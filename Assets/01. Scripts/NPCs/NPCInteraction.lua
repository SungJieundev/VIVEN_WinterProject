--region Variables
-- Injection
local _INJECTED_ORDER = 0
local function checkInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    assert(OBJECT, _INJECTED_ORDER .. "th object is missing")
    return OBJECT
end
local function NullableInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    if OBJECT == nil then
        Debug.Log(_INJECTED_ORDER .. "th object is missing")
    end
    return OBJECT
end

-- Injection (Inspector에서 연결)
NpcId = checkInject(NpcId)
DialogueSystemObject = checkInject(DialogueSystemObject)
QuestObject = NullableInject(QuestObject)

-- 튜토리얼 전용 옵션 (Inspector에서 설정)
AutoStartDialogue = NullableInject(AutoStartDialogue) or false  -- 접근 시 자동 대화 시작
TutorialQuestObject = NullableInject(TutorialQuestObject)        -- TutorialQuest 참조 (튜토리얼 퀘스트 연동)

Debug.Log("[NPCInteraction] 초기화, NpcId: " .. tostring(NpcId) .. ", AutoStart: " .. tostring(AutoStartDialogue))

-- 컴포넌트
---@type OutlineModule
local Outline = nil
---@type Animator
local NpcAnimator = nil
---@type table
local dialogueSystem = nil
---@type table
local questScript = nil
---@type table
local tutorialQuest = nil

-- 상태
local canInteract = false
local tutorialCompleted = false  -- 튜토리얼 완료 여부 (재대화 방지)
local currentQuestId = nil       -- 현재 NPC의 퀘스트 ID (DialogueData에서 가져옴)
local completesQuestId = nil     -- 이 NPC가 완료시키는 퀘스트 ID
local givesBeanOnComplete = false  -- 대화 완료 시 콩 지급 여부

-- 퀘스트 ID → 퀘스트 스크립트 이름 매핑
local questScriptMap = {
    ["quest_cheonggyesa"] = "CheonggeyesaQuest",
    ["quest_brothers"] = "ThreeBrothersQuest",
    ["quest_tutorial"] = "TutorialQuest",
    ["quest_moraksan"] = "MoraksanQuest",
    ["quest_hauhyeon"] = "HauhyeonQuest"
    -- 추후 퀘스트 추가 시 여기에 매핑 추가
}
--endregion

--region Lifecycle
function awake()
    -- Outline 컴포넌트 가져오기
    Outline = self:GetComponent(typeof(OutlineModule))
    if Outline ~= nil then
        Outline.enabled = false
    end

    -- 하위 오브젝트에서 Animator 가져오기 (실제 캐릭터 모델에 있음)
    NpcAnimator = self:GetComponentInChildren(typeof(Animator))
    if NpcAnimator == nil then
        Debug.Log("[NPCInteraction] Animator를 찾을 수 없습니다! 하위 오브젝트를 확인하세요.")
    end
end

function start()
    -- DialogueSystem 스크립트 가져오기
    dialogueSystem = DialogueSystemObject:GetLuaComponent("DialogueSystem")
    if dialogueSystem == nil then
        Debug.Log("[NPCInteraction] DialogueSystem을 찾을 수 없습니다!")
        return
    end

    -- DialogueData에서 퀘스트 정보 가져오기
    local dialogueData = dialogueSystem.GetDialogueDataForNpc(NpcId)
    if dialogueData ~= nil then
        -- 퀘스트 시작 NPC (questId)
        if dialogueData.questId ~= nil then
            currentQuestId = dialogueData.questId
            Debug.Log("[NPCInteraction] 퀘스트 시작 ID 로드됨: " .. currentQuestId)
        end

        -- 퀘스트 완료 NPC (completesQuestId)
        if dialogueData.completesQuestId ~= nil then
            completesQuestId = dialogueData.completesQuestId
            Debug.Log("[NPCInteraction] 퀘스트 완료 ID 로드됨: " .. completesQuestId)
        end

        -- 대화 완료 시 콩 지급 여부
        if dialogueData.givesBeanOnComplete then
            givesBeanOnComplete = true
            Debug.Log("[NPCInteraction] 대화 완료 시 콩 지급 설정됨")
        end
    end

    -- Quest 스크립트 가져오기 (퀘스트 시작 NPC용)
    if QuestObject ~= nil and currentQuestId ~= nil then
        local questScriptName = questScriptMap[currentQuestId]
        if questScriptName ~= nil then
            questScript = QuestObject:GetLuaComponent(questScriptName)
            if questScript ~= nil then
                Debug.Log("[NPCInteraction] " .. questScriptName .. " 연동 완료 (시작 NPC)")
            else
                Debug.Log("[NPCInteraction] " .. questScriptName .. " 스크립트를 찾을 수 없습니다.")
            end
        else
            Debug.Log("[NPCInteraction] 퀘스트 ID에 해당하는 스크립트 매핑이 없습니다: " .. currentQuestId)
        end
    end

    -- Quest 스크립트 가져오기 (퀘스트 완료 NPC용)
    if QuestObject ~= nil and completesQuestId ~= nil then
        local questScriptName = questScriptMap[completesQuestId]
        if questScriptName ~= nil then
            questScript = QuestObject:GetLuaComponent(questScriptName)
            if questScript ~= nil then
                Debug.Log("[NPCInteraction] " .. questScriptName .. " 연동 완료 (완료 NPC)")
            else
                Debug.Log("[NPCInteraction] " .. questScriptName .. " 스크립트를 찾을 수 없습니다.")
            end
        else
            Debug.Log("[NPCInteraction] 퀘스트 완료 ID에 해당하는 스크립트 매핑이 없습니다: " .. completesQuestId)
        end
    end

    -- TutorialQuest 스크립트 가져오기 (튜토리얼 NPC용)
    if TutorialQuestObject ~= nil then
        tutorialQuest = TutorialQuestObject:GetLuaComponent("TutorialQuest")
        if tutorialQuest ~= nil then
            Debug.Log("[NPCInteraction] TutorialQuest 연동 완료")
        else
            Debug.Log("[NPCInteraction] TutorialQuest 스크립트를 찾을 수 없습니다.")
        end
    end

    Debug.Log("[NPCInteraction] 초기화 완료: " .. NpcId .. ", QuestId: " .. tostring(currentQuestId) .. ", AutoStart: " .. tostring(AutoStartDialogue))
