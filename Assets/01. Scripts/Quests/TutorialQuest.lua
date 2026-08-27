--region Variables
-- 코루틴 유틸
local util = require 'xlua.util'

-- 퀘스트 상태
local isQuestActive = false              -- 퀘스트 활성화 여부
local isQuestCompleted = false           -- 퀘스트 완료 여부 (중복 완료 방지)

-- GameManager 참조
---@type table
local gameManager = nil

-- QuestManager 참조 (같은 GameObject에 있는 Lua 컴포넌트)
---@type table
local questManager = nil

-- 퀘스트 ID
local QUEST_ID = "quest_tutorial"

-- Room Prop 키 (완료 상태 저장용)
local COMPLETION_PROP_KEY = "Tutorial_Quest_Completed_"
--endregion

--region Lifecycle
function awake()
    Debug.Log("[TutorialQuest] 초기화 완료")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager == nil then
            Debug.Log("[TutorialQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    end

    -- QuestManager 찾기 (같은 GameObject 또는 전역)
    questManager = self:GetLuaComponent("QuestManager")
    if questManager == nil then
        local questManagerObj = GameObject.Find("QuestManager")
        if questManagerObj ~= nil then
            questManager = questManagerObj:GetLuaComponent("QuestManager")
        end
    end

    if questManager == nil then
        Debug.Log("[TutorialQuest] QuestManager를 찾을 수 없습니다!")
    end

    -- 이미 완료한 퀘스트인지 확인
    local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
    local completed = Room.GetRoomProp(completionKey)

    if completed == "true" then
        Debug.Log("[TutorialQuest] 이미 완료한 튜토리얼입니다.")
        isQuestCompleted = true
        return
    end

    -- 자동으로 튜토리얼 퀘스트 시작 (약간 딜레이)
    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(1.0))  -- 입장 후 1초 대기
        AutoStartQuest()
    end))
end
--endregion

--region Public API
-- 자동 퀘스트 시작 (내부 호출)
function AutoStartQuest()
    if isQuestActive or isQuestCompleted then
        return
    end

    isQuestActive = true

    -- QuestManager 연동 - UI 표시
    if questManager ~= nil then
        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[TutorialQuest] QuestManager: 퀘스트 시작 실패")
        end

        -- 공용 UI로 퀘스트 표시
        questManager.ShowQuestUI("튜토리얼", "메인광장 NPC와 대화하기")
        questManager.UpdateQuestStatus("진행 중...")
    else
        Debug.Log("[TutorialQuest] QuestManager가 없어 UI를 표시할 수 없습니다!")
    end

    UI.ToastMessage("튜토리얼을 시작합니다!")
    Debug.Log("[TutorialQuest] 퀘스트 자동 시작")
end

-- 퀘스트 시작 (외부 호출용)
---@param giveBean boolean|nil 콩 보상 지급 여부 (튜토리얼은 항상 true)
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[TutorialQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    if isQuestCompleted then
        Debug.Log("[TutorialQuest] 이미 완료한 퀘스트입니다.")
        return false
    end

    AutoStartQuest()
    return true
end

-- NPC 대화 완료 시 호출 (NPCInteraction에서 호출)
function OnDialogueComplete()
    if not isQuestActive then
        Debug.Log("[TutorialQuest] 퀘스트가 활성화되지 않았습니다.")
        return
    end

    Debug.Log("[TutorialQuest] NPC 대화 완료!")
    CompleteQuest(true)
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

-- 퀘스트 리셋 (테스트/치트용)
function ResetQuest()
    isQuestActive = false
    isQuestCompleted = false

    -- Room Prop 리셋
    local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
    local ok, err = pcall(function()
        Room.SetRoomProp(completionKey, "")
    end)

    Debug.Log("[TutorialQuest] 퀘스트 리셋 완료")
end
--endregion

--region Internal Functions
-- 퀘스트 완료
function CompleteQuest(success)
    if not isQuestActive then
        return
    end

    isQuestActive = false
    isQuestCompleted = true

    -- QuestManager UI 업데이트
    if questManager ~= nil then
        questManager.UpdateQuestStatus(success and "완료!" or "실패")
        -- 잠시 후 UI 숨기기
        questManager.HideQuestUIDelayed(2.0)
    end

    if success then
        Debug.Log("[TutorialQuest] 퀘스트 완료!")

        -- 콩 보상 지급
        if gameManager ~= nil then
            local beanAdded = gameManager.AddBean(1)
            if beanAdded then
                UI.ToastMessage("첫 번째 황금 콩을 획득했습니다! (1/5)")
                Debug.Log("[TutorialQuest] 콩 보상 지급")
            end
        else
            Debug.Log("[TutorialQuest] GameManager가 없어 콩을 지급할 수 없습니다!")
            UI.ToastMessage("튜토리얼 완료!")
        end

        -- Room Prop에 완료 상태 저장
        local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
        local ok, err = pcall(function()
            Room.SetRoomProp(completionKey, "true")
        end)
        if not ok then
            Debug.Log("[TutorialQuest] Room Prop 저장 실패: " .. tostring(err))
        end
    end

    -- QuestManager 연동
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[TutorialQuest] QuestManager에 완료 상태 전달")
    end
end
--endregion
