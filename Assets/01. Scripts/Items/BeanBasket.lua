--region BeanBasket Module
-- 콩 바구니 소켓
-- 성수를 놓으면 퀘스트 완료
-- ThreeBrotherSocket.lua 패턴 그대로 사용

--region Variables
-- 컴포넌트
---@type OutlineModule
local outlineModule = nil

-- 상태
local currentItem = nil      -- 현재 배치된 HolyWater 스크립트
local isOccupied = false     -- 아이템이 배치되어 있는지
local itemsInTrigger = {}    -- 트리거 내 아이템들 (GameObject → script)

-- 콜백 (퀘스트 연동용)
local onItemPlacedCallback = nil   -- function(socketId, itemType, isCorrect)
local onItemRemovedCallback = nil  -- function(socketId)

-- 소켓 설정
local SOCKET_ID = "Basket"   -- 소켓 ID (하나뿐이므로 고정)
local SNAP_Y_OFFSET = 0.3    -- 스냅 위치 Y 오프셋
--endregion

--region Lifecycle
function awake()
    outlineModule = self:GetComponent(typeof(OutlineModule))

    -- Outline 초기 활성화 (빈 소켓 표시)
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    Debug.Log("[BeanBasket] 초기화 완료")
end

function start()
    -- Collider 확인
    local collider = self:GetComponent(typeof(CS.UnityEngine.Collider))
    if collider ~= nil then
        Debug.Log("[BeanBasket] Collider 있음, isTrigger: " .. tostring(collider.isTrigger))
        -- Trigger로 강제 설정
        if not collider.isTrigger then
            collider.isTrigger = true
            Debug.Log("[BeanBasket] Collider를 Trigger로 설정함")
        end
    else
        Debug.Log("[BeanBasket] WARNING: Collider가 없습니다!")
    end

    Debug.Log("[BeanBasket] start 완료")
end
--endregion

--region Trigger Events
function onTriggerEnter(other)
    -- other는 Collider이므로 gameObject로 접근
    local otherObj = other.gameObject
    if otherObj == nil then
        return
    end

    -- HolyWater 스크립트 확인
    local holyWaterScript = otherObj:GetLuaComponent("HolyWater")
    if holyWaterScript == nil then
        -- 성수가 아닌 오브젝트는 무시
        return
    end

    -- 이미 배치됨
    if isOccupied then
        return
    end

    -- 트리거 내 아이템 등록
    itemsInTrigger[otherObj] = holyWaterScript
    Debug.Log("[BeanBasket] 아이템 진입: " .. holyWaterScript.GetItemType())

    -- 잡히지 않은 상태면 바로 배치
    if not holyWaterScript.IsGrabbed() then
        Debug.Log("[BeanBasket] 잡히지 않은 상태 - 바로 배치!")
        TryPlaceItem(holyWaterScript, otherObj)
    end
end

function onTriggerStay(other)
    -- 이미 아이템이 배치되어 있으면 무시
    if isOccupied then
        return
    end

    local otherObj = other.gameObject
    if otherObj == nil then
        return
    end

    -- 트리거 내 아이템 확인
    local holyWaterScript = itemsInTrigger[otherObj]
    if holyWaterScript == nil then
        return
    end

    -- 아이템이 놓인 상태인지 확인 (IsGrabbed == false)
    local grabbed = holyWaterScript.IsGrabbed()
    if not grabbed then
        Debug.Log("[BeanBasket] 아이템 놓인 상태 감지!")
        -- 소켓에 배치 시도
        TryPlaceItem(holyWaterScript, otherObj)
    end
end

function onTriggerExit(other)
    local otherObj = other.gameObject
    if otherObj == nil then
        return
    end

    -- 트리거에서 나간 아이템 제거
    if itemsInTrigger[otherObj] ~= nil then
        Debug.Log("[BeanBasket] 아이템 이탈: " .. otherObj.name)
        itemsInTrigger[otherObj] = nil
    end
end
--endregion

--region Internal Functions
-- 아이템 배치 시도
function TryPlaceItem(holyWaterScript, itemObject)
    if isOccupied then
        return
    end

    local itemType = holyWaterScript.GetItemType()
    Debug.Log("[BeanBasket] 아이템 배치 시도: " .. itemType)

    -- 스냅 위치 계산
    local snapPosition = self.transform.position + Vector3(0, SNAP_Y_OFFSET, 0)
    local snapRotation = self.transform.rotation

    -- HolyWater에 배치 알림
    holyWaterScript.PlaceInSocket(self.gameObject, snapPosition, snapRotation)

    -- 상태 업데이트
    currentItem = holyWaterScript
    isOccupied = true

    -- 성수는 무조건 정답 (하나뿐이므로)
    local isCorrect = true

    -- ToastMessage 출력
    UI.ToastMessage("성수를 바구니에 놓았습니다!")
    Debug.Log("[BeanBasket] 배치 완료: " .. itemType)

    -- Outline 비활성화
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end

    -- 콜백 호출 (퀘스트에 알림)
    if onItemPlacedCallback ~= nil then
        onItemPlacedCallback(SOCKET_ID, itemType, isCorrect)
    end

    Debug.Log("[BeanBasket] === 아이템 배치 완료 ===")
end
--endregion

--region Public API
-- 소켓 ID 반환
function GetSocketId()
    return SOCKET_ID
end

-- 아이템 배치 여부
function IsOccupied()
    return isOccupied
end

-- 현재 아이템 타입 반환 (없으면 nil)
function GetCurrentItemType()
    if currentItem ~= nil then
        return currentItem.GetItemType()
    end
    return nil
end

-- 아이템 분리됨 (HolyWater에서 호출)
function OnItemRemoved(holyWaterScript)
    if currentItem ~= holyWaterScript then
        return
    end

    Debug.Log("[BeanBasket] 아이템 분리됨")

    currentItem = nil
    isOccupied = false

    -- Outline 다시 활성화
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    -- 콜백 호출 (퀘스트에 알림)
    if onItemRemovedCallback ~= nil then
        onItemRemovedCallback(SOCKET_ID)
    end
end

-- 콜백 설정 (퀘스트 연동용)
---@param onPlaced function|nil function(socketId, itemType, isCorrect)
---@param onRemoved function|nil function(socketId)
function SetCallbacks(onPlaced, onRemoved)
    onItemPlacedCallback = onPlaced
    onItemRemovedCallback = onRemoved
    Debug.Log("[BeanBasket] 콜백 설정 완료")
end

-- 강제 리셋 (테스트용)
function Reset()
    currentItem = nil
    isOccupied = false
    itemsInTrigger = {}

    -- Outline 활성화
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    Debug.Log("[BeanBasket] 리셋 완료")
end
--endregion
--endregion
