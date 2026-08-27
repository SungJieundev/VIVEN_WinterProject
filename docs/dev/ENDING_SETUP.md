# 엔딩 퀘스트 설정 가이드

> **최종 업데이트**: 2026-01-08
>
> 엔딩 퀘스트 스크립트 로직 및 Unity 에디터 설정 가이드

---

## 1. 개요

### 1.1 퀘스트 조건
- **시작 조건**: 콩 5개 수집 완료 시 자동 시작
- **완료 조건**: 메인광장 우투리 동상에서 E키 상호작용

### 1.2 스크립트 구성

| 스크립트 | 위치 | 역할 |
|---------|------|------|
| `EndingQuest.lua` | `Quests/EndingQuest.lua` | 엔딩 퀘스트 로직 |
| `UturiStatue.lua` | `Quests/UturiStatue.lua` | 우투리 동상 E키 상호작용 |
| `GameManager.lua` | `Managers/GameManager.lua` | 콩 5개 수집 시 콜백 호출 (수정됨) |

---

## 2. 작동 흐름

```
┌─────────────────────────────────────────────────────────────┐
│  1. 게임 진행 중 콩 수집                                      │
│     GameManager.AddBean() 호출                               │
└─────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  2. 콩 5개 도달                                               │
│     GameManager.CheckGameClear()                             │
│     → isGameCleared = true                                   │
│     → OnGameCleared() 호출                                   │
└─────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  3. 엔딩 퀘스트 자동 시작                                      │
│     EndingQuest.OnAllBeansCollected() (콜백)                 │
│     → 0.5초 대기                                             │
│     → AutoStartQuest()                                       │
│     → Toast: "새로운 퀘스트가 있습니다!"                       │
│     → 퀘스트 UI: "메인광장 우투리 동상으로 가세요"              │
└─────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  4. 플레이어가 우투리 동상 접근                                │
│     UturiStatue.onPlayerEnter()                              │
│     → 엔딩 퀘스트 활성 상태 확인                              │
│     → Outline 활성화                                         │
│     → Toast: "[E] 우투리 동상과 상호작용"                      │
└─────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  5. E키 상호작용                                              │
│     UturiStatue.OnInteract()                                 │
│     → EndingQuest.OnStatueInteracted() 호출                  │
└─────────────────────────────────────────────────────────────┘
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  6. 퀘스트 완료                                               │
│     EndingQuest.CompleteQuest(true)                          │
│     → 퀘스트 UI: "완료!"                                      │
│     → PlayClearEffect() (클리어 연출 placeholder)            │
│     → Room Prop 저장 (완료 상태)                              │
│     → Toast: "축하합니다! 의왕시 설화 탐험을 완료했습니다!"     │
└─────────────────────────────────────────────────────────────┘
```

---

## 3. Unity 에디터 설정

### 3.1 QuestManager에 EndingQuest.lua 추가

1. **QuestManager** GameObject 선택
2. **Add Component** → `VivenLuaBehaviour`
3. **Lua Script** 필드에 `Assets/01. Scripts/Quests/EndingQuest.lua` 연결

> **참고**: EndingQuest는 Inspector injection 필드가 없습니다. GameManager를 `GameObject.Find()`로 자동 검색합니다.

### 3.2 우투리 동상에 UturiStatue.lua 추가

1. **우투리 동상** GameObject 선택 (이미 씬에 존재)
2. **필수 컴포넌트 확인**:

| 컴포넌트 | 설정 | 설명 |
|---------|------|------|
| `Collider` | - | 플레이어 접근 감지용 |
| `OutlineModule` | 초기 비활성 | 하이라이트 효과 (선택) |
| `VivenLuaBehaviour` | Script: **UturiStatue.lua** | 상호작용 스크립트 |

3. **VivenLuaBehaviour** 추가
4. **Lua Script** 필드에 `Assets/01. Scripts/Quests/UturiStatue.lua` 연결

> **참고**: UturiStatue.lua도 Inspector injection 필드가 없습니다. EndingQuest를 `GameObject.Find("QuestManager")`로 자동 검색합니다.

### 3.3 컴포넌트 체크리스트

**QuestManager GameObject:**
- [ ] VivenLuaBehaviour + EndingQuest.lua

**우투리 동상 GameObject:**
- [ ] Collider (플레이어 감지용)
- [ ] OutlineModule (선택사항)
- [ ] VivenLuaBehaviour + UturiStatue.lua

---

## 4. 테스트 방법

### 4.1 빠른 테스트 (콩 5개 강제 수집)

Unity Console에서 다음 순서로 로그 확인:

1. **게임 시작 시:**
   ```
   [EndingQuest] 초기화 완료
   [EndingQuest] GameManager 콜백 등록 완료
   [UturiStatue] 초기화 완료
   [UturiStatue] EndingQuest 연동 완료
   ```

2. **콩 5개 수집 시:**
   ```
   [GameManager] 콩 5개 수집 완료! 엔딩 퀘스트 시작 트리거
   [EndingQuest] OnAllBeansCollected 호출됨!
   [EndingQuest] 엔딩 퀘스트 시작!
   ```
   - Toast: "새로운 퀘스트가 있습니다!"

