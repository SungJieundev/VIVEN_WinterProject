--region Variables
---@type ZoneManager
local Instance = nil

-- 구역 정의
local Zone = {
    NONE = "None",
    ENTRANCE = "Entrance",
    MORAKSAN = "Moraksan",
    THREE_BROTHERS = "ThreeBrothers",
    CHEONGGYESA = "Cheonggyesa",
    HAUHYEON = "Hauhyeon",
    BAEGUN_LAKE = "BaegunLake",
    RAILWAY_MUSEUM = "RailwayMuseum"
}

-- 구역별 정보
-- bgm: SoundManager의 Audio_BGM_XXX 자식 오브젝트 키 (예: "Main" → Audio_BGM_Main)
local zoneInfo = {
    [Zone.ENTRANCE] = {
        displayName = "입구 광장",
        bgm = "Main",
        description = "의왕시 설화 탐험의 시작점"
    },
    [Zone.MORAKSAN] = {
        displayName = "모락산",
        bgm = "Calm",          -- 테스트용 (실제로는 Upbeat 등)
        description = "구름을 타고 정상을 향해!"
    },
    [Zone.THREE_BROTHERS] = {
        displayName = "삼형제 바위",
        bgm = "Calm",
        description = "세 형제의 보물을 찾아라"
    },
    [Zone.CHEONGGYESA] = {
        displayName = "청계사",
        bgm = "Calm",
        description = "숨겨진 진짜 불상을 찾아라"
    },
    [Zone.HAUHYEON] = {
        displayName = "하우현 성당",
        bgm = "Main",
        description = "성수로 검은 콩을 정화하라"
    },
    [Zone.BAEGUN_LAKE] = {
        displayName = "백운 호수",
        bgm = "Main",
        description = "뜰채로 떠다니는 콩을 건져라"
    },
    [Zone.RAILWAY_MUSEUM] = {
        displayName = "철도 박물관",
        bgm = "Main",
        description = "추억을 사진에 담아라"
    }
}

-- 현재 구역
local currentZone = Zone.NONE
local previousZone = Zone.NONE

-- 컴포넌트
local SyncView = nil

-- 외부 매니저 참조 (Optional)
local soundManager = nil
local uiManager = nil

-- 네트워크 관련
local isHost = false
local hostId = nil

-- 이벤트 콜백
local onZoneEnterCallbacks = {}
local onZoneExitCallbacks = {}

-- Room Prop 키
local ROOM_PROP_CURRENT_ZONE = "Zone_Current"

-- BGM 크로스페이드 설정
local BGM_CROSSFADE_DURATION = 1.5  -- 초
--endregion

--region Lifecycle
function awake()
    -- 싱글톤 설정
    if Instance == nil then
        Instance = self
        Debug.Log("[ZoneManager] 초기화 완료")
    else
        Debug.Log("[ZoneManager] 이미 인스턴스가 존재합니다!")
        self.gameObject:SetActive(false)
        return
    end

    -- SyncView 가져오기
    SyncView = self:GetComponent("VivenCustomSyncView")
end

function start()
    -- SoundManager 찾기 (Optional)
    local soundManagerObj = GameObject.Find("SoundManager")
    if soundManagerObj ~= nil then
        soundManager = soundManagerObj:GetLuaComponent("SoundManager")
        if soundManager ~= nil then
            Debug.Log("[ZoneManager] SoundManager 연동 완료")
        end
    end

    -- UIManager 찾기 (Optional)
    local uiManagerObj = GameObject.Find("UIManager")
    if uiManagerObj ~= nil then
        uiManager = uiManagerObj:GetLuaComponent("UIManager")
        if uiManager ~= nil then
            Debug.Log("[ZoneManager] UIManager 연동 완료")
        end
    end

    Debug.Log("[ZoneManager] 구역 " .. GetZoneCount() .. "개 등록됨")
end

function onEnable()
    -- Room 이벤트 리스너는 SyncView 초기화 후 설정됨
end

function onDisable()
    -- 콜백 정리
    onZoneEnterCallbacks = {}
    onZoneExitCallbacks = {}
end

-- SyncView 초기화 완료 시 호출
function onSyncViewInitialized()
    Debug.Log("[ZoneManager] SyncView 초기화 완료")

    -- Host 여부 확인
    UpdateHostStatus()

    -- 기존 Room Prop에서 구역 상태 복원
    RestoreZoneStateFromRoomProp()
