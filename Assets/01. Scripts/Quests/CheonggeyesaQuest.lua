--region Variables
-- 코루틴 유틸
local util = require 'xlua.util'

-- 퀘스트 상태
local isQuestActive = false              -- 퀘스트 활성화 여부
local allowBeanReward = true             -- 콩 보상 지급 여부
local questCompleteCallback = nil        -- 퀘스트 완료 콜백

-- GameManager 참조
---@type table
local gameManager = nil

-- QuestManager 참조 (같은 GameObject에 있는 Lua 컴포넌트)
---@type table
local questManager = nil

-- 퀘스트 ID (QuestManager 연동용)
local QUEST_ID = "quest_cheonggyesa"
--endregion

--region Lifecycle
function awake()
    Debug.Log("[CheonggeyesaQuest] 초기화 완료")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager == nil then
            Debug.Log("[CheonggeyesaQuest] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[CheonggeyesaQuest] GameManager 오브젝트를 찾을 수 없습니다!")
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
        Debug.Log("[CheonggeyesaQuest] QuestManager 연동 완료")
    else
        Debug.Log("[CheonggeyesaQuest] QuestManager를 찾을 수 없습니다!")
    end
end
--endregion

--region Public API
-- 퀘스트 시작
---@param giveBean boolean|nil 콩 보상 지급 여부 (nil이면 QuestManager에서 결정)
---@param onComplete function|nil 완료 콜백
function StartQuest(giveBean, onComplete)
    if isQuestActive then
        Debug.Log("[CheonggeyesaQuest] 이미 퀘스트가 진행 중입니다.")
        return false
    end

    -- QuestManager 연동 - dot 문법 사용
    if questManager ~= nil then
        -- QuestManager를 통해 시작 가능 여부 확인
        if not questManager.CanStartQuest(QUEST_ID) then
            UI.ToastMessage("다른 퀘스트가 진행 중입니다.")
            Debug.Log("[CheonggeyesaQuest] QuestManager: 퀘스트 시작 불가")
            return false
        end

        -- QuestManager를 통해 퀘스트 시작
        local started = questManager.StartQuest(QUEST_ID)
        if not started then
            Debug.Log("[CheonggeyesaQuest] QuestManager: 퀘스트 시작 실패")
            return false
        end

        -- QuestManager에서 보상 지급 여부 가져오기
        allowBeanReward = questManager.ShouldGiveBean(QUEST_ID)
        Debug.Log("[CheonggeyesaQuest] QuestManager 연동: 보상 지급 = " .. tostring(allowBeanReward))

        -- 공용 UI로 퀘스트 표시
        questManager.ShowQuestUI("숨은 불상 찾기", "진짜 불상을 찾으세요")
        questManager.UpdateQuestStatus("진행 중...")
    else
        -- 독립 모드: 전달된 파라미터 사용
        allowBeanReward = (giveBean ~= false)  -- nil이면 true
        Debug.Log("[CheonggeyesaQuest] QuestManager가 없어 UI를 표시할 수 없습니다!")
    end

    isQuestActive = true
    questCompleteCallback = onComplete

    UI.ToastMessage("퀘스트 시작: 숨은 불상 찾기")
    Debug.Log("[CheonggeyesaQuest] 퀘스트 시작 (보상 지급: " .. tostring(allowBeanReward) .. ")")
    return true
end

-- 불상 인터랙션 처리
---@param isTarget boolean 정답 불상 여부
---@param statueObject GameObject 불상 오브젝트
function OnStatueInteracted(isTarget, statueObject)
    if not isQuestActive then
        UI.ToastWarningMessage("퀘스트를 먼저 받으세요.")
        Debug.Log("[CheonggeyesaQuest] 퀘스트가 활성화되지 않았습니다.")
        return
    end

    if isTarget then
        -- 정답 불상
        Debug.Log("[CheonggeyesaQuest] 정답 불상 발견!")
        UI.ToastMessage("진짜 불상을 찾았습니다!")

        -- 황금빛 발광 효과 (프로토타입에서는 간단하게 처리)
        PlayGoldenEffect(statueObject)

        -- 퀘스트 완료
        CompleteQuest(true)
    else
        -- 오답 불상
        Debug.Log("[CheonggeyesaQuest] 오답 불상 선택")
        UI.ToastMessage("텅 비었습니다...")
    end
end

-- 퀘스트 활성화 상태 확인
---@return boolean 퀘스트 활성화 여부
function IsQuestActive()
    return isQuestActive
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

-- 퀘스트 리셋 (테스트/치트용)
function ResetQuest()
    isQuestActive = false
    allowBeanReward = true
    questCompleteCallback = nil
    Debug.Log("[CheonggeyesaQuest] 퀘스트 리셋 완료")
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
        -- 잠시 후 UI 숨기기
        questManager.HideQuestUIDelayed(2.0)
    end

    if success then
        Debug.Log("[CheonggeyesaQuest] 퀘스트 완료!")

        -- 콩 보상 지급 (dot 문법)
        if allowBeanReward then
            if gameManager ~= nil then
                gameManager.AddBean(1)
                Debug.Log("[CheonggeyesaQuest] 콩 보상 지급")
            else
                Debug.Log("[CheonggeyesaQuest] GameManager가 없어 콩을 지급할 수 없습니다!")
            end
        else
            UI.ToastMessage("퀘스트 완료! (이미 보상을 받았습니다)")
            Debug.Log("[CheonggeyesaQuest] 보상 지급 없음 (재도전)")
        end

        -- 완료 콜백 실행
        if questCompleteCallback ~= nil then
            questCompleteCallback(true)
        end
    else
        Debug.Log("[CheonggeyesaQuest] 퀘스트 실패")

        -- 실패 콜백 실행
        if questCompleteCallback ~= nil then
            questCompleteCallback(false)
        end
    end

    -- QuestManager 연동 - dot 문법
    if questManager ~= nil then
        questManager.CompleteQuest(QUEST_ID, success)
        Debug.Log("[CheonggeyesaQuest] QuestManager에 완료 상태 전달")
    end

    -- 콜백 초기화
    questCompleteCallback = nil
end

-- 황금빛 발광 효과 (프로토타입)
function PlayGoldenEffect(statueObject)
    if statueObject == nil then
        return
    end

    -- 프로토타입: 간단한 색상 변경
    local renderer = statueObject:GetComponent(typeof(Renderer))
    if renderer ~= nil then
        -- Material 색상을 황금색으로 변경
        local material = renderer.material
        if material ~= nil then
            material.color = Color(1.0, 0.84, 0.0, 1.0)  -- 황금색
            Debug.Log("[CheonggeyesaQuest] 황금빛 효과 적용")
        end
    end

    -- TODO (V2): Particle System, VFX, 사운드 효과 추가
end
--endregion
