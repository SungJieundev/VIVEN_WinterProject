--region Variables
local util = require 'xlua.util'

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
DialoguePanel = checkInject(DialoguePanel)
ChoicePanel = checkInject(ChoicePanel)
NpcNameText = checkInject(NpcNameText)
DialogueText = checkInject(DialogueText)
ContinueHint = NullableInject(ContinueHint)
AcceptButton = checkInject(AcceptButton)
DeclineButton = checkInject(DeclineButton)
DialogueDataScript = checkInject(DialogueDataScript)

-- DialogueData 모듈 로드
local DialogueDataModule = ImportLuaScript(DialogueDataScript)

-- TMP 컴포넌트 참조
---@type TMP_Text
local npcNameTextTmp = nil
---@type TMP_Text
local dialogueTextTmp = nil
---@type TMP_Text
local continueHintTmp = nil
---@type CS.UnityEngine.UI.Button
local acceptButtonComp = nil
---@type CS.UnityEngine.UI.Button
local declineButtonComp = nil

-- 대화 상태
local isDialogueActive = false      -- 대화 활성화 여부
local currentDialogueData = nil     -- 현재 대화 데이터
local currentLineIndex = 0          -- 현재 대사 인덱스

-- 타이핑 효과
local typingSpeed = 0.03            -- 초/글자
local isTyping = false              -- 타이핑 중 여부
local currentText = ""              -- 현재 표시 중인 텍스트
local targetText = ""               -- 목표 텍스트 (전체 대사)
local typingCoroutine = nil         -- 타이핑 코루틴

-- 플레이어 이동 잠금
local wasMovementLocked = false     -- 이전 이동 잠금 상태

-- UTF-8 문자열 처리 함수
-- 각 문자의 바이트 끝 위치 배열 반환 (한 번만 계산)
local function GetUtf8CharPositions(str)
    local positions = {}  -- 각 문자의 끝 바이트 위치
    local i = 1
    local strLen = #str

    while i <= strLen do
        local byte = string.byte(str, i)
        local charLen = 1

        if byte < 128 then
            charLen = 1
        elseif byte < 224 then
            charLen = 2
        elseif byte < 240 then
            charLen = 3
        else
            charLen = 4
        end

        i = i + charLen
        table.insert(positions, i - 1)  -- 문자의 끝 바이트 위치 저장
    end

    return positions
end
--endregion

--region Lifecycle
function awake()
    -- TMP 컴포넌트 가져오기
    npcNameTextTmp = NpcNameText:GetComponent(typeof(TMP_Text))
    dialogueTextTmp = DialogueText:GetComponent(typeof(TMP_Text))
    if ContinueHint ~= nil then
        continueHintTmp = ContinueHint:GetComponent(typeof(TMP_Text))
    end

    -- 버튼 컴포넌트 가져오기
    acceptButtonComp = AcceptButton:GetComponent(typeof(CS.UnityEngine.UI.Button))
    declineButtonComp = DeclineButton:GetComponent(typeof(CS.UnityEngine.UI.Button))

    -- 초기화
    DialoguePanel:SetActive(false)
    ChoicePanel:SetActive(false)

    Debug.Log("[DialogueSystem] 초기화 완료")
end

function start()
    -- 버튼 이벤트 등록 (null 체크)
    if acceptButtonComp ~= nil then
        acceptButtonComp.onClick:AddListener(OnAcceptClicked)
    else
        Debug.Log("[DialogueSystem] WARNING: AcceptButton의 Button 컴포넌트가 없습니다!")
    end

    if declineButtonComp ~= nil then
        declineButtonComp.onClick:AddListener(OnDeclineClicked)
    else
        Debug.Log("[DialogueSystem] WARNING: DeclineButton의 Button 컴포넌트가 없습니다!")
    end
end

function update()
    if not isDialogueActive then
        return
    end

    -- 스페이스바 입력 감지 (New Input System)
    if Keyboard.current ~= nil and Keyboard.current[Key.Space].wasPressedThisFrame then
        OnInputReceived()
    end
end

