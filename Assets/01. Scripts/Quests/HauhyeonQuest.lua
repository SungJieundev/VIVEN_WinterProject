--region HauhyeonQuest Module
-- 하우현 성당 퀘스트 관리
-- 성수 1개를 콩 바구니에 놓으면 완료
-- ThreeBrothersQuest.lua 패턴 그대로 사용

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

-- Inspector 주입 (소켓 오브젝트)
---@type GameObject
BeanBasketObject = NullableInject(BeanBasketObject)  -- 콩 바구니 소켓 (ThreeBrotherSocket.lua 사용)

-- 퀘스트 ID
local QUEST_ID = "quest_hauhyeon"

-- 퀘스트 상태
local isQuestActive = false
local allowBeanReward = true
local questCompleteCallback = nil

-- 소켓 상태
local isSocketOccupied = false

-- 소켓 스크립트 참조
local beanBasketScript = nil

-- 매니저 참조
---@type table
local gameManager = nil
---@type table
local questManager = nil
--endregion

--region Lifecycle
function awake()
    Debug.Log("[HauhyeonQuest] 초기화 시작")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager == nil then
            Debug.Log("[HauhyeonQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[HauhyeonQuest] GameManager 오브젝트를 찾을 수 없습니다!")
    end

    -- QuestManager 찾기
    questManager = self:GetLuaComponent("QuestManager")
    if questManager == nil then
        local questManagerObj = GameObject.Find("QuestManager")
        if questManagerObj ~= nil then
            questManager = questManagerObj:GetLuaComponent("QuestManager")
        end
    end

    if questManager ~= nil then
        Debug.Log("[HauhyeonQuest] QuestManager 연동 완료")
    else
        Debug.Log("[HauhyeonQuest] QuestManager를 찾을 수 없습니다!")
    end

    -- 소켓 Injection 폴백: nil이면 GameObject.Find로 직접 찾기
    if BeanBasketObject == nil then
        BeanBasketObject = GameObject.Find("BeanBasket")
        if BeanBasketObject ~= nil then
            Debug.Log("[HauhyeonQuest] BeanBasket을 GameObject.Find로 찾음")
        end
    end

    -- 소켓 콜백 연결
    ConnectSocketCallbacks()

    Debug.Log("[HauhyeonQuest] 초기화 완료")
end

function ConnectSocketCallbacks()
    Debug.Log("[HauhyeonQuest] ConnectSocketCallbacks 시작...")
    Debug.Log("[HauhyeonQuest] BeanBasketObject=" .. tostring(BeanBasketObject))

    -- 콩 바구니 소켓 연결 (ThreeBrotherSocket.lua 사용)
    if BeanBasketObject ~= nil then
        local socketScript = BeanBasketObject:GetLuaComponent("ThreeBrotherSocket")
        if socketScript ~= nil then
            beanBasketScript = socketScript
            socketScript.SetCallbacks(OnSocketItemPlaced, OnSocketItemRemoved)
            Debug.Log("[HauhyeonQuest] 콩 바구니 콜백 연결 성공 (ThreeBrotherSocket)")
        else
            Debug.Log("[HauhyeonQuest] WARNING: BeanBasket에 ThreeBrotherSocket 스크립트가 없습니다!")
        end
    else
        Debug.Log("[HauhyeonQuest] ERROR: BeanBasketObject Injection이 nil입니다!")
    end

    Debug.Log("[HauhyeonQuest] ConnectSocketCallbacks 완료")
end
--endregion

--region Socket Callbacks
-- 소켓에 아이템 배치됨
---@param socketId string
---@param itemType string
---@param isCorrect boolean
function OnSocketItemPlaced(socketId, itemType, isCorrect)
    Debug.Log("[HauhyeonQuest] OnSocketItemPlaced 호출됨! socketId=" .. tostring(socketId) .. ", itemType=" .. tostring(itemType))

    -- 퀘스트가 시작되지 않았으면 자동 시작 (무지성 모드)
    if not isQuestActive then
        Debug.Log("[HauhyeonQuest] 퀘스트 미시작 - 자동 시작!")
        isQuestActive = true
        -- 첫 완료이므로 콩 보상 지급
        allowBeanReward = true
    end

    -- 소켓 상태 업데이트
    isSocketOccupied = true
    Debug.Log("[HauhyeonQuest] 소켓 " .. socketId .. " 업데이트 - 아이템: " .. itemType)

    -- UI 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus("완료!")
    end

    -- 성수가 배치되면 바로 퀘스트 완료 (1개만 있으므로)
    CompleteQuest(true)
end

-- 소켓에서 아이템 분리됨
---@param socketId string
function OnSocketItemRemoved(socketId)
    if not isQuestActive then
        return
    end

    -- 소켓 상태 업데이트
    isSocketOccupied = false
    Debug.Log("[HauhyeonQuest] 소켓 " .. socketId .. " 아이템 분리됨")

    -- 진행 상황 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus("진행 중...")
    end
