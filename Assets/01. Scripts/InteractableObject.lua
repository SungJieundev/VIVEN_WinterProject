--region Variables
local Outline
local canInteract = false  -- 인터랙션 가능 상태
local interactionKey = Key.E  -- PC용 인터랙션 키 (E)
--endregion

function start()
    Outline = self:GetComponent(typeof(OutlineModule))
    -- Outline을 끄고 켤 수 있습니다.
    Outline.enabled = false
end

function update()
    -- 인터랙션 가능 상태일 때만 입력 체크
    if canInteract then
        -- PC 모드: 키보드 E 키 체크
        if Player.Mine.PlayMode == "PC" then
            if Keyboard.current:IsPressed(interactionKey) then
                OnInteract()
            end
        -- VR 모드: 컨트롤러 A 버튼 체크 (오른손)
        elseif Player.Mine.PlayMode == "XR" then
            -- XR 컨트롤러의 Primary Button (A 버튼) 체크
            local rightController = XR.GetRightController()
            if rightController ~= nil then
                local primaryButton = rightController:TryGetFeatureValue_Button(CS.UnityEngine.XR.CommonUsages.primaryButton)
                if primaryButton then
                    OnInteract()
                end
            end
        end
    end
end

function onPlayerEnter(id)
    Debug.Log("입장: " .. id)
    -- 입장 시 인터랙션 키 입력 가능하게
    canInteract = true
    Outline.enabled = true

    -- 사용자에게 안내 메시지 표시 (선택사항)
    if id == Player.Mine.UserID then
        if Player.Mine.PlayMode == "PC" then
            UI.ToastMessage("[E] 키를 눌러 상호작용")
        else
            UI.ToastMessage("[A] 버튼을 눌러 상호작용")
        end
    end
end

function onPlayerExit(id)
    Debug.Log("퇴장: " .. id)
    -- 퇴장 시 인터랙션 키 입력 불가능하게
    canInteract = false
    Outline.enabled = false
end

-- 상호작용 실행 함수
function OnInteract()
    Debug.Log("상호작용 실행!")

    -- 여기에 상호작용 로직 작성
    -- 예시:
    -- 1. 대화창 열기
    -- 2. 아이템 획득
    -- 3. 퀘스트 진행
    -- 4. 애니메이션 재생

    UI.ToastMessage("NPC와 상호작용했습니다!")

    -- 한 번만 실행하려면 아래 주석 해제
    -- canInteract = false
    -- Outline.enabled = false
end