end

function update()
    -- 인터랙션 가능 상태일 때만 입력 체크
    if not canInteract then
        return
    end

    -- PC 모드: 키보드 E 키 체크 (New Input System)
    if Keyboard.current ~= nil and Keyboard.current[Key.E].wasPressedThisFrame then
        OnInteract()
    end
end
--endregion

--region Interaction Events
function onPlayerEnter(id)
    Debug.Log("[NPCInteraction] 플레이어 입장: " .. id)

    -- 입장 시 인터랙션 키 입력 가능하게
    canInteract = true

    -- Outline 활성화
    if Outline ~= nil then
        Outline.enabled = true
    end

    -- 튜토리얼 NPC: 자동 대화 시작 (AutoStartDialogue = true)
    if AutoStartDialogue and not tutorialCompleted then
        Debug.Log("[NPCInteraction] 튜토리얼 NPC - 자동 대화 시작")
        OnInteract()  -- 즉시 대화 시작
        return        -- 아래 Toast 메시지 스킵
    end

    -- 일반 NPC: 안내 메시지 표시
    if id == Player.Mine.UserID then
        local keyText = Player.Mine.PlayMode == "PC" and "[E]" or "[A]"
        UI.ToastMessage(keyText .. " 키를 눌러 대화하기")
    end
end

function onPlayerExit(id)
    Debug.Log("[NPCInteraction] 플레이어 퇴장: " .. id)

    -- 퇴장 시 인터랙션 키 입력 불가능하게
    canInteract = false

    -- Outline 비활성화
    if Outline ~= nil then
        Outline.enabled = false
    end
end
--endregion

--region Interaction Logic
-- 상호작용 실행 함수
function OnInteract()
    Debug.Log("[NPCInteraction] 상호작용 실행: " .. NpcId)

    -- 이미 대화 중인지 확인 (dot 문법)
    if dialogueSystem.IsDialogueActive() then
        Debug.Log("[NPCInteraction] 이미 대화가 진행 중입니다.")
        return
    end

    -- Talk 애니메이션 시작
    if NpcAnimator ~= nil then
        NpcAnimator:SetBool("IsTalking", true)
    end

    -- 튜토리얼 NPC인 경우: 대화 완료 콜백 전달
    if AutoStartDialogue then
        Debug.Log("[NPCInteraction] 튜토리얼 대화 시작, NpcId: " .. NpcId)
        dialogueSystem.StartDialogue(NpcId, OnTutorialComplete, nil)
    elseif completesQuestId ~= nil then
        -- 퀘스트 완료 NPC: 대화 완료 시 퀘스트 완료 처리
        Debug.Log("[NPCInteraction] 퀘스트 완료 NPC 대화 시작, NpcId: " .. NpcId .. ", completesQuestId: " .. completesQuestId)
        dialogueSystem.StartDialogue(NpcId, OnQuestCompletingDialogueEnd, nil)
    else
        -- 일반 NPC: 퀘스트 수락/거절 콜백
        Debug.Log("[NPCInteraction] StartDialogue 호출, NpcId: " .. NpcId)
        dialogueSystem.StartDialogue(NpcId, OnQuestAccepted, OnQuestDeclined)
    end

    -- Outline 비활성화 (대화 중)
    if Outline ~= nil then
        Outline.enabled = false
    end
end

-- 대화 종료 시 Idle 애니메이션 복귀
local function StopTalkAnimation()
    if NpcAnimator ~= nil then
        NpcAnimator:SetBool("IsTalking", false)
    end
end
--endregion

