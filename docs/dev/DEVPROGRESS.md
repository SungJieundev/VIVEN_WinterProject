# 개발 진행 현황 (Development Progress)

> **최종 업데이트**: 2026-01-08
>
> 이 문서는 개발팀을 위한 상세 진행 현황입니다.
> 프로젝트 전체 현황은 [docs/PROGRESS.md](../PROGRESS.md)를 참고하세요.

---

## ⚠️ 중요 주의사항 (VIVEN SDK)

> **VivenCustomSyncView 사용 시 반드시 VObject 컴포넌트 필요!**
>
> `VivenCustomSyncView`를 사용하려면 **반드시** 같은 GameObject에 `VObject` 컴포넌트가 있어야 합니다.
> VObject 없이 SyncView만 추가하면 네트워크 동기화가 작동하지 않습니다.
>
> ```
> 필수 컴포넌트 조합:
> ┌─────────────────────────────┐
> │  GameObject                 │
> │  ├─ VObject           ✅ 필수  │
> │  ├─ VivenCustomSyncView ✅    │
> │  └─ VivenLuaBehaviour       │
> └─────────────────────────────┘
> ```

---

## 1. 개발 진행률

```
전체 개발 진행률: ███████████░░░░░░░░░ 55%

Phase 1 - 프로토타입 (청계사): ████████████████████ 100% ✅ 완료!
Phase 2 - 코어 시스템:         ████████████████████ 100% ✅
Phase 3 - 구역별 개발:         ███████████░░░░░░░░░ 57%  (입구+모락산+청계사+삼형제+하우현 4/7)
Phase 4 - 폴리싱:              █░░░░░░░░░░░░░░░░░░░ 5%   (UI 레이아웃 진행중)
Phase 5 - 테스트/출시:         ░░░░░░░░░░░░░░░░░░░░ 0%
```

---

## 2. Phase별 상세 문서

| Phase | 문서 | 상태 |
|-------|------|------|
| Phase 1 | [progress-day2.md](./progress-day2.md) | 청계사 프로토타입 상세 |
| Phase 2 | (본 문서) | 코어 시스템 |
| Phase 3 | (본 문서) | 구역별 개발 |
| 하우현 성당 | [HAUHYEON_SETUP.md](./HAUHYEON_SETUP.md) | Unity 에디터 설정 가이드 |

---

## 3. Phase 1: 프로토타입 (청계사) - 100% ✅

> **상세 문서**: [progress-day2.md](./progress-day2.md)

### 3.1 완료된 스크립트

| 항목 | 파일 | 상태 |
|------|------|------|
| DialogueData | `Data/DialogueData.lua` | `완료` |
| DialogueSystem | `Systems/DialogueSystem.lua` | `완료` |
| NPCInteraction | `NPCs/NPCInteraction.lua` | `완료` |
| CheonggeyesaQuest | `Quests/CheonggeyesaQuest.lua` | `완료` |
| MoraksanQuest | `Quests/MoraksanQuest.lua` | `완료` |
| ThreeBrothersQuest | `Quests/ThreeBrothersQuest.lua` | `완료` |
| HauhyeonQuest | `Quests/HauhyeonQuest.lua` | `완료` |
| TutorialQuest | `Quests/TutorialQuest.lua` | `완료` |
| StatueInteractable | `Quests/StatueInteractable.lua` | `완료` |
| GameManager | `Managers/GameManager.lua` | `완료` |

### 3.2 Unity 씬 구성 ✅ 완료

- [x] **TestScene.unity 생성**
- [x] **GameManager GameObject**
  - [x] VObject ⚠️ **(SyncView 사용 시 필수!)**
  - [x] VivenLuaBehaviour + GameManager.lua
  - [x] VivenCustomSyncView
- [x] **DialogueSystem GameObject**
  - [x] VivenLuaBehaviour + DialogueSystem.lua
  - [x] DialogueCanvas (Screen Space Overlay)
  - [x] DialoguePanel + Button 컴포넌트
  - [x] NpcNameText (TMP)
  - [x] DialogueText (TMP)
  - [x] ContinueHint (TMP)
  - [x] ChoicePanel (초기 비활성)
  - [x] AcceptButton, DeclineButton
  - [x] Inspector 7개 필드 연결
  - [x] DialoguePanel Button OnClick → OnPanelClicked 연결
- [x] **QuestManager_Cheonggyesa GameObject**
  - [x] VivenLuaBehaviour + CheonggeyesaQuest.lua
  - [x] QuestCanvas
  - [x] QuestPanel (초기 비활성)
  - [x] TitleText (TMP)
  - [x] HintText (TMP)
  - [x] StatusText (TMP)
  - [x] Inspector 4개 필드 연결
- [x] **NPC_Monk (혜안 스님) GameObject**
  - [x] Capsule (Position: 0, 1, 5)
  - [x] VivenLuaBehaviour + NPCInteraction.lua
  - [x] OutlineModule
  - [x] Capsule Collider (Is Trigger, Radius: 2)
  - [x] VObject
  - [x] Inspector 설정:
    - [x] NpcId = "npc_cheonggyesa_monk"
    - [x] DialogueSystemObject = DialogueSystem GameObject
    - [x] QuestObject = QuestManager_Cheonggyesa GameObject
- [x] **불상 3개**
  - [x] Statue_1 (Position: -3, 0.5, 2, IsTarget: false)
  - [x] Statue_2 (Position: 0, 0.5, 2, IsTarget: **true**)
  - [x] Statue_3 (Position: 3, 0.5, 2, IsTarget: false)
  - [x] 각각 VivenLuaBehaviour + StatueInteractable.lua
  - [x] 각각 OutlineModule
  - [x] 각각 Box Collider (Is Trigger)
- [x] **환경**
  - [x] Ground (Plane)
  - [x] Camera 위치 조정
  - [x] Lighting 확인

### 3.3 통합 테스트 ✅ 완료

- [x] 게임 시작 메시지 확인
- [x] NPC 접근 → Outline 활성화
- [x] E 키 → 대화 시작
- [x] 타이핑 효과 확인
- [x] 스페이스바/클릭 → 대화 진행
- [x] 타이핑 스킵 확인
- [x] 선택지 표시
- [x] 수락 → 퀘스트 시작
- [x] 퀘스트 패널 (우측 상단) 정상 표시
- [x] 오답 불상 → "텅 비었습니다..."
- [x] 정답 불상 → 황금색 + 퀘스트 완료
- [x] 콩 획득 메시지 (1/5)
- [x] 대화 중 이동 불가

---

## 4. Phase 2: 코어 시스템 - 100% ✅

### 4.1 매니저 시스템 현황

| 시스템 | 파일 | 상태 | 설명 |
|--------|------|------|------|
| GameManager | `Managers/GameManager.lua` | `완료` | 콩 수집, 게임 클리어, 네트워크 동기화 |
| QuestManager | `Managers/QuestManager.lua` | `완료` | 퀘스트 전역 관리, 네트워크 동기화 |
| ZoneManager | `Managers/ZoneManager.lua` | `완료` | 구역 전환, BGM, 네트워크 동기화 |
| ZoneTrigger | `Zones/ZoneTrigger.lua` | `완료` | 구역 진입/이탈 감지 |
| SoundManager | `Managers/SoundManager.lua` | `완료` | BGM 크로스페이드, SFX (FMOD 연동 TODO) |
| UIManager | `Managers/UIManager.lua` | `완료` | Progress Bar (Fill 방식), 구역 알림 |

> **참고**: SoundManager/UIManager는 기본 기능 완료. Phase 4에서 슬롯 방식 UI, DOTween 애니메이션 등 폴리싱 예정.

### 4.2 QuestManager.lua (완료)

퀘스트 중복 방지 및 전역 관리 시스템

- [x] 퀘스트 상태 enum (locked, available, active, completed)
- [x] 전체 퀘스트 목록 관리 (7개 구역)
- [x] 현재 활성 퀘스트 추적
- [x] 동시 퀘스트 진행 방지
- [x] 퀘스트 시작 API
- [x] 퀘스트 완료 API
- [x] 퀘스트 포기 기능
- [x] 퀘스트 재도전 (보상 미지급)
- [x] 퀘스트 진행도 동기화 (Room Prop)
- [x] RPC 이벤트 브로드캐스트
- [x] 콜백 등록 API (외부 스크립트 알림)
- [x] CheonggeyesaQuest 연동 (Optional 패턴)

**구현된 API:**
```lua
-- 퀘스트 관리
StartQuest(questId)           -- 퀘스트 시작
CompleteQuest(questId, success) -- 퀘스트 완료
AbandonQuest(questId)         -- 퀘스트 포기
RetryQuest(questId)           -- 퀘스트 재도전
CanStartQuest(questId)        -- 시작 가능 여부

-- 상태 조회
GetActiveQuestId()            -- 현재 활성 퀘스트
GetQuestStatus(questId)       -- 퀘스트 상태
ShouldGiveBean(questId)       -- 보상 지급 여부
GetCompletedQuestCount()      -- 완료된 퀘스트 수
GetQuestIdByZone(zone)        -- 구역별 퀘스트 ID

-- 콜백 등록
RegisterOnQuestStarted(callback)   -- 시작 이벤트
RegisterOnQuestCompleted(callback) -- 완료 이벤트
RegisterOnQuestAbandoned(callback) -- 포기 이벤트
```

### 4.3 ZoneManager.lua (완료)

구역 진입/이탈 처리 및 BGM 전환 시스템

- [x] 현재 구역 추적 (currentZone, previousZone)
- [x] 구역 정보 관리 (displayName, bgm, description)
- [x] 구역별 BGM 매핑 테이블 (FMOD 이벤트 경로)
- [x] BGM 크로스페이드 (SoundManager 연동 - Optional)
- [x] 구역 진입 시 UI 표시 (UIManager 연동 - Optional)
- [x] 네트워크 동기화 (Room Prop, RPC)
- [x] 콜백 등록 API (외부 스크립트 알림)

**구현된 API:**
```lua
-- 구역 관리
EnterZone(zoneName, playerId)     -- 구역 진입
ExitZone(zoneName)                -- 구역 이탈

-- 상태 조회
GetCurrentZone()                  -- 현재 구역
GetPreviousZone()                 -- 이전 구역
GetZoneInfo(zoneName)             -- 구역 정보
GetZoneDisplayName(zoneName)      -- 표시 이름
GetZoneBGM(zoneName)              -- BGM 경로
IsValidZone(zoneName)             -- 유효 구역 확인
GetZone()                         -- Zone 상수 테이블

-- 콜백 등록
RegisterOnZoneEnter(callback)     -- 진입 이벤트
RegisterOnZoneExit(callback)      -- 이탈 이벤트
```