3. **우투리 동상 접근 시:**
   ```
   [UturiStatue] 플레이어 입장: [UserID]
   ```
   - Outline 활성화
   - Toast: "[E] 우투리 동상과 상호작용"

4. **E키 상호작용 시:**
   ```
   [UturiStatue] 동상 상호작용!
   [EndingQuest] 우투리 동상 상호작용!
   [EndingQuest] 엔딩 퀘스트 완료!
   [EndingQuest] === 클리어 연출 시작 ===
   [EndingQuest] === 클리어 연출 완료 ===
   ```
   - Toast: "축하합니다! 의왕시 설화 탐험을 완료했습니다!"

### 4.2 테스트 시 주의사항

- **콩 개수 확인**: GameManager의 `targetBeanCount = 5`
- **퀘스트 중복 시작 방지**: 이미 시작/완료된 퀘스트는 재시작 불가
- **Room Prop 초기화**: 테스트 반복 시 `Ending_Quest_Completed_[UserID]` 값 삭제 필요

---

## 5. 클리어 연출 확장 방법

`EndingQuest.lua`의 `PlayClearEffect()` 함수에서 연출을 추가합니다:

```lua
function PlayClearEffect()
    Debug.Log("[EndingQuest] === 클리어 연출 시작 ===")

    -- TODO: 클리어 연출 구현 예정
    -- 예시:
    -- - 파티클 이펙트 재생
    -- - 사운드 재생
    -- - 화면 페이드 효과
    -- - 엔딩 컷신 재생
    -- - 크레딧 표시

    -- 기본 피드백 (VR 햅틱)
    XR.StartControllerVibration(false, 0.8, 0.5)
    XR.StartControllerVibration(true, 0.8, 0.5)

    -- 기본 축하 메시지
    UI.ToastMessage("축하합니다! 의왕시 설화 탐험을 완료했습니다!")

    Debug.Log("[EndingQuest] === 클리어 연출 완료 ===")
end
```

### 연출 추가 예시

**파티클 이펙트:**
```lua
-- Inspector injection 필드 추가 필요
local particleObj = GameObject.Find("ClearParticle")
if particleObj ~= nil then
    local ps = particleObj:GetComponent(typeof(ParticleSystem))
    if ps ~= nil then
        ps:Play()
    end
end
```

**페이드 효과:**
```lua
UI.FadeOut(1.0, function()
    -- 페이드 아웃 완료 후 처리
    UI.FadeIn(1.0, nil)
end, true)
```

**사운드 재생:**
```lua
local soundManagerObj = GameObject.Find("SoundManager")
if soundManagerObj ~= nil then
    local soundManager = soundManagerObj:GetLuaComponent("SoundManager")
    if soundManager ~= nil then
        soundManager.PlayQuestCompleteSFX()
    end
end
```

---

## 6. 트러블슈팅

### Q1. 콩 5개 수집해도 퀘스트가 시작되지 않음

**확인 사항:**
1. QuestManager에 EndingQuest.lua가 추가되었는지
2. Console에서 `[EndingQuest] GameManager 콜백 등록 완료` 로그 확인
3. GameManager가 씬에 존재하는지

### Q2. 우투리 동상에 접근해도 아무 반응 없음

**확인 사항:**
1. 우투리 동상에 Collider가 있는지
2. UturiStatue.lua가 연결되었는지
3. `[UturiStatue] EndingQuest 연동 완료` 로그 확인
4. 엔딩 퀘스트가 활성화되었는지 (`IsQuestActive()`)

### Q3. E키를 눌러도 상호작용 안됨

**확인 사항:**
1. 엔딩 퀘스트가 활성 상태인지 (콩 5개 수집 완료?)
2. 플레이어가 Collider 범위 내에 있는지
3. `canInteract = true` 상태인지 (onPlayerEnter 호출되었는지)

### Q4. 클리어 후 재시작 시 퀘스트가 시작 안됨

**원인:** Room Prop에 완료 상태가 저장됨

**해결:**
1. Room Prop 초기화 (개발자 도구로 `Ending_Quest_Completed_[UserID]` 삭제)
2. 또는 EndingQuest.lua에서 완료 체크 로직 임시 비활성화

---

## 7. 관련 파일

```
Assets/01. Scripts/
├── Quests/
│   ├── EndingQuest.lua    # 엔딩 퀘스트 로직 (신규)
│   └── UturiStatue.lua    # 우투리 동상 상호작용 (신규)
└── Managers/
    └── GameManager.lua    # 콩 5개 수집 트리거 (수정됨)
```

---

## 8. 변경 이력

| 날짜 | 내용 |
|------|------|
| 2026-01-08 | EndingQuest.lua 신규 작성 |
| 2026-01-08 | UturiStatue.lua 신규 작성 |
| 2026-01-08 | GameManager.lua 토스트 메시지 수정 |
