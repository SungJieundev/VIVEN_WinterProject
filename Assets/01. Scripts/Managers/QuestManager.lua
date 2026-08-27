--region Variables
-- 코루틴 유틸
local util = require 'xlua.util'

-- Injection
local _INJECTED_ORDER = 0
local function checkInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    assert(OBJECT, _INJECTED_ORDER .. "th object is missing")
    return OBJECT
end
local function NullableInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    if OBJECT == nil then
        Debug.Log(_INJECTED_ORDER .. "th object is missing")
    end
    return OBJECT
end

-- UI Injection (공용 퀘스트 UI - Inspector에서 연결)
QuestPanel = NullableInject(QuestPanel)
TitleText = NullableInject(TitleText)
HintText = NullableInject(HintText)
StatusText = NullableInject(StatusText)

-- TMP 컴포넌트
---@type TMP_Text
local titleTextTmp = nil
---@type TMP_Text
local hintTextTmp = nil
---@type TMP_Text
local statusTextTmp = nil

-- 현재 퀘스트 UI 상태
local isUIShowing = false

---@type QuestManager
local Instance = nil

-- 퀘스트 상태 상수
local QuestState = {
    LOCKED = "locked",
    AVAILABLE = "available",
    ACTIVE = "active",
    COMPLETED = "completed"
}

-- 퀘스트 목록 (상태: locked, available, active, completed)
local quests = {
    -- 튜토리얼 (입장 시 자동 시작)
    { id = "quest_tutorial", zone = "Entrance", status = QuestState.AVAILABLE, giveBean = true },
    -- 콩 획득 퀘스트 (NPC 대화로 시작)
    { id = "quest_cheonggyesa", zone = "Cheonggyesa", status = QuestState.AVAILABLE, giveBean = true },
    { id = "quest_moraksan", zone = "Moraksan", status = QuestState.AVAILABLE, giveBean = true },
    { id = "quest_brothers", zone = "ThreeBrothers", status = QuestState.AVAILABLE, giveBean = true },
    { id = "quest_hauhyeon", zone = "Hauhyeon", status = QuestState.AVAILABLE, giveBean = true },
    -- 힐링존 (퀘스트 없음)
    -- { id = "quest_lake", zone = "BaegunLake", status = QuestState.AVAILABLE, giveBean = false },
    -- { id = "quest_railway", zone = "RailwayMuseum", status = QuestState.AVAILABLE, giveBean = false },
}

-- 현재 진행 중인 퀘스트 ID (nil이면 진행 중인 퀘스트 없음)
local activeQuestId = nil

-- 컴포넌트
local SyncView = nil

-- 네트워크 관련
local isHost = false
local hostId = nil

-- 이벤트 콜백 (외부 스크립트 알림용)
local onQuestStartedCallbacks = {}
local onQuestCompletedCallbacks = {}
local onQuestAbandonedCallbacks = {}

-- Room Prop 키 접두사
local ROOM_PROP_PREFIX = "Quest_"
local ROOM_PROP_ACTIVE = "Quest_ActiveId"
--endregion

--region Lifecycle
function awake()
    -- 싱글톤 설정
    if Instance == nil then
        Instance = self
        Debug.Log("[QuestManager] 초기화 완료")
    else
        Debug.Log("[QuestManager] 이미 인스턴스가 존재합니다!")
        self.gameObject:SetActive(false)
        return
    end

    -- SyncView 가져오기
    SyncView = self:GetComponent("VivenCustomSyncView")

    -- TMP 컴포넌트 가져오기
    if TitleText ~= nil then
        titleTextTmp = TitleText:GetComponent(typeof(TMP_Text))
    end
    if HintText ~= nil then
        hintTextTmp = HintText:GetComponent(typeof(TMP_Text))
    end
    if StatusText ~= nil then
        statusTextTmp = StatusText:GetComponent(typeof(TMP_Text))
    end

    -- UI 초기 상태: 숨김
    if QuestPanel ~= nil then
        QuestPanel:SetActive(false)
    end
end

