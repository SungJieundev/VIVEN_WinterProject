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
---@type GameObject
---@details 텔레포트 목적지 오브젝트
TargetGameObject = checkInject(TargetGameObject)
--endregion

--region Variables
---@type AudioSource
local audioSource = nil

---@type Transform
local targetTransform = nil

---@type Collider
local triggerCollider = nil
--endregion

--region Lifecycle
function awake()
    -- AudioSource 컴포넌트 가져오기
    audioSource = self:GetComponent(typeof(AudioSource))
    if audioSource == nil then
        Debug.Log("[TeleportTrigger] AudioSource가 없습니다. 효과음 없이 작동합니다.")
    end

    -- 목적지 Transform 캐싱
    targetTransform = TargetGameObject.transform

    -- Collider 확인
    triggerCollider = self:GetComponent(typeof(CS.UnityEngine.Collider))
    if triggerCollider == nil then
        Debug.Log("[TeleportTrigger] Collider가 없습니다! " .. self.gameObject.name)
        return
    end

    -- Is Trigger 확인
    if not triggerCollider.isTrigger then
        Debug.Log("[TeleportTrigger] Collider가 Trigger가 아닙니다. 자동 설정합니다.")
        triggerCollider.isTrigger = true
    end

    Debug.Log("[TeleportTrigger] 초기화 완료: " .. self.gameObject.name)
end
--endregion

--region Trigger Events
---@param other Collider
function onTriggerEnter(other)
    -- 플레이어인지 확인
    if not IsPlayer(other) then
        return
    end

    Debug.Log("[TeleportTrigger] 텔레포트 실행")

    -- 효과음 재생
    if audioSource ~= nil then
        audioSource:Play()
    end

    -- 텔레포트 실행
    local targetPos = targetTransform.position
    local targetRot = targetTransform.rotation
    Player.Mine.TeleportPlayer(targetPos, targetRot)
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