**지원 구역:**
| 상수 | 표시 이름 | BGM 키 |
|------|----------|--------|
| ENTRANCE | 입구 광장 | Main |
| MORAKSAN | 모락산 | Calm |
| THREE_BROTHERS | 삼형제 바위 | Calm |
| CHEONGGYESA | 청계사 | Calm |
| HAUHYEON | 하우현 성당 | Main |
| BAEGUN_LAKE | 백운 호수 | Main |
| RAILWAY_MUSEUM | 철도 박물관 | Main |

> **참고**: BGM 키는 SoundManager의 `Audio_BGM_XXX` 자식 오브젝트 이름에서 접두사 제외한 부분

### 4.4 ZoneTrigger.lua (완료)

구역 진입/이탈 감지 트리거 컴포넌트

- [x] Collider 기반 트리거 감지
- [x] 플레이어 식별 (Tag, Name, CharacterController)
- [x] ZoneManager 자동 연동
- [x] 테스트용 ForceEnter/ForceExit API

**Injection:**
```lua
ZoneName = "Cheonggyesa"  -- Zone 상수 값
```

### 4.5 SoundManager.lua (완료) ✅

**자식 오브젝트 기반 오디오 시스템** (VivenAudioEventInstance 사용)

> **설계 변경**: FMOD 이벤트 경로 → AudioClip 기반 자식 오브젝트 방식
> - `Audio_BGM_XXX`: BGM 오디오 (예: Audio_BGM_Main, Audio_BGM_Calm)
> - `Audio_SFX_XXX`: SFX 오디오 (예: Audio_SFX_Bean)
> - 키(문자열)로 접근: `PlayBGM("Main")`, `PlaySFX("Bean")`

**SoundManager 구조:**
```
SoundManager (GameObject)
├── BGM_A (VivenAudioEventInstance) - 크로스페이드용
├── BGM_B (VivenAudioEventInstance) - 크로스페이드용
├── Audio_BGM_Main (VivenAudioEventInstance + AudioClip)
├── Audio_BGM_Calm (VivenAudioEventInstance + AudioClip)
└── Audio_SFX_Bean (VivenAudioEventInstance + AudioClip)
```

**구현 현황:**
- [x] 싱글톤 패턴
- [x] 자식 오브젝트 자동 캐싱 (awake에서 BGM/SFX 검색)
- [x] PlayBGM(key) - 키 기반 BGM 재생
- [x] CrossFadeBGM(key, duration) - 크로스페이드 (BGM_A ↔ BGM_B)
- [x] StopBGM()
- [x] PlaySFX(key) - 키 기반 SFX 재생 (PlayOneShot)
- [x] PlayBeanCollectSFX() - 콩 획득 (`PlaySFX("Bean")`)
- [x] SetVolume(volume) / GetVolume()
- [x] SetMute(mute) / ToggleMute()
- [x] GetAvailableBGMs() / GetAvailableSFXs() - 사용 가능한 오디오 목록

**TestSceneSetupEditor 자동 설정:**
- 메뉴: `1st > Test Scene Setup > 2-5. SoundManager 설정`
- 자동 생성: BGM_A, BGM_B, Audio_BGM_Main, Audio_BGM_Calm, Audio_SFX_Bean
- Injection 자동 연결 (BgmInstanceA, BgmInstanceB)
- AudioClip만 수동 연결 필요

**향후 개선 고려사항:**

| 항목 | 현재 방식 | 대안 | 검토 필요 |
|------|----------|------|----------|
| 크로스페이드 | 두 인스턴스(A/B) 교대 재생 | FMOD 내장 크로스페이드, DOTween 볼륨 페이드, Coroutine 볼륨 보간 | 메모리 효율 vs 구현 복잡도 |
| 볼륨 조절 | Lua 변수(currentVolume) 관리 | VivenAudioEventInstance 컴포넌트 직접 제어 | FMOD 믹서 그룹 연동 여부 |

> **참고**: 현재 구현은 프로토타입 테스트용. 실제 서비스 시 FMOD 믹서 그룹 및 버스(Bus) 구조와의 통합 검토 필요.

### 4.6 UIManager.lua (완료) ✅

HUD 관리 (Screen Space UI) - **콩 슬롯 방식**

- [x] 싱글톤 패턴
- [x] HUD Canvas 참조 (Screen Space Overlay)
- [x] **콩 슬롯 시스템** (5칸 슬롯 방식) ✅
  - [x] UpdateBeanCount(count, animate)
  - [x] 슬롯 스케일 애니메이션 (Ease Out Back)
  - [x] 슬롯 흔들림 애니메이션 (띠링띠링 효과)
  - [x] 텍스트 업데이트 ("0/5" ~ "5/5")
  - [ ] ~~초기 상태: 비활성 (숨김)~~ (Phase 4)
  - [ ] ~~ActivateBeanProgress() - 튜토리얼 후 활성화~~ (Phase 4)
- [x] **구역 알림 시스템** (Toast 메시지 방식)
  - [x] UI.ToastMessage() 사용
  - [x] ZoneNotificationPanel 제거됨

**현재 구현된 API:**
```lua
-- 콩 슬롯 시스템
UpdateBeanCount(count, animate)   -- 슬롯 업데이트 + 애니메이션
SetTargetBeanCount(target)        -- 목표 개수 설정 (기본 5)
GetCurrentBeanCount()             -- 현재 개수 조회

-- 구역 알림: UI.ToastMessage() 사용 (ZoneManager에서 호출)
```

### 4.6.1 ✅ UI 레이아웃 작업 (완료)

> **문제**: 퀘스트 패널(우측 상단)과 콩 현황 패널 위치 겹침
> **해결**: 콩 패널을 **좌측 상단**으로 이동 ✅

**완료된 작업:**
- [x] 콩 패널 위치 변경 (우측 상단 → **좌측 상단**) ✅
- [x] **슬롯 형식 UI로 변경** (Progress Bar → 5칸 슬롯) ✅
  - [x] 빈 슬롯 5개 (회색/비활성) ✅
  - [x] 획득 시 슬롯 스케일 애니메이션 (Ease Out Back) ✅
  - [x] **"띠링띠링" 좌우 흔들림 효과** (Sin 파형 + 감쇠) ✅
- [x] 콩 획득 연출 ✅
  - [x] 슬롯 채워질 때 시각 효과 (스케일 + 흔들림) ✅
  - [x] SFX 연동 코드 완료 (AudioClip 연결 대기) ✅

**UI 레이아웃 완료:**
```
┌─────────────────────────────────────────────┐
│ [콩 슬롯 0/5]                [퀘스트 패널] │
│  ○ ○ ○ ○ ○                    청계사 퀘스트 │
│  좌상단                          우상단     │
└─────────────────────────────────────────────┘
```

**TODO (Phase 4 - 폴리싱):**
```lua
-- 추가 예정 API
ActivateBeanProgress()            -- Progress Bar 활성화 (튜토리얼 완료 후)
IsBeanProgressActive()            -- 활성화 여부 확인
```

### 4.7 콩 획득 시스템 (Bean Acquisition System)

콩 획득 시 발생하는 시스템 및 연출 절차입니다.

#### 콩 획득 위치 (5곳)

| # | 구역 | 획득 조건 | 비고 |
|---|------|----------|------|
| 1 | **입구** | 튜토리얼 대화 완료 | 첫 번째 콩 (Progress Bar 활성화와 동시) |
| 2 | **모락산** | 정상 NPC 대화 완료 | 등산 퀘스트 완료 |
| 3 | **삼형제 바위** | 퍼즐 완료 | 3개 아이템 올바른 배치 |
| 4 | **청계사** | 정답 불상 찾기 | 탐색 완료 |
| 5 | **하우현 성당** | 검은 콩 정화 | 성수로 정화 |

#### 콩 획득 시스템 흐름

```
┌─────────────────────────────────────────────────────────────┐
│                    콩 획득 트리거                            │
│  (퀘스트 완료, 튜토리얼 완료, 보물상자 열기 등)              │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  1. GameManager.AddBean(1) 호출                             │
│     - beanCount 증가                                        │
│     - 게임 클리어 조건 체크 (beanCount >= 5)                 │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  2. UIManager.UpdateBeanCount(count, animate)               │
│     - Progress Bar 슬롯 업데이트                            │
│     - 텍스트 업데이트 ("1/5" → "2/5" 등)                    │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  3. 연출 효과                                                │
│     - SFX: sfx_get_bean 재생                                │
│     - VFX: 슬롯 펄스 애니메이션 (DOTween)                    │
│     - Toast: "콩 획득! (N/5)"                               │
└─────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────┐
│  4. 네트워크 동기화 (멀티플레이어)                           │
│     - SyncView.SendRPC("OnBeanCountSynced", ...)            │
└─────────────────────────────────────────────────────────────┘
```

#### 튜토리얼 완료 시 특별 연출

입구에서 박의왕 NPC와의 튜토리얼 대화 완료 시:

```
1. 대화 종료
      │
      ▼
2. Progress Bar 활성화 (페이드 인)
   UIManager.ActivateBeanProgress()
      │
      ▼
3. 첫 번째 콩 획득
   GameManager.AddBean(1)
      │
      ▼
4. 슬롯 1번 채워지는 애니메이션
   - 빈 슬롯 (회색) → 황금색
   - 펄스 효과
   - "1/5" 텍스트
      │
      ▼
5. Toast 메시지
   "첫 번째 콩을 획득했습니다! (1/5)"
```

#### 구현 상태

| 항목 | 상태 | 파일 | 비고 |
|------|------|------|------|
| GameManager.AddBean() | `완료` | GameManager.lua | 콩 증가, 클리어 체크 |
| GameManager.UpdateUI() | `완료` | GameManager.lua | UIManager 연동 |
| UIManager.UpdateBeanCount() | `완료` | UIManager.lua | **슬롯 방식** ✅ |
| SoundManager.PlayBeanCollectSFX() | `완료` | SoundManager.lua | `PlaySFX("Bean")` 호출 |
| 네트워크 동기화 | `완료` | GameManager.lua | SyncView RPC |
| 슬롯 방식 UI | `완료` | UIManager.lua | 5칸 슬롯 ✅ |
| 슬롯 획득 애니메이션 | `완료` | UIManager.lua | 스케일 + 흔들림 ✅ |
| UIManager.ActivateBeanProgress() | `Phase 4` | UIManager.lua | 튜토리얼 완료 후 활성화 |
| NPCInteraction 튜토리얼 확장 | `Phase 3` | NPCInteraction.lua | AutoStartDialogue 플래그 추가 |

---

## 5. Phase 3: 구역별 개발 - 57% (4/7)

### 5.1 구역 개발 현황

