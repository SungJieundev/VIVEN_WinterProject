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

-- Injection (Inspector에서 설정) - Bool 값은 기본값 유지
-- IsTarget은 Inspector에서 주입되며, 주입되지 않으면 false
IsTarget = IsTarget or false

Debug.Log("[StatueInteractable] IsTarget 주입값: " .. tostring(IsTarget))

-- 컴포넌트
---@type OutlineModule
local Outline = nil
---@type table
local questManager = nil

-- 상태
local canInteract = false
--endregion

--region Lifecycle
function awake()
    -- Outline 컴포넌트 가져오기
    Outline = self:GetComponent(typeof(OutlineModule))
    if Outline ~= nil then
        Outline.enabled = false
    else
        Debug.Log("[StatueInteractable] OutlineModule이 없습니다.")
    end

    Debug.Log("[StatueInteractable] 초기화 완료 (정답: " .. tostring(IsTarget) .. ")")
end

function start()
    -- CheonggeyesaQuest 찾기 (통합 QuestManager 사용)
    local questManagerObj = GameObject.Find("QuestManager")
    if questManagerObj ~= nil then
        questManager = questManagerObj:GetLuaComponent("CheonggeyesaQuest")
        if questManager == nil then
            Debug.Log("[StatueInteractable] CheonggeyesaQuest 스크립트를 찾을 수 없습니다!")
        else
            Debug.Log("[StatueInteractable] CheonggeyesaQuest 연동 완료")
        end
    else
        Debug.Log("[StatueInteractable] QuestManager 오브젝트를 찾을 수 없습니다.")
    end
end

function update()
    if not canInteract then
        return
    end

    -- PC: E 키 (New Input System)
    if Keyboard.current ~= nil and Keyboard.current[Key.E].wasPressedThisFrame then
        OnInteract()
    end
end
--endregion

--region Interaction Events
function onPlayerEnter(id)
    -- 로컬 플레이어가 아니면 무시
    if id ~= Player.Mine.UserID then
        return
    end

    Debug.Log("[StatueInteractable] 플레이어 입장: " .. id)

    -- 인터랙션 활성화
    canInteract = true

    -- Outline 활성화
    if Outline ~= nil then
        Outline.enabled = true
    end

    -- 안내 메시지
    local keyText = Player.Mine.PlayMode == "PC" and "[E]" or "[A]"
    UI.ToastMessage(keyText .. " 불상 조사하기")
end

function onPlayerExit(id)
    -- 로컬 플레이어가 아니면 무시
    if id ~= Player.Mine.UserID then
        return
    end

    Debug.Log("[StatueInteractable] 플레이어 퇴장: " .. id)

    -- 인터랙션 비활성화
    canInteract = false

    -- Outline 비활성화
    if Outline ~= nil then
        Outline.enabled = false
    end
end
--endregion

--region Interaction Logic
function OnInteract()
    Debug.Log("[StatueInteractable] 불상 인터랙션 (정답: " .. tostring(IsTarget) .. ")")

    -- 퀘스트 매니저에 알림 (dot 문법 사용)
    if questManager ~= nil then
        questManager.OnStatueInteracted(IsTarget, self.gameObject)
    else
        Debug.Log("[StatueInteractable] QuestManager가 없습니다!")
        UI.ToastWarningMessage("퀘스트 시스템 오류")
    end

    -- 인터랙션 후 Outline 비활성화 (정답일 경우)
    if IsTarget and Outline ~= nil then
        Outline.enabled = false
        canInteract = false
    end
end
--endregion
