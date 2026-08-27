--region CollectibleItem Module
-- Grabbable 수집 아이템 기본 클래스
-- 삼형제 바위 퍼즐용 아이템 (부추, 벌꿀, 버섯)

--region Variables
-- 코루틴 유틸
local util = require 'xlua.util'

-- Injection
local _INJECTED_ORDER = 0
local function NullableInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    if OBJECT == nil then
        Debug.Log(_INJECTED_ORDER .. "th object is missing")
    end
    return OBJECT
end

-- Inspector 주입 변수
---@type string 아이템 타입 ("chives", "honey", "mushroom")
ItemType = ItemType or "unknown"

-- 컴포넌트 (typeof 사용 - HolyWater 패턴 참조)
---@type VivenGrabbableModule
local grabbableModule = nil
---@type OutlineModule
local outlineModule = nil
---@type VivenRigidbodyControlModule
local rigidbodyModule = nil

-- 상태
local isGrabbed = false
local isPlacedInSocket = false
local currentSocket = nil  -- 현재 배치된 소켓
local originalPosition = nil
local originalRotation = nil
--endregion

--region Lifecycle
function awake()
    -- 컴포넌트 가져오기 (typeof 사용 - HolyWater 패턴)
    grabbableModule = self:GetComponent(typeof(VivenGrabbableModule))
    outlineModule = self:GetComponent(typeof(OutlineModule))
    rigidbodyModule = self:GetComponent(typeof(VivenRigidbodyControlModule))

    -- 초기 위치 저장
    originalPosition = self.transform.position
    originalRotation = self.transform.rotation

    -- Outline 초기 비활성화
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end

    -- 컴포넌트 체크 로그
    if grabbableModule == nil then
        Debug.Log("[CollectibleItem] WARNING: VivenGrabbableModule이 없습니다!")
    end
    if rigidbodyModule == nil then
        Debug.Log("[CollectibleItem] WARNING: VivenRigidbodyControlModule이 없습니다!")
    end

    Debug.Log("[CollectibleItem] 초기화 완료 - 타입: " .. tostring(ItemType))
end

function start()
    -- start에서는 초기 설정만 수행 (이벤트 등록은 onEnable에서)
    Debug.Log("[CollectibleItem] start 완료 - GrabbableModule: " .. tostring(grabbableModule ~= nil))
end

function onEnable()
    -- Grabbable 이벤트 연결 (onEnable에서 등록 - HolyWater 패턴)
    if grabbableModule ~= nil then
        grabbableModule.onGrabEvent:AddListener(OnGrab)
        grabbableModule.onReleaseEvent:AddListener(OnRelease)
        Debug.Log("[CollectibleItem] Grabbable 이벤트 연결 완료")
    else
        Debug.Log("[CollectibleItem] GrabbableModule이 없어서 이벤트 연결 실패!")
    end
end

function onDisable()
    -- 이벤트 정리
    if grabbableModule ~= nil then
        grabbableModule.onGrabEvent:RemoveListener(OnGrab)
        grabbableModule.onReleaseEvent:RemoveListener(OnRelease)
    end
end
--endregion

--region Grab Events (이벤트 리스너용)
function OnGrab()
    HandleGrab()
end

function OnRelease()
    HandleRelease()
end
--endregion

--region Built-in Callbacks (VivenLuaBehaviour 내장)
-- VivenLuaBehaviour가 자동으로 호출하는 내장 콜백 (소문자)
function onGrab()
    Debug.Log("[CollectibleItem] 내장 onGrab 호출됨!")
    HandleGrab()
end

function onRelease()
    Debug.Log("[CollectibleItem] 내장 onRelease 호출됨!")
    HandleRelease()
end
--endregion

--region Grab Logic (공통 처리)
function HandleGrab()
    if isGrabbed then
        return  -- 이미 잡힌 상태
    end

    isGrabbed = true
    Debug.Log("[CollectibleItem] === 아이템 잡음: " .. ItemType .. " ===")

    -- 물리 활성화 (바닥에서 잡을 때)
    local rb = self:GetComponent(typeof(Rigidbody))
    if rb ~= nil then
        rb.isKinematic = false
    end

    -- 소켓에서 분리
    if isPlacedInSocket and currentSocket ~= nil then
        local socketScript = currentSocket:GetLuaComponent("ThreeBrotherSocket")
        if socketScript ~= nil then
            socketScript.OnItemRemoved(self)
        end
        currentSocket = nil
        isPlacedInSocket = false
    end

    -- Outline 비활성화
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end

    -- 햅틱 피드백 (VR)
    XR.StartControllerVibration(false, 0.3, 0.1)