| # | 구역 | 기믹 | 콩 | 씬 구성 | 스크립트 | 테스트 | 비고 |
|---|------|------|-----|---------|----------|--------|------|
| 1 | **입구 (튜토리얼)** | 대화 | O | `완료` ✅ | `완료` ✅ | `완료` ✅ | |
| 2 | **모락산 (등산 퀘스트)** | NPC 대화 | O | `완료` ✅ | `완료` ✅ | `준비` ⏳ | 입구→정상 NPC 대화 |
| 3 | **삼형제 바위 (퍼즐)** | 아이템 배치 | O | `완료` ✅ | `완료` ✅ | `테스트 중` ⏳ | E키 그랩 시스템 완료 |
| 4 | **청계사 (탐색)** | 불상 찾기 | O | `완료` ✅ | `완료` ✅ | `완료` ✅ | |
| 5 | **하우현 성당 (정화)** | 성수 정화 | O | `완료` ✅ | `완료` ✅ | `준비` ⏳ | 테스트 메뉴 추가됨 |
| 6 | 백운 호수 (힐링) | 없음 | - | `대기` | - | - | |
| 7 | 철도 박물관 (포토존) | 없음 | - | `대기` | - | - | |

### 5.2 입구 (튜토리얼) ⭐ - 완료 ✅

**목적**: 게임 시작점, 조작법 및 세계관 소개

#### 스크립트 구현 현황 ✅

- [x] **NPCInteraction.lua 확장** (AutoStartDialogue 플래그 추가) ✅
- [x] DialogueData.lua에 박의왕 튜토리얼 대화 추가 ✅
- [x] 튜토리얼 대화 시퀀스 (8문장) ✅
  - [x] 우투리 설화 소개
  - [x] 게임 목표 안내 (콩 5개 수집)
- [x] **대화 완료 시 콩 획득 로직** ✅
  - [x] OnTutorialComplete() 콜백 구현
  - [x] GameManager.AddBean(1) 호출
  - [x] Room Prop에 튜토리얼 완료 저장

#### TODO: Unity 씬 구성

- [ ] 메인 광장 환경 구성
- [ ] **NPC "박의왕" GameObject 배치** (아래 가이드 참조)
- [ ] 전체 맵 조망 포인트

#### 박의왕 NPC 특수 동작

박의왕은 **튜토리얼 NPC**로, `AutoStartDialogue = true` 플래그로 일반 NPC와 구분합니다.

> **설계 결정**: 별도 스크립트(TutorialNPCInteraction.lua) 대신 NPCInteraction.lua에 통합.
> - 이유: 코드 80%가 동일 (Outline, 플레이어 감지, DialogueSystem 연동)
> - 플래그 1개 + 조건문으로 해결 → 유지보수 용이

| 구분 | 일반 NPC | 박의왕 (튜토리얼) |
|------|----------|------------------|
| AutoStartDialogue | false | **true** |
| 대화 시작 | E 키 입력 필요 | **자동 시작** (접근 시) |
| 트리거 | onPlayerEnter + 입력 | **onPlayerEnter 즉시** |
| 완료 효과 | 퀘스트 시작 | **Progress Bar + 콩 획득** |

#### Unity 씬 배치 가이드: 박의왕 NPC ✅ (구현 완료)

**NPC_ParkUiwang GameObject 생성:**

```
NPC_ParkUiwang (GameObject)
├── VObject              ⚠️ 필수! (SyncView 사용 시)
├── VivenLuaBehaviour    + NPCInteraction.lua
├── OutlineModule        (하이라이트용)
├── Capsule Collider     (Is Trigger ✓, Radius: 2~3)
└── [선택] Capsule Mesh  (임시 비주얼)
```

**Inspector 설정 (VivenLuaBehaviour):**

| 필드 | 값 | 설명 |
|------|-----|------|
| NpcId | `npc_entrance_parkuiwang` | DialogueData와 일치 필수! |
| DialogueSystemObject | DialogueSystem GameObject | 씬의 DialogueSystem 연결 |
| QuestObject | `None` (null) | 튜토리얼은 퀘스트 없음 |
| **AutoStartDialogue** | `true` ✅ | **튜토리얼 핵심 설정!** |
| **GameManagerObject** | GameManager GameObject | 콩 획득용 |
| UIManagerObject | UIManager GameObject | (선택) Phase 4용 |

**위치 권장:**
- 입구 광장 중앙, 플레이어 스폰 포인트 근처
- Position: (0, 0, 3) ~ (0, 0, 5) 정도

**테스트 체크리스트:** ✅ 완료
- [x] 플레이어 접근 시 자동 대화 시작 ✅
- [x] 8문장 대화 정상 진행 ✅
- [x] 대화 완료 후 콩 획득 Toast 표시 ✅
- [x] 콩 슬롯 1개 채워짐 확인 ✅
- [x] 재접근 시 대화 시작하지 않음 (tutorialCompleted) ✅

### 5.3 모락산 (등산 퀘스트) - 스크립트 완료 ✅ (테스트 준비)

**목적**: 간단한 탐험 퀘스트 (입구 NPC → 정상 NPC)

> **설계 변경 (2026-01-07)**: 점프맵에서 등산 퀘스트로 변경
> - 입구에서 산악 안내원에게 퀘스트 수락
> - 정상까지 이동 (도보/등산)
> - 정상에서 산지기 어르신과 대화 → 퀘스트 완료 + 콩 획득

#### 퀘스트 흐름

```
[입구] 산악 안내원 (npc_moraksan_guide)
    │
    │  1. 플레이어 접근 → E키 대화
    │  2. 모락산 소개 + 정상 NPC 안내
    │  3. 수락 → MoraksanQuest.StartQuest()
    │
    ▼
[등산] 정상까지 이동
    │
    ▼
[정상] 산지기 어르신 (npc_moraksan_hermit)
    │
    │  1. 플레이어 접근 → E키 대화
    │  2. 우투리 설화 이야기
    │  3. 대화 완료 → MoraksanQuest.OnSummitReached()
    │  4. 콩 획득 + 퀘스트 완료
    │
    ▼
[완료]
```

#### 스크립트 구현 현황 ✅

- [x] **DialogueData.lua** 모락산 NPC 대화 추가 ✅
  - [x] npc_moraksan_guide (산악 안내원) - 입구
  - [x] npc_moraksan_hermit (산지기 어르신) - 정상
- [x] **MoraksanQuest.lua** 신규 작성 ✅
  - [x] StartQuest() - 입구 NPC에서 호출
  - [x] OnSummitReached() - 정상 NPC 대화 완료 시 호출
  - [x] QuestManager 연동 (선택적)
  - [x] 콩 보상 지급
- [x] **NPCInteraction.lua** 확장 ✅
  - [x] `completesQuestId` 필드 추가 (퀘스트 완료 NPC 지원)
  - [x] `OnQuestCompletingDialogueEnd()` 콜백 추가
  - [x] questScriptMap에 MoraksanQuest 매핑 추가
- [x] **TestSceneSetupEditor.cs** 모락산 설정 추가 ✅
  - [x] SetupMoraksanGuideNPC() - 입구 NPC
  - [x] SetupMoraksanHermitNPC() - 정상 NPC
  - [x] SetupMoraksanComplete() - 전체 세팅
  - [x] AddMoraksanQuestScript() - QuestManager에 추가

#### Unity 씬 배치 가이드

**Moraksan_Zone 구조:**

```
Moraksan_Zone/
├── NPC_MoraksanGuide (산악 안내원)
│   ├── VObject
│   ├── OutlineModule
│   └── InteractZone/
│       ├── SphereCollider (Trigger, R=2)
│       └── VivenLuaBehaviour + NPCInteraction.lua
│           - NpcId: npc_moraksan_guide
│           - AutoStartDialogue: false
│           - DialogueSystemObject: DialogueSystem
│           - QuestObject: QuestManager
│
└── NPC_MoraksanHermit (산지기 어르신)
    ├── VObject
    ├── OutlineModule
    └── InteractZone/
        ├── SphereCollider (Trigger, R=2)
        └── VivenLuaBehaviour + NPCInteraction.lua
            - NpcId: npc_moraksan_hermit
            - AutoStartDialogue: false
            - DialogueSystemObject: DialogueSystem
            - QuestObject: QuestManager
```

#### TODO: Unity 씬 구성

- [ ] 산 지형 환경 구성 (맵 팀과 협업)
- [ ] NPC 모델 배치 (캐릭터 팀과 협업)
- [ ] 등산로 경로 설정
- [ ] 실제 테스트

### 5.4 삼형제 바위 (퍼즐) - 🔄 구현 중 (90%)

**목적**: 짝 맞추기 퍼즐

> **⚠️ 시스템 변경 (2026-01-08)**: E키 기반 → VIVEN SDK Grabbable 기반으로 재구현
> - VIVEN SDK (VivenGrabbableModule, VObject, VivenRigidbodyControlModule, VivenGrabbableRigidView) 사용
> - CollectibleItem.lua의 ItemType 정상 작동 확인
> - 기존 E키 시스템 스크립트 삭제 완료

#### ✅ 완료된 작업

**삭제된 스크립트:**
- [x] `Items/ItemSocket.lua` - 삭제 완료
- [x] `Zones/PuzzleSocket.lua` - 삭제 완료
- [x] `Items/InteractableItem.lua` - 삭제 완료

**새로 구현된 스크립트:**

| 스크립트 | 파일 | 상태 | 설명 |
|----------|------|------|------|
| ThreeBrotherSocket.lua | `Quests/ThreeBrotherSocket.lua` | `완료` ✅ | 삼형제 전용 소켓 (콜백 시스템 포함) |
| CollectibleItem.lua | `Items/CollectibleItem.lua` | `수정` ✅ | 미끄러짐 방지 + 소켓 연동 개선 |
| ThreeBrothersQuest.lua | `Quests/ThreeBrothersQuest.lua` | `수정` ✅ | 콜백 시스템 연동 |

**구현 완료 항목:**
- [x] 1단계: 소켓 기본 감지 + 스냅 배치 ✅
  - Trigger Collider로 소켓 영역 정의
  - onTriggerStay에서 Grabbable 아이템 감지
  - 잡힌 상태로 진입했을 때만 스냅 허용 (미끄러져 들어온 건 무시)
  - 소켓 위치로 아이템 스냅
- [x] 2단계: 정답/오답 체크 + ToastMessage ✅
  - CollectibleItem.ItemType vs Socket.RequiredItemType 검증
  - 정답: "올바른 제물입니다!" 토스트
  - 오답: "이 제단에 맞는 제물이 아닙니다... 다시 배치해보세요." 토스트
- [x] 3단계: 퀘스트 연동 (콜백 시스템) ✅
  - ThreeBrotherSocket → ThreeBrothersQuest 콜백 연결
  - 진행 상황 추적 (X/3)
  - 퀘스트 완료 시 콩 보상 지급
  - Socket Injection nil 문제 해결 (GameObject.Find 폴백)
- [x] 바닥 미끄러짐 방지 ✅
  - 놓은 후 0.1초 뒤 물리 정지 (isKinematic = true)
  - 경사면에서 아이템 분실 방지
- [x] 아이템 생성 Y 위치 수정 ✅
  - TestSceneSetupEditor: 1.0 → 1.5로 조정 (바닥에 박히는 문제 해결)

#### ⚠️ 테스트 결과 (2026-01-08)

