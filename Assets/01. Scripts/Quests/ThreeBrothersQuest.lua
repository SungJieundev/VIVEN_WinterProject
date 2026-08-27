--region ThreeBrothersQuest Module
-- 삼형제 바위 퍼즐 퀘스트 관리
-- 3개의 특산물을 올바른 제단에 배치하면 완료
-- ThreeBrotherSocket 콜백 시스템 사용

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

-- Inspector 주입 (소켓 오브젝트들)
---@type GameObject
SocketA = NullableInject(SocketA)  -- 첫째 바위 (부추)
---@type GameObject
SocketB = NullableInject(SocketB)  -- 둘째 바위 (벌꿀)
---@type GameObject
SocketC = NullableInject(SocketC)  -- 셋째 바위 (버섯)

-- 퀘스트 ID
local QUEST_ID = "quest_brothers"

-- 퀘스트 상태
local isQuestActive = false
local allowBeanReward = true
local questCompleteCallback = nil

-- 소켓 상태 (A, B, C)
local socketStatus = {
    A = false,  -- 첫째 바위 (부추)
    B = false,  -- 둘째 바위 (벌꿀)
    C = false   -- 셋째 바위 (버섯)
}

-- 소켓 스크립트 참조
local socketScripts = {}

-- 매니저 참조
---@type table
local gameManager = nil
---@type table
local questManager = nil
--endregion

--region Lifecycle
function awake()
    Debug.Log("[ThreeBrothersQuest] 초기화 시작")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager == nil then
            Debug.Log("[ThreeBrothersQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[ThreeBrothersQuest] GameManager 오브젝트를 찾을 수 없습니다!")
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
        Debug.Log("[ThreeBrothersQuest] QuestManager 연동 완료")
    else
        Debug.Log("[ThreeBrothersQuest] QuestManager를 찾을 수 없습니다!")
    end

    -- 소켓 Injection 폴백: nil이면 GameObject.Find로 직접 찾기
    if SocketA == nil then
        SocketA = GameObject.Find("Socket_A")
        if SocketA ~= nil then
            Debug.Log("[ThreeBrothersQuest] SocketA를 GameObject.Find로 찾음")
        end
    end
    if SocketB == nil then
        SocketB = GameObject.Find("Socket_B")
        if SocketB ~= nil then
            Debug.Log("[ThreeBrothersQuest] SocketB를 GameObject.Find로 찾음")
        end
    end
    if SocketC == nil then
        SocketC = GameObject.Find("Socket_C")
        if SocketC ~= nil then
            Debug.Log("[ThreeBrothersQuest] SocketC를 GameObject.Find로 찾음")
        end
    end

    -- 소켓 콜백 연결
    ConnectSocketCallbacks()

    Debug.Log("[ThreeBrothersQuest] 초기화 완료")
end

function ConnectSocketCallbacks()
    Debug.Log("[ThreeBrothersQuest] ConnectSocketCallbacks 시작...")
    Debug.Log("[ThreeBrothersQuest] SocketA=" .. tostring(SocketA) .. ", SocketB=" .. tostring(SocketB) .. ", SocketC=" .. tostring(SocketC))

    -- 소켓 A 연결
    if SocketA ~= nil then
        local socketScript = SocketA:GetLuaComponent("ThreeBrotherSocket")
        if socketScript ~= nil then
            socketScripts["A"] = socketScript
            socketScript.SetCallbacks(OnSocketItemPlaced, OnSocketItemRemoved)
            Debug.Log("[ThreeBrothersQuest] 소켓 A 콜백 연결 성공")
        else
            Debug.Log("[ThreeBrothersQuest] WARNING: 소켓 A에 ThreeBrotherSocket 스크립트가 없습니다!")
        end
    else
        Debug.Log("[ThreeBrothersQuest] ERROR: SocketA Injection이 nil입니다!")
    end

    -- 소켓 B 연결
    if SocketB ~= nil then
        local socketScript = SocketB:GetLuaComponent("ThreeBrotherSocket")
        if socketScript ~= nil then
            socketScripts["B"] = socketScript
            socketScript.SetCallbacks(OnSocketItemPlaced, OnSocketItemRemoved)
            Debug.Log("[ThreeBrothersQuest] 소켓 B 콜백 연결 성공")
        else
            Debug.Log("[ThreeBrothersQuest] WARNING: 소켓 B에 ThreeBrotherSocket 스크립트가 없습니다!")
        end
    else
        Debug.Log("[ThreeBrothersQuest] ERROR: SocketB Injection이 nil입니다!")
    end

    -- 소켓 C 연결
    if SocketC ~= nil then
        local socketScript = SocketC:GetLuaComponent("ThreeBrotherSocket")
        if socketScript ~= nil then
            socketScripts["C"] = socketScript
            socketScript.SetCallbacks(OnSocketItemPlaced, OnSocketItemRemoved)
            Debug.Log("[ThreeBrothersQuest] 소켓 C 콜백 연결 성공")
        else
            Debug.Log("[ThreeBrothersQuest] WARNING: 소켓 C에 ThreeBrotherSocket 스크립트가 없습니다!")
        end
    else
        Debug.Log("[ThreeBrothersQuest] ERROR: SocketC Injection이 nil입니다!")
    end

    Debug.Log("[ThreeBrothersQuest] ConnectSocketCallbacks 완료")
