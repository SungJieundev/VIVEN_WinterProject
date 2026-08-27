# 프로젝트 진행 현황

소규모 게임 루프 프로토타입 개발 현황 및 향후 계획을 정리합니다.

---

## 📊 현재 진행 현황

### 전체 진행률: **85%** (코딩 완료, 씬 구성 대기)

| 단계 | 작업 | 상태 | 진행률 |
|------|------|------|--------|
| 1 | DialogueData.lua | ✅ 완료 | 100% |
| 2 | DialogueSystem.lua | ✅ 완료 | 100% |
| 3 | NPCInteraction.lua | ✅ 완료 | 100% |
| 4 | CheonggeyesaQuest.lua | ✅ 완료 | 100% |
| 5 | StatueInteractable.lua | ✅ 완료 | 100% |
| 6 | GameManager.lua 수정 | ✅ 완료 | 100% |
| 7 | 개발 문서 작성 | ✅ 완료 | 100% |
| 8 | Unity TestScene 구성 | ⏳ 대기 | 0% |
| 9 | 통합 테스트 | ⏳ 대기 | 0% |
| 10 | 버그 수정 | ⏳ 대기 | 0% |

---

## ✅ 완료된 작업

### Lua 스크립트 (6개)
```
Assets/01. Scripts/
├── Data/
│   └── DialogueData.lua          ✅ 대화 데이터 관리
├── Systems/
│   └── DialogueSystem.lua        ✅ 대화 시스템 (타이핑, 선택지)
├── NPCs/
│   └── NPCInteraction.lua        ✅ NPC 상호작용
├── Quests/
│   ├── CheonggeyesaQuest.lua     ✅ 청계사 퀘스트
│   └── StatueInteractable.lua    ✅ 불상 인터랙션
└── Managers/
    └── GameManager.lua           ✅ 게임 매니저 (수정)
```

### 개발 문서 (3개)
```
docs/dev/
├── SCENE_SETUP.md       ✅ 씬 구성 가이드
├── TESTING_GUIDE.md     ✅ 테스트 가이드
├── TROUBLESHOOTING.md   ✅ 트러블슈팅 가이드
└── PROGRESS.md          ✅ 진행 현황 (현재 문서)
```

---

## ⏳ 남은 작업 체크리스트

### Phase 1: Unity 씬 구성 (예상 1.5시간)
- [ ] TestScene.unity 새 씬 생성
- [ ] GameManager GameObject 생성
  - [ ] VivenLuaBehaviour + GameManager.lua
  - [ ] VivenCustomSyncView
- [ ] DialogueSystem GameObject 생성
  - [ ] VivenLuaBehaviour + DialogueSystem.lua
  - [ ] DialogueCanvas (Screen Space Overlay)
  - [ ] DialoguePanel + Button 컴포넌트
  - [ ] NpcNameText, DialogueText, ContinueHint (TMP)
  - [ ] ChoicePanel (초기 비활성)
  - [ ] AcceptButton, DeclineButton
  - [ ] Inspector 7개 필드 연결
  - [ ] DialoguePanel Button OnClick 연결
- [ ] QuestManager_Cheonggyesa GameObject 생성
  - [ ] VivenLuaBehaviour + CheonggeyesaQuest.lua
  - [ ] QuestCanvas
  - [ ] QuestPanel (초기 비활성)
  - [ ] TitleText, HintText, StatusText (TMP)
  - [ ] Inspector 4개 필드 연결
- [ ] NPC_Monk GameObject 생성
  - [ ] Capsule (Position: 0, 1, 5)
  - [ ] VivenLuaBehaviour + NPCInteraction.lua
  - [ ] OutlineModule
  - [ ] Capsule Collider (Is Trigger, Radius: 2)
  - [ ] VObject
  - [ ] Inspector 3개 필드 설정
- [ ] 불상 3개 생성
  - [ ] Statue_1 (Position: -3, 0.5, 2, IsTarget: false)
  - [ ] Statue_2 (Position: 0, 0.5, 2, IsTarget: **true**)
  - [ ] Statue_3 (Position: 3, 0.5, 2, IsTarget: false)
  - [ ] 각각 VivenLuaBehaviour + StatueInteractable.lua
  - [ ] 각각 OutlineModule
  - [ ] 각각 Box Collider (Is Trigger)
- [ ] 환경 설정
  - [ ] Ground (Plane)
  - [ ] Camera 위치 조정
  - [ ] Lighting 확인

### Phase 2: 통합 테스트 (예상 1시간)
- [ ] 정상 플로우 테스트
  - [ ] 게임 시작 메시지 확인
  - [ ] NPC 접근 → Outline 활성화
  - [ ] E 키 → 대화 시작
  - [ ] 타이핑 효과 확인
  - [ ] 스페이스바/클릭 → 대화 진행
  - [ ] 타이핑 스킵 확인
  - [ ] 선택지 표시
  - [ ] 수락 → 퀘스트 시작
  - [ ] 오답 불상 → "텅 비었습니다..."
  - [ ] 정답 불상 → 황금색 + 퀘스트 완료
  - [ ] 콩 획득 메시지 (1/7)
- [ ] 예외 케이스 테스트
  - [ ] 대화 중 이동 불가
  - [ ] 버튼 더블 클릭 방지
  - [ ] 퀘스트 없이 불상 조사 시 경고

### Phase 3: 버그 수정 (예상 30분)
- [ ] 발견된 버그 수정
- [ ] 콘솔 에러/경고 해결
- [ ] 최종 확인

---

## ⏭️ V2 추가 예정 기능

프로토타입 완료 후 추가할 기능들입니다.