**정상 작동:**
- [x] 아이템 잡기 정상 작동 ✅
- [x] 소켓에 놓으면 스냅 ✅
- [x] NPC 보라와 대화 → 퀘스트 시작 ✅
- [x] ThreeBrotherSocket 초기화 정상 (ID: A/B/C, 정답: chives/honey/mushroom) ✅
- [x] CollectibleItem 초기화 정상 (타입: chives/honey/mushroom) ✅

**✅ 해결된 이슈 - Socket Injection nil 문제:**

**문제:** Injection이 연결되지 않아 `SocketA=nil, SocketB=nil, SocketC=nil` 발생

**해결:** ThreeBrothersQuest.lua에 폴백 로직 추가
```lua
-- 소켓 Injection 폴백: nil이면 GameObject.Find로 직접 찾기
if SocketA == nil then
    SocketA = GameObject.Find("Socket_A")
end
```

**결과:** 정상 작동 확인 ✅
```
[ThreeBrothersQuest] SocketA를 GameObject.Find로 찾음
[ThreeBrothersQuest] 소켓 A/B/C 콜백 연결 성공
[ThreeBrothersQuest] 현재 진행: 3/3
[ThreeBrothersQuest] 퀘스트 완료!
[GameManager] 콩 획득: 1 -> 2
```

**⚠️ TODO: 에디터 스크립트 확인 필요**
- `TestSceneSetupEditor.cs`의 **"1. 전체 설정 실행"** (`SetupAll()`) 함수에 삼형제 바위/모락산 퀘스트 셋업이 포함되어 있는지 확인 필요
- 포함되어 있지 않다면 `SetupBrothersZone()` 호출을 `SetupAll()`에 추가해야 함
- 이렇게 해야 "1. 전체 설정 실행" 한 번으로 모든 퀘스트 Injection이 연결됨

#### ❌ 롤백된 기능 (SDK 이슈)

- **퀘스트 시작 전 아이템 상호작용 차단**: VivenGrabbableModule.enabled = false → true 전환 시 잡기가 복구되지 않는 SDK 이슈 발견
  - 시도한 방법: Grabbable 비활성화/활성화
  - 결과: 퀘스트 수락 후에도 아이템 잡기 불가
  - 결정: 기능 롤백, 추후 다른 방식으로 재시도 필요

- **정답 아이템 재잡기 불가 (4단계)**: Collider.isTrigger = false 방식 시도했으나 작동 안됨
  - 시도한 방법: LockGrab() 함수에서 Collider.isTrigger = false 설정
  - 예상: "trigger를 끄면 잡기가 막힌다"는 정보로 시도
  - 결과: 정답 아이템 배치 후에도 여전히 잡힘
  - 결정: 기능 롤백, 4단계/5단계 보류

#### ⏸️ 보류된 작업 (4단계/5단계)

- [ ] 4단계: 정답 시 재잡기 불가 (보류)
  - 정답 아이템은 소켓에 고정
  - Collider.isTrigger = false 방식 실패
- [ ] 5단계: 오답 시 재잡기 + 안내 (보류)
  - 오답 아이템은 다시 잡아서 재배치 가능
- [ ] (선택) 퀘스트 시작 전 상호작용 차단
  - 다른 방식으로 재시도 필요 (Collider 비활성화 또는 레이어 변경)

#### 🚀 TODO: 다음 작업

- [x] **하우현 성당 퀘스트 단계별 개발 계획 수립** ✅
- [x] **하우현 성당 1단계: HolyWater.lua 재작성** ✅ (CollectibleItem.lua 패턴)
- [x] **하우현 성당 2단계: BeanBasket.lua 재작성** ✅ (ThreeBrotherSocket.lua 패턴)
- [x] **하우현 성당 3단계: HauhyeonQuest.lua 재작성** ✅ (ThreeBrothersQuest.lua 패턴)
  - SetCallbacks() 콜백 시스템
  - ConnectSocketCallbacks() 패턴
  - OnSocketItemPlaced/OnSocketItemRemoved 콜백
- [ ] **하우현 성당 Unity 에디터 설정** ⏳ (대기)
- [ ] **하우현 성당 플레이 테스트** ⏳ (대기)

> **상세 설정 가이드**: [HAUHYEON_SETUP.md](./HAUHYEON_SETUP.md)

**구현 흐름:**
```
1. 플레이어가 Grabbable 아이템 잡기 (VIVEN SDK 기본 기능) ✅
2. 소켓 Trigger 영역으로 이동 (잡힌 상태로 진입) ✅
3. 아이템 놓기 → 소켓 위치로 스냅 ✅
4. CollectibleItem.ItemType vs Socket.RequiredItemType 검증 ✅
5. ToastMessage 출력 (정답/오답) ✅
6. 퀘스트 진행 상황 업데이트 (X/3) ✅
7. 정답 → 재잡기 불가 (TODO)
8. 3개 완료 → 퀘스트 완료 + 콩 획득 ✅ (콜백 연동 완료)
```

**소켓-아이템 매칭:**
| 소켓 | RequiredItemType | 정답 아이템 |
|------|------------------|-------------|
| Socket_A | chives | Item_Chives (월암 부추) |
| Socket_B | honey | Item_Honey (청계산 벌꿀) |
| Socket_C | mushroom | Item_Mushroom (표고버섯) |

**Unity 에디터 메뉴:**
- `1st > Test Scene Setup > 5-5. 삼형제 바위 전체 세팅`

---

#### 📜 (참고) 이전 E키 기반 시스템 - 폐기됨

#### E키 그랩 시스템 구조 ⭐

```
플레이어 접근 (2m 이내)
    │
    ▼
[E] 키를 눌러 (아이템명) 잡기  ← Toast 메시지
    │
    ▼
아이템이 플레이어 오른손에 부착
    │
    ▼
소켓 근처 이동
    │
    ▼
[E] 키를 눌러 내려놓기  ← Toast 메시지
    │
    ▼
태그 검증 (정답/오답)
    │
    ├─ 정답 → 소켓에 스냅 + 퀘스트 진행
    └─ 오답 → 아이템 해제 + "맞지 않습니다" 메시지
```

#### 🎮 삼형제 바위 퀘스트 - 플레이어 경험 사이클 (ToastMessage 플로우)

```
┌──────────────────────────────────────────────────────────────────────┐
│  1. NPC "보라"에게 접근                                               │
│     └─ Outline 하이라이트                                             │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│  2. [E] 키로 대화 시작 → 퀘스트 수락                                   │
│     └─ Toast: "퀘스트 시작: 삼형제 제물 바치기"                        │
│     └─ 퀘스트 UI 표시: "삼형제 제물 바치기" (0/3 완료)                 │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│  3. 아이템 근처 접근 (2m 이내)                                         │
│     └─ Outline 하이라이트                                             │
│     └─ Toast: "[E] 키를 눌러 월암 부추 잡기"                          │
│                (또는 "청계산 벌꿀", "표고버섯")                         │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│  4. [E] 키 → 아이템 잡기                                               │
│     └─ Toast: "월암 부추 획득!"                                        │
│     └─ 아이템이 플레이어 오른손에 부착                                 │
│     └─ Rigidbody: Kinematic (물리 비활성화)                           │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│  5. 소켓(제단) 근처로 이동 (트리거 진입)                               │
│     └─ Toast: "[E] 키를 눌러 내려놓기"                                 │
└──────────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌──────────────────────────────────────────────────────────────────────┐
│  6. [E] 키 → 소켓에 배치 시도                                          │
│     └─ 태그 검증: ItemTag vs AcceptedTag                              │
├──────────────────────────────────────────────────────────────────────┤
│  🔹 정답 (태그 일치)                                                   │
│     └─ Toast: "올바른 제물입니다!"                                     │
│     └─ 아이템이 소켓 위치에 스냅                                       │
│     └─ 퀘스트 UI 업데이트: "1/3 완료" → "2/3 완료" → "3/3 완료"       │
├──────────────────────────────────────────────────────────────────────┤
│  🔸 오답 (태그 불일치)                                                 │
│     └─ Toast: "이 자리에는 맞지 않습니다..."                           │
│     └─ 아이템 해제 (바닥에 떨어짐)                                     │
│     └─ Rigidbody: Gravity 활성화                                      │
└──────────────────────────────────────────────────────────────────────┘
                              │
            ┌─────────────────┴─────────────────┐
            │ 3개 모두 정답 시                   │
            ▼                                   ▼
┌──────────────────────────────────────────────────────────────────────┐
│  7. 퀘스트 완료                                                        │
│     └─ Toast: "삼형제가 매우 기뻐합니다!"                              │
│     └─ 퀘스트 UI: "완료!"                                              │
│     └─ 콩 보상 지급 (첫 클리어 시만)                                   │
│        └─ GameManager.AddBean(1)                                      │
│        └─ 콩 슬롯 애니메이션 + SFX                                     │
│     └─ 재도전 시: Toast: "퀘스트 완료! (이미 보상을 받았습니다)"       │
└──────────────────────────────────────────────────────────────────────┘
```

**아이템-소켓 매칭 테이블:**

| 소켓 | SocketId | AcceptedTag | 정답 아이템 |
|------|----------|-------------|-------------|
| 첫째 바위 | A | chives | 월암 부추 (ItemTag: chives) |
| 둘째 바위 | B | honey | 청계산 벌꿀 (ItemTag: honey) |
| 셋째 바위 | C | mushroom | 표고버섯 (ItemTag: mushroom) |

#### 구현된 스크립트

| 스크립트 | 파일 | 상태 | 설명 |
|----------|------|------|------|
| InteractableItem.lua | `Items/InteractableItem.lua` | `완료` ✅ | E키 기반 그랩 아이템 (재사용 가능) |
| ItemSocket.lua | `Items/ItemSocket.lua` | `완료` ✅ | 태그 기반 소켓 + 콜백 시스템 |
| ThreeBrothersQuest.lua | `Quests/ThreeBrothersQuest.lua` | `완료` ✅ | 퍼즐 상태 관리, 소켓 연동 |

#### InteractableItem.lua 주요 기능

- **거리 기반 플레이어 감지** (코루틴, 0.2초 간격)
  - Trigger Collider 대신 `Vector3.Distance` 사용
  - `Player.Mine.CharacterHead` 위치 기준
- **E키 인터랙션** (`Keyboard.current[Key.E].wasPressedThisFrame`)
- **VObject displayName 활용** (토스트 메시지에 아이템 이름 표시)
- **Outline 모듈 연동** (접근 시 하이라이트)
- **물리 처리** (잡을 때 Kinematic, 놓을 때 Gravity)
- **소켓 트리거 감지** (onTriggerEnter/Exit)
- **콜백 시스템** (onItemGrabbed, onItemPlaced, onItemRemoved)

#### ItemSocket.lua 주요 기능

