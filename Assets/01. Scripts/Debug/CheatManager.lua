--region CheatManager Module
-- 개발/테스트용 치트키 시스템
-- Ctrl+Alt+1: 모든 콩 획득 + 중앙 광장 텔레포트 + 엔딩 퀘스트 시작
-- Ctrl+Alt+2: 게임 초기화 (모든 값 리셋)
--
-- 사용법:
-- 1. 빈 GameObject 생성 (이름: CheatManager)
-- 2. VivenLuaBehaviour 컴포넌트 추가
-- 3. 이 스크립트 연결
-- 4. Inspector에서 TeleportTarget 설정 (우투리 동상 근처 빈 오브젝트)

--region Variables
-- 코루틴 유틸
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
        Debug.Log(_INJECTED_ORDER .. "th object is missing (optional)")
    end
    return OBJECT
end

---@type GameObject
---@details 텔레포트 목적지 오브젝트 (우투리 동상 근처, Inspector에서 설정)
TeleportTarget = NullableInject(TeleportTarget)

-- Transform 캐싱
---@type Transform
local teleportTargetTransform = nil

-- 매니저 참조
---@type table
local gameManager = nil
---@type table
local questManager = nil
---@type table
local uiManager = nil
---@type table
local endingQuest = nil
---@type table
local uturiStatue = nil

-- 퀘스트 스크립트 참조
---@type table
local tutorialQuest = nil
---@type table
local cheonggeyesaQuest = nil
---@type table
local moraksanQuest = nil
---@type table
local threeBrothersQuest = nil
---@type table
local hauhyeonQuest = nil

-- 치트 활성화 여부 (PC 모드에서만 작동)
local isCheatEnabled = true

-- 키 상태 추적
local wasCheat1Pressed = false
local wasCheat2Pressed = false
local wasCheat3Pressed = false

-- StatueSwapEffect 참조
---@type table
local statueSwapEffect = nil
--endregion

--region Lifecycle
function awake()
    -- 텔레포트 타겟 Transform 캐싱
    if TeleportTarget ~= nil then
        teleportTargetTransform = TeleportTarget.transform
    end

    Debug.Log("[CheatManager] === 치트키 시스템 초기화 ===")
    Debug.Log("[CheatManager] Ctrl+Alt+1: 모든 콩 획득 + 텔레포트")
    Debug.Log("[CheatManager] Ctrl+Alt+2: 게임 초기화")
    Debug.Log("[CheatManager] Ctrl+Alt+3: 바꿔치기 효과 테스트")
end

function start()
    -- GameManager 찾기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager ~= nil then
            Debug.Log("[CheatManager] GameManager 연동 완료")
        end
    end

    -- QuestManager 찾기 (EndingQuest, TutorialQuest도 같이 찾기)
    local questManagerObj = GameObject.Find("QuestManager")
    if questManagerObj ~= nil then
        questManager = questManagerObj:GetLuaComponent("QuestManager")
        endingQuest = questManagerObj:GetLuaComponent("EndingQuest")
        tutorialQuest = questManagerObj:GetLuaComponent("TutorialQuest")
        cheonggeyesaQuest = questManagerObj:GetLuaComponent("CheonggeyesaQuest")
        moraksanQuest = questManagerObj:GetLuaComponent("MoraksanQuest")
        threeBrothersQuest = questManagerObj:GetLuaComponent("ThreeBrothersQuest")
        hauhyeonQuest = questManagerObj:GetLuaComponent("HauhyeonQuest")

        if questManager ~= nil then
            Debug.Log("[CheatManager] QuestManager 연동 완료")
        end
        if endingQuest ~= nil then
            Debug.Log("[CheatManager] EndingQuest 연동 완료")
        end
    end

    -- UIManager 찾기
    local uiManagerObj = GameObject.Find("UIManager")
    if uiManagerObj ~= nil then
        uiManager = uiManagerObj:GetLuaComponent("UIManager")
        if uiManager ~= nil then
            Debug.Log("[CheatManager] UIManager 연동 완료")
        end
    end

    -- UturiStatue 찾기 (다양한 이름으로 시도)
    local statueNames = {"UturiStatue", "Uturi", "우투리", "우투리동상", "Statue_Uturi"}
    for _, name in ipairs(statueNames) do
        local obj = GameObject.Find(name)
        if obj ~= nil then
            uturiStatue = obj:GetLuaComponent("UturiStatue")
            if uturiStatue ~= nil then
                Debug.Log("[CheatManager] UturiStatue 연동 완료 (이름: " .. name .. ")")
                break
            end
        end
    end

    -- StatueSwapEffect 찾기
    local swapObj = GameObject.Find("StatueSwapEffect")
    if swapObj ~= nil then
        statueSwapEffect = swapObj:GetLuaComponent("StatueSwapEffect")
        if statueSwapEffect ~= nil then
            Debug.Log("[CheatManager] StatueSwapEffect 연동 완료")
        end
    end

    -- PC 모드 확인
    if Player.Mine.PlayMode ~= "PC" then
        Debug.Log("[CheatManager] PC 모드가 아닙니다. 치트키 비활성화")
        isCheatEnabled = false
    end

    Debug.Log("[CheatManager] 초기화 완료")
    if TeleportTarget ~= nil then
        Debug.Log("[CheatManager] 텔레포트 타겟: " .. TeleportTarget.name)
    else
        Debug.Log("[CheatManager] 텔레포트 타겟: 미설정 (Inspector에서 TeleportTarget 설정 필요)")
    end
