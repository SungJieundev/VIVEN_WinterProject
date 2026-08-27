--region DialogueData Module
-- 대화 데이터 관리 모듈
-- 기획자가 쉽게 수정/추가/삭제할 수 있도록 설계됨

-- 대화 데이터 테이블
local DialogueData = {
    -- NPC ID를 키로 사용

    --region 입구 - 박의왕 (튜토리얼 NPC)
    -- 의왕 메인광장을 오래 지켜온 이야기꾼
    -- 톤: 친근하지만 의미심장함
    ["npc_entrance_parkuiwang"] = {
        npcName = "박의왕",
        dialogues = {
            "오, 여행객인가 보구나. 여기 의왕 메인광장은 모든 여정이 시작되는 자리란다. 천천히 둘러봐.",
            "의왕에는 오래전부터 우투리라는 아이의 설화가 전해 내려오지.",
            "우투리는 태어날 때부터 비범한 힘을 지닌 아이였다고 해.",
            "아주 옛날 이야기다. 어느 마을에 늙은 부부가 늦둥이 하나를 얻었지. 그 아이가 바로 우투리란다.",
            "태어나자마자 겨드랑이에 날개가 달려 하늘을 날아다녔다 하더구나.",
            "부모는 영웅이 태어났다고도, 화를 부를 아이라고도 생. 결국 아이를 죽이기로 마음먹었단다.",
            "우투리는 말했지. '날 묻을 땐 콩 한 말과 함께 해 주세요.' 어머니는 아이를 콩과 함께 뒷산에 묻었지만... 콩 한 알이 모자랐단다.",
            "소문을 들은 임금이 병사들을 데리고 찾아왔고, 우투리는 콩을 갑옷 삼아 맞섰지.",
            "허나 겨드랑이, 딱 그 한 곳이 완성되지 않아 그곳에 화살을 맞고 쓰러졌단다.",
            "우투리가 죽자 뒷산에서 날개 달린 용마가 나타나 하늘로 울며 올라갔다 하지... 그래서 사람들은 말한다. 콩 한 알, 그게 영웅의 운명을 갈랐다고 말이야.",
            "너의 눈빛을 보니 우투리의 용기를 닮았구나. 이곳 의왕 광장에서 시작된 발걸음이 나중에 어떤 전설이 될지 정말 기대되는군.",
            "의왕의 유명한 관광지를 돌며 숨겨진 콩을 하나씩 찾아라. 모은 콩은 현대판 아기 우투리의 영웅 갑옷이 되어 네 몸을 지켜줄 게야. 자, 망설이지 말고 가보렴."
        },
        showChoice = false,          -- 선택지 없음 (튜토리얼)
        questId = nil,               -- 퀘스트 연결 없음
        isTutorial = true,           -- 튜토리얼 NPC 표시
        givesBeanOnComplete = true   -- 대화 완료 시 콩 지급
    },
    --endregion

    --region 청계사 - 혜안 스님
    ["npc_cheonggyesa_monk"] = {
        npcName = "혜안 스님",
        dialogues = {
            "먼 길 오느라 고생 많으셨습니다. 이곳은 청계산 자락에 자리 잡은 평온한 사찰, 청계사라오.",
            "통일신라 시대부터 이 자리를 지켜온, 우리 의왕의 소중한 보물 같은 곳이지요.",
            "혹시 3,000년 만에 한 번 핀다는 전설의 꽃, 우담바라 이야기를 아시나요?",
            "과거 이곳 불상의 얼굴에 그 꽃이 피어나 세상을 놀라게 했었지요. 그 신비로운 기운이 여전히 사찰 곳곳에 숨겨진 불상들에 머물러 있다오.",
            "자, 이제 마음을 가다듬고 주변을 천천히 살펴보세요. 사찰 곳곳에 모셔진 불상들을 찾아 가볍게 터치해 보는 겁니다.",
            "서두를 필요는 없어요. 진심을 담아 불상을 마주하는 것이 중요하니까요.",
            "당신의 손길이 불상에 닿아 정성이 전해지면, 불상이 환한 빛을 내뿜으며 답해줄 거예요.",
            "모든 불상을 찾아 빛을 밝히면, 그 갈무리된 빛 속에서 우리가 찾는 우투리의 콩이 그 모습을 드러낼 것입니다.",
            "사찰의 고요한 풍경을 즐기며 천천히 걸어보세요. 당신의 맑은 마음이 불상의 빛과 공명하기를 빌겠습니다."
        },
        showChoice = true,           -- 선택지 표시 여부
        questId = "quest_cheonggyesa",  -- 연결된 퀘스트 ID
        declineDialogue = "그렇군요... 마음이 바뀌시면 다시 말씀해주세요."  -- 거절 시 대사
    },
    --endregion

    --region 삼형제 바위 - 보라
    -- 삼형제 바위를 좋아하는 활발한 소녀
    -- 톤: 활발하고 귀여움, 친근함
    ["npc_threebrothers_bora"] = {
        npcName = "보라",
        dialogues = {
            "안녕! 여긴 내가 제일 좋아하는 삼형제 바위 앞이야.",
            "바위 세 개가 옹기종기 모여 있는 게 꼭 형제 같지 않아?",
            "근데 이 바위 형제들이 배가 고프면 가끔씩 웅성거리는 소리가 들리는 것 같단 말이지~",
            "그래서 내가 이 형제들이 좋아하는 의왕 특산물을 준비했어!",
            "자, 여기 파릇파릇한 월암 부추, 달콤한 청계산의 벌꿀, 그리고 향긋한 표고버섯이 있지?",
            "이걸 삼형제 바위 앞에 하나씩 딱 맞게 놓아주면 돼.",
            "삼형제가 배불리 먹으면 기분이 좋아져서 숨겨둔 보물을 보여줄지도 몰라!",
            "방법은 아주 쉬워! 바닥에 떨어진 음식을 터치해서 줍고, 바위 앞 빈자리에 다시 터치해서 놓으면 돼.",
            "만약 주인에게 딱 맞는 음식을 놓으면 바위에서 번쩍! 하고 빛이 날 거야. 그게 바로 '정답!'이라는 신호지!",
            "세 바위가 모두 빛나면, 삼형제가 고맙다며 우투리의 콩을 뿅! 하고 만들어줄 거야.",
            "삼형제가 뭘 좋아하는지 잘 생각해서 하나씩 놓아봐. 틀리면 다시 집어서 옮기면 되니까 걱정 마!",
            "자, 그럼 삼형제 바위를 행복하게 만들어줄래? 난 여기서 구경하고 있을게. 파이팅!"
        },
        showChoice = true,
        questId = "quest_brothers",
        declineDialogue = "에이~ 재밌을 텐데... 나중에 또 와요!"
    },
    --endregion

    --region 하우현 성당 - 안나 수녀님
    -- 100년 역사의 하우현 성당을 관리하는 온화한 수녀님
    -- 톤: 친근하고 온화함, 차분한 설명
    ["npc_hauhyeon_anna"] = {
        npcName = "안나 수녀님",
        dialogues = {
            "어서 오세요, 여행자님. 이곳은 100년이 넘는 역사를 간직한 하우현 성당이랍니다.",
            "사제관 건물을 보세요. 한국의 전통 기와와 서양식 벽돌이 참 아름답게 어우러져 있죠?",
            "이곳은 언제나 누구에게나 열린 평화로운 쉼터랍니다.",
            "그런데 요즘, 성당 주변에서 발견되는 우투리의 콩들이 검게 변해버렸어요.",
            "누군가의 슬픈 마음이나 어두운 기운이 묻은 것 같아 마음이 아프네요.",
            "이 콩들을 다시 원래의 깨끗한 모습으로 되돌려주실 수 있을까요?",
            "제 옆에 맑은 기운을 머금고 있는 성수가 담긴 유리병들이 놓여 있어요.",
            "성수에는 마음을 치유하고 정화하는 힘이 깃들어 있답니다.",
            "이 성수를 들고 성당 안으로 들어가시면 검게 변한 콩이 들어있는 바구니가 있어요.",
            "이제 검게 변한 콩이 있는 바구니 옆에 성수를 두세요.",
            "검은 얼룩들이 사라지고 반짝이는 본래의 빛을 되찾게 될 거예요."
        },
        showChoice = true,
        questId = "quest_hauhyeon",
        declineDialogue = "그렇군요... 마음이 바뀌시면 언제든 다시 찾아와 주세요. 이곳은 항상 열려 있답니다."
    },
    --endregion

    --region 모락산 - 모선생 (퀘스트 시작, 산 입구)
    -- 모락산 신령 또는 등산 마니아 구름할아버지
    -- 톤: 지혜롭고 신비로움
    ["npc_moraksan_guide"] = {
        npcName = "모선생",
        dialogues = {
            "거기 자네, 걸음걸이가 꽤 씩씩하구먼! 잠시 멈추게.",
            "이곳은 모락산이라네. 아주 먼 옛날, 전쟁을 피해 숨어든 백성들이 밥을 지으며 피워 올린 연기가 모락모락 피어올랐던 곳이지.",
            "그 간절한 마음들이 모여 이 산에는 신비한 기운이 서려 있다네.",
            "자, 이걸 받게. 전설 속 우투리의 콩일세.",
            "하지만 보시다시피 지금은 깊은 잠에 빠져 빛을 잃었지.",
            "이 녀석은 땅의 기운만으로는 깨어나지 않아. 하늘과 가장 가까운 곳, 정상의 바람을 맞아야만 눈을 뜬다네.",
            "자네가 이 콩을 품고 정상까지 올라가 주겠나?",
            "콩이 자네의 심장 박동과 거친 숨소리를 기억하게 된다면, 정상에 닿는 순간 놀라운 일이 벌어질 걸세.",
            "나는 바람을 타고 먼저 가 있을 테니, 정상인 국기봉 앞에서 다시 보세! 콩을 잃어버리지 않게 조심하고!"
        },
        showChoice = true,
        questId = "quest_moraksan",
        declineDialogue = "그렇군요. 산책만 하셔도 좋아요! 조심히 다녀오세요."
    },
    --endregion

    --region 모락산 - 모선생 (퀘스트 완료, 산 정상)
    -- 모락산 정상에서 기다리는 모선생
    -- 톤: 지혜롭고 따뜻함, 칭찬
    ["npc_moraksan_hermit"] = {
        npcName = "모선생",
        dialogues = {
            "허허, 정말로 해냈구먼! 숨이 턱 끝까지 차오르지?",
            "그 거친 숨소리가 바로 살아있다는 증거라네.",
            "보게나! 자네가 흘린 땀방울과 정상의 맑은 바람이 만나 콩을 깨웠네.",
            "이것이야말로 우투리가 가졌던 진정한 힘, 노력 끝에 얻는 결실이지.",
            "모락산의 정기를 머금은 그 콩은 이제 자네를 주인으로 인정했네.",
            "의왕의 산과 호수가 자네를 지켜줄 걸세.",
            "수고했네, 젊은이. 자네 덕분에 나도 오랜만에 아주 기분 좋은 바람을 쐬었어.",
            "이 콩을 잘 간직하게. 언젠가 더 큰 모험에서 자네를 도울 테니."
        },
        showChoice = false,  -- 선택지 없음 (바로 완료)
        questId = nil,       -- 새 퀘스트 시작 아님
        completesQuestId = "quest_moraksan",  -- 이 퀘스트를 완료시킴
        givesBeanOnComplete = true  -- 대화 완료 시 콩 지급
    },
    --endregion

    --region 철도 포토존 - 박 기관사
    -- 철도 포토존을 안내하는 역무원
    -- 톤: 활기차고 친근함
    ["npc_railway_engineer"] = {
        npcName = "박 기관사",
        dialogues = {
            "허허, 어서 오시게! 여기가 바로 우리나라 최초의 철도 특구 도시, 의왕이라네!",
            "대한민국의 대동맥을 잇는 철도 산업이 아주 활발하게 살아 숨 쉬는 곳이지.",
            "이런 역동적인 곳을 그냥 지나치면 섭섭하지 않겠나?",
            "자, 자! 쭈뼛거리지 말고 서 보시게. 이 멋있는 철도 위에서 잊지 못할 추억 한 번 남겨보게나."
        },
        showChoice = false,  -- 선택지 없음 (정보성 대화)
        questId = nil
    },
    --endregion

    --region 백운호수 - 관광객 커플 (찬미)
    -- 백운호수에서 데이트 중인 커플 여자
    -- 톤: 감탄, 행복함
    ["npc_lake_chanmi"] = {
        npcName = "찬미",
        dialogues = {
            "와... 여기가 의왕시 백운호수래.",
            "도심 바로 옆인데도 공기 완전 다르다. 산책하기 딱이네.",
            "사진 안 찍을 수가 없네. 계절마다 분위기 다르다던데 진짜 예쁘다.",
            "의왕에 이런 데 있는 줄 몰랐어. 조용해서 데이트 코스로도 완전 최고야."
        },
        showChoice = false,  -- 선택지 없음 (정보성 대화)
        questId = nil
    },
    --endregion

    --region 백운호수 - 관광객 커플 (길운)
    -- 백운호수에서 데이트 중인 커플 남자
    -- 톤: 여유로움
    ["npc_lake_gilwoon"] = {
        npcName = "길운",
        dialogues = {
            "와... 여기가 의왕시 백운호수래.",
            "도심 바로 옆인데도 공기 완전 다르다. 산책하기 딱이네."
        },
        showChoice = false,  -- 선택지 없음 (정보성 대화)
        questId = nil
    },
    --endregion

    --region 메인광장 - 관광객 민수 (가족여행 온 아빠)
    ["npc_plaza_minsu"] = {
        npcName = "민수",
        dialogues = {
            "광장 넓어서 애들 뛰어놀기 좋네. 주변도 깔끔하고.",
            "의왕이 수도권이라 접근성도 좋고, 가족 여행으로도 괜찮은 것 같아."
        },
        showChoice = false,
        questId = nil
    },
    --endregion

    --region 메인광장 - 관광객 유리 (여자 직장인)
    ["npc_plaza_yuri"] = {
        npcName = "유리",
        dialogues = {
            "생각보다 조용해서 마음 편하다. 혼자 여행 오기 딱 좋은 도시네.",
            "의왕은 유명 관광지보다 일상적인 풍경이 인상 깊은 곳인 것 같아."
        },
        showChoice = false,
        questId = nil
    },
    --endregion

    --region 메인광장 - 관광객 연서 (여고생)
    ["npc_plaza_yeonseo"] = {
        npcName = "연서",
        dialogues = {
            "의왕 처음 와봤는데 생각보다 아기자기하다."
        },
        showChoice = false,
        questId = nil
    },
    --endregion

    --region 메인광장 - 관광객 서연 (사진작가)
    ["npc_plaza_seoyeon"] = {
        npcName = "서연",
        dialogues = {
            "네, 의왕은 막 화려하진 않은데 자연이 예뻐서 사진도 예쁘게 나와요."
        },
        showChoice = false,
        questId = nil
    },
    --endregion

    --region 메인광장 - 관광객 유준 (남자아이)
    ["npc_plaza_yujun"] = {
        npcName = "유준",
        dialogues = {
            "아니요! 여기서 친구들 기다리고 있어요!",
            "저번 주에는 레일바이크 타러 갔었는데.. 진짜 재밌어요! 추천추천!"
        },
        showChoice = false,
        questId = nil
    }
    --endregion
}
--endregion