function start()
    -- 초기화 로그
    Debug.Log("[QuestManager] 퀘스트 " .. #quests .. "개 등록됨")
end

function onEnable()
    -- Room 이벤트 리스너는 SyncView 초기화 후 설정됨
end

function onDisable()
    -- 콜백 정리
    onQuestStartedCallbacks = {}
    onQuestCompletedCallbacks = {}
    onQuestAbandonedCallbacks = {}
end

-- SyncView 초기화 완료 시 호출
function onSyncViewInitialized()
    Debug.Log("[QuestManager] SyncView 초기화 완료")

    -- Host 여부 확인
    UpdateHostStatus()

    -- 기존 Room Prop에서 퀘스트 상태 복원
    RestoreQuestStateFromRoomProp()
end

-- 소유권 변경 시 호출
function onOwnershipChanged(isMine)
    Debug.Log("[QuestManager] 소유권 변경: " .. tostring(isMine))
    UpdateHostStatus()
end
--endregion

--region Public API
-- 퀘스트 시작 가능 여부 확인
---@param questId string 퀘스트 ID
---@return boolean 시작 가능 여부
function CanStartQuest(questId)
    -- 이미 다른 퀘스트 진행 중이면 불가
    if activeQuestId ~= nil then
        Debug.Log("[QuestManager] 이미 퀘스트 진행 중: " .. activeQuestId)
        return false
    end

    -- 퀘스트 찾기
    local quest = FindQuest(questId)
    if quest == nil then
        Debug.Log("[QuestManager] 퀘스트를 찾을 수 없음: " .. questId)
        return false
    end

    -- available 또는 completed(재도전) 상태만 시작 가능
    if quest.status ~= QuestState.AVAILABLE and quest.status ~= QuestState.COMPLETED then
        Debug.Log("[QuestManager] 퀘스트 상태가 시작 불가: " .. quest.status)
        return false
    end

    return true
end

-- 퀘스트 시작 (네트워크 동기화 포함)
---@param questId string 퀘스트 ID
---@return boolean 시작 성공 여부
function StartQuest(questId)
    if not CanStartQuest(questId) then
        return false
    end

    local quest = FindQuest(questId)

    -- 재도전인 경우 보상 비활성화
    local isRetry = (quest.status == QuestState.COMPLETED)
    if isRetry then
        quest.giveBean = false
    end

    quest.status = QuestState.ACTIVE
    activeQuestId = questId

    Debug.Log("[QuestManager] 퀘스트 시작: " .. questId .. (isRetry and " (재도전)" or ""))

    -- Room Prop에 상태 저장
    SaveQuestStateToRoomProp(questId)

    -- 다른 플레이어에게 알림
    BroadcastQuestStarted(questId, isRetry)

    -- 콜백 호출
    InvokeCallbacks(onQuestStartedCallbacks, questId, quest.giveBean)

    return true
end

-- 퀘스트 완료 (네트워크 동기화 포함)
---@param questId string 퀘스트 ID
---@param success boolean 성공 여부
function CompleteQuest(questId, success)
    local quest = FindQuest(questId)
    if quest == nil then
        Debug.Log("[QuestManager] 퀘스트를 찾을 수 없음: " .. questId)
        return
    end

    if quest.status ~= QuestState.ACTIVE then
        Debug.Log("[QuestManager] 활성 상태가 아닌 퀘스트: " .. questId)
        return
    end

    local previousGiveBean = quest.giveBean

    if success then
        quest.status = QuestState.COMPLETED
        Debug.Log("[QuestManager] 퀘스트 완료: " .. questId)
    else
        -- 실패 시 다시 available로 (보상 복구)
        quest.status = QuestState.AVAILABLE
        quest.giveBean = true  -- 실패 시 보상 복구
        Debug.Log("[QuestManager] 퀘스트 실패, 재시도 가능: " .. questId)
    end

    activeQuestId = nil

    -- Room Prop에 상태 저장
    SaveQuestStateToRoomProp(questId)

    -- 다른 플레이어에게 알림
    BroadcastQuestCompleted(questId, success, previousGiveBean)

    -- 콜백 호출
    InvokeCallbacks(onQuestCompletedCallbacks, questId, success, previousGiveBean)
end

-- 퀘스트 포기 (네트워크 동기화 포함)
---@param questId string 퀘스트 ID
function AbandonQuest(questId)
    local quest = FindQuest(questId)
    if quest == nil then
        return
    end

    if quest.status ~= QuestState.ACTIVE then
        Debug.Log("[QuestManager] 활성 상태가 아닌 퀘스트는 포기 불가: " .. questId)
        return
    end

    quest.status = QuestState.AVAILABLE
    quest.giveBean = true  -- 포기 시 보상 복구
    activeQuestId = nil

    Debug.Log("[QuestManager] 퀘스트 포기: " .. questId)
    UI.ToastMessage("퀘스트를 포기했습니다.")

    -- Room Prop에 상태 저장
    SaveQuestStateToRoomProp(questId)

    -- 다른 플레이어에게 알림
    BroadcastQuestAbandoned(questId)

    -- 콜백 호출
    InvokeCallbacks(onQuestAbandonedCallbacks, questId)
end

-- 퀘스트 재도전 (StartQuest로 통합, 하위 호환용)
---@param questId string 퀘스트 ID
---@return boolean 재도전 가능 여부
function RetryQuest(questId)
    local quest = FindQuest(questId)
    if quest == nil then
        return false
    end

    if quest.status ~= QuestState.COMPLETED then
        Debug.Log("[QuestManager] 완료되지 않은 퀘스트는 재도전 불가: " .. questId)
        return false
    end

    return StartQuest(questId)
end
--endregion

--region UI API (공용 퀘스트 UI 관리)
-- 퀘스트 UI 표시
---@param title string 퀘스트 제목
---@param hint string 힌트 텍스트
function ShowQuestUI(title, hint)
    if QuestPanel == nil then
        Debug.Log("[QuestManager] QuestPanel이 설정되지 않았습니다!")
        return
    end

    -- 텍스트 설정
    if titleTextTmp ~= nil then
        titleTextTmp.text = title or ""
    end
    if hintTextTmp ~= nil then
        hintTextTmp.text = hint or ""
    end
    if statusTextTmp ~= nil then
        statusTextTmp.text = ""
    end

    -- 패널 활성화
    QuestPanel:SetActive(true)
    isUIShowing = true

    Debug.Log("[QuestManager] 퀘스트 UI 표시: " .. (title or ""))
end

-- 퀘스트 상태 텍스트 업데이트
---@param status string 상태 텍스트
function UpdateQuestStatus(status)
    if statusTextTmp ~= nil then
        statusTextTmp.text = status or ""
    end
end

-- 퀘스트 힌트 텍스트 업데이트
---@param hint string 힌트 텍스트
function UpdateQuestHint(hint)
    if hintTextTmp ~= nil then
        hintTextTmp.text = hint or ""
    end
end

-- 퀘스트 UI 숨기기
function HideQuestUI()
    if QuestPanel == nil then
        return
    end

    QuestPanel:SetActive(false)
    isUIShowing = false

    Debug.Log("[QuestManager] 퀘스트 UI 숨김")
end

-- 퀘스트 UI 딜레이 후 숨기기
---@param delay number 딜레이 시간(초)
function HideQuestUIDelayed(delay)
    if QuestPanel == nil then
        return
    end

    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(delay))
        HideQuestUI()
    end))
