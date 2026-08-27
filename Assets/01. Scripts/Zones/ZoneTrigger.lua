--region Injection list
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

-- Injection (Inspector에서 설정)
---@type string
---@details 구역 이름 (Zone enum 값: Entrance, Moraksan, ThreeBrothers, Cheonggyesa, Hauhyeon, BaegunLake, RailwayMuseum)
ZoneName = checkInject(ZoneName)
--endregion

--region Variables
-- ZoneManager 참조
---@type table
local zoneManager = nil

-- 트리거 상태
local isPlayerInside = false

-- Collider 컴포넌트
local triggerCollider = nil
--endregion

--region Lifecycle
function awake()
    -- Collider 확인
    triggerCollider = self:GetComponent(typeof(CS.UnityEngine.Collider))
    if triggerCollider == nil then
        Debug.Log("[ZoneTrigger] Collider가 없습니다! " .. self.gameObject.name)
        return
    end

    -- Is Trigger 확인
    if not triggerCollider.isTrigger then
        Debug.Log("[ZoneTrigger] Collider가 Trigger가 아닙니다. 자동 설정합니다.")
        triggerCollider.isTrigger = true
    end

    Debug.Log("[ZoneTrigger] 초기화: " .. ZoneName)
end

function start()
    -- ZoneManager 찾기
    local zoneManagerObj = GameObject.Find("ZoneManager")
    if zoneManagerObj ~= nil then
        zoneManager = zoneManagerObj:GetLuaComponent("ZoneManager")
        if zoneManager ~= nil then
            Debug.Log("[ZoneTrigger] ZoneManager 연동 완료: " .. ZoneName)
        else
            Debug.Log("[ZoneTrigger] ZoneManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[ZoneTrigger] ZoneManager 오브젝트를 찾을 수 없습니다!")
    end
end
--endregion

--region Trigger Events
-- 플레이어 진입 감지
---@param other Collider
function onTriggerEnter(other)
    -- 이미 내부에 있으면 무시
    if isPlayerInside then
        return
    end

    -- 플레이어인지 확인
    if not IsPlayer(other) then
        return
    end

    isPlayerInside = true
    Debug.Log("[ZoneTrigger] 플레이어 진입: " .. ZoneName)

    -- ZoneManager에 알림 (dot 문법)
    if zoneManager ~= nil then
        zoneManager.EnterZone(ZoneName, nil)
    else
        -- ZoneManager 없으면 직접 Toast 표시
        UI.ToastMessage("구역 진입: " .. ZoneName)
    end
end

-- 플레이어 이탈 감지
---@param other Collider
function onTriggerExit(other)
    -- 내부에 없으면 무시
    if not isPlayerInside then
        return
    end

    -- 플레이어인지 확인
    if not IsPlayer(other) then
        return
    end

    isPlayerInside = false
    Debug.Log("[ZoneTrigger] 플레이어 이탈: " .. ZoneName)

    -- ZoneManager에는 알리지 않음 (다른 구역 진입 시 자동 처리)
    -- 명시적 이탈이 필요하면 아래 주석 해제
    -- if zoneManager ~= nil then
    --     zoneManager:ExitZone(ZoneName)
    -- end
end
--endregion

--region Internal Functions
-- 플레이어인지 확인
---@param other Collider
---@return boolean
function IsPlayer(other)
    if other == nil or other.gameObject == nil then
        return false
    end

    -- Tag로 확인 (Player 태그)
    if other.gameObject.tag == "Player" then
        return true
    end

    -- 이름으로 확인 (VIVEN SDK 플레이어 오브젝트)
    local objName = other.gameObject.name
    if objName ~= nil then
        -- VIVEN 플레이어 오브젝트 이름 패턴 확인
        if string.find(objName, "Player") ~= nil or
           string.find(objName, "Character") ~= nil or
           string.find(objName, "Avatar") ~= nil then
            return true
        end
    end

    -- CharacterController 컴포넌트 확인
    local characterController = other.gameObject:GetComponent(typeof(CS.UnityEngine.CharacterController))
    if characterController ~= nil then
        return true
    end

    return false
end
--endregion

--region Public API
-- 현재 플레이어가 구역 내부에 있는지 확인
---@return boolean
function IsPlayerInside()
    return isPlayerInside
end

-- 구역 이름 반환
---@return string
function GetZoneName()
    return ZoneName
end

-- 수동으로 구역 진입 처리 (테스트용)
function ForceEnter()
    if isPlayerInside then
        return
    end

    isPlayerInside = true
    Debug.Log("[ZoneTrigger] 강제 진입: " .. ZoneName)

    if zoneManager ~= nil then
        zoneManager.EnterZone(ZoneName, nil)
    end
end

-- 수동으로 구역 이탈 처리 (테스트용)
function ForceExit()
    if not isPlayerInside then
        return
    end

    isPlayerInside = false
    Debug.Log("[ZoneTrigger] 강제 이탈: " .. ZoneName)

    if zoneManager ~= nil then
        zoneManager.ExitZone(ZoneName)
    end
end
--endregion