end
--endregion

--region Public API
-- 퀘스트 시작
---@param giveBean boolean|nil 콩 보상 지급 여부
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[HauhyeonQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    -- QuestManager 연동
    if questManager ~= nil then
        -- 시작 가능 여부 확인
        if not questManager.CanStartQuest(QUEST_ID) then
            UI.ToastMessage("다른 퀘스트가 진행 중입니다.")
            Debug.Log("[HauhyeonQuest] QuestManager: 퀘스트 시작 불가")
            return false
        end

        -- 퀘스트 시작
        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[HauhyeonQuest] QuestManager: 퀘스트 시작 실패")
            return false
        end

        -- 보상 지급 여부
        allowBeanReward = questManager.ShouldGiveBean(QUEST_ID)
        Debug.Log("[HauhyeonQuest] QuestManager 연동: 보상 지급 = " .. tostring(allowBeanReward))

        -- 퀘스트 UI 표시
        questManager.ShowQuestUI("검은 콩 정화", "성수를 콩 바구니에 놓으세요")
        questManager.UpdateQuestStatus("진행 중...")
    else
        -- 독립 모드
        allowBeanReward = (giveBean ~= false)
        Debug.Log("[HauhyeonQuest] 독립 모드로 시작")
    end

    -- 상태 초기화
    isQuestActive = true
    questCompleteCallback = onComplete
    isSocketOccupied = false

    UI.ToastMessage("퀘스트 시작: 검은 콩 정화")
    Debug.Log("[HauhyeonQuest] 퀘스트 시작 (보상 지급: " .. tostring(allowBeanReward) .. ")")
    return true
end

-- 퀘스트 활성화 상태 확인
---@return boolean
function IsQuestActive()
    return isQuestActive
end

-- 퀘스트 ID 반환
---@return string
function GetQuestId()
    return QUEST_ID
end

-- 보상 지급 여부 확인
---@return boolean
function WillGiveReward()
    return allowBeanReward
end
--endregion

--region Internal Functions
-- 퀘스트 완료
function CompleteQuest(success)
    if not isQuestActive then
        return
    end

    isQuestActive = false

    -- UI 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus(success and "완료!" or "실패")
        questManager.HideQuestUIDelayed(2.0)
    end

    if success then
        Debug.Log("[HauhyeonQuest] 퀘스트 완료!")
        UI.ToastMessage("검은 콩이 정화되었습니다!")

        -- 완료 이펙트
        PlayCompletionEffect()

        -- 콩 보상 지급
        if allowBeanReward then
            if gameManager ~= nil then
                gameManager.AddBean(1)
                Debug.Log("[HauhyeonQuest] 콩 보상 지급")
            else
                Debug.Log("[HauhyeonQuest] GameManager가 없어 콩을 지급할 수 없습니다!")
            end
        else
            UI.ToastMessage("퀘스트 완료! (이미 보상을 받았습니다)")
            Debug.Log("[HauhyeonQuest] 보상 지급 없음 (재도전)")
        end

        -- 완료 콜백
        if questCompleteCallback ~= nil then
            questCompleteCallback(true)
        end
    else
        Debug.Log("[HauhyeonQuest] 퀘스트 실패")

        if questCompleteCallback ~= nil then
            questCompleteCallback(false)
        end
    end

    -- QuestManager 연동
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[HauhyeonQuest] QuestManager에 완료 상태 전달")
    end

    questCompleteCallback = nil
end

-- 완료 이펙트 (프로토타입)
function PlayCompletionEffect()
    -- VR 햅틱 피드백
    XR.StartControllerVibration(false, 0.7, 0.3)
    XR.StartControllerVibration(true, 0.7, 0.3)
    Debug.Log("[HauhyeonQuest] 완료 이펙트 재생")
end

-- 퀘스트 목표 도달 (NPCInteraction에서 호출)
function OnQuestGoalReached()
    Debug.Log("[HauhyeonQuest] OnQuestGoalReached 호출됨")

    -- 이미 소켓에 아이템이 배치되어 있으면 완료
    if isSocketOccupied then
        CompleteQuest(true)
    else
        Debug.Log("[HauhyeonQuest] 아직 성수가 배치되지 않았습니다.")
    end
end

-- 퀘스트 리셋 (테스트용)
function ResetQuest()
    isQuestActive = false
    isSocketOccupied = false

    -- 바구니 리셋
    if beanBasketScript ~= nil then
        local success, err = pcall(function()
            beanBasketScript.Reset()
        end)
        if not success then
            Debug.Log("[HauhyeonQuest] 바구니 리셋 실패: " .. tostring(err))
        end
    end

    Debug.Log("[HauhyeonQuest] 퀘스트 리셋 완료")
end
--endregion
--endregion