end

-- 퀘스트 UI 표시 여부 확인
---@return boolean UI 표시 여부
function IsQuestUIShowing()
    return isUIShowing
end
--endregion

--region Query API
-- 현재 활성 퀘스트 ID 반환
---@return string|nil 활성 퀘스트 ID
function GetActiveQuestId()
    return activeQuestId
end

-- 퀘스트 진행 중 여부
---@return boolean 퀘스트 진행 중 여부
function IsQuestActive()
    return activeQuestId ~= nil
end

-- 특정 퀘스트 상태 조회
---@param questId string 퀘스트 ID
---@return string|nil 퀘스트 상태
function GetQuestStatus(questId)
    local quest = FindQuest(questId)
    if quest == nil then
        return nil
    end
    return quest.status
end

-- 퀘스트 보상 지급 여부 확인
---@param questId string 퀘스트 ID
---@return boolean 보상 지급 여부
function ShouldGiveBean(questId)
    local quest = FindQuest(questId)
    if quest == nil then
        return false
    end
    return quest.giveBean
end

-- 완료된 퀘스트 수 반환
---@return number 완료된 퀘스트 수
function GetCompletedQuestCount()
    local count = 0
    for _, quest in ipairs(quests) do
        if quest.status == QuestState.COMPLETED then
            count = count + 1
        end
    end
    return count
end

-- Host 여부 확인
---@return boolean Host 여부
function IsHost()
    return isHost
end

-- 퀘스트 상태 상수 반환 (외부 사용용)
---@return table QuestState 상수 테이블
function GetQuestState()
    return QuestState
end

-- 특정 구역의 퀘스트 ID 반환
---@param zone string 구역 이름
---@return string|nil 퀘스트 ID
function GetQuestIdByZone(zone)
    for _, quest in ipairs(quests) do
        if quest.zone == zone then
            return quest.id
        end
    end
    return nil
end
--endregion

--region Callback Registration API
-- 퀘스트 시작 콜백 등록
---@param callback function callback(questId, giveBean)
function RegisterOnQuestStarted(callback)
    if callback ~= nil then
        table.insert(onQuestStartedCallbacks, callback)
        Debug.Log("[QuestManager] 퀘스트 시작 콜백 등록됨")
    end