end

-- 소유권 변경 시 호출
function onOwnershipChanged(isMine)
    Debug.Log("[ZoneManager] 소유권 변경: " .. tostring(isMine))
    UpdateHostStatus()
end
--endregion

--region Public API
-- 구역 진입 (ZoneTrigger에서 호출)
---@param zoneName string 구역 이름
---@param playerId string|nil 플레이어 ID (nil이면 로컬 플레이어)
function EnterZone(zoneName, playerId)
    -- 유효한 구역인지 확인
    if not IsValidZone(zoneName) then
        Debug.Log("[ZoneManager] 유효하지 않은 구역: " .. tostring(zoneName))
        return
    end

    -- 같은 구역이면 무시
    if currentZone == zoneName then
        return
    end

    -- 이전 구역 저장
    previousZone = currentZone

    -- 이전 구역 이탈 처리
    if previousZone ~= Zone.NONE then
        OnZoneExit(previousZone)
    end

    -- 새 구역 진입
    currentZone = zoneName
    Debug.Log("[ZoneManager] 구역 진입: " .. zoneName)

    -- 구역 진입 처리
    OnZoneEnter(zoneName)

    -- Room Prop에 상태 저장
    SaveZoneStateToRoomProp()

    -- 다른 플레이어에게 알림
    BroadcastZoneChanged(zoneName)
end

-- 구역 이탈 (명시적 호출용)
---@param zoneName string 구역 이름
function ExitZone(zoneName)
    if currentZone ~= zoneName then
        Debug.Log("[ZoneManager] 현재 구역이 아님: " .. tostring(zoneName))
        return
    end

    OnZoneExit(zoneName)
    previousZone = currentZone
    currentZone = Zone.NONE

    Debug.Log("[ZoneManager] 구역 이탈: " .. zoneName)

    -- Room Prop에 상태 저장
    SaveZoneStateToRoomProp()
end

-- 현재 구역 반환
---@return string 현재 구역 이름
function GetCurrentZone()
    return currentZone
end

-- 이전 구역 반환
---@return string 이전 구역 이름
function GetPreviousZone()
    return previousZone
end

-- 구역 정보 반환
---@param zoneName string 구역 이름
---@return table|nil 구역 정보
function GetZoneInfo(zoneName)
    return zoneInfo[zoneName]
end

-- 구역 표시 이름 반환
---@param zoneName string 구역 이름
---@return string 표시 이름
function GetZoneDisplayName(zoneName)
    local info = zoneInfo[zoneName]
    if info ~= nil then
        return info.displayName
    end
    return zoneName
end

-- 구역 BGM 키 반환
---@param zoneName string 구역 이름
---@return string|nil BGM 키
function GetZoneBGM(zoneName)
    local info = zoneInfo[zoneName]
    if info ~= nil then
        return info.bgm
    end
    return nil
end

-- 유효한 구역인지 확인
---@param zoneName string 구역 이름
---@return boolean 유효 여부
function IsValidZone(zoneName)
    return zoneInfo[zoneName] ~= nil
end

-- 구역 상수 반환 (외부 사용용)
---@return table Zone 상수 테이블
function GetZone()
    return Zone
end

-- 등록된 구역 수 반환
---@return number 구역 수
function GetZoneCount()
    local count = 0
    for _ in pairs(zoneInfo) do
        count = count + 1
    end
    return count
end

-- Host 여부 확인
---@return boolean Host 여부
function IsHost()
    return isHost
end
--endregion

--region Callback Registration API
-- 구역 진입 콜백 등록
---@param callback function callback(zoneName, zoneInfo)
function RegisterOnZoneEnter(callback)
    if callback ~= nil then
        table.insert(onZoneEnterCallbacks, callback)
        Debug.Log("[ZoneManager] 구역 진입 콜백 등록됨")
    end
end

-- 구역 이탈 콜백 등록
---@param callback function callback(zoneName)
function RegisterOnZoneExit(callback)
    if callback ~= nil then
        table.insert(onZoneExitCallbacks, callback)
        Debug.Log("[ZoneManager] 구역 이탈 콜백 등록됨")
    end
end

-- 콜백 해제
---@param callback function
function UnregisterCallback(callback)
    RemoveFromTable(onZoneEnterCallbacks, callback)
    RemoveFromTable(onZoneExitCallbacks, callback)