- **태그 기반 검증** (`AcceptedTag` vs `ItemTag`)
- **스냅 위치 제공** (소켓 위 0.2m)
- **콜백 시스템** (onItemPlaced, onItemRemoved)
- **Outline 모듈 연동** (빈 소켓 표시)

#### 삼형제 바위 설정 (Injection)

| Socket | SocketId | AcceptedTag | 아이템 |
|--------|----------|-------------|--------|
| Socket_A | A | chives | 월암 부추 |
| Socket_B | B | honey | 청계산 벌꿀 |
| Socket_C | C | mushroom | 표고버섯 |

#### 진행 상황

- [x] 바위 환경 구성 (3개 소켓 + 3개 아이템) ✅
- [x] **E키 그랩 시스템 개발** ✅
  - [x] InteractableItem.lua (E키 기반 그랩 아이템)
  - [x] ItemSocket.lua (태그 기반 소켓 + 콜백)
- [x] ThreeBrothersQuest.lua 업데이트 (소켓 콜백 연동) ✅
- [x] NPC "보라" 배치 ✅
- [x] TestSceneSetupEditor 업데이트 ✅
  - [x] CreateInteractableItem: 이전 Grabbable 컴포넌트 자동 제거
  - [x] CreateItemSocket: ItemSocket.lua 연결
  - [x] RemoveComponentByTypeName 헬퍼 추가
- [ ] **플레이 모드 테스트** ⏳ (진행 중)

#### 테스트 체크리스트

- [ ] 아이템 근처 접근 시 Toast 메시지 표시
- [ ] E키로 아이템 잡기
- [ ] 아이템이 오른손에 부착
- [ ] 소켓 근처 이동 시 Toast 메시지 표시
- [ ] E키로 소켓에 배치
- [ ] 정답 아이템 → 소켓에 스냅
- [ ] 오답 아이템 → 해제 + 피드백
- [ ] 3개 모두 정답 → 퀘스트 완료 + 콩 획득

### 5.5 하우현 성당 (정화) - ✅ 스크립트 완료

**목적**: 오염된 콩 정화

> **상세 설정 가이드**: [HAUHYEON_SETUP.md](./HAUHYEON_SETUP.md)
>
> **VIVEN SDK 기반 구현**: 삼형제 바위와 **동일한 패턴**으로 전체 재작성 완료
> - VivenGrabbableModule, VObject, VivenRigidbodyControlModule, VivenGrabbableRigidView
> - Trigger 기반 소켓 감지 (잡힌 상태 진입 → 놓인 상태 감지)
> - SetCallbacks() 콜백 시스템 (ThreeBrothersQuest 패턴)

#### ✅ 스크립트 현황 (2026-01-08 재작성 완료)

**스크립트 상태:**

| 스크립트 | 파일 | 상태 | 기반 패턴 |
|----------|------|------|----------|
| HolyWater.lua | `Items/HolyWater.lua` | `완료` ✅ | CollectibleItem.lua |
| BeanBasket.lua | `Items/BeanBasket.lua` | `완료` ✅ | ThreeBrotherSocket.lua |
| HauhyeonQuest.lua | `Quests/HauhyeonQuest.lua` | `완료` ✅ | ThreeBrothersQuest.lua |

#### 📋 단계별 개발 계획 (삼형제 바위 참고)

> **구현 방침**: 삼형제 바위 로직 참고, **개별 하드코딩**으로 구현
> **오류 대응**: 오류 시 정상 작동 시점으로 롤백

| 단계 | 설명 | 참고 스크립트 | 상태 |
|-----|------|--------------|------|
| 1단계 | 성수 Grabbable + IsGrabbed 상태 | CollectibleItem.lua | `완료` ✅ |
| 2단계 | 바구니 Trigger 감지 + SetCallbacks | ThreeBrotherSocket.lua | `완료` ✅ |
| 3단계 | 퀘스트 연동 (콜백 시스템) | ThreeBrothersQuest.lua | `완료` ✅ |
| 4단계 | Unity 에디터 설정 + 테스트 | - | `대기` |

**1~3단계: 스크립트 전체 재작성** ✅ 완료 (2026-01-08)

삼형제 바위와 **동일한 패턴**으로 전체 재작성:
- [x] HolyWater.lua → CollectibleItem.lua 패턴
- [x] BeanBasket.lua → ThreeBrotherSocket.lua 패턴
- [x] HauhyeonQuest.lua → ThreeBrothersQuest.lua 패턴
- [x] SetCallbacks() 콜백 시스템 적용
- [x] ConnectSocketCallbacks() 패턴 적용
- [x] OnSocketItemPlaced/OnSocketItemRemoved 콜백

> **상세 설정 방법**: [HAUHYEON_SETUP.md](./HAUHYEON_SETUP.md) 참조

**4단계: Unity 에디터 설정** (대기)
- [ ] Unity 씬에 오브젝트 배치 (HolyWater, BeanBasket, HauhyeonQuest)
- [ ] Inspector 필드 연결
- [ ] 플레이 테스트

#### 삼형제 바위와의 차이점

| 항목 | 삼형제 바위 | 하우현 성당 |
|-----|------------|------------|
| 소켓 수 | 3개 (A, B, C) | 1개 (콩 바구니) |
| 아이템 수 | 3개 (부추, 꿀, 버섯) | 1개 (성수) |
| 검증 방식 | ItemType 매칭 (3쌍) | HolyWater 스크립트 확인 |
| 완료 조건 | 3개 모두 정답 배치 | 성수 1회 배치 |
| 시각 효과 | 스냅 배치 | **Material 변경** (검은 콩 → 황금 콩) |
| 스크립트 | CollectibleItem + ThreeBrotherSocket | HolyWater + BeanBasket |

#### Unity 테스트 설정 - 완료 ✅

**TestSceneSetupEditor 메뉴:**
- `1st > Test Scene Setup > 5-4. 하우현 성당 NPC 설정 (안나 수녀님)`
- `1st > Test Scene Setup > 5-5. 하우현 성당 전체 세팅` ⭐

**자동 생성되는 구조:**
```
Hauhyeon_Zone/
  ├─ NPC_Anna (안나 수녀님, 성당 밖)
  │   ├─ VivenLuaBehaviour + DialogueNPC.lua
  │   └─ NpcId = "npc_hauhyeon_anna"
  ├─ HolyWater (성수병, 수녀님 옆)
  │   ├─ VObject + VivenGrabbableModule + VivenRigidbodyControlModule
  │   ├─ VivenGrabbableRigidView (멀티플레이 동기화)
  │   ├─ VivenLuaBehaviour + HolyWater.lua
  │   ├─ OutlineModule
  │   └─ Tag = "HolyWater"
  └─ BeanBasket (콩 바구니, 성당 안)
      ├─ VivenLuaBehaviour + BeanBasket.lua
      │   ├─ BlackBeanMaterial (Inspector 주입) ⭐ NEW
      │   └─ GoldenBeanMaterial (Inspector 주입) ⭐ NEW
      ├─ Collider (Is Trigger)
      ├─ OutlineModule
      └─ Tag = "BeanBasket"
```

**테스트 방법:** (2026-01-08 업데이트)
1. Unity 메뉴 `5-5. 하우현 성당 전체 세팅` 실행
2. BeanBasket 오브젝트에 **Material 주입 확인**:
   - `BlackBeanMaterial`: 검은 콩 Material
   - `GoldenBeanMaterial`: 황금 콩 Material
3. Play 모드 진입
4. 성수병 **잡아서** 콩 바구니 위로 이동
5. 바구니 트리거 영역 안에서 성수 **놓기**
6. 0.5초 후 **Material 변경** 확인 (검은 콩 → 황금 콩)
7. Toast 메시지 "콩이 황금빛으로 정화되었습니다!" 확인

### 5.6 백운 호수 (힐링 존)

**목적**: 힐링/관람 (퀘스트 없음)

- [ ] 호수 환경 구성
- [ ] NPC "찬미 & 길운" 배치 (분위기 연출용)

> **참고**: 백운호수는 퀘스트가 없는 휴식 구역입니다. 콩 획득 불가.

### 5.7 철도 박물관 (힐링/포토존)

**목적**: 힐링/관람, 스크린샷 촬영 (퀘스트 없음)

- [ ] 철도 환경 구성
- [ ] 기차 전시물 배치
- [ ] **PhotoZone.lua** 신규 작성 (선택적)
  - [ ] 포토존 Trigger 영역
  - [ ] 진입 시 안내 메시지
  - [ ] 스크린샷 기능 연동 (ScreenRecording API)
- [ ] NPC "박 기관사" 배치 (안내 역할)
- [ ] 철도 역사 대화 콘텐츠

> **참고**: 철도 박물관은 퀘스트가 없는 힐링/포토존입니다. 콩 획득 불가.

---

## 6. Phase 4: 폴리싱 - 0%

### 6.1 TODO: UI/UX 개선

- [ ] 대화 박스 DOTween 애니메이션
  - [ ] 하단에서 슬라이드 업 (DOAnchorPosY)
  - [ ] 페이드 아웃 (DOFade)
- [ ] 버튼 호버 효과 (DOScale)
- [ ] 선택지 순차 등장 (DOTween.Sequence)
- [ ] 퀘스트 완료 펄스 효과 (DOPunchScale)

### 6.2 TODO: DialogueSystem 이벤트

- [ ] onDialogueStart 이벤트
- [ ] onDialogueLineStart 이벤트
- [ ] onDialogueEnd 이벤트
- [ ] NPC 애니메이션 트리거
- [ ] 대화 사운드 연동

### 6.3 TODO: 사운드 에셋

- [ ] bgm_main (국악 퓨전) - 입구, 이동로
- [ ] bgm_dungeon (신비) - 삼형제 바위, 청계사
- [ ] bgm_upbeat (경쾌) - 모락산 점프맵
- [ ] sfx_get_bean - 콩 획득
- [ ] sfx_magic - 퍼즐 성공/정화
- [ ] sfx_splash - 백운호수 물 상호작용
- [ ] sfx_wrong - 오답 효과음

### 6.4 TODO: VFX 에셋

- [ ] VFX_Sparkle - 아이템 반짝임
- [ ] VFX_Explosion_Light - 성공 연출
- [ ] VFX_Smoke_Black - 검은 콩 연기
- [ ] VFX_Water_Ripple - 물결 효과

### 6.5 TODO: 에셋 교체

- [ ] NPC Capsule → 캐릭터 모델
- [ ] 불상 Cube → 불상 3D 모델
- [ ] 프로토타입 환경 → 실제 맵

---

## 7. Phase 5: 테스트 및 출시 - 0%

### 7.1 TODO: 기능 테스트

- [ ] 전체 게임 플로우 테스트
- [ ] 각 구역 퀘스트 완료 테스트 (4개 퀘스트 구역)
- [ ] 콩 5개 수집 → 클리어 테스트 (튜토리얼 1 + 퀘스트 4)
- [ ] 멀티플레이어 동기화 테스트

### 7.2 TODO: 성능 테스트