--region Quest Callbacks
-- 퀘스트 수락
function OnQuestAccepted()
    Debug.Log("[NPCInteraction] 퀘스트 수락: " .. NpcId)

    -- Idle 애니메이션 복귀
    StopTalkAnimation()

    -- 퀘스트 시작 (dot 문법)
    if questScript ~= nil then
        questScript.StartQuest(true, OnQuestComplete)
        UI.ToastMessage("퀘스트를 수락했습니다!")
    else
        Debug.Log("[NPCInteraction] 퀘스트 스크립트가 없습니다.")
        UI.ToastMessage("수락했습니다!")
    end
end

-- 퀘스트 거절
function OnQuestDeclined()
    Debug.Log("[NPCInteraction] 퀘스트 거절: " .. NpcId)

    -- Idle 애니메이션 복귀
    StopTalkAnimation()

    -- Toast 메시지는 DialogueSystem에서 처리함
end

-- 퀘스트 완료
function OnQuestComplete(success)
    if success then
        Debug.Log("[NPCInteraction] 퀘스트 완료: " .. NpcId)
        UI.ToastMessage("퀘스트를 완료했습니다!")
    else
        Debug.Log("[NPCInteraction] 퀘스트 실패: " .. NpcId)
        UI.ToastMessage("퀘스트를 완료하지 못했습니다.")
    end
end

-- 퀘스트 완료 NPC 대화 종료 시 호출
function OnQuestCompletingDialogueEnd()
    Debug.Log("[NPCInteraction] 퀘스트 완료 NPC 대화 종료: " .. NpcId .. ", completesQuestId: " .. tostring(completesQuestId))

    -- Idle 애니메이션 복귀
    StopTalkAnimation()

    if questScript == nil then
        Debug.Log("[NPCInteraction] 퀘스트 스크립트가 없습니다!")
        -- 퀘스트 스크립트 없이도 콩 지급 처리
        if givesBeanOnComplete then
            GiveBeanReward()
        end
        return
    end

    -- 퀘스트 활성 상태 확인
    if questScript.IsQuestActive ~= nil and not questScript.IsQuestActive() then
        Debug.Log("[NPCInteraction] 퀘스트가 활성화되지 않았습니다. 정보성 대화만 진행.")
        -- 퀘스트 없이 대화만 한 경우 - 정보성 대화
        return
    end

    -- 퀘스트별 완료 메서드 호출
    if completesQuestId == "quest_moraksan" then
        if questScript.OnSummitReached ~= nil then
            questScript.OnSummitReached()
            Debug.Log("[NPCInteraction] MoraksanQuest.OnSummitReached() 호출")
        end
    elseif completesQuestId == "quest_hauhyeon" then
        -- 하우현 퀘스트 완료 처리 (추후 구현)
        if questScript.OnQuestGoalReached ~= nil then
            questScript.OnQuestGoalReached()
            Debug.Log("[NPCInteraction] HauhyeonQuest.OnQuestGoalReached() 호출")
        end
    else
        -- 기타 퀘스트: 범용 완료 메서드 호출
        if questScript.CompleteQuest ~= nil then
            questScript.CompleteQuest(true)
            Debug.Log("[NPCInteraction] 범용 CompleteQuest() 호출")
        end
    end
end

-- 콩 보상 지급
function GiveBeanReward()
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        local gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager ~= nil then
            gameManager.AddBean(1)
            Debug.Log("[NPCInteraction] 대화 완료 콩 보상 지급")
            UI.ToastMessage("콩을 획득했습니다!")
        else
            Debug.Log("[NPCInteraction] GameManager 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[NPCInteraction] GameManager 오브젝트를 찾을 수 없습니다!")
    end
end
--endregion

--region Tutorial Callbacks
-- 튜토리얼 대화 완료 시 호출
function OnTutorialComplete()
    Debug.Log("[NPCInteraction] 튜토리얼 대화 완료: " .. NpcId)

    -- Idle 애니메이션 복귀
    StopTalkAnimation()

    -- 이미 완료된 튜토리얼인지 확인
    if tutorialCompleted then
        Debug.Log("[NPCInteraction] 이미 튜토리얼이 완료되었습니다.")
        return
    end

    -- 튜토리얼 완료 표시
    tutorialCompleted = true

    -- TutorialQuest에 대화 완료 알림 (퀘스트 완료 + 콩 지급)
    if tutorialQuest ~= nil then
        tutorialQuest.OnDialogueComplete()
        Debug.Log("[NPCInteraction] TutorialQuest.OnDialogueComplete() 호출")
    else
        -- TutorialQuest가 없으면 기본 메시지만 표시
        Debug.Log("[NPCInteraction] TutorialQuest 없음 - 기본 완료 처리")
        UI.ToastMessage("튜토리얼을 완료했습니다!")
    end

    Debug.Log("[NPCInteraction] 튜토리얼 완료 처리 끝")
end

-- 튜토리얼 완료 여부 확인 (외부에서 호출 가능)
function IsTutorialCompleted()
    return tutorialCompleted
end
--endregion