end

function update()
    if not isCheatEnabled then
        return
    end

    -- 키보드 입력 확인
    if Keyboard.current == nil then
        return
    end

    local ctrl = Keyboard.current[Key.LeftCtrl].isPressed or Keyboard.current[Key.RightCtrl].isPressed
    local alt = Keyboard.current[Key.LeftAlt].isPressed or Keyboard.current[Key.RightAlt].isPressed

    -- Ctrl+Alt 조합 확인
    if not ctrl or not alt then
        wasCheat1Pressed = false
        wasCheat2Pressed = false
        wasCheat3Pressed = false
        return
    end

    -- Ctrl+Alt+1: 모든 콩 획득 + 텔레포트
    local key1Pressed = Keyboard.current[Key.Digit1].isPressed
    if key1Pressed and not wasCheat1Pressed then
        wasCheat1Pressed = true
        ExecuteCheat1()
    elseif not key1Pressed then
        wasCheat1Pressed = false
    end

    -- Ctrl+Alt+2: 게임 초기화
    local key2Pressed = Keyboard.current[Key.Digit2].isPressed
    if key2Pressed and not wasCheat2Pressed then
        wasCheat2Pressed = true
        ExecuteCheat2()
    elseif not key2Pressed then
        wasCheat2Pressed = false
    end

    -- Ctrl+Alt+3: 바꿔치기 효과 테스트
    local key3Pressed = Keyboard.current[Key.Digit3].isPressed
    if key3Pressed and not wasCheat3Pressed then
        wasCheat3Pressed = true
        ExecuteCheat3()
    elseif not key3Pressed then
        wasCheat3Pressed = false
    end
end
--endregion

--region Cheat Functions
-- 치트 1: 모든 콩 획득 + 중앙 광장 텔레포트 + 엔딩 퀘스트 시작
function ExecuteCheat1()
    Debug.Log("[CheatManager] ========================================")
    Debug.Log("[CheatManager] 치트 1 실행: 모든 콩 획득 + 텔레포트")
    Debug.Log("[CheatManager] ========================================")

    UI.ToastMessage("[치트] 모든 콩 획득 + 엔딩 퀘스트 시작!")

    -- 1. 모든 콩 획득 (5개)
    CollectAllBeans()

    -- 2. 약간 딜레이 후 텔레포트 (UI 업데이트 대기)
    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(0.5))

        -- 3. 중앙 광장으로 텔레포트
        TeleportToCenter()

        coroutine.yield(WaitForSeconds(0.3))

        -- 4. 엔딩 퀘스트 강제 시작 (이미 시작되지 않았다면)
        ForceStartEndingQuest()

        Debug.Log("[CheatManager] 치트 1 완료!")
        UI.ToastMessage("[치트] 우투리 동상 근처로 이동했습니다. E키로 상호작용하세요!")
    end))
end

-- 치트 2: 게임 초기화
function ExecuteCheat2()
    Debug.Log("[CheatManager] ========================================")
    Debug.Log("[CheatManager] 치트 2 실행: 게임 초기화")
    Debug.Log("[CheatManager] ========================================")

    UI.ToastMessage("[치트] 게임 초기화 중...")

    -- 1. 모든 퀘스트 리셋 (가장 먼저!)
    ResetAllQuests()

    -- 2. UturiStatue 리셋
    ResetUturiStatue()

    -- 3. GameManager 리셋
    ResetGameManager()

    -- 4. UIManager 리셋
    ResetUIManager()

    Debug.Log("[CheatManager] 치트 2 완료!")
    UI.ToastMessage("[치트] 게임이 초기화되었습니다. 다시 테스트하세요!")
