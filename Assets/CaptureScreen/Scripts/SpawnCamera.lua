-- Viven에서 카메라를 포함한 상태로 맵을 빌드할 수 없기 때문에, 런타임에 카메라 오브젝트를 스폰하기 위해 작성됨.

--region Injection list
local _INJECTED_ORDER = 0
local function checkInject(OBJECT) _INJECTED_ORDER = _INJECTED_ORDER+1 assert(OBJECT, _INJECTED_ORDER .. "th object is missing") return OBJECT end
local function NullableInject(OBJECT) _INJECTED_ORDER = _INJECTED_ORDER+1 if OBJECT == nil then Debug.Log(_INJECTED_ORDER .. "th object is missing") end return OBJECT end

--[[ 
---@type TYPE_OF_VARIABLE
--- : 
OBJECT = checkInject(OBJECT) -- {displayName}
]]
-- ... 
---@type GameObject
-- 카메라 오브젝트는 프로젝트 창에서 직접 참조함.
CameraObject = checkInject(CameraObject) --

_INJECTED_ORDER = 0
--endregion

local Keyboard = CS.UnityEngine.InputSystem.Keyboard

---@type boolean
-- 핸드폰이 스폰되었는지 여부
local isPhoneSpawned = false

---@type GameObject
local spawnedCamera = nil

---@type SelfieCamera
local cameraScript

---@type boolean
-- 플레이어가 카메라를 활성화 할 수 있는 트리거 영역에 있는지 여부
local isPlayerTrigger = false

--#region Unity Lifecycle Functions

function start()
    spawnedCamera = Object.Instantiate(CameraObject, self.transform.position, self.transform.rotation)
    spawnedCamera.transform:SetParent(self.transform)
    
    cameraScript = spawnedCamera:GetLuaComponent("SelfieCamera")

    DeactivatePhone()
end

function update()
    if Keyboard.current.pKey.wasPressedThisFrame then
        -- 핸드폰 스폰/비활성화 토글
        if isPhoneSpawned then
            DeactivatePhone()
        elseif isPlayerTrigger then
            ActivatePhone()
        end
    end
end

---#endregion

function onPlayerEnter(userID)
    if userID == Player.Mine.UserID then
        -- 플레이어가 맵에 들어오면 카메라 활성화 가능한 상태 
        isPlayerTrigger = true
    end
end

function onPlayerExit(userID)
    if userID == Player.Mine.UserID then
        -- 플레이어가 맵에서 나가면 카메라 비활성화 및 활성화는 불가능
        isPlayerTrigger = false
        if isPhoneSpawned then
            DeactivatePhone()
        end
    end
end

function ActivatePhone()
    isPhoneSpawned = true
    spawnedCamera:SetActive(true)
    spawnedCamera.transform.localPosition = Vector3(0, 0, 0)
    spawnedCamera.transform.localRotation = Quaternion.Euler(0, 0, 0)

    cameraScript.TurnOnCamera()
end

function DeactivatePhone()
    isPhoneSpawned = false
    spawnedCamera:SetActive(false)

    cameraScript.TurnOffCamera()
end

--#endregion