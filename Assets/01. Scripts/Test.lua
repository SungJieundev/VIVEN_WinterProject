-- npc 또는 상호작용 가능한 물체에 다가가면 outline 활성화
-- 인터랙션 키 입력 대기 


function start()
    Outline = self:GetComponent(typeof(OutlineModule))
    -- Outline을 끄고 켤 수 있습니다.
    Outline.enabled = false
    
end

function onPlayerEnter(id)
    Debug.Log("입장")
    -- 입장 시 인터랙션 키 입력 가능하게 
    Outline.enabled = true
end

function onPlayerExit(id)
    Debug.Log("퇴장")
    -- 퇴장 시 인터랙션 키 입력 불가능하게
    Outline.enabled = false
end

-- [ memo ]
---- Outline의 색상 변경
--Outline:SetOutlineColor(Color(Random.Range(0,1), Random.Range(0, 1), Random.Range(0, 1), 1))
---- Outline의 너비 변경
--Outline:SetOutlineWidth(Random.Range(0, 10))