end

-- 치트 3: 바꿔치기 효과 테스트 (StatueSwapEffect 직접 실행)
function ExecuteCheat3()
    Debug.Log("[CheatManager] ========================================")
    Debug.Log("[CheatManager] 치트 3 실행: 바꿔치기 효과 테스트")
    Debug.Log("[CheatManager] ========================================")

    if statueSwapEffect == nil then
        Debug.Log("[CheatManager] StatueSwapEffect를 찾을 수 없습니다!")
        UI.ToastWarningMessage("[치트] StatueSwapEffect가 없습니다! Unity에서 설정 필요")
        return
    end

    -- 이미 바꿔치기 완료 상태면 리셋 먼저
    if statueSwapEffect.IsSwapped() then
        Debug.Log("[CheatManager] 이미 바꿔치기 완료됨 - 리셋 후 재실행")
        statueSwapEffect.Reset()
    end

    UI.ToastMessage("[치트] 바꿔치기 효과 실행!")

    -- 바꿔치기 효과 실행
    statueSwapEffect.PlaySwapEffect(function()
        Debug.Log("[CheatManager] 바꿔치기 효과 완료!")
        UI.ToastMessage("[치트] 바꿔치기 완료!")
    end)
end
--endregion

--region Cheat 1 Helper Functions
-- 모든 콩 획득
function CollectAllBeans()
    if gameManager == nil then
        Debug.Log("[CheatManager] GameManager가 없습니다!")
        return
    end

    local currentBeans = gameManager.GetBeanCount()
    local targetBeans = gameManager.GetTargetBeanCount()
    local neededBeans = targetBeans - currentBeans

    Debug.Log(string.format("[CheatManager] 현재 콩: %d, 목표: %d, 필요: %d", currentBeans, targetBeans, neededBeans))

    if neededBeans <= 0 then
        Debug.Log("[CheatManager] 이미 모든 콩을 가지고 있습니다!")
        return
    end

    -- 콩 한번에 추가 (AddBean은 1개씩 추가하므로 루프)
    for i = 1, neededBeans do
        -- AddBean 내부 검증을 우회하기 위해 짧은 딜레이 없이 호출
        local success = gameManager.AddBean(1)
        if not success then
            Debug.Log("[CheatManager] 콩 추가 실패 (게임 클리어됨)")
            break
        end
    end

    Debug.Log("[CheatManager] 콩 획득 완료: " .. gameManager.GetBeanCount() .. "개")
end

-- 중앙 광장으로 텔레포트
function TeleportToCenter()
    if teleportTargetTransform == nil then
        Debug.Log("[CheatManager] TeleportTarget이 설정되지 않았습니다!")
        UI.ToastWarningMessage("[치트] 텔레포트 위치가 설정되지 않았습니다!")
        return
    end

    local targetPos = teleportTargetTransform.position
    local targetRot = teleportTargetTransform.rotation

    Debug.Log(string.format("[CheatManager] 텔레포트: (%.1f, %.1f, %.1f)", targetPos.x, targetPos.y, targetPos.z))
    Player.Mine.TeleportPlayer(targetPos, targetRot)
end

-- 엔딩 퀘스트 강제 시작
function ForceStartEndingQuest()
    if endingQuest == nil then
        Debug.Log("[CheatManager] EndingQuest가 없습니다!")
        return
    end

    -- 이미 활성화되어 있으면 스킵
    if endingQuest.IsQuestActive() then
        Debug.Log("[CheatManager] 엔딩 퀘스트가 이미 활성화되어 있습니다.")
        return
    end

    -- 이미 완료했으면 스킵
    if endingQuest.IsQuestCompleted() then
        Debug.Log("[CheatManager] 엔딩 퀘스트가 이미 완료되었습니다.")
        return
    end

    -- 강제로 퀘스트 시작
    endingQuest.AutoStartQuest()
    Debug.Log("[CheatManager] 엔딩 퀘스트 강제 시작!")
end
--endregion