- [ ] PC VR: 90 FPS 이상
- [ ] Quest: 72 FPS 이상
- [ ] 로딩 시간: 30초 이내

### 7.3 TODO: VR 호환성

- [ ] Meta Quest 2/3 테스트
- [ ] SteamVR 테스트
- [ ] PC Desktop 모드 테스트

### 7.4 TODO: 출시 준비

- [ ] VIVEN 플랫폼 빌드
- [ ] 에셋 번들 최적화
- [ ] 최종 QA

---

## 8. 스크립트 구조

### 8.1 현재 파일 구조 (Phase 2 완료)

```
Assets/01. Scripts/
├── Data/
│   └── DialogueData.lua          ✅ 대화 데이터 관리
├── Managers/
│   ├── GameManager.lua           ✅ 게임 상태, 콩 수집, 네트워크 동기화
│   ├── QuestManager.lua          ✅ 퀘스트 전역 관리, 네트워크 동기화
│   ├── ZoneManager.lua           ✅ 구역 전환/BGM 관리
│   ├── SoundManager.lua          ✅ BGM 크로스페이드, SFX
│   └── UIManager.lua             ✅ Progress Bar, 구역 알림
├── NPCs/
│   └── NPCInteraction.lua        ✅ NPC 상호작용 (튜토리얼 확장 예정)
├── Quests/
│   ├── CheonggeyesaQuest.lua     ✅ 청계사 퀘스트
│   ├── MoraksanQuest.lua         ✅ 모락산 등산 퀘스트
│   ├── ThreeBrothersQuest.lua    ✅ 삼형제 바위 퍼즐
│   ├── HauhyeonQuest.lua         ✅ 하우현 성당 정화
│   ├── TutorialQuest.lua         ✅ 입구 튜토리얼
│   └── StatueInteractable.lua    ✅ 불상 인터랙션
├── Systems/
│   └── DialogueSystem.lua        ✅ 대화 시스템
├── Zones/
│   └── ZoneTrigger.lua           ✅ 구역 진입 감지
├── InteractableObject.lua        ✅ 기본 상호작용 템플릿
└── Test.lua
```

### 8.2 계획된 파일 구조 (Phase 3~4)

```
Assets/01. Scripts/
├── Data/
│   └── DialogueData.lua          ✅
├── Managers/
│   ├── GameManager.lua           ✅
│   ├── QuestManager.lua          ✅
│   ├── ZoneManager.lua           ✅
│   ├── SoundManager.lua          ✅
│   └── UIManager.lua             ✅
├── NPCs/
│   └── NPCInteraction.lua        ✅ (Phase 3: 튜토리얼 확장)
├── Quests/
│   ├── CheonggeyesaQuest.lua     ✅
│   ├── StatueInteractable.lua    ✅
│   ├── MoraksanQuest.lua         ⏳ Phase 3
│   ├── ThreeBrothersQuest.lua    ✅ 완료 (E키 그랩)
│   └── HauhyeonQuest.lua         ✅ 완료
├── Systems/
│   ├── DialogueSystem.lua        ✅
│   ├── PuzzleSystem.lua          ⏳ Phase 3
│   └── PhotoSystem.lua           ⏳ Phase 3 (선택)
├── Items/
│   ├── InteractableItem.lua      ✅ 완료 (E키 기반 그랩 아이템) ⭐ NEW
│   ├── ItemSocket.lua            ✅ 완료 (태그 기반 소켓) ⭐ NEW
│   ├── CollectibleItem.lua       ✅ 완료 (Grabbable 아이템, 레거시)
│   ├── HolyWater.lua             ✅ 완료 (성수병)
│   └── BeanBasket.lua            ✅ 완료 (콩 바구니)
└── Zones/
    ├── ZoneTrigger.lua           ✅
    ├── CloudPlatform.lua         ⏳ Phase 3
    └── PuzzleSocket.lua          ✅ 완료 (레거시, ItemSocket으로 대체)
```

---

## 9. 변경 로그

### 2026-01-08 (심야9 - DialogueData.lua 대화 데이터 업데이트) ⭐

- **[스크립트]** DialogueData.lua 전체 대화 데이터 업데이트 ✅
  - **보라 (삼형제 바위)**: md 파일 기반 대화 전체 교체 (12줄)
  - **안나 수녀님 (하우현 성당)**: md 파일 기반 대화 교체 (11줄)
  - **모선생 (모락산)**: 이름 변경 (산악 안내원 → 모선생) + md 대화 적용
    - `npc_moraksan_guide`: 입구 대화 (9줄)
    - `npc_moraksan_hermit`: 정상 대화 (8줄)
- **[스크립트]** DialogueData.lua 신규 NPC 8명 추가 ✅
  - `npc_railway_engineer` (박 기관사): 철도 포토존 안내
  - `npc_lake_chanmi` (찬미): 백운호수 커플 여자
  - `npc_lake_gilwoon` (길운): 백운호수 커플 남자
  - `npc_plaza_minsu` (민수): 메인광장 관광객 (가족여행 아빠)
  - `npc_plaza_yuri` (유리): 메인광장 관광객 (여자 직장인)
  - `npc_plaza_yeonseo` (연서): 메인광장 관광객 (여고생)
  - `npc_plaza_seoyeon` (서연): 메인광장 관광객 (사진작가)
  - `npc_plaza_yujun` (유준): 메인광장 관광객 (남자아이)
- **[TODO]** TestSceneSetupEditor.cs 신규 NPC 설정 메뉴 추가 필요 ⏳
  - 철도 포토존: `npc_railway_engineer` 설정 메뉴
  - 백운호수: `npc_lake_chanmi`, `npc_lake_gilwoon` 설정 메뉴
  - 메인광장 관광객: 5명 일괄 설정 메뉴
  - 모선생 NPC 이름 업데이트 (산악 안내원 → 모선생)

### 2026-01-07 (심야8 - 모락산 등산 퀘스트 완료) ⭐⭐

- **[설계 변경]** 모락산 점프맵 → 등산 퀘스트로 변경 ✅
  - 복잡한 점프맵 대신 간단한 "입구 NPC → 정상 NPC" 대화 퀘스트
  - 산악 안내원(입구)에게 퀘스트 수락 → 정상까지 이동 → 산지기 어르신(정상) 대화 완료 → 콩 획득
- **[스크립트]** DialogueData.lua 모락산 NPC 대화 추가 ✅
  - `npc_moraksan_guide` (산악 안내원, 입구): 모락산 소개 + 정상 안내 + 퀘스트 시작
  - `npc_moraksan_hermit` (산지기 어르신, 정상): 우투리 설화 + 퀘스트 완료 + 콩 지급
  - 새 필드 `completesQuestId` 추가: 퀘스트 완료 NPC 지원
- **[스크립트]** MoraksanQuest.lua 신규 작성 ✅
  - `StartQuest()`: 입구 NPC에서 호출
  - `OnSummitReached()`: 정상 NPC 대화 완료 시 호출
  - QuestManager 연동, 콩 보상 지급
- **[스크립트]** NPCInteraction.lua 확장 ✅
  - `completesQuestId`, `givesBeanOnComplete` 필드 추가
  - `OnQuestCompletingDialogueEnd()` 콜백 추가
  - questScriptMap에 MoraksanQuest, HauhyeonQuest 매핑 추가
- **[도구]** TestSceneSetupEditor.cs 모락산 설정 추가 ✅
  - 메뉴: `5-6. 모락산 입구 NPC 설정 (산악 안내원)`
  - 메뉴: `5-7. 모락산 정상 NPC 설정 (산지기 어르신)`
  - 메뉴: `5-8. 모락산 전체 세팅`
  - `AddMoraksanQuestScript()`: QuestManager에 스크립트 추가
- **[진행률]** Phase 3 구역별 개발 57% (4/7 완료: 입구, 모락산, 청계사, 삼형제+하우현)

### 2026-01-07 (심야7 - 플레이어 경험 사이클 문서화) ⭐

- **[문서]** 삼형제 바위 퀘스트 플레이어 경험 사이클 문서화 ✅
  - ToastMessage 플로우 다이어그램 작성
  - 아이템-소켓 매칭 테이블 추가
  - 7단계 플레이어 경험 흐름 정리
- **[문서]** 하우현 성당 퀘스트 플레이어 경험 사이클 문서화 ✅
  - ToastMessage 플로우 다이어그램 작성
  - 정화 애니메이션 흐름 포함
- **[설계]** E키 그랩 시스템 설계 확정
  - 싱글플레이어 전용 (네트워크 동기화 없음)
  - PC 모드 전용 (E키 인터랙션)
  - VIVEN SDK Grabbable/SyncView 미사용
  - 삼형제 바위 + 하우현 성당 공통 적용

### 2026-01-07 (심야6 - 삼형제 바위 E키 그랩 시스템 완료) ⭐⭐

- **[개발]** 삼형제 바위 E키 기반 그랩 시스템 완료 ✅
  - VIVEN SDK Grabbable이 PC 모드에서 작동하지 않아 E키 인터랙션으로 전환
  - NPC 인터랙션 스타일 (접근 → Toast → E키 → 잡기/놓기)
- **[스크립트]** InteractableItem.lua 작성 완료 ✅
  - 거리 기반 플레이어 감지 (코루틴, 0.2초 간격)
  - `Vector3.Distance` + `Player.Mine.CharacterHead` 사용
  - E키 입력 (`Keyboard.current[Key.E].wasPressedThisFrame`)
  - VObject displayName 활용 (토스트 메시지)
  - Outline 모듈 연동 (접근 시 하이라이트)
  - 물리 처리 (잡을 때 Kinematic, 놓을 때 Gravity)
  - 소켓 트리거 감지 (onTriggerEnter/Exit)
  - 콜백 시스템 (onItemGrabbed, onItemPlaced, onItemRemoved)
- **[스크립트]** ItemSocket.lua 작성 완료 ✅
  - 태그 기반 검증 (AcceptedTag vs ItemTag)
  - 스냅 위치 제공 (소켓 위 0.2m)
  - 콜백 시스템 (onItemPlaced, onItemRemoved)
- **[스크립트]** ThreeBrothersQuest.lua 업데이트 ✅
  - 소켓 콜백 연동 (OnSocketItemPlaced, OnSocketItemRemoved)
  - QuestManager UI 연동
- **[도구]** TestSceneSetupEditor.cs 업데이트 ✅
  - `CreateInteractableItem()`: 이전 Grabbable 컴포넌트 자동 제거
    - VivenGrabbableModule, VivenRigidbodyControlModule, VivenGrabbableRigidView 제거
  - `RemoveComponentByTypeName()` 헬퍼 메서드 추가
  - 씬 재설정 시 이전 컴포넌트 자동 정리
- **[씬 구성]** 아이템 컴포넌트 정리 완료 ✅
  - Item_Chives, Item_Honey, Item_Mushroom에서 이전 Grabbable 컴포넌트 제거
  - 현재 컴포넌트: Transform, MeshFilter, SphereCollider, MeshRenderer, VObject, OutlineModule, VivenLuaBehaviour, Rigidbody