end

-- 퀘스트 완료 콜백 등록
---@param callback function callback(questId, success, giveBean)
function RegisterOnQuestCompleted(callback)
    if callback ~= nil then
        table.insert(onQuestCompletedCallbacks, callback)
        Debug.Log("[QuestManager] 퀘스트 완료 콜백 등록됨")
    end
end

-- 퀘스트 포기 콜백 등록
---@param callback function callback(questId)
function RegisterOnQuestAbandoned(callback)
    if callback ~= nil then
        table.insert(onQuestAbandonedCallbacks, callback)
        Debug.Log("[QuestManager] 퀘스트 포기 콜백 등록됨")
    end
end

-- 콜백 해제
---@param callback function
function UnregisterCallback(callback)
    RemoveFromTable(onQuestStartedCallbacks, callback)
    RemoveFromTable(onQuestCompletedCallbacks, callback)
    RemoveFromTable(onQuestAbandonedCallbacks, callback)
end
--endregion

--region Internal Functions
-- 퀘스트 찾기
---@param questId string 퀘스트 ID
---@return table|nil 퀘스트 테이블
function FindQuest(questId)
    for _, quest in ipairs(quests) do
        if quest.id == questId then
            return quest
        end
    end
    return nil
end

-- 테이블에서 항목 제거
---@param tbl table
---@param item any
function RemoveFromTable(tbl, item)
    for i = #tbl, 1, -1 do
        if tbl[i] == item then
            table.remove(tbl, i)
        end
    end
end

-- 콜백 호출
---@param callbacks table
---@vararg any
function InvokeCallbacks(callbacks, ...)
    for _, callback in ipairs(callbacks) do
        local success, err = pcall(callback, ...)
        if not success then
            Debug.Log("[QuestManager] 콜백 실행 오류: " .. tostring(err))
        end
    end
end
--endregion

--region Network Sync (Room Prop)
-- Host 상태 업데이트
function UpdateHostStatus()
    if SyncView == nil then
        isHost = true  -- SyncView 없으면 싱글플레이어
        hostId = Player.Mine.UserID
        return
    end

    isHost = SyncView.IsMine
    hostId = SyncView.MotherObject.ControlUserId

    Debug.Log("[QuestManager] Host 상태: " .. tostring(isHost) .. ", HostId: " .. tostring(hostId))
end

-- Room Prop에 퀘스트 상태 저장
---@param questId string 퀘스트 ID
function SaveQuestStateToRoomProp(questId)
    local quest = FindQuest(questId)
    if quest == nil then
        return
    end

    -- 퀘스트 상태 저장: Quest_[questId] = "status,giveBean"
    local propKey = ROOM_PROP_PREFIX .. questId
    local propValue = quest.status .. "," .. tostring(quest.giveBean)
    Room.SetRoomProp(propKey, propValue)

    -- 현재 활성 퀘스트 ID 저장
    Room.SetRoomProp(ROOM_PROP_ACTIVE, activeQuestId or "")

    Debug.Log("[QuestManager] Room Prop 저장: " .. propKey .. " = " .. propValue)
end

-- Room Prop에서 퀘스트 상태 복원
function RestoreQuestStateFromRoomProp()
    Debug.Log("[QuestManager] Room Prop에서 상태 복원 시작")

    -- 활성 퀘스트 복원
    local activeId = Room.GetRoomProp(ROOM_PROP_ACTIVE)
    if activeId ~= nil and activeId ~= "" then
        activeQuestId = activeId
        Debug.Log("[QuestManager] 활성 퀘스트 복원: " .. activeId)
    else
        activeQuestId = nil
    end

    -- 각 퀘스트 상태 복원
    for _, quest in ipairs(quests) do
        local propKey = ROOM_PROP_PREFIX .. quest.id
        local propValue = Room.GetRoomProp(propKey)

        if propValue ~= nil and propValue ~= "" then
            local parts = SplitString(propValue, ",")
            if #parts >= 2 then
                quest.status = parts[1]
                quest.giveBean = (parts[2] == "true")
                Debug.Log("[QuestManager] 퀘스트 복원: " .. quest.id .. " = " .. quest.status)
            end
        end
    end

    Debug.Log("[QuestManager] Room Prop에서 상태 복원 완료")
end

-- 문자열 분리 유틸리티
---@param str string
---@param delimiter string
---@return table
function SplitString(str, delimiter)
    local result = {}
    for match in (str .. delimiter):gmatch("(.-)" .. delimiter) do
        table.insert(result, match)
    end
    return result
end
--endregion