end

function HandleRelease()
    if not isGrabbed then
        return  -- 이미 놓은 상태
    end

    isGrabbed = false
    Debug.Log("[CollectibleItem] === 아이템 놓음: " .. ItemType .. " ===")

    -- 소켓에서 놓은 게 아니면 물리 정지 (미끄러짐 방지)
    -- 소켓이 onTriggerStay로 감지하면 PlaceInSocket이 호출됨
    -- 짧은 딜레이 후 소켓에 배치되지 않았으면 물리 정지
    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(0.1))  -- 소켓 감지 대기

        -- 소켓에 배치되지 않았으면 물리 정지
        if not isPlacedInSocket and not isGrabbed then
            local rb = self:GetComponent(typeof(Rigidbody))
            if rb ~= nil then
                rb.isKinematic = true
                Debug.Log("[CollectibleItem] 바닥에 놓음 - 물리 정지: " .. ItemType)
            end
        end
    end))
end
--endregion

--region Public API
-- 아이템 타입 반환
---@return string
function GetItemType()
    return ItemType
end

-- 아이템이 잡힌 상태인지 확인
---@return boolean
function IsGrabbed()
    return isGrabbed
end

-- 소켓에 배치된 상태인지 확인
---@return boolean
function IsPlacedInSocket()
    return isPlacedInSocket
end

-- 소켓에 배치됨 (ThreeBrotherSocket에서 호출)
---@param socket GameObject
---@param snapPosition Vector3
---@param snapRotation Quaternion
function PlaceInSocket(socket, snapPosition, snapRotation)
    if isGrabbed then
        return  -- 잡고 있는 중이면 무시
    end

    currentSocket = socket
    isPlacedInSocket = true

    -- 스냅 위치로 이동
    self.transform.position = snapPosition
    self.transform.rotation = snapRotation

    -- 물리 비활성화 (Rigidbody 직접 접근)
    local rb = self:GetComponent(typeof(Rigidbody))
    if rb ~= nil then
        rb.isKinematic = true
        rb.velocity = Vector3.zero
        rb.angularVelocity = Vector3.zero
    end

    Debug.Log("[CollectibleItem] 소켓에 배치됨: " .. ItemType)
end

-- 소켓에서 분리됨
function RemoveFromSocket()
    currentSocket = nil
    isPlacedInSocket = false

    -- 물리 활성화 (Rigidbody 직접 접근)
    local rb = self:GetComponent(typeof(Rigidbody))
    if rb ~= nil then
        rb.isKinematic = false
    end

    Debug.Log("[CollectibleItem] 소켓에서 분리됨: " .. ItemType)
end

-- 원래 위치로 리셋
function ResetToOriginal()
    if originalPosition ~= nil then
        self.transform.position = originalPosition
        self.transform.rotation = originalRotation
    end

    isPlacedInSocket = false
    currentSocket = nil
    isGrabbed = false

    -- 물리 활성화 (Rigidbody 직접 접근)
    local rb = self:GetComponent(typeof(Rigidbody))
    if rb ~= nil then
        rb.isKinematic = false
    end

    Debug.Log("[CollectibleItem] 원래 위치로 리셋: " .. ItemType)
end
--endregion

--region Player Interaction (근접 시 Outline)
function onPlayerEnter(id)
    if id ~= Player.Mine.UserID then
        return
    end

    -- 소켓에 배치되지 않았고, 잡히지 않은 상태에서만 Outline 및 안내 표시
    if not isPlacedInSocket and not isGrabbed then
        -- Outline 활성화
        if outlineModule ~= nil then
            outlineModule.enabled = true
        end

        -- 그랩 안내 메시지 표시
        local itemName = GetItemDisplayName()
        UI.ToastMessage(itemName .. " - 집을 수 있습니다")
    end
end

function onPlayerExit(id)
    if id ~= Player.Mine.UserID then
        return
    end

    if outlineModule ~= nil then
        outlineModule.enabled = false
    end
end

-- 아이템 타입에 따른 표시 이름 반환
function GetItemDisplayName()
    local displayNames = {
        ["chives"] = "월암 부추",
        ["honey"] = "청계산 벌꿀",
        ["mushroom"] = "표고버섯"
    }
    return displayNames[ItemType] or ItemType
end
--endregion
--endregion