- **[진행률]** Phase 3 구역별 개발 43% (3/7 완료: 입구, 청계사, 삼형제 바위)
- **[다음]** 플레이 모드 테스트 필요

### 2026-01-07 (심야5 - 테스트 설정 & 통합 스크립트 계획) ⭐

- **[도구]** TestSceneSetupEditor.cs 하우현 성당 설정 추가 ✅
  - 메뉴: `5-4. 하우현 성당 NPC 설정 (안나 수녀님)`
  - 메뉴: `5-5. 하우현 성당 전체 세팅`
  - `SetupHauhyeonNPC()`: 안나 수녀님 NPC 생성
  - `SetupHauhyeonComplete()`: 전체 존 (NPC + 성수병 + 콩바구니)
  - `CreateHolyWater()`: 성수병 Grabbable 생성
  - `CreateBeanBasket()`: 콩 바구니 Trigger 생성
  - `AddHauhyeonQuestScript()`: QuestManager에 퀘스트 스크립트 추가
- **[설계 변경]** 삼형제 바위 + 하우현 성당 통합 스크립트 계획
  - 두 퀘스트의 공통 로직 발견:
    - Grabbable 아이템 집기
    - Target에 아이템 배치 (태그/스크립트 확인)
    - 배치 성공 시 연출 (색상 변환, 파티클 등)
    - 퀘스트 완료 처리
  - 삼형제 바위 개발팀에서 통합 스크립트 구현 중
  - 완료 후 하우현 성당도 통합 스크립트로 교체 예정

### 2026-01-07 (심야4 - 하우현 성당 스크립트 완료) ✅

- **[개발]** 하우현 성당 정화 퀘스트 스크립트 작성 완료 ✅
  - `Items/HolyWater.lua`: 성수병 Grabbable
  - `Items/BeanBasket.lua`: 콩 바구니, 성수 감지, 정화 애니메이션
  - `Quests/HauhyeonQuest.lua`: 퀘스트 로직
- **[데이터]** DialogueData.lua에 안나 수녀님 대화 추가 ✅
  - NPC ID: `npc_hauhyeon_anna`
  - 대화 11문장 (성당 소개 + 퀘스트 안내)
- **[시스템 설계]**
  - 수녀님(성당 밖) 옆에 성수 배치
  - 성당 안에 콩 바구니 배치
  - 성수 주워서 바구니에 놓으면 → 콩 빛나면서 황금색 변환 → 퀘스트 완료

### 2026-01-07 (심야3 - SoundManager BGM 루프 수정) ⭐

- **[버그 수정]** SoundManager BGM 재생 오류 해결 ✅
  - 문제: BGM이 게임 시작 시 재생되지 않음, Zone 전환 시에도 변경 안됨
  - 원인: BgmInstanceA/B 복잡한 구조 사용 중 Injection 누락
  - 해결: 캐시된 Audio_BGM_XXX 인스턴스에서 직접 재생하도록 간소화
- **[버그 수정]** BGM 루프 재생 오류 해결 ✅
  - 문제: BGM이 한 번 재생 후 정지됨 (루프 안됨)
  - 원인: `Play()` 호출 시 isLoopingOnStart 설정이 적용 안됨
  - 해결: `Play(true)` 명시적 루프 파라미터 사용
- **[코드]** SoundManager.lua 간소화
  - BgmInstanceA/BgmInstanceB 제거
  - `bgmCache[key]:Play(true)` 직접 호출 방식
  - pcall 에러 핸들링 추가
- **[테스트]** BGM 시스템 전체 테스트 완료 ✅
  - 게임 시작 시 기본 BGM 자동 재생 확인
  - Zone 전환 시 BGM 변경 정상 작동
  - BGM 루프 재생 정상 작동

### 2026-01-07 (심야2 - 입구 튜토리얼 완료) ⭐

- **[테스트]** 입구 튜토리얼 전체 테스트 완료 ✅
  - 플레이어 접근 시 자동 대화 시작 확인
  - 튜토리얼 대화 8문장 정상 진행
  - 대화 완료 → 퀘스트 클리어 → 콩 획득 (1/5)
  - 콩 슬롯 UI 애니메이션 정상 작동
  - 재접근 시 대화 시작 방지 (tutorialCompleted) 확인
- **[버그 수정]** 퀘스트 패널 텍스트 중복 문제 해결 ✅
  - 원인: TMP_Text에 기본 텍스트(영어)가 하드코딩되어 있어 한국어와 겹침
  - 해결: 씬 파일에서 TMP_Text `m_text` 값을 빈 문자열로 변경
- **[진행률]** Phase 3 구역별 개발 28% (2/7 완료: 입구, 청계사)
- **[진행 중]** SoundManager/ZoneManager BGM 크로스페이드 오류 수정 중 (별도 작업)

### 2026-01-07 (심야 - 퀘스트 시스템 통합 리팩토링) ⭐

- **[리팩토링]** 퀘스트 UI 통합 구조로 변경 ✅
  - 기존: 각 퀘스트별 별도 QuestPanel (QuestManager_Tutorial, QuestManager_Cheonggyesa)
  - 변경: **하나의 QuestManager에 공용 QuestPanel** 사용
  - 같은 GameObject에 여러 VivenLuaBehaviour 붙이고 `self:GetLuaComponent()` 참조

- **[코드]** QuestManager.lua 공용 UI 기능 추가 ✅
  - UI Injection 추가: QuestPanel, TitleText, HintText, StatusText
  - `ShowQuestUI(title, hint)` - 퀘스트 패널 표시
  - `UpdateQuestStatus(status)` - 상태 텍스트 업데이트
  - `UpdateQuestHint(hint)` - 힌트 텍스트 업데이트
  - `HideQuestUI()` / `HideQuestUIDelayed(delay)` - 패널 숨기기
  - `IsQuestUIShowing()` - UI 표시 여부 확인

- **[코드]** TutorialQuest.lua 리팩토링 ✅
  - 자체 UI injection (QuestPanel, TitleText 등) 제거
  - `self:GetLuaComponent("QuestManager")`로 공용 UI 참조
  - `questManager.ShowQuestUI()`, `questManager.HideQuestUIDelayed()` 사용

- **[코드]** CheonggeyesaQuest.lua 리팩토링 ✅
  - 자체 UI injection 제거
  - QuestManager 공용 UI API 사용

- **[도구]** TestSceneSetupEditor.cs 통합 구조 업데이트 ✅
  - `SetupGlobalQuestManager()` → 통합 구조로 변경
  - `AddOrGetVivenLuaBehaviour()` 헬퍼 추가 (같은 오브젝트에 여러 스크립트)
  - QuestManager + TutorialQuest + CheonggeyesaQuest + 공용 QuestPanel 자동 설정
  - 튜토리얼 NPC injection → 통합 QuestManager 참조로 변경

**새로운 QuestManager 구조:**
```
QuestManager (통합 GameObject)
├─ VObject
├─ VivenCustomSyncView
├─ VivenLuaBehaviour: QuestManager.lua (공용 UI + 퀘스트 상태)
├─ VivenLuaBehaviour: TutorialQuest.lua
├─ VivenLuaBehaviour: CheonggeyesaQuest.lua
└─ QuestCanvas/
    └─ QuestPanel (공용, 우상단)
        ├─ TitleText
        ├─ HintText
        └─ StatusText
```

**퀘스트 스크립트에서 UI 사용:**
```lua
local questManager = self:GetLuaComponent("QuestManager")
questManager.ShowQuestUI("퀘스트 제목", "힌트 텍스트")
questManager.UpdateQuestStatus("진행 중...")
questManager.HideQuestUIDelayed(2.0)
```

### 2026-01-07 (밤 - SoundManager 재설계)

- **[설계]** SoundManager.lua 자식 오브젝트 기반으로 재설계 ✅
  - FMOD 이벤트 경로 → AudioClip 기반 자식 오브젝트 방식
  - `Audio_BGM_XXX`, `Audio_SFX_XXX` 네이밍 컨벤션
  - 키(문자열)로 접근: `PlayBGM("Main")`, `PlaySFX("Bean")`
  - 새 오디오 추가 시 자식 오브젝트만 추가 (코드 수정 불필요)
- **[코드]** SoundManager.lua 전면 수정
  - CacheAudioInstances(): 자식 오브젝트 자동 검색/캐싱
  - PlayBGM(key), CrossFadeBGM(key, duration): 키 기반 재생
  - PlaySFX(key): PlayOneShot 호출
  - GetAvailableBGMs(), GetAvailableSFXs(): 사용 가능한 오디오 목록
- **[코드]** TestSceneSetupEditor.cs 확장
  - CreateAudioChild(): VivenAudioEventInstance 자식 오브젝트 생성
  - SetupSoundManagerInjection(): BGM_A, BGM_B Injection 자동 연결
  - 메뉴 실행 시 5개 자식 오브젝트 자동 생성
- **[향후 고려]** SoundManager 개선 검토 사항
  - **크로스페이드 방식**: 현재 두 인스턴스(BGM_A, BGM_B) 방식 vs FMOD 내장 크로스페이드 vs DOTween 볼륨 페이드 등 대안 검토 필요
  - **볼륨 조절 방식**: 현재 Lua 변수(currentVolume) 방식 vs VivenAudioEventInstance 컴포넌트 직접 제어 방식 결정 필요
- **[코드]** ZoneManager.lua BGM 키 방식으로 변경
  - `"event:/BGM/bgm_main"` → `"Main"`
  - `"event:/BGM/bgm_dungeon"` → `"Calm"` (테스트용)
- **[확인]** GameManager.lua SFX 연동 이미 완료됨
  - AddBean() → PlayBeanSFX() → soundManager.PlayBeanCollectSFX()

### 2026-01-07 (저녁 - Phase 3 시작)

- **[개발]** 입구 튜토리얼 스크립트 구현 완료 ✅
  - NPCInteraction.lua 확장: AutoStartDialogue 플래그 추가
  - DialogueData.lua: 박의왕 튜토리얼 대화 8문장 추가
  - DialogueSystem.lua: showChoice=false 시 onAccept 콜백 지원
  - OnTutorialComplete() 콜백: GameManager.AddBean(1) + Room Prop 저장
- **[문서]** 박의왕 NPC Unity 씬 배치 가이드 작성
  - Inspector 설정 테이블 (NpcId, AutoStartDialogue 등)
  - 테스트 체크리스트

### 2026-01-07 (저녁 - UI)

- **[UI]** 콩 슬롯 UI 시스템 완료 ✅
  - 콩 패널 위치: 우상단 → **좌측 상단** 이동 ✅
  - Fill Image → **5칸 슬롯** 방식 변경 ✅
  - 슬롯 스케일 애니메이션 (Ease Out Back) ✅
  - **"띠링띠링" 흔들림 효과** (Sin 파형 + 감쇠) ✅
  - ZoneNotificationPanel 제거 → Toast 메시지 사용 ✅