--region Cheat 2 Helper Functions
-- 모든 퀘스트 리셋
function ResetAllQuests()
    Debug.Log("[CheatManager] --- 모든 퀘스트 리셋 시작 ---")

    -- TutorialQuest 리셋
    if tutorialQuest ~= nil and tutorialQuest.ResetQuest ~= nil then
        tutorialQuest.ResetQuest()
        Debug.Log("[CheatManager] TutorialQuest 리셋 완료")
    end

    -- CheonggeyesaQuest 리셋
    if cheonggeyesaQuest ~= nil and cheonggeyesaQuest.ResetQuest ~= nil then
        cheonggeyesaQuest.ResetQuest()
        Debug.Log("[CheatManager] CheonggeyesaQuest 리셋 완료")
    end

    -- MoraksanQuest 리셋
    if moraksanQuest ~= nil and moraksanQuest.ResetQuest ~= nil then
        moraksanQuest.ResetQuest()
        Debug.Log("[CheatManager] MoraksanQuest 리셋 완료")
    end

    -- ThreeBrothersQuest 리셋
    if threeBrothersQuest ~= nil and threeBrothersQuest.ResetQuest ~= nil then
        threeBrothersQuest.ResetQuest()
        Debug.Log("[CheatManager] ThreeBrothersQuest 리셋 완료")
    end

    -- HauhyeonQuest 리셋
    if hauhyeonQuest ~= nil and hauhyeonQuest.ResetQuest ~= nil then
        hauhyeonQuest.ResetQuest()
        Debug.Log("[CheatManager] HauhyeonQuest 리셋 완료")
    end

    -- EndingQuest 리셋
    if endingQuest ~= nil and endingQuest.ResetQuest ~= nil then
        endingQuest.ResetQuest()
        Debug.Log("[CheatManager] EndingQuest 리셋 완료")
    end

    -- QuestManager Room Prop 리셋
    ResetQuestManagerRoomProps()

    Debug.Log("[CheatManager] --- 모든 퀘스트 리셋 완료 ---")
end

-- QuestManager Room Prop 리셋
function ResetQuestManagerRoomProps()
    -- 모든 퀘스트 관련 Room Prop 초기화
    local questIds = {
        "quest_tutorial",
        "quest_cheonggyesa",
        "quest_moraksan",
        "quest_brothers",
        "quest_hauhyeon",
        "quest_ending"
    }

    for _, questId in ipairs(questIds) do
        local propKey = "Quest_" .. questId
        pcall(function()
            Room.SetRoomProp(propKey, "")
        end)
    end

    -- 활성 퀘스트 ID도 리셋
    pcall(function()
        Room.SetRoomProp("Quest_ActiveId", "")
    end)

    Debug.Log("[CheatManager] QuestManager Room Prop 리셋 완료")
end

-- GameManager 리셋
function ResetGameManager()
    if gameManager == nil then
        Debug.Log("[CheatManager] GameManager가 없어서 리셋 스킵")
        return
    end

    -- ResetGame 함수 호출
    gameManager.ResetGame()

    -- 게임 다시 시작
    gameManager.StartGame()

    Debug.Log("[CheatManager] GameManager 리셋 완료")
end

-- UIManager 리셋
function ResetUIManager()
    if uiManager == nil then
        Debug.Log("[CheatManager] UIManager가 없어서 리셋 스킵")
        return
    end

    -- 콩 개수 0으로 업데이트
    uiManager.UpdateBeanCount(0, false)

    Debug.Log("[CheatManager] UIManager 리셋 완료")
end

-- UturiStatue 리셋
function ResetUturiStatue()
    if uturiStatue ~= nil and uturiStatue.Reset ~= nil then
        uturiStatue.Reset()
        Debug.Log("[CheatManager] UturiStatue 리셋 완료")
    else
        Debug.Log("[CheatManager] UturiStatue가 없어서 리셋 스킵")
    end
end
--endregion

--region Public API
-- 치트 활성화/비활성화
---@param enabled boolean
function SetCheatEnabled(enabled)
    isCheatEnabled = enabled
    Debug.Log("[CheatManager] 치트 " .. (enabled and "활성화" or "비활성화"))
end

-- 치트 상태 확인
---@return boolean
function IsCheatEnabled()
    return isCheatEnabled
end

-- 외부에서 치트 1 호출
function TriggerCheat1()
    ExecuteCheat1()
end

-- 외부에서 치트 2 호출
function TriggerCheat2()
    ExecuteCheat2()
end

-- 외부에서 치트 3 호출 (바꿔치기 효과 테스트)
function TriggerCheat3()
    ExecuteCheat3()
end

-- StatueSwapEffect 리셋만 실행
function ResetStatueSwap()
    if statueSwapEffect ~= nil then
        statueSwapEffect.Reset()
        Debug.Log("[CheatManager] StatueSwapEffect 리셋 완료")
        UI.ToastMessage("[치트] 동상 바꿔치기 리셋!")
    else
        Debug.Log("[CheatManager] StatueSwapEffect가 없습니다!")
    end
end
--endregion
--endregion
