--region Variables
---@type GameManager
local Instance = nil

-- 게임 상태
local beanCount = 0           -- 수집한 콩 개수
local targetBeanCount = 5     -- 목표 콩 개수 (5개 퀘스트 구역)
local isGameStarted = false   -- 게임 시작 여부
local isGameCleared = false   -- 게임 클리어 여부

-- 컴포넌트
local SyncView = nil

-- 외부 매니저 참조
---@type table
local uiManager = nil
---@type table
local soundManager = nil

-- 이벤트 콜백
local onGameClearedCallbacks = {}
--endregion

--region Lifecycle
function awake()
    -- 싱글톤 설정
    if Instance == nil then
        Instance = self
        Debug.Log("[GameManager] 초기화 완료")
    else
        Debug.Log("[GameManager] 이미 인스턴스가 존재합니다!")
        self.gameObject:SetActive(false)
        return
    end

    -- SyncView 가져오기
    SyncView = self:GetComponent("VivenCustomSyncView")
end

function start()
    -- UIManager 찾기
    local uiManagerObj = GameObject.Find("UIManager")
    if uiManagerObj ~= nil then
        uiManager = uiManagerObj:GetLuaComponent("UIManager")
        if uiManager ~= nil then
            Debug.Log("[GameManager] UIManager 연동 완료")
        end
    end

    -- SoundManager 찾기
    local soundManagerObj = GameObject.Find("SoundManager")
    if soundManagerObj ~= nil then
        soundManager = soundManagerObj:GetLuaComponent("SoundManager")
        if soundManager ~= nil then
            Debug.Log("[GameManager] SoundManager 연동 완료")
        end
    end

    -- 게임 초기화 및 자동 시작
    ResetGame()
    StartGame()

    UI.ToastMessage("의왕시 설화 탐험에 오신 것을 환영합니다!")
end

function onEnable()
    -- 이벤트 리스너 등록
end

function onDisable()
    -- 이벤트 리스너 해제
end
--endregion

--region Game State Management
-- 게임 시작
function StartGame()
    if isGameStarted then
        Debug.Log("[GameManager] 게임이 이미 시작되었습니다.")
        return
    end

    isGameStarted = true
    beanCount = 0
    isGameCleared = false

    UI.ToastMessage("게임 시작! 5개의 콩을 모으세요!")
    Debug.Log("[GameManager] 게임 시작")

    UpdateUI()
end

-- 게임 리셋
function ResetGame()
    isGameStarted = false
    isGameCleared = false
    beanCount = 0

    Debug.Log("[GameManager] 게임 리셋")
    UpdateUI()
end

-- 게임 클리어 확인 (콩 5개 수집 완료)
function CheckGameClear()
    if beanCount >= targetBeanCount and not isGameCleared then
        isGameCleared = true
        -- 토스트 메시지는 EndingQuest에서 처리 ("새로운 퀘스트가 있습니다!")
        Debug.Log("[GameManager] 콩 5개 수집 완료! 엔딩 퀘스트 시작 트리거")

        -- 클리어 콜백 호출 (EndingQuest.OnAllBeansCollected 등)
        OnGameCleared()
    end
end

-- 게임 클리어 시 호출
function OnGameCleared()
    Debug.Log("[GameManager] 클리어 처리 중...")

    -- 등록된 콜백 호출
    for _, callback in ipairs(onGameClearedCallbacks) do
        local ok, err = pcall(callback)
        if not ok then
            Debug.LogError("[GameManager] 클리어 콜백 오류: " .. tostring(err))
        end
    end
end

--- 게임 클리어 콜백 등록 (공개 API)
---@param callback function 클리어 시 호출될 함수
function RegisterOnGameCleared(callback)
    if callback ~= nil then
        table.insert(onGameClearedCallbacks, callback)
        Debug.Log("[GameManager] 클리어 콜백 등록 완료")
    end
end

--- 게임 클리어 콜백 해제
---@param callback function 해제할 콜백 함수
function UnregisterOnGameCleared(callback)
    for i, cb in ipairs(onGameClearedCallbacks) do
        if cb == callback then
            table.remove(onGameClearedCallbacks, i)
            Debug.Log("[GameManager] 클리어 콜백 해제 완료")
            return
        end
    end
end
--endregion

--region Bean Management
-- 콩 추가 (공개 API)
function AddBean(amount)
    if not isGameStarted then
        Debug.Log("[GameManager] 게임이 시작되지 않았습니다.")
        return false
    end

    if isGameCleared then
        Debug.Log("[GameManager] 이미 게임이 클리어되었습니다.")
        return false
    end

    local previousCount = beanCount
    beanCount = beanCount + (amount or 1)

    Debug.Log(string.format("[GameManager] 콩 획득: %d -> %d", previousCount, beanCount))
    UI.ToastMessage(string.format("콩 획득! (%d/%d)", beanCount, targetBeanCount))

    -- 효과음 재생
    PlayBeanSFX()

    UpdateUI()
    CheckGameClear()

    -- 네트워크 동기화 (멀티플레이어용) - pcall로 안전하게 처리
    if SyncView ~= nil then
        local ok, isMine = pcall(function() return SyncView.IsMine end)
        if ok and isMine then
            SyncBeanCount()
        end
    end

    return true
end

-- 현재 콩 개수 반환 (공개 API)
function GetBeanCount()
    return beanCount
end

-- 목표 콩 개수 반환
function GetTargetBeanCount()
    return targetBeanCount
end

-- 게임 시작 상태 확인
function IsGameStarted()
    return isGameStarted
end

-- 게임 클리어 상태 확인
function IsGameCleared()
    return isGameCleared
end
--endregion

--region Network Sync
-- 네트워크 동기화 (SyncView 사용)
function SyncBeanCount()
    if SyncView == nil then
        return
    end

    -- RPC로 모든 플레이어에게 콩 개수 전송 (pcall로 오류 방지)
    local ok, err = pcall(function()
        SyncView:SendRPC("OnBeanCountSynced", RPCSendOption.Others, { beanCount })
    end)
    if not ok then
        Debug.Log("[GameManager] RPC 전송 실패 (오프라인 모드): " .. tostring(err))
    end
end

-- RPC 수신: 콩 개수 동기화
function OnBeanCountSynced(functionName, messageId, mode, senderId, serializedParams)
    if serializedParams ~= nil and #serializedParams > 0 then
        beanCount = tonumber(serializedParams[1]) or 0
        Debug.Log(string.format("[GameManager] 콩 개수 동기화: %d", beanCount))
        UpdateUI()
        CheckGameClear()
    end
end

-- SyncView 초기화 완료
function onSyncViewInitialized()
    Debug.Log("[GameManager] SyncView 초기화 완료")
end
--endregion

--region UI Update
-- UI 업데이트
function UpdateUI()
    -- UIManager가 있으면 사용
    if uiManager ~= nil then
        uiManager.UpdateBeanCount(beanCount, true)
    end

    Debug.Log(string.format("[GameManager] UI 업데이트: 콩 %d/%d", beanCount, targetBeanCount))
end

-- 효과음 재생 (콩 획득 시)
function PlayBeanSFX()
    if soundManager ~= nil then
        soundManager.PlayBeanCollectSFX()
    end
end
--endregion

--region Public Static Access
-- 다른 스크립트에서 GameManager에 접근
function GetInstance()
    return Instance
end
--endregion