### 1. QuestManager 시스템
| 기능 | 설명 | 우선순위 |
|------|------|----------|
| 퀘스트 중복 방지 | 다른 NPC의 퀘스트 진행 중일 때 차단 | 높음 |
| 퀘스트 포기 | 진행 중인 퀘스트 포기 기능 | 중간 |
| 퀘스트 재도전 | 완료한 퀘스트 다시 도전 (보상 미지급) | 중간 |
| 퀘스트 진행 상태 저장 | Room Prop으로 상태 동기화 | 낮음 |

**예상 파일:**
```
Assets/01. Scripts/Managers/QuestManager.lua
```

### 2. DialogueSystem 확장
| 기능 | 설명 | 우선순위 |
|------|------|----------|
| 이벤트 시스템 | onDialogueStart, onDialogueLineStart, onDialogueEnd | 높음 |
| NPC 애니메이션 트리거 | 대사별 애니메이션 재생 | 중간 |
| 효과음 재생 연동 | 대화 시작/진행/완료 사운드 | 중간 |
| 대화 분기 | 선택에 따라 다른 대화 흐름 | 낮음 |

**이벤트 시스템 예시:**
```lua
-- DialogueSystem.lua에 추가
local Event = ImportLuaScript(EventCallback)

function StartDialogue(dialogueData)
    Event.invoke("onDialogueStart", dialogueData.npcId)
    -- ...
end

function TypeText(text, lineIndex)
    Event.invoke("onDialogueLineStart", lineIndex)
    -- ...
end

function EndDialogue()
    Event.invoke("onDialogueEnd")
    -- ...
end
```

### 3. UI/UX 개선 (DOTween Pro)
| 기능 | 설명 | DOTween 메서드 |
|------|------|---------------|
| 대화 박스 등장 | 하단에서 슬라이드 업 | DOTween.DOAnchorPosY |
| 대화 박스 퇴장 | 페이드 아웃 | DOTween.DOFade |
| 버튼 호버 효과 | Scale 변화 | DOTween.DOScale |
| 선택지 순차 등장 | 시퀀스 애니메이션 | DOTween.Sequence |
| 퀘스트 완료 효과 | 펄스 애니메이션 | DOTween.DOPunchScale |

**DOTween 사용 예시:**
```lua
-- Lua에서 DOTween 사용
local VivenTweenUtil = CS.TwentyOz.VivenSDK.Scripts.Utils.VivenTweenUtil

-- 페이드 인
VivenTweenUtil.DoFade(canvasGroup, 1, 0.3)

-- 스케일 애니메이션
VivenTweenUtil.DoScale(transform, Vector3(1.1, 1.1, 1), 0.2)
```

---

## ⏭️ V3 추가 예정 기능

V2 완료 후 추가할 기능들입니다.

### 1. 실제 에셋 교체
| 항목 | 현재 | V3 |
|------|------|-----|
| NPC 모델 | Capsule | 캐릭터 모델 (스님) |
| 불상 모델 | Cube | 불상 3D 모델 |
| 환경 | Plane | 청계사 맵 |

### 2. 오디오 (FMOD)
| 사운드 | 설명 |
|--------|------|
| NPC 대화 비프음 | 타이핑 효과 사운드 |
| 퀘스트 시작 | 퀘스트 수락 시 효과음 |
| 퀘스트 성공 | 정답 불상 발견 시 팡파레 |
| 오답 사운드 | "텅 비었습니다" 효과음 |
| 배경음악 | 청계사 분위기 BGM |

### 3. VFX 효과
| 효과 | 설명 |
|------|------|
| 황금빛 발광 | Particle System으로 빛 효과 |
| 콩 획득 이펙트 | 획득 시 파티클 |
| Outline 강화 | 더 눈에 띄는 하이라이트 |

### 4. 멀티플레이어 동기화
| 기능 | 설명 |
|------|------|
| 퀘스트 상태 공유 | Room Prop으로 동기화 |
| 협력 퀘스트 | 여러 플레이어가 함께 진행 |
| 결과 공유 | 다른 플레이어에게 완료 알림 |

---

## 📅 예상 일정

### 프로토타입 완료 (현재)
```
[██████████████████░░] 85%

완료: 코딩, 문서 작성
남음: 씬 구성, 테스트, 버그 수정
예상 소요: 3시간
```

### V2 개발
```
[░░░░░░░░░░░░░░░░░░░░] 0%

예상 소요: 5~8시간
- QuestManager: 2시간
- DialogueSystem 이벤트: 2시간
- DOTween 애니메이션: 3시간
```

### V3 개발
```
[░░░░░░░░░░░░░░░░░░░░] 0%

예상 소요: 16~24시간
- 에셋 교체: 4시간
- FMOD 사운드: 4시간
- VFX: 4시간
- 멀티플레이어: 8시간
```

---

## 📝 메모

### 프로토타입 핵심 원칙
1. **최소 기능**: 게임 루프가 돌아가는 것이 목표
2. **확장 가능**: V2/V3 기능 추가가 쉽도록 설계
3. **빠른 테스트**: 임시 모델(Capsule, Cube)로 빠르게 검증

### 코드 컨벤션
- Injection 변수: 타입 어노테이션 없음
- GetComponent 변수: 타입 어노테이션 있음 (자동완성용)
- 모든 Debug.Log에 `[스크립트명]` 접두사

### 참고 문서
- [씬 구성 가이드](./SCENE_SETUP.md)
- [테스트 가이드](./TESTING_GUIDE.md)
- [트러블슈팅 가이드](./TROUBLESHOOTING.md)

---

*마지막 업데이트: 프로토타입 코딩 완료 시점*
