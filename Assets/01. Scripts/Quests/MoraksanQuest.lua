--region Variables
-- 모락산 퀘스트
-- 산 입구 NPC에게 퀘스트 수락 → 정상 NPC에게 대화 → 완료

-- 코루틴 유틸
local util = require 'xlua.util'

-- 퀘스트 설정
local QUEST_ID = "quest_moraksan"

-- 퀘스트 상태
local isQuestActive = false           -- 퀘스트 활성화 여부
local isQuestCompleted = false        -- 퀘스트 완료 여부
local allowBeanReward = true          -- 콩 보상 지급 여부
local questCompleteCallback = nil     -- 퀘스트 완료 콜백

-- GameManager 참조
---@type table
local gameManager = nil

-- QuestManager 참조
---@type table
local questManager = nil
--endregion

--region Lifecycle
function awake()
    Debug.Log("[MoraksanQuest] 초기화 완료")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager == nil then
            Debug.Log("[MoraksanQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[MoraksanQuest] GameManager 오브젝트를 찾을 수 없습니다!")
    end

    -- QuestManager 찾기 (같은 GameObject 또는 전역)
    questManager = self:GetLuaComponent("QuestManager")
    if questManager == nil then
        local questManagerObj = GameObject.Find("QuestManager")
        if questManagerObj ~= nil then
            questManager = questManagerObj:GetLuaComponent("QuestManager")
        end
    end

    if questManager ~= nil then
        Debug.Log("[MoraksanQuest] QuestManager 연동 완료")
    else
        Debug.Log("[MoraksanQuest] QuestManager를 찾을 수 없습니다!")
    end
end
--endregion

--region Public API
-- 퀘스트 시작 (입구 NPC에서 호출)
---@param giveBean boolean|nil 콩 보상 지급 여부 (nil이면 QuestManager에서 결정)
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[MoraksanQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    if isQuestCompleted then
        UI.ToastMessage("이미 완료한 퀘스트입니다.")
        Debug.Log("[MoraksanQuest] 이미 완료된 퀘스트입니다.")
        return false
    end

    -- QuestManager 연동
    if questManager ~= nil then
        if not questManager.CanStartQuest(QUEST_ID) then
            UI.ToastMessage("다른 퀘스트가 진행 중입니다.")
            Debug.Log("[MoraksanQuest] QuestManager: 퀘스트 시작 불가")
            return false
        end

        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[MoraksanQuest] QuestManager: 퀘스트 시작 실패")
            return false
        end

        allowBeanReward = questManager.ShouldGiveBean(QUEST_ID)
        Debug.Log("[MoraksanQuest] QuestManager 연동: 보상 지급 = " .. tostring(allowBeanReward))

        -- 공용 UI 표시
        questManager.ShowQuestUI("모락산 정복", "정상의 산지기를 찾아가세요")
        questManager.UpdateQuestStatus("진행 중...")
    else
        allowBeanReward = (giveBean ~= false)
        Debug.Log("[MoraksanQuest] 독립 모드: 보상 지급 = " .. tostring(allowBeanReward))
    end

    isQuestActive = true
    questCompleteCallback = onComplete

    UI.ToastMessage("퀘스트 시작: 모락산 정복")
    Debug.Log("[MoraksanQuest] 퀘스트 시작!")
    return true
end

-- 퀘스트 완료 (정상 NPC 대화 완료 시 호출)
function OnSummitReached()
    Debug.Log("[MoraksanQuest] 정상 NPC 대화 완료!")

    if not isQuestActive then
        Debug.Log("[MoraksanQuest] 퀘스트가 활성화되지 않았습니다.")
        -- 퀘스트 없이도 대화는 가능 (정보성)
        return false
    end

    -- 퀘스트 완료 처리
    CompleteQuest(true)
    return true
end

-- 퀘스트 활성화 상태 확인
---@return boolean 퀘스트 활성화 여부
function IsQuestActive()
    return isQuestActive
end

-- 퀘스트 완료 여부 확인
---@return boolean 퀘스트 완료 여부
function IsQuestCompleted()
    return isQuestCompleted
end

-- 퀘스트 ID 반환
---@return string 퀘스트 ID
function GetQuestId()
    return QUEST_ID
end

-- 보상 지급 여부 확인
---@return boolean 보상 지급 여부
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

    -- QuestManager UI 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus(success and "완료!" or "실패")
        questManager.HideQuestUIDelayed(2.0)
    end

    if success then
        isQuestCompleted = true
        Debug.Log("[MoraksanQuest] 퀘스트 완료!")
        UI.ToastMessage("모락산 정복 완료!")

        -- 완료 효과
        PlayCompletionEffect()

        -- 콩 보상 지급
        if allowBeanReward then
            if gameManager ~= nil then
                gameManager.AddBean(1)
                Debug.Log("[MoraksanQuest] 콩 보상 지급")
            else
                Debug.Log("[MoraksanQuest] GameManager가 없어 콩을 지급할 수 없습니다!")
            end
        else
            UI.ToastMessage("퀘스트 완료! (이미 보상을 받았습니다)")
            Debug.Log("[MoraksanQuest] 보상 지급 없음 (재도전)")
        end

        -- 완료 콜백 실행
        if questCompleteCallback ~= nil then
            questCompleteCallback(true)
        end
    else
        Debug.Log("[MoraksanQuest] 퀘스트 실패")

        if questCompleteCallback ~= nil then
            questCompleteCallback(false)
        end
    end

    -- QuestManager 연동
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[MoraksanQuest] QuestManager에 완료 상태 전달")
    end

    questCompleteCallback = nil
end

-- 완료 효과 재생
function PlayCompletionEffect()
    -- 사운드 매니저 연동
    local soundManagerObj = GameObject.Find("SoundManager")
    if soundManagerObj ~= nil then
        local soundManager = soundManagerObj:GetLuaComponent("SoundManager")
        if soundManager ~= nil then
            local success, err = pcall(function()
                soundManager.PlaySFX("QuestComplete")
            end)
            if not success then
                Debug.Log("[MoraksanQuest] SFX 재생 실패: " .. tostring(err))
            end
        end
    end

    -- VR 햅틱 피드백
    XR.StartControllerVibration(false, 0.7, 0.3)
    XR.StartControllerVibration(true, 0.7, 0.3)
end

-- 퀘스트 포기
function AbandonQuest()
    if not isQuestActive then
        return
    end

    Debug.Log("[MoraksanQuest] 퀘스트 포기")
    isQuestActive = false

    if questManager ~= nil then
        questManager.AbandonQuest(QUEST_ID)
        questManager.HideQuestUI()
    end

    UI.ToastWarningMessage("퀘스트를 포기했습니다")
    questCompleteCallback = nil
end

-- 퀘스트 리셋 (테스트용)
function ResetQuest()
    isQuestActive = false
    isQuestCompleted = false
    Debug.Log("[MoraksanQuest] 퀘스트 리셋 완료")
end
--endregion
