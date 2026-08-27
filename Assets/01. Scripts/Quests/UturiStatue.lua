--region UturiStatue Module
-- 우투리 동상 상호작용
-- 엔딩 퀘스트 활성화 시 E키로 상호작용 가능
-- StatueInteractable.lua 패턴 기반

--region Variables
-- 컴포넌트
---@type OutlineModule
local outlineModule = nil

-- EndingQuest 참조
---@type table
local endingQuest = nil

-- 상태
local canInteract = false
local hasInteracted = false  -- 중복 상호작용 방지
--endregion

--region Lifecycle
function awake()
    -- Outline 컴포넌트 가져오기
    outlineModule = self:GetComponent(typeof(OutlineModule))
    if outlineModule ~= nil then
        outlineModule.enabled = false
    else
        Debug.Log("[UturiStatue] OutlineModule이 없습니다.")
    end

    Debug.Log("[UturiStatue] 초기화 완료")
end

function start()
    -- EndingQuest 찾기
    local questManagerObj = GameObject.Find("QuestManager")
    if questManagerObj ~= nil then
        endingQuest = questManagerObj:GetLuaComponent("EndingQuest")
        if endingQuest ~= nil then
            Debug.Log("[UturiStatue] EndingQuest 연동 완료")
        else
            Debug.Log("[UturiStatue] EndingQuest 스크립트를 찾을 수 없습니다!")
        end
    else
        Debug.Log("[UturiStatue] QuestManager 오브젝트를 찾을 수 없습니다!")
    end

    Debug.Log("[UturiStatue] start 완료")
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

    Debug.Log("[UturiStatue] 플레이어 입장: " .. id)

    -- 이미 상호작용 완료했으면 무시
    if hasInteracted then
        return
    end

    -- 엔딩 퀘스트가 활성화되었는지 확인
    if endingQuest == nil then
        Debug.Log("[UturiStatue] EndingQuest 참조 없음")
        return
    end

    if not endingQuest.IsQuestActive() then
        -- 퀘스트가 활성화되지 않았으면 일반 메시지만 표시
        UI.ToastMessage("우투리 동상입니다.")
        return
    end

    -- 인터랙션 활성화
    canInteract = true

    -- Outline 활성화
    if outlineModule ~= nil then
        outlineModule.enabled = true
    end

    -- 안내 메시지
    local keyText = Player.Mine.PlayMode == "PC" and "[E]" or "[A]"
    UI.ToastMessage(keyText .. " 우투리 동상과 상호작용")
end

function onPlayerExit(id)
    -- 로컬 플레이어가 아니면 무시
    if id ~= Player.Mine.UserID then
        return
    end

    Debug.Log("[UturiStatue] 플레이어 퇴장: " .. id)

    -- 인터랙션 비활성화
    canInteract = false

    -- Outline 비활성화
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end
end
--endregion

--region Interaction Logic
function OnInteract()
    Debug.Log("[UturiStatue] 동상 상호작용!")

    -- 중복 상호작용 방지
    if hasInteracted then
        Debug.Log("[UturiStatue] 이미 상호작용 완료됨")
        return
    end

    -- EndingQuest 확인
    if endingQuest == nil then
        Debug.Log("[UturiStatue] EndingQuest 참조 없음!")
        UI.ToastWarningMessage("퀘스트 시스템 오류")
        return
    end

    -- 퀘스트 활성 상태 확인
    if not endingQuest.IsQuestActive() then
        Debug.Log("[UturiStatue] 엔딩 퀘스트가 활성화되지 않음")
        UI.ToastMessage("아직 때가 아닌 것 같습니다...")
        return
    end

    -- 상호작용 처리
    local success = endingQuest.OnStatueInteracted()
    if success then
        hasInteracted = true

        -- Outline 비활성화
        if outlineModule ~= nil then
            outlineModule.enabled = false
        end
        canInteract = false

        Debug.Log("[UturiStatue] 엔딩 퀘스트 완료 처리됨")
    end
end
--endregion

--region Public API
-- 상호작용 가능 상태 리셋 (테스트용)
function Reset()
    hasInteracted = false
    canInteract = false
    if outlineModule ~= nil then
        outlineModule.enabled = false
    end
    Debug.Log("[UturiStatue] 리셋 완료")
end
--endregion
--endregion