- **[코드]** UIManager.lua 대폭 수정
  - targetBeanCount: 7 → 5
  - AnimateSlotFill(): 스케일 + 흔들림 애니메이션
  - SLOT_SHAKE_DURATION = 0.4, SLOT_SHAKE_ANGLE = 15
- **[코드]** TestSceneSetupEditor.cs 수정
  - 슬롯 생성: 7개 → 5개
  - BeanProgressPanel 위치: TopLeft
- **[테스트]** 슬롯 UI 전체 테스트 완료 ✅

### 2026-01-07 (오후)

- **[씬 구성]** Phase 1 청계사 프로토타입 씬 구성 완료 ✅
  - GameManager, DialogueSystem, QuestManager 배치
  - 혜안 스님 NPC (NPCInteraction + OutlineModule)
  - 불상 3개 (StatueInteractable)
- **[테스트]** 청계사 통합 테스트 완료 ✅
  - NPC 대화 정상작동 ✅
  - 퀘스트 수락/패널 표시 정상작동 ✅
  - 오답 불상 → "텅 비었습니다..." ✅
  - 정답 불상 → 황금색 + 퀘스트 완료 ✅
  - 콩 획득 메시지 (1/5) ✅
  - 대화 중 이동 불가 ✅
- **[진행률]** Phase 1 프로토타입 100% 완료! 🎉
- **[UI]** 레이아웃 조정 작업 진행중
  - 퀘스트 패널(우상단)과 콩 패널 위치 겹침 발견
  - 콩 패널 → **좌측 상단**으로 이동 작업
  - 슬롯 형식 UI + 획득 연출 테스트 진행중

### 2026-01-07 (오전)

- **[문서]** PRD.md, PROGRESS.md 콩 획득 구조 정리
  - 콩 획득 구역: 5곳 (입구 튜토리얼 + 4개 퀘스트)
  - 콩 미획득: 백운호수 (힐링), 철도박물관 (포토존)
  - TARGET_BEAN_COUNT = 5, UI 슬롯 5개
- **[문서]** 콩 획득 시스템/연출 절차 문서화 (Section 4.7)
- **[문서]** VObject 필수 요구사항 경고 추가
  - VivenCustomSyncView 사용 시 반드시 VObject 컴포넌트 필요
  - 문서 상단 "중요 주의사항" 섹션 추가
- **[설계]** 튜토리얼 NPC - NPCInteraction.lua 통합 결정
  - TutorialNPCInteraction.lua 분리 대신 AutoStartDialogue 플래그 방식
- **[코드]** GameManager.lua targetBeanCount 7→5 수정
- **[진행률]** Phase 2 코어 시스템 100% 완료

### 2026-01-06 (저녁)

- **[개발]** ZoneManager.lua 구현
  - 7개 구역 정보 관리 (입구, 모락산, 삼형제, 청계사, 하우현, 백운호수, 철도박물관)
  - BGM 전환 (SoundManager 연동 - Optional)
  - 구역 진입 시 UI 표시 (UIManager 연동 - Optional)
  - Room Prop 기반 네트워크 동기화
  - 콜백 등록 API
- **[개발]** ZoneTrigger.lua 구현
  - Collider 기반 플레이어 진입/이탈 감지
  - ZoneManager 자동 연동
- **[도구]** TestSceneSetupEditor.cs ZoneManager 설정 추가

### 2026-01-06 (오후)

- **[개발]** QuestManager.lua 네트워크 동기화 구현
  - Room Prop 기반 퀘스트 상태 저장/복원
  - RPC 이벤트 브로드캐스트 (시작/완료/포기)
  - 콜백 등록 API 추가
- **[개발]** CheonggeyesaQuest.lua + QuestManager 연동
  - Optional 패턴 적용 (QuestManager 없어도 독립 동작)
  - 퀘스트 중복 시작 방지 연동

### 2026-01-06

- **[개발]** 청계사 프로토타입 스크립트 완료 (6개 파일)
- **[문서]** dev/PROGRESS.md 통합 개발 문서로 재작성
- **[문서]** progress-day2.md 생성 (청계사 상세)

### 2026-01-05

- **[에셋]** Temple 에셋 임포트 (TemplesKor)

---

## 10. 다음 작업 (Next Steps)

> **현재 상태**: 입구/청계사/삼형제 바위 스크립트 완료 (3/7), 삼형제 바위 테스트 중

### 10.1 진행 중인 작업

#### 삼형제 바위 E키 그랩 시스템 테스트 ⭐

E키 기반 그랩 시스템 개발 완료, 플레이 모드 테스트 필요

**테스트 체크리스트:**
- [ ] 아이템 근처 접근 시 Toast 메시지 표시 (`[E] 키를 눌러 (아이템명) 잡기`)
- [ ] E키로 아이템 잡기
- [ ] 아이템이 오른손에 부착
- [ ] 소켓 근처 이동 시 Toast 메시지 표시 (`[E] 키를 눌러 내려놓기`)
- [ ] E키로 소켓에 배치
- [ ] 정답 아이템 → 소켓에 스냅 + 퀘스트 진행
- [ ] 오답 아이템 → 해제 + 피드백 메시지
- [ ] 3개 모두 정답 → 퀘스트 완료 + 콩 획득

**테스트 방법:**
1. Unity 에디터에서 Play 버튼 클릭
2. ThreeBrothers_Zone으로 이동 (Position: 100, 0, 0 근처)
3. 아이템(부추/벌꿀/버섯) 2m 이내로 접근
4. 콘솔에서 `[InteractableItem] 플레이어 접근` 로그 확인
5. E키로 잡기/놓기 테스트

### 10.2 완료된 항목 ✅

#### 삼형제 바위 E키 그랩 시스템 - 개발 완료 ✅

- [x] **InteractableItem.lua** 작성 (E키 기반 그랩 아이템)
  - 거리 기반 플레이어 감지 (코루틴)
  - VObject displayName 활용
  - Outline 모듈 연동
  - 콜백 시스템
- [x] **ItemSocket.lua** 작성 (태그 기반 소켓)
  - AcceptedTag 기반 검증
  - 스냅 위치 제공
  - 콜백 시스템
- [x] **ThreeBrothersQuest.lua** 업데이트 (소켓 콜백 연동)
- [x] **TestSceneSetupEditor.cs** 업데이트
  - 이전 Grabbable 컴포넌트 자동 제거 로직 추가
  - RemoveComponentByTypeName 헬퍼

#### 하우현 성당 - 테스트 환경 구성 완료 ✅

- [x] HolyWater.lua 작성 (성수병 Grabbable)
- [x] BeanBasket.lua 작성 (콩 바구니, 성수 감지 → 정화)
- [x] HauhyeonQuest.lua 작성 (바구니 정화 시 퀘스트 완료)
- [x] DialogueData.lua 안나 수녀님 대화 추가
- [x] **TestSceneSetupEditor 설정 추가** ✅
  - 메뉴: `5-4. 하우현 성당 NPC 설정`
  - 메뉴: `5-5. 하우현 성당 전체 세팅`
- [ ] E키 그랩 시스템으로 교체 예정 (InteractableItem + ItemSocket)
- [ ] 통합 스크립트 적용 후 기존 스크립트 교체 예정

#### SoundManager 수정 - 완료 ✅

- [x] SoundManager 간소화 (BgmInstanceA/B 제거, 캐시된 인스턴스 직접 재생)
- [x] Play(true) 루프 모드 정상 작동
- [x] 기본 BGM 자동 재생 (게임 시작 시)
- [x] Zone 전환 시 BGM 변경 정상 작동
- [x] BGM 루프 재생 확인 완료

#### 입구 튜토리얼 - 완료 ✅

- [x] 플레이어 접근 시 자동 대화 시작
- [x] 8문장 대화 정상 진행
- [x] 대화 완료 → 퀘스트 클리어 → 콩 획득
- [x] 콩 슬롯 UI 애니메이션 정상 작동
- [x] 재접근 시 대화 시작 방지 (tutorialCompleted)
- [x] 퀘스트 패널 텍스트 중복 문제 해결

#### 청계사 프로토타입 - 완료 ✅

- [x] NPC 대화 → 퀘스트 수락 → 패널 표시
- [x] 불상 찾기 퀘스트 진행
- [x] 정답 불상 → 퀘스트 완료 + 콩 획득

### 10.3 다음 개발 작업 (Phase 3 계속)

1. ~~**모락산 점프맵 개발**~~ → **모락산 등산 퀘스트 완료** ✅
   - [x] MoraksanQuest.lua 작성 (정상 NPC 대화 완료 시 콩 획득)
   - [x] DialogueData.lua 모락산 NPC 대화 추가
   - [x] NPCInteraction.lua completesQuestId 지원 추가
   - [x] TestSceneSetupEditor 모락산 설정 추가

2. **Unity 씬 통합 테스트** ⭐ 다음 우선순위
   - [ ] 모락산 맵 환경 구성 (맵 팀과 협업)
   - [ ] 모락산 NPC 배치 및 테스트
   - [ ] 하우현 성당 실제 테스트
   - [ ] 삼형제 바위 실제 테스트

3. **백운 호수 / 철도 박물관** (힐링 존 - 퀘스트 없음)
   - [ ] 백운 호수 환경 구성
   - [ ] 철도 박물관 환경 구성
   - [ ] BGM 설정

### 10.3 참고: 통합된 구조

```
QuestManager (통합 GameObject)
├─ VObject
├─ VivenCustomSyncView
├─ VivenLuaBehaviour: QuestManager.lua (공용 UI + 퀘스트 상태)
├─ VivenLuaBehaviour: TutorialQuest.lua
├─ VivenLuaBehaviour: CheonggeyesaQuest.lua
└─ QuestCanvas/
    └─ QuestPanel (공용)
        ├─ TitleText
        ├─ HintText
        └─ StatusText
```

**스크립트 간 참조:**
```lua
local questManager = self:GetLuaComponent("QuestManager")
questManager.ShowQuestUI("제목", "힌트")
```

---

## 11. 참고 문서

| 문서 | 설명 |
|------|------|
| [../PRD.md](../PRD.md) | 기획 명세서 |
| [../ARCHITECTURE.md](../ARCHITECTURE.md) | 기술 아키텍처 |
| [progress-day2.md](./progress-day2.md) | 청계사 프로토타입 상세 |
| [SCENE_SETUP.md](./SCENE_SETUP.md) | 씬 구성 가이드 |
| [TESTING_GUIDE.md](./TESTING_GUIDE.md) | 테스트 가이드 |
| [TROUBLESHOOTING.md](./TROUBLESHOOTING.md) | 트러블슈팅 |

---

## 부록: 상태 정의

| 상태 | 설명 |
|------|------|
| `완료` | 작업 완료 |
| `진행중` | 현재 작업 중 |
| `대기` | 아직 시작하지 않음 |