--region Network Sync (RPC Broadcast)
-- 퀘스트 시작 브로드캐스트
---@param questId string
---@param isRetry boolean
function BroadcastQuestStarted(questId, isRetry)
    if SyncView == nil then
        return
    end

    -- pcall로 RPC 오류 방지 (네트워크 미연결 시)
    local success, err = pcall(function()
        SyncView:SendRPC("RPC_OnQuestStarted", RPCSendOption.Others, { questId, tostring(isRetry) })
    end)
    if success then
        Debug.Log("[QuestManager] RPC 전송: 퀘스트 시작 " .. questId)
    else
        Debug.Log("[QuestManager] RPC 전송 실패 (오프라인 모드): " .. tostring(err))
    end
end

-- 퀘스트 완료 브로드캐스트
---@param questId string
---@param success boolean
---@param giveBean boolean
function BroadcastQuestCompleted(questId, success, giveBean)
    if SyncView == nil then
        return
    end

    local ok, err = pcall(function()
        SyncView:SendRPC("RPC_OnQuestCompleted", RPCSendOption.Others, { questId, tostring(success), tostring(giveBean) })
    end)
    if ok then
        Debug.Log("[QuestManager] RPC 전송: 퀘스트 완료 " .. questId)
    else
        Debug.Log("[QuestManager] RPC 전송 실패 (오프라인 모드): " .. tostring(err))
    end
end

-- 퀘스트 포기 브로드캐스트
---@param questId string
function BroadcastQuestAbandoned(questId)
    if SyncView == nil then
        return
    end

    local ok, err = pcall(function()
        SyncView:SendRPC("RPC_OnQuestAbandoned", RPCSendOption.Others, { questId })
    end)
    if ok then
        Debug.Log("[QuestManager] RPC 전송: 퀘스트 포기 " .. questId)
    else
        Debug.Log("[QuestManager] RPC 전송 실패 (오프라인 모드): " .. tostring(err))
    end
end
--endregion

--region RPC Handlers
-- RPC 수신: 퀘스트 시작
function RPC_OnQuestStarted(functionName, messageId, mode, senderId, serializedParams)
    if serializedParams == nil or #serializedParams < 2 then
        return
    end

    local questId = serializedParams[1]
    local isRetry = (serializedParams[2] == "true")

    Debug.Log("[QuestManager] RPC 수신: 퀘스트 시작 " .. questId .. " from " .. senderId)

    -- 로컬 상태 업데이트 (Room Prop에서 이미 동기화됨, 추가 처리용)
    local quest = FindQuest(questId)
    if quest ~= nil then
        if isRetry then
            quest.giveBean = false
        end
        quest.status = QuestState.ACTIVE
        activeQuestId = questId

        -- 콜백 호출
        InvokeCallbacks(onQuestStartedCallbacks, questId, quest.giveBean)
    end
end

-- RPC 수신: 퀘스트 완료
function RPC_OnQuestCompleted(functionName, messageId, mode, senderId, serializedParams)
    if serializedParams == nil or #serializedParams < 3 then
        return
    end

    local questId = serializedParams[1]
    local success = (serializedParams[2] == "true")
    local giveBean = (serializedParams[3] == "true")

    Debug.Log("[QuestManager] RPC 수신: 퀘스트 완료 " .. questId .. " (성공: " .. tostring(success) .. ") from " .. senderId)

    -- 로컬 상태 업데이트
    local quest = FindQuest(questId)
    if quest ~= nil then
        if success then
            quest.status = QuestState.COMPLETED
        else
            quest.status = QuestState.AVAILABLE
            quest.giveBean = true
        end
        activeQuestId = nil

        -- 콜백 호출
        InvokeCallbacks(onQuestCompletedCallbacks, questId, success, giveBean)
    end
end

-- RPC 수신: 퀘스트 포기
function RPC_OnQuestAbandoned(functionName, messageId, mode, senderId, serializedParams)
    if serializedParams == nil or #serializedParams < 1 then
        return
    end

    local questId = serializedParams[1]

    Debug.Log("[QuestManager] RPC 수신: 퀘스트 포기 " .. questId .. " from " .. senderId)

    -- 로컬 상태 업데이트
    local quest = FindQuest(questId)
    if quest ~= nil then
        quest.status = QuestState.AVAILABLE
        quest.giveBean = true
        activeQuestId = nil

        -- 콜백 호출
        InvokeCallbacks(onQuestAbandonedCallbacks, questId)
    end
end
--endregion

--region Singleton Access
-- 다른 스크립트에서 QuestManager 접근
---@return QuestManager
function GetInstance()
    return Instance
end
--endregion