--region Public API
-- 대화 데이터 가져오기
---@param npcId string NPC 고유 ID
---@return table|nil 대화 데이터 (없으면 nil)
function GetDialogueData(npcId)
    Debug.Log("[DialogueData] GetDialogueData 호출됨, npcId: " .. tostring(npcId))

    local data = DialogueData[npcId]

    if data == nil then
        Debug.Log("[DialogueData] NPC ID를 찾을 수 없습니다: " .. tostring(npcId))
        return nil
    end

    Debug.Log("[DialogueData] 데이터 찾음: " .. tostring(data.npcName))

    -- 데이터 복사본 반환 (원본 보호)
    local copy = {
        npcName = data.npcName,
        dialogues = {},
        showChoice = data.showChoice,
        questId = data.questId,
        completesQuestId = data.completesQuestId,  -- 이 NPC가 완료시키는 퀘스트 ID
        declineDialogue = data.declineDialogue,  -- 거절 시 대사
        isTutorial = data.isTutorial or false,   -- 튜토리얼 NPC 여부
        givesBeanOnComplete = data.givesBeanOnComplete or false  -- 대화 완료 시 콩 지급 여부
    }

    -- 대화 내용 복사
    for i, dialogue in ipairs(data.dialogues) do
        copy.dialogues[i] = dialogue
    end

    Debug.Log("[DialogueData] 복사 완료, dialogues 수: " .. tostring(#copy.dialogues))

    return copy
end

-- NPC 존재 여부 확인
---@param npcId string NPC 고유 ID
---@return boolean NPC 데이터 존재 여부
function HasDialogueData(npcId)
    return DialogueData[npcId] ~= nil
end

-- 모든 NPC ID 목록 가져오기 (디버그용)
---@return table<int, string> NPC ID 목록
function GetAllNpcIds()
    local ids = {}
    for npcId, _ in pairs(DialogueData) do
        table.insert(ids, npcId)
    end
    return ids
end
--endregion

--region Module Export
return {
    GetDialogueData = GetDialogueData,
    HasDialogueData = HasDialogueData,
    GetAllNpcIds = GetAllNpcIds
}
--endregion