function onDisable()
    -- 코루틴 정리
    if typingCoroutine ~= nil then
        self:StopCoroutine(typingCoroutine)
        typingCoroutine = nil
    end

    -- 버튼 이벤트 해제
    if acceptButtonComp ~= nil then
        acceptButtonComp.onClick:RemoveListener(OnAcceptClicked)
    end
    if declineButtonComp ~= nil then
        declineButtonComp.onClick:RemoveListener(OnDeclineClicked)
    end

    -- 플레이어 이동 잠금 해제
    if isDialogueActive then
        UnlockPlayerMovement()
    end
end
--endregion

--region Public API
-- 대화 시작 (npcId와 개별 콜백을 받아서 내부에서 데이터 로드)
---@param npcId string NPC ID
---@param onAcceptCallback function 수락 콜백
---@param onDeclineCallback function 거절 콜백
function StartDialogue(npcId, onAcceptCallback, onDeclineCallback)
    Debug.Log("[DialogueSystem] StartDialogue 호출됨, npcId: " .. tostring(npcId))

    if isDialogueActive then
        Debug.Log("[DialogueSystem] 이미 대화가 진행 중입니다.")
        return
    end

    -- DialogueData에서 직접 데이터 가져오기
    if DialogueDataModule == nil then
        Debug.Log("[DialogueSystem] ERROR: DialogueDataModule이 nil입니다!")
        return
    end

    local dialogueData = DialogueDataModule.GetDialogueData(npcId)

    if dialogueData == nil then
        Debug.Log("[DialogueSystem] 대화 데이터를 찾을 수 없습니다: " .. tostring(npcId))
        return
    end

    Debug.Log("[DialogueSystem] 대화 데이터 로드 완료: " .. tostring(dialogueData.npcName))
    Debug.Log("[DialogueSystem] dialogues count: " .. tostring(#dialogueData.dialogues))

    -- 콜백 설정 (개별 파라미터로 받음)
    dialogueData.onAccept = onAcceptCallback
    dialogueData.onDecline = onDeclineCallback

    -- 대화 데이터 설정
    currentDialogueData = dialogueData
    currentLineIndex = 1
    isDialogueActive = true

    -- UI 활성화
    DialoguePanel:SetActive(true)
    ChoicePanel:SetActive(false)

    -- NPC 이름 표시
    if dialogueData.npcName ~= nil then
        npcNameTextTmp.text = dialogueData.npcName
    else
        npcNameTextTmp.text = "???"
    end

    -- 힌트 표시
    if continueHintTmp ~= nil then
        continueHintTmp.text = "스페이스바 또는 클릭으로 계속..."
    end

    -- 플레이어 이동 잠금
    LockPlayerMovement()

    -- 첫 번째 대사 시작
    ShowNextDialogue()

    Debug.Log("[DialogueSystem] 대화 시작: " .. dialogueData.npcName)
end

-- 대화 종료
function EndDialogue()
    if not isDialogueActive then
        return
    end

    -- 코루틴 중지
    if typingCoroutine ~= nil then
        self:StopCoroutine(typingCoroutine)
        typingCoroutine = nil
    end

    -- UI 비활성화
    DialoguePanel:SetActive(false)
    ChoicePanel:SetActive(false)

    -- 상태 초기화
    isDialogueActive = false
    isTyping = false
    currentDialogueData = nil
    currentLineIndex = 0

    -- 플레이어 이동 잠금 해제
    UnlockPlayerMovement()

    Debug.Log("[DialogueSystem] 대화 종료")
end

-- 대화 활성화 상태 확인
---@return boolean 대화 활성화 여부
function IsDialogueActive()
    return isDialogueActive
end

-- NPC ID로 대화 데이터 가져오기 (NPCInteraction에서 퀘스트 ID 조회용)
---@param npcId string NPC ID
---@return table|nil 대화 데이터
function GetDialogueDataForNpc(npcId)
    if DialogueDataModule == nil then
        Debug.Log("[DialogueSystem] ERROR: DialogueDataModule이 nil입니다!")
        return nil
    end
    return DialogueDataModule.GetDialogueData(npcId)
end

-- 타이핑 스킵
function SkipTyping()
    if not isTyping then
        return
    end

    -- 코루틴 중지
    if typingCoroutine ~= nil then
        self:StopCoroutine(typingCoroutine)
        typingCoroutine = nil
    end

    -- 전체 텍스트 즉시 표시
    dialogueTextTmp.text = targetText
    isTyping = false

    Debug.Log("[DialogueSystem] 타이핑 스킵")
end
--endregion

--region Internal Functions
-- 다음 대사 표시
function ShowNextDialogue()
    if currentDialogueData == nil then
        return
    end

    -- 모든 대사를 표시했는지 확인
    if currentLineIndex > #currentDialogueData.dialogues then
        OnAllDialoguesComplete()
        return
    end

    -- 현재 대사 가져오기
    local dialogue = currentDialogueData.dialogues[currentLineIndex]

    -- 타이핑 효과 시작
    TypeText(dialogue)
end

-- 타이핑 효과
function TypeText(text)
    -- 이전 타이핑 코루틴 중지 (깜빡임 방지)
    if typingCoroutine ~= nil then
        self:StopCoroutine(typingCoroutine)
        typingCoroutine = nil
    end

    targetText = text
    isTyping = true

    -- UTF-8 문자 위치 한 번만 계산 (O(N))
    local charPositions = GetUtf8CharPositions(text)
    local textLen = #charPositions

    -- 첫 글자 즉시 표시 (깜빡임 방지)
    if textLen > 0 then
        currentText = string.sub(text, 1, charPositions[1])
        dialogueTextTmp.text = currentText
    else
        currentText = ""
        dialogueTextTmp.text = ""
    end

    -- 타이핑 코루틴 시작 (두 번째 글자부터)
    typingCoroutine = self:StartCoroutine(util.cs_generator(function()
        for i = 2, textLen do
            coroutine.yield(WaitForSeconds(typingSpeed))
            -- 미리 계산된 위치 사용 (O(1))
            currentText = string.sub(text, 1, charPositions[i])
            dialogueTextTmp.text = currentText
        end
        isTyping = false
        OnTypingComplete()
    end))
end

-- 타이핑 완료
function OnTypingComplete()
    -- 힌트 표시
    if continueHintTmp ~= nil then
        continueHintTmp.text = "스페이스바 또는 클릭으로 계속..."
    end
end

-- 입력 수신 (스페이스바 또는 패널 클릭)
function OnInputReceived()
    if isTyping then
        -- 타이핑 중이면 스킵
        SkipTyping()
    else
        -- 다음 대사로 진행
        AdvanceDialogue()
    end
end

-- 대사 진행
function AdvanceDialogue()
    if currentDialogueData == nil then
        return
    end

    -- 다음 대사 인덱스로 이동
    currentLineIndex = currentLineIndex + 1

    -- 다음 대사 표시
    ShowNextDialogue()
end

-- 모든 대사 완료
function OnAllDialoguesComplete()
    if currentDialogueData == nil then
        return
    end

    Debug.Log("[DialogueSystem] 모든 대사 완료")

    -- 거절 흐름인 경우
    if currentDialogueData.isDeclineFlow then
        Debug.Log("[DialogueSystem] 거절 흐름 완료")

        -- 거절 콜백 실행
        if currentDialogueData.onDecline ~= nil then
            currentDialogueData.onDecline()
        end

        -- 대화 종료
        EndDialogue()

        -- 버튼 재활성화
        if acceptButtonComp ~= nil then
            acceptButtonComp.interactable = true
        end
        if declineButtonComp ~= nil then
            declineButtonComp.interactable = true
        end
        return
    end

    -- 선택지 표시 여부 확인
    if currentDialogueData.showChoice then
        -- 선택지 표시
        ShowChoicePanel()
    else
        -- 선택지 없으면 바로 종료 (튜토리얼 등)
        Debug.Log("[DialogueSystem] 선택지 없음 - 대화 완료 콜백 실행")

        -- onAccept 또는 onComplete 콜백 실행 (튜토리얼 NPC용)
        if currentDialogueData.onAccept ~= nil then
            currentDialogueData.onAccept()
        elseif currentDialogueData.onComplete ~= nil then
            currentDialogueData.onComplete()
        end
        EndDialogue()
    end
end

-- 선택지 패널 표시
function ShowChoicePanel()
    -- 힌트 숨김
    if continueHintTmp ~= nil then
        continueHintTmp.text = ""
    end

    -- 대화창 숨김 (선택사항)
    -- DialoguePanel:SetActive(false)

    -- 선택지 패널 활성화
    ChoicePanel:SetActive(true)

    Debug.Log("[DialogueSystem] 선택지 표시")
end
--endregion

--region Button Callbacks
-- 수락 버튼 클릭
function OnAcceptClicked()
    Debug.Log("[DialogueSystem] 퀘스트 수락")

    -- 버튼 비활성화 (더블 클릭 방지)
    if acceptButtonComp ~= nil then
        acceptButtonComp.interactable = false
    end
    if declineButtonComp ~= nil then
        declineButtonComp.interactable = false
    end

    -- 선택지 패널 먼저 숨기기 (깜빡임 방지)
    ChoicePanel:SetActive(false)

    -- 콜백 실행
    if currentDialogueData ~= nil and currentDialogueData.onAccept ~= nil then
        currentDialogueData.onAccept()
    end

    -- 대화 종료
    EndDialogue()

    -- 버튼 재활성화
    if acceptButtonComp ~= nil then
        acceptButtonComp.interactable = true
    end
    if declineButtonComp ~= nil then
        declineButtonComp.interactable = true
    end
end

-- 거절 버튼 클릭
function OnDeclineClicked()
    Debug.Log("[DialogueSystem] 퀘스트 거절")

    -- 버튼 비활성화 (더블 클릭 방지)
    if acceptButtonComp ~= nil then
        acceptButtonComp.interactable = false
    end
    if declineButtonComp ~= nil then
        declineButtonComp.interactable = false
    end

    -- 선택지 패널 숨기기
    ChoicePanel:SetActive(false)

    -- 거절 대사가 있으면 표시
    if currentDialogueData ~= nil and currentDialogueData.declineDialogue ~= nil then
        -- 거절 메시지 표시
        UI.ToastMessage("퀘스트를 거절하셨습니다.")

        -- 거절 대사 타이핑 효과로 표시 (기존 대화 흐름과 동일하게 처리)
        -- 거절 대사를 dialogues 배열에 임시 추가하여 기존 흐름 사용
        currentDialogueData.dialogues = { currentDialogueData.declineDialogue }
        currentDialogueData.showChoice = false  -- 선택지 다시 표시 방지
        currentDialogueData.isDeclineFlow = true  -- 거절 흐름 플래그
        currentLineIndex = 1

        -- 거절 대사 표시
        ShowNextDialogue()
    else
        -- 거절 대사 없으면 바로 종료
        UI.ToastMessage("퀘스트를 거절하셨습니다.")

        -- 콜백 실행
        if currentDialogueData ~= nil and currentDialogueData.onDecline ~= nil then
            currentDialogueData.onDecline()
        end

        -- 대화 종료
        EndDialogue()

        -- 버튼 재활성화
        if acceptButtonComp ~= nil then
            acceptButtonComp.interactable = true
        end
        if declineButtonComp ~= nil then
            declineButtonComp.interactable = true
        end
    end
end
--endregion

--region Player Control
-- 플레이어 이동 잠금
function LockPlayerMovement()
    wasMovementLocked = Player.Mine.CharacterMoveLock
    Player.Mine.CharacterMoveLock = true
    Debug.Log("[DialogueSystem] 플레이어 이동 잠금")
end

-- 플레이어 이동 잠금 해제
function UnlockPlayerMovement()
    Player.Mine.CharacterMoveLock = wasMovementLocked
    Debug.Log("[DialogueSystem] 플레이어 이동 잠금 해제")
end
--endregion

--region Panel Click Handler
-- 패널 클릭 (Button 컴포넌트로 연결 가능)
function OnPanelClicked()
    OnInputReceived()
end
--endregion