end
--endregion

--region Internal Functions
-- 구역 진입 처리
---@param zoneName string
function OnZoneEnter(zoneName)
    local info = zoneInfo[zoneName]
    if info == nil then
        return
    end

    -- UI 표시
    ShowZoneUI(zoneName, info)

    -- BGM 전환
    ChangeBGM(info.bgm)

    -- 콜백 호출
    InvokeCallbacks(onZoneEnterCallbacks, zoneName, info)
end

-- 구역 이탈 처리
---@param zoneName string
function OnZoneExit(zoneName)
    -- 콜백 호출
    InvokeCallbacks(onZoneExitCallbacks, zoneName)
end

-- 구역 UI 표시 (Toast 메시지 사용)
---@param zoneName string
---@param info table
function ShowZoneUI(zoneName, info)
    -- Toast 메시지로 구역 진입 알림
    local message = info.displayName
    if info.description ~= nil and info.description ~= "" then
        message = info.displayName .. " - " .. info.description
    end
    UI.ToastMessage(message)

    Debug.Log("[ZoneManager] 구역 표시: " .. info.displayName)
end

-- BGM 전환
---@param bgmKey string BGM 키 (예: "Main", "Calm")
function ChangeBGM(bgmKey)
    if bgmKey == nil or bgmKey == "" then
        return
    end

    -- SoundManager가 있으면 크로스페이드 사용 (dot 문법)
    if soundManager ~= nil then
        if soundManager.CrossFadeBGM ~= nil then
            soundManager.CrossFadeBGM(bgmKey, BGM_CROSSFADE_DURATION)
        elseif soundManager.PlayBGM ~= nil then
            soundManager.PlayBGM(bgmKey)
        end
        Debug.Log("[ZoneManager] BGM 전환: " .. bgmKey)
    else
        -- SoundManager 없으면 로그만 출력
        Debug.Log("[ZoneManager] BGM 전환 예정 (SoundManager 없음): " .. bgmKey)
    end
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
            Debug.Log("[ZoneManager] 콜백 실행 오류: " .. tostring(err))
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

    Debug.Log("[ZoneManager] Host 상태: " .. tostring(isHost) .. ", HostId: " .. tostring(hostId))
end

-- Room Prop에 구역 상태 저장
function SaveZoneStateToRoomProp()
    Room.SetRoomProp(ROOM_PROP_CURRENT_ZONE, currentZone)
    Debug.Log("[ZoneManager] Room Prop 저장: " .. currentZone)
end

-- Room Prop에서 구역 상태 복원
function RestoreZoneStateFromRoomProp()
    local savedZone = Room.GetRoomProp(ROOM_PROP_CURRENT_ZONE)
    if savedZone ~= nil and savedZone ~= "" and IsValidZone(savedZone) then
        currentZone = savedZone
        Debug.Log("[ZoneManager] 구역 상태 복원: " .. savedZone)
    end
end
--endregion

--region Network Sync (RPC Broadcast)
-- 구역 변경 브로드캐스트
---@param zoneName string
function BroadcastZoneChanged(zoneName)
    if SyncView == nil then
        return
    end

    local ok, err = pcall(function()
        SyncView:SendRPC("RPC_OnZoneChanged", RPCSendOption.Others, { zoneName })
    end)
    if ok then
        Debug.Log("[ZoneManager] RPC 전송: 구역 변경 " .. zoneName)
    else
        Debug.Log("[ZoneManager] RPC 전송 실패 (오프라인 모드): " .. tostring(err))
    end
end
--endregion

--region RPC Handlers
-- RPC 수신: 구역 변경
function RPC_OnZoneChanged(functionName, messageId, mode, senderId, serializedParams)
    if serializedParams == nil or #serializedParams < 1 then
        return
    end

    local zoneName = serializedParams[1]

    Debug.Log("[ZoneManager] RPC 수신: 구역 변경 " .. zoneName .. " from " .. senderId)

    -- 다른 플레이어의 구역 변경은 UI 표시 없이 상태만 업데이트
    -- (각 플레이어가 자신의 구역을 독립적으로 관리)
end
--endregion

--region Singleton Access
-- 다른 스크립트에서 ZoneManager 접근
---@return ZoneManager
function GetInstance()
    return Instance
end
--endregion