end
--endregion

--region Socket Callbacks
-- 소켓에 아이템 배치됨
---@param socketId string
---@param itemTag string
---@param isCorrect boolean
function OnSocketItemPlaced(socketId, itemTag, isCorrect)
    if not isQuestActive then
        Debug.Log("[ThreeBrothersQuest] 퀘스트가 활성화되지 않음 - 무시")
        return
    end

    -- 소켓 상태 업데이트
    socketStatus[socketId] = isCorrect
    Debug.Log("[ThreeBrothersQuest] 소켓 " .. socketId .. " 업데이트 - 정답: " .. tostring(isCorrect))

    -- 진행 상황 체크
    local correctCount = GetCorrectCount()
    Debug.Log("[ThreeBrothersQuest] 현재 진행: " .. correctCount .. "/3")

    -- UI 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus(correctCount .. "/3 완료")
    end

    -- 피드백 메시지는 ThreeBrotherSocket에서 출력함 (중복 방지)

    -- 모두 정답이면 퀘스트 완료
    if correctCount >= 3 then
        CompleteQuest(true)
    end
end

-- 소켓에서 아이템 분리됨
---@param socketId string
function OnSocketItemRemoved(socketId)
    if not isQuestActive then
        return
    end

    -- 소켓 상태 업데이트
    socketStatus[socketId] = false
    Debug.Log("[ThreeBrothersQuest] 소켓 " .. socketId .. " 아이템 분리됨")

    -- 진행 상황 업데이트
    local correctCount = GetCorrectCount()
    if questManager ~= nil then
        questManager.UpdateQuestStatus(correctCount .. "/3 완료")
    end
end
--endregion

--region Public API
-- 퀘스트 시작
---@param giveBean boolean|nil 콩 보상 지급 여부
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[ThreeBrothersQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    -- QuestManager 연동
    if questManager ~= nil then
        -- 시작 가능 여부 확인
        if not questManager.CanStartQuest(QUEST_ID) then
            UI.ToastMessage("다른 퀘스트가 진행 중입니다.")
            Debug.Log("[ThreeBrothersQuest] QuestManager: 퀘스트 시작 불가")
            return false
        end

        -- 퀘스트 시작
        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[ThreeBrothersQuest] QuestManager: 퀘스트 시작 실패")
            return false
        end

        -- 보상 지급 여부
        allowBeanReward = questManager.ShouldGiveBean(QUEST_ID)
        Debug.Log("[ThreeBrothersQuest] QuestManager 연동: 보상 지급 = " .. tostring(allowBeanReward))

        -- 퀘스트 UI 표시
        questManager.ShowQuestUI("삼형제 제물 바치기", "특산물을 올바른 제단에 올려주세요")
        questManager.UpdateQuestStatus("0/3 완료")
    else
        -- 독립 모드
        allowBeanReward = (giveBean ~= false)
        Debug.Log("[ThreeBrothersQuest] 독립 모드로 시작")
    end

    -- 상태 초기화
    isQuestActive = true
    questCompleteCallback = onComplete
    ResetSocketStatus()

    UI.ToastMessage("퀘스트 시작: 삼형제 제물 바치기")
    Debug.Log("[ThreeBrothersQuest] 퀘스트 시작 (보상 지급: " .. tostring(allowBeanReward) .. ")")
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
-- 정답 개수 반환
function GetCorrectCount()
    local count = 0
    for _, isCorrect in pairs(socketStatus) do
        if isCorrect then
            count = count + 1
        end
    end
    return count
end

-- 소켓 상태 리셋
function ResetSocketStatus()
    socketStatus.A = false
    socketStatus.B = false
    socketStatus.C = false
end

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
        Debug.Log("[ThreeBrothersQuest] 퀘스트 완료!")
        UI.ToastMessage("삼형제가 매우 기뻐합니다!")

        -- 완료 이펙트
        PlayCompletionEffect()

        -- 콩 보상 지급
        if allowBeanReward then
            if gameManager ~= nil then
                gameManager.AddBean(1)
                Debug.Log("[ThreeBrothersQuest] 콩 보상 지급")
            else
                Debug.Log("[ThreeBrothersQuest] GameManager가 없어 콩을 지급할 수 없습니다!")
            end
        else
            UI.ToastMessage("퀘스트 완료! (이미 보상을 받았습니다)")
            Debug.Log("[ThreeBrothersQuest] 보상 지급 없음 (재도전)")
        end

        -- 완료 콜백
        if questCompleteCallback ~= nil then
            questCompleteCallback(true)
        end
    else
        Debug.Log("[ThreeBrothersQuest] 퀘스트 실패")

        if questCompleteCallback ~= nil then
            questCompleteCallback(false)
        end
    end

    -- QuestManager 연동
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[ThreeBrothersQuest] QuestManager에 완료 상태 전달")
    end

    questCompleteCallback = nil
end

-- 완료 이펙트 (프로토타입)
function PlayCompletionEffect()
    -- TODO: 파티클 이펙트, 사운드 등 추가
    Debug.Log("[ThreeBrothersQuest] 완료 이펙트 재생")
end
--endregion
--endregion
