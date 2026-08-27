--region EndingQuest Module
-- 엔딩 퀘스트 관리
-- 콩 5개 수집 시 자동 시작, 우투리 동상 상호작용 시 클리어
-- TutorialQuest.lua 패턴 기반

--region Variables
-- 코루틴 유틸
local util = require 'xlua.util'

-- 퀘스트 상태
local isQuestActive = false              -- 퀘스트 활성화 여부
local isQuestCompleted = false           -- 퀘스트 완료 여부 (중복 완료 방지)

-- GameManager 참조
---@type table
local gameManager = nil

-- QuestManager 참조
---@type table
local questManager = nil

-- StatueSwapEffect 참조
---@type table
local statueSwapEffect = nil

-- 퀘스트 ID
local QUEST_ID = "quest_ending"

-- Room Prop 키 (완료 상태 저장용)
local COMPLETION_PROP_KEY = "Ending_Quest_Completed_"
--endregion

--region Lifecycle
function awake()
    Debug.Log("[EndingQuest] 초기화 완료")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager ~= nil then
            -- 콩 5개 수집 시 콜백 등록
            gameManager.RegisterOnGameCleared(OnAllBeansCollected)
            Debug.Log("[EndingQuest] GameManager 콜백 등록 완료")
        else
            Debug.Log("[EndingQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[EndingQuest] GameManager 오브젝트를 찾을 수 없습니다!")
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
        Debug.Log("[EndingQuest] QuestManager 연동 완료")
    else
        Debug.Log("[EndingQuest] QuestManager를 찾을 수 없습니다!")
    end

    -- StatueSwapEffect 찾기
    local statueSwapObj = GameObject.Find("StatueSwapEffect")
    if statueSwapObj ~= nil then
        statueSwapEffect = statueSwapObj:GetLuaComponent("StatueSwapEffect")
        if statueSwapEffect ~= nil then
            Debug.Log("[EndingQuest] StatueSwapEffect 연동 완료")
        end
    end
    if statueSwapEffect == nil then
        Debug.Log("[EndingQuest] StatueSwapEffect를 찾을 수 없습니다 (선택적)")
    end

    -- 이미 완료한 퀘스트인지 확인
    local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
    local completed = Room.GetRoomProp(completionKey)

    if completed == "true" then
        Debug.Log("[EndingQuest] 이미 완료한 엔딩 퀘스트입니다.")
        isQuestCompleted = true
    end

    Debug.Log("[EndingQuest] start 완료")
end

function onDisable()
    -- 콜백 해제
    if gameManager ~= nil then
        gameManager.UnregisterOnGameCleared(OnAllBeansCollected)
    end
end
--endregion

--region Callback Functions
-- 콩 5개 수집 완료 시 GameManager에서 호출
function OnAllBeansCollected()
    Debug.Log("[EndingQuest] OnAllBeansCollected 호출됨!")

    if isQuestActive or isQuestCompleted then
        Debug.Log("[EndingQuest] 이미 활성화되었거나 완료됨")
        return
    end

    -- 약간의 딜레이 후 퀘스트 시작 (Toast 메시지 중복 방지)
    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(0.5))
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

    -- 토스트 메시지
    UI.ToastMessage("새로운 퀘스트가 있습니다!")

    -- QuestManager 연동 - UI 표시
    if questManager ~= nil then
        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[EndingQuest] QuestManager: 퀘스트 시작 실패 (다른 퀘스트 진행 중?)")
        end

        -- 공용 UI로 퀘스트 표시
        questManager.ShowQuestUI("마지막 여정", "메인광장 우투리 동상으로 가세요")
        questManager.UpdateQuestStatus("진행 중...")
    else
        Debug.Log("[EndingQuest] QuestManager가 없어 UI를 표시할 수 없습니다!")
    end

    Debug.Log("[EndingQuest] 엔딩 퀘스트 시작!")
end

-- 퀘스트 시작 (외부 호출용)
---@param giveBean boolean|nil 사용 안 함 (엔딩 퀘스트는 콩 보상 없음)
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[EndingQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    if isQuestCompleted then
        Debug.Log("[EndingQuest] 이미 완료한 퀘스트입니다.")
        return false
    end

    AutoStartQuest()
    return true
end

-- 우투리 동상 상호작용 시 호출 (UturiStatue에서 호출)
function OnStatueInteracted()
    if not isQuestActive then
        Debug.Log("[EndingQuest] 퀘스트가 활성화되지 않았습니다.")
        return false
    end

    Debug.Log("[EndingQuest] 우투리 동상 상호작용!")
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

-- 퀘스트 리셋 (테스트/치트용)
function ResetQuest()
    isQuestActive = false
    isQuestCompleted = false

    -- Room Prop 리셋
    local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
    local ok, err = pcall(function()
        Room.SetRoomProp(completionKey, "")
    end)

    Debug.Log("[EndingQuest] 퀘스트 리셋 완료")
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
        Debug.Log("[EndingQuest] 엔딩 퀘스트 완료!")

        -- 클리어 연출 실행
        PlayClearEffect()

        -- Room Prop에 완료 상태 저장
        local completionKey = COMPLETION_PROP_KEY .. Player.Mine.UserID
        local ok, err = pcall(function()
            Room.SetRoomProp(completionKey, "true")
        end)
        if not ok then
            Debug.Log("[EndingQuest] Room Prop 저장 실패: " .. tostring(err))
        end
    end

    -- QuestManager 연동
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[EndingQuest] QuestManager에 완료 상태 전달")
    end
end

-- 클리어 연출 (StatueSwapEffect 사용)
function PlayClearEffect()
    Debug.Log("[EndingQuest] === 클리어 연출 시작 ===")

    -- StatueSwapEffect가 있으면 바꿔치기 연출 실행
    if statueSwapEffect ~= nil then
        Debug.Log("[EndingQuest] StatueSwapEffect 실행")
        statueSwapEffect.PlaySwapEffect(function()
            -- 바꿔치기 완료 후 축하 메시지
            UI.ToastMessage("축하합니다! 의왕시 설화 탐험을 완료했습니다!")
            Debug.Log("[EndingQuest] === 클리어 연출 완료 ===")
        end)
    else
        -- StatueSwapEffect가 없으면 기본 연출
        Debug.Log("[EndingQuest] StatueSwapEffect 없음 - 기본 연출 실행")

        -- 기본 피드백 (VR 햅틱)
        XR.StartControllerVibration(false, 0.8, 0.5)
        XR.StartControllerVibration(true, 0.8, 0.5)

        -- 기본 축하 메시지
        UI.ToastMessage("축하합니다! 의왕시 설화 탐험을 완료했습니다!")

        Debug.Log("[EndingQuest] === 클리어 연출 완료 ===")
    end
end
--endregion
--endregion
