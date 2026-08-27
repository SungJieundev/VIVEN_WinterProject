--region ThreeBrotherSocket Module
-- 삼형제 바위 전용 소켓
-- 아이템을 놓으면 스냅 위치에 배치

--region Variables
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
---@type string 소켓 ID ("A", "B", "C")
SocketId = SocketId or "A"
---@type string 정답 아이템 타입 ("chives", "honey", "mushroom")
RequiredItemType = RequiredItemType or "chives"

-- 컴포넌트
---@type OutlineModule
local outlineModule = nil

-- 상태
local currentItem = nil      -- 현재 배치된 CollectibleItem 스크립트
local isOccupied = false     -- 아이템이 배치되어 있는지
local hasCorrectItem = false -- 정답 아이템이 배치되었는지
local itemsInTrigger = {}    -- 트리거 내 아이템들 (GameObject → true)

-- 콜백 (퀘스트 연동용)
local onItemPlacedCallback = nil   -- function(socketId, itemType, isCorrect)
local onItemRemovedCallback = nil  -- function(socketId)

-- 스냅 위치 (소켓 위치 + Y 오프셋)
local SNAP_Y_OFFSET = 0.3
--endregion

--region Lifecycle
function awake()
    outlineModule = self:GetComponent(typeof(OutlineModule))

    -- Outline 초기 활성화 (빈 소켓 표시)
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    Debug.Log("[ThreeBrotherSocket] 초기화 - ID: " .. SocketId .. ", 정답: " .. RequiredItemType)
end

function start()
    -- Collider 확인
    local collider = self:GetComponent(typeof(CS.UnityEngine.Collider))
    if collider ~= nil then
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] Collider 있음, isTrigger: " .. tostring(collider.isTrigger))
        -- Trigger로 강제 설정
        if not collider.isTrigger then
            collider.isTrigger = true
            Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] Collider를 Trigger로 설정함")
        end
    else
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] WARNING: Collider가 없습니다!")
    end

    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] start 완료")
end
--endregion

--region Trigger Events
function onTriggerEnter(other)
    -- other는 Collider이므로 gameObject로 접근
    local otherObj = other.gameObject
    if otherObj == nil then
        return
    end

    -- CollectibleItem 스크립트 확인 (gameObject에서 GetLuaComponent 호출)
    local collectibleScript = otherObj:GetLuaComponent("CollectibleItem")
    if collectibleScript == nil then
        -- Grabber나 다른 오브젝트는 무시
        return
    end

    -- 트리거 내 아이템 등록
    itemsInTrigger[otherObj] = collectibleScript

    -- 잡히지 않은 상태로 진입했다면 바로 배치 시도
    if not collectibleScript.IsGrabbed() then
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템이 잡히지 않은 상태로 진입 - 배치 시도: " .. otherObj.name)
        TryPlaceItem(collectibleScript, otherObj)
    else
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템 진입 (잡힌 상태): " .. collectibleScript.GetItemType())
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
    local collectibleScript = itemsInTrigger[otherObj]
    if collectibleScript == nil then
        return
    end

    -- 아이템이 놓인 상태인지 확인 (IsGrabbed == false)
    local grabbed = collectibleScript.IsGrabbed()
    if not grabbed then
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템 놓인 상태 감지!")
        -- 소켓에 배치 시도
        TryPlaceItem(collectibleScript, otherObj)
    end
end

function onTriggerExit(other)
    local otherObj = other.gameObject
    if otherObj == nil then
        return
    end

    -- 트리거에서 나간 아이템 제거
    if itemsInTrigger[otherObj] ~= nil then
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템 이탈: " .. otherObj.name)
        itemsInTrigger[otherObj] = nil
    end
end
--endregion

--region Internal Functions
-- 아이템 배치 시도
function TryPlaceItem(collectibleScript, itemObject)
    if isOccupied then
        return
    end

    local itemType = collectibleScript.GetItemType()
    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템 배치 시도: " .. itemType)

    -- 스냅 위치 계산
    local snapPosition = self.transform.position + Vector3(0, SNAP_Y_OFFSET, 0)
    local snapRotation = self.transform.rotation

    -- CollectibleItem에 배치 알림
    collectibleScript.PlaceInSocket(self.gameObject, snapPosition, snapRotation)

    -- 상태 업데이트
    currentItem = collectibleScript
    isOccupied = true

    -- 정답 체크
    local isCorrect = (itemType == RequiredItemType)
    hasCorrectItem = isCorrect

    -- ToastMessage 출력
    if isCorrect then
        UI.ToastMessage("올바른 제물입니다!")
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 정답! " .. itemType .. " == " .. RequiredItemType)
    else
        UI.ToastMessage("이 제단에 맞는 제물이 아닙니다... 다시 배치해보세요.")
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 오답! " .. itemType .. " != " .. RequiredItemType)
    end

    -- Outline 비활성화 (아이템 있음)
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end

    -- 콜백 호출 (퀘스트에 알림)
    if onItemPlacedCallback ~= nil then
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 콜백 호출!")
        onItemPlacedCallback(SocketId, itemType, isCorrect)
    else
        Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 콜백이 nil - 직접 퀘스트 처리 시도")
        -- 콜백이 없으면 직접 HauhyeonQuest 찾아서 호출 (하우현 성당용)
        if SocketId == "Basket" and itemType == "holywater" then
            local questObj = GameObject.Find("HauhyeonQuest")
            if questObj == nil then
                questObj = GameObject.Find("QuestManager")
            end
            if questObj ~= nil then
                local hauhyeonQuest = questObj:GetLuaComponent("HauhyeonQuest")
                if hauhyeonQuest ~= nil then
                    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] HauhyeonQuest 직접 호출!")
                    hauhyeonQuest.OnSocketItemPlaced(SocketId, itemType, isCorrect)
                else
                    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] HauhyeonQuest 스크립트를 찾을 수 없음!")
                end
            else
                Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] HauhyeonQuest/QuestManager 오브젝트를 찾을 수 없음!")
            end
        end
    end

    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] === 아이템 배치 완료: " .. itemType .. " ===")
end
--endregion

--region Public API
-- 소켓 ID 반환
function GetSocketId()
    return SocketId
end

-- 정답 타입 반환
function GetAcceptedType()
    return AcceptedType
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

-- 아이템 분리됨 (CollectibleItem에서 호출)
function OnItemRemoved(collectibleScript)
    if currentItem ~= collectibleScript then
        return
    end

    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 아이템 분리됨")

    currentItem = nil
    isOccupied = false
    hasCorrectItem = false

    -- Outline 다시 활성화
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    -- 콜백 호출 (퀘스트에 알림)
    if onItemRemovedCallback ~= nil then
        onItemRemovedCallback(SocketId)
    end
end

-- 정답 아이템이 배치되었는지 확인
function HasCorrectItem()
    return hasCorrectItem
end

-- 콜백 설정 (퀘스트 연동용)
---@param onPlaced function|nil function(socketId, itemType, isCorrect)
---@param onRemoved function|nil function(socketId)
function SetCallbacks(onPlaced, onRemoved)
    onItemPlacedCallback = onPlaced
    onItemRemovedCallback = onRemoved
    Debug.Log("[ThreeBrotherSocket:" .. SocketId .. "] 콜백 설정 완료")
end
--endregion
--endregion
