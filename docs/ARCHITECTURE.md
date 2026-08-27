# Architecture: 의왕시 설화 탐험 프로젝트

## 1. 시스템 개요

### 1.1 기술 스택

```
┌─────────────────────────────────────────────────────────────┐
│                      VIVEN Platform                          │
├─────────────────────────────────────────────────────────────┤
│  Unity 6000.0.x (LTS)                                       │
│  Universal Render Pipeline (URP) 17.0.4+                    │
│  XR Interaction Toolkit 3.0.7+                              │
│  OpenXR 1.14.0+                                             │
│  XR Hands 1.5.0+                                            │
├─────────────────────────────────────────────────────────────┤
│  VIVEN SDK (TwentyOz.VivenSDK)                             │
│  └── Lua Scripting (xLua)                                   │
│  └── Network Sync (Photon-based)                            │
│  └── FMOD Audio System                                      │
└─────────────────────────────────────────────────────────────┘
```

### 1.2 플랫폼 지원

| 플랫폼             | 지원  | 비고            |
| --------------- | --- | ------------- |
| PC VR (SteamVR) | O   | 기본 타겟         |
| Meta Quest      | O   | Standalone VR |
| PC Desktop      | O   | Non-VR 모드     |
| Mobile          | -   | 추후 검토         |

---

## 2. 프로젝트 구조

```
1st-content/
├── Assets/
│   ├── 01. Contents/               # 프로젝트 콘텐츠 (생성 예정)
│   │   ├── Scenes/                 # 씬 파일
│   │   │   └── UiwangMap.unity     # 메인 맵
│   │   ├── Scripts/                # Lua 스크립트
│   │   │   ├── Managers/           # 게임 매니저
│   │   │   ├── Zones/              # 구역별 로직
│   │   │   ├── NPC/                # NPC 대화/행동
│   │   │   ├── Items/              # 아이템 상호작용
│   │   │   └── UI/                 # UI 컨트롤러
│   │   ├── Prefabs/                # 프리팹
│   │   │   ├── VObjects/           # 네트워크 오브젝트
│   │   │   ├── NPCs/               # NPC 프리팹
│   │   │   └── Items/              # 아이템 프리팹
│   │   └── Materials/              # 머티리얼
│   │
│   ├── 02. Mesh/                   # 3D 모델 에셋
│   │   ├── TemplesKor/             # 한국 사찰 모델
│   │   └── [구역별 폴더]/          # 구역 에셋
│   │
│   ├── TwentyOz/                   # VIVEN SDK
│   │   ├── VivenSDK/               # SDK 코어
│   │   │   ├── Client/             # 클라이언트 컴포넌트
│   │   │   └── Scripts/            # SDK 스크립트
│   │   └── Sample/                 # SDK 샘플
│   │
│   └── Plugins/                    # 외부 플러그인
│
├── docs/                           # 문서
│   ├── PRD.md                      # 기획 명세서
│   ├── ARCHITECTURE.md             # 아키텍처 (본 문서)
│   ├── PROGRESS.md                 # 진행 현황
│   └── drafts/                     # 초안 문서
│
├── Packages/                       # Unity 패키지
├── ProjectSettings/                # Unity 프로젝트 설정
├── viven-snippets/                 # VIVEN 코드 스니펫
├── CLAUDE.md                       # Claude Code 가이드
└── README.md                       # 프로젝트 소개
```

---

## 3. 아키텍처 레이어

### 3.1 레이어 다이어그램

```
┌─────────────────────────────────────────────────────────────┐
│                    Presentation Layer                        │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │   HUD UI    │  │  Dialog UI  │  │ Inventory UI│         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
├─────────────────────────────────────────────────────────────┤
│                     Game Logic Layer                         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │GameManager  │  │ ZoneManager │  │ NPCManager  │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │SoundManager │  │ UIManager   │  │QuestManager │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
├─────────────────────────────────────────────────────────────┤
│                   Interaction Layer                          │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │ Grabbable   │  │  Trigger    │  │   Socket    │         │
│  │  Objects    │  │  Volumes    │  │   System    │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
├─────────────────────────────────────────────────────────────┤
│                    VIVEN SDK Layer                           │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │   VObject   │  │VivenLua     │  │VivenCustom  │         │
│  │             │  │  Behaviour  │  │  SyncView   │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
├─────────────────────────────────────────────────────────────┤
│                     Unity Engine                             │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐         │
│  │  Physics    │  │   XR Input  │  │   Audio     │         │
│  └─────────────┘  └─────────────┘  └─────────────┘         │
└─────────────────────────────────────────────────────────────┘
```

### 3.2 레이어 책임

| 레이어          | 책임             | 주요 컴포넌트                           |
| ------------ | -------------- | --------------------------------- |
| Presentation | UI 표시, 사용자 피드백 | HUD, Dialog, Inventory            |
| Game Logic   | 게임 규칙, 상태 관리   | Managers (Game, Zone, NPC, Quest) |
| Interaction  | 오브젝트 상호작용      | Grabbable, Trigger, Socket        |
| VIVEN SDK    | 네트워크, 스크립팅     | VObject, VivenLuaBehaviour        |
| Unity Engine | 기반 시스템         | Physics, XR, Audio                |

---

## 4. 컴포넌트 설계

### 4.1 핵심 컴포넌트 계층

```
VObject (네트워크 동기화 기반)
    │
    ├── VivenGrabbableModule (잡기 기능)
    │   └── VivenRigidbodyControlModule (물리 제어)
    │   └── VivenGrabbableRigidView (네트워크 뷰)
    │
    ├── VivenSittable (앉기 기능)
    │
    ├── VivenCustomSyncView (커스텀 동기화)
    │
    └── VivenLuaBehaviour (Lua 스크립트)
```

### 4.2 오브젝트 타입별 컴포넌트 구성

#### 수집 아이템 (Bean, Materials)

```
[GameObject: Bean]
├── VObject
│   └── objectId: [auto]
│   └── contentType: Prepared
│   └── objectSyncType: Continuous
├── VivenGrabbableModule
├── VivenRigidbodyControlModule
├── VivenGrabbableRigidView
├── Collider (Trigger)
├── VivenLuaBehaviour
│   └── Script: CollectibleItem.lua
└── ParticleSystem (VFX_Sparkle)
```

#### 퍼즐 오브젝트 (Socket)

```
[GameObject: RockSocket_A]
├── VObject
├── Collider (Trigger)
├── VivenLuaBehaviour
│   └── Script: PuzzleSocket.lua
└── Transform
    └── [SnapPoint]
```

#### NPC

```
[GameObject: NPC_박의왕]
├── VObject
├── Animator
├── Collider (Interaction)
├── VivenLuaBehaviour
│   └── Script: NPCDialog.lua
└── AudioSource
```

---

## 5. 매니저 시스템

### 5.1 GameManager

게임 전체 상태 관리, 클리어 조건 체크

```lua
-- GameManager.lua
--region State
local state = "Playing"  -- "Playing" | "Cleared"
local beanCount = 0
local TARGET_BEANS = 6
--endregion

function awake()
    -- 싱글톤 패턴
end

function AddBean()
    beanCount = beanCount + 1
    UIManager:UpdateBeanCount(beanCount)

    if beanCount >= TARGET_BEANS then
        OnGameClear()
    end
end

function OnGameClear()
    state = "Cleared"
    -- 갑옷 복원 연출
    PlayTimeline("ArmorRestoration")
end
```

### 5.2 ZoneManager

구역 진입/이탈 처리, BGM 전환

```lua
-- ZoneManager.lua
local currentZone = "Entrance"

local ZONE_BGM = {
    Entrance = "bgm_main",
    Moraksan = "bgm_upbeat",
    ThreeBrothers = "bgm_dungeon",
    Cheonggyesa = "bgm_dungeon",
    Hauhyeon = "bgm_main",
    BaegunLake = "bgm_main",
    RailwayMuseum = "bgm_main"
}

function OnZoneEnter(zoneName)
    if zoneName ~= currentZone then
        currentZone = zoneName
        SoundManager:CrossFadeBGM(ZONE_BGM[zoneName])
        UIManager:UpdateZoneName(zoneName)
    end
end
```

### 5.3 QuestManager

퀘스트 상태 관리, 진행도 추적

```lua
-- QuestManager.lua
local quests = {}

---@class Quest
---@field id string
---@field zone string
---@field status "locked" | "available" | "active" | "completed"
---@field progress number
---@field target number

function InitQuests()
    quests = {
        { id = "moraksan_climb", zone = "Moraksan", status = "available", progress = 0, target = 1 },
        { id = "brothers_puzzle", zone = "ThreeBrothers", status = "available", progress = 0, target = 3 },
        { id = "temple_search", zone = "Cheonggyesa", status = "available", progress = 0, target = 5 },
        { id = "church_purify", zone = "Hauhyeon", status = "available", progress = 0, target = 3 },
        { id = "lake_fishing", zone = "BaegunLake", status = "available", progress = 0, target = 1 },
    }
end

function UpdateQuestProgress(questId, amount)
    local quest = FindQuest(questId)
    quest.progress = quest.progress + amount

    if quest.progress >= quest.target then
        CompleteQuest(questId)
    end
end
```

---

## 6. 상호작용 시스템

### 6.1 Grabbable 시스템

```
┌─────────────────────────────────────────────────────────┐
│                    Grab Flow                             │
├─────────────────────────────────────────────────────────┤
│                                                          │
│   [Player Hand] ──Hover──▶ [Grabbable Object]           │
│        │                         │                       │
│        │                    OutlineModule                │
│        │                    (Highlight)                  │
│        │                         │                       │
│   Grip Button ─────────────────▶│                       │
│        │                         │                       │
│        ▼                         ▼                       │
│   onGrabEvent ◀──────────── Attach to Hand              │
│        │                                                 │
│   Release ──────────────────────────────────────────────│
│        │                                                 │
│        ▼                                                 │
│   onReleaseEvent                                        │
│                                                          │
└─────────────────────────────────────────────────────────┘
```

### 6.2 Socket 시스템 (퍼즐용)

```lua
-- PuzzleSocket.lua
---@type string
local expectedItem = ""  -- "Chives" | "Honey" | "Mushroom"
local placedItem = nil

function onTriggerEnter(other)
    local itemScript = other:GetLuaComponent("CollectibleItem")
    if itemScript then
        TryPlaceItem(other.gameObject, itemScript.itemType)
    end
end

function TryPlaceItem(obj, itemType)
    if placedItem ~= nil then return end

    placedItem = obj
    obj.transform.position = snapPoint.position
    obj.transform.rotation = snapPoint.rotation

    -- 정답 체크
    if itemType == expectedItem then
        PlayVFX("VFX_Explosion_Light")
        NotifyPuzzleManager(true)
    else
        NotifyPuzzleManager(false)
    end
end
```

---

## 7. 네트워크 아키텍처

### 7.1 동기화 전략

| 오브젝트         | 동기화 방식        | 비고                      |
| ------------ | ------------- | ----------------------- |
| 플레이어 위치      | Continuous    | VivenTransformView      |
| 잡을 수 있는 오브젝트 | Continuous    | VivenGrabbableRigidView |
| 퍼즐 상태        | Event-based   | RPC                     |
| 콩 수집         | Room Property | Room.SetRoomProp        |
| NPC 대화 상태    | Local         | 동기화 불필요                 |

### 7.2 Room Property 활용

```lua
-- 게임 진행 상태 동기화
Room.SetRoomProp("Host_BeanCount", tostring(beanCount))
Room.SetRoomProp("Host_GameState", "Playing")

-- 퍼즐 상태 동기화
Room.SetRoomProp("Puzzle_ThreeBrothers_A", "Chives")
Room.SetRoomProp("Puzzle_ThreeBrothers_B", "")
Room.SetRoomProp("Puzzle_ThreeBrothers_C", "")
```

---

## 8. UI 아키텍처

### 8.1 UI 계층 구조

```
[Canvas - Screen Space Overlay]
├── HUD Panel
│   ├── BeanProgressPanel (우측 상단) ⚠️ 초기 비활성
│   │   │   ※ 활성화 조건: NPC "박의왕" 튜토리얼 대화 완료 후
│   │   ├── ProgressTitle (TMP_Text) - "🫘 Progress"
│   │   ├── ProgressCount (TMP_Text) - "0/7"
│   │   └── SlotContainer (HorizontalLayoutGroup)
│   │       ├── BeanSlot_1 (Image) - 빈 상태/획득 상태
│   │       ├── BeanSlot_2 (Image)
│   │       ├── BeanSlot_3 (Image)
│   │       ├── BeanSlot_4 (Image)
│   │       ├── BeanSlot_5 (Image)
│   │       ├── BeanSlot_6 (Image)
│   │       └── BeanSlot_7 (Image)
│   ├── CurrentObjective (TMP_Text)
│   └── ZoneNotification (CanvasGroup) - 페이드 인/아웃
│       ├── ZoneName (TMP_Text)
│       └── ZoneDescription (TMP_Text)
│
├── Dialog Panel
│   ├── NPCPortrait (Image)
│   ├── NPCName (TMP_Text)
│   ├── DialogText (TMP_Text)
│   └── ContinueButton (Button)
│
└── Inventory Panel
    ├── Slot_1 (Image)
    ├── Slot_2 (Image)
    └── Slot_3 (Image)
```

### 8.2 UI 고려사항

> **참고**: PC 화면 전용으로 개발하며, Screen Space UI를 사용합니다.

- **Screen Space Overlay**: 화면 고정 UI
- **VivenCanvasSetting**: VIVEN SDK의 캔버스 설정 컴포넌트
- **VivenGraphicRaycaster**: UI 상호작용

---

## 9. 오디오 아키텍처

### 9.1 FMOD 통합

```
┌─────────────────────────────────────────────────────────┐
│                    FMOD Audio System                     │
├─────────────────────────────────────────────────────────┤
│  Master Bus                                              │
│  ├── Music Bus                                          │
│  │   ├── bgm_main                                       │
│  │   ├── bgm_dungeon                                    │
│  │   └── bgm_upbeat                                     │
│  │                                                       │
│  ├── SFX Bus                                            │
│  │   ├── sfx_get_bean                                   │
│  │   ├── sfx_magic                                      │
│  │   ├── sfx_splash                                     │
│  │   └── sfx_wrong                                      │
│  │                                                       │
│  └── Ambient Bus                                        │
│      ├── amb_nature                                     │
│      └── amb_water                                      │
└─────────────────────────────────────────────────────────┘
```

### 9.2 SoundManager 구현

```lua
-- SoundManager.lua
local currentBGM = nil

function PlayBGM(eventPath)
    if currentBGM then
        currentBGM:Stop()
    end
    currentBGM = VivenAudioEventInstance.Create(eventPath)
    currentBGM:Start()
end

function CrossFadeBGM(newEventPath, duration)
    -- 페이드 아웃 후 새 BGM 시작
    self:StartCoroutine(util.cs_generator(function()
        -- Fade out current
        if currentBGM then
            -- Volume tween
            currentBGM:Stop()
        end
        coroutine.yield(WaitForSeconds(duration / 2))

        -- Start new
        currentBGM = VivenAudioEventInstance.Create(newEventPath)
        currentBGM:Start()
    end))
end

function PlaySFX(eventPath, position)
    local sfx = VivenAudioEventInstance.Create(eventPath)
    sfx:Set3DAttributes(position)
    sfx:Start()
end
```

---

## 10. 성능 최적화

### 10.1 LOD 전략

| 거리     | LOD Level | 폴리곤  | 텍스처     |
| ------ | --------- | ---- | ------- |
| 0-10m  | LOD0      | 100% | Full    |
| 10-30m | LOD1      | 50%  | Half    |
| 30m+   | LOD2      | 25%  | Quarter |

### 10.2 오클루전 컬링

- Unity Occlusion Culling 활용
- 구역별 Occlusion Area 설정
- 실내 영역(청계사, 성당) 별도 처리

### 10.3 VR 최적화 체크리스트

- [ ] 타겟 프레임레이트: 72 FPS (Quest), 90 FPS (PCVR)
- [ ] Single Pass Instanced Rendering
- [ ] 동적 배칭 활성화
- [ ] 실시간 그림자 제한
- [ ] 포스트 프로세싱 최소화

---

## 11. 빌드 파이프라인

### 11.1 빌드 타겟

| 플랫폼          | 빌드 설정                 |
| ------------ | --------------------- |
| PC (SteamVR) | Windows x64, IL2CPP   |
| Quest        | Android ARM64, IL2CPP |
| VIVEN Upload | Asset Bundle          |

### 11.2 씬 관리

```
Build Settings - Scenes in Build:
[0] Scenes/Loading.unity
[1] Scenes/UiwangMap.unity
```

---

## 12. 테스트 전략

### 12.1 테스트 케이스

| 영역   | 테스트 항목                   |
| ---- | ------------------------ |
| 이동   | Teleport, 스틱 이동, 점프      |
| 상호작용 | Grab, Release, Socket 배치 |
| 퀘스트  | 각 구역 퀘스트 완료              |
| UI   | HUD 갱신, 대화 시스템           |
| 네트워크 | 멀티플레이어 동기화               |
| 성능   | 프레임레이트, 메모리              |

### 12.2 VR 테스트 환경

- Meta Quest 2/3 (Standalone)
- Meta Quest Link (PCVR)
- Valve Index (SteamVR)

---

## 부록: 디렉토리 명명 규칙

| 구분       | 규칙               | 예시                  |
| -------- | ---------------- | ------------------- |
| 씬        | PascalCase       | UiwangMap.unity     |
| Lua 스크립트 | PascalCase       | GameManager.lua     |
| 프리팹      | PascalCase + 접두사 | VObj_Bean.prefab    |
| 머티리얼     | snake_case       | mat_golden_bean.mat |
| 텍스처      | snake_case + 접미사 | tex_bean_albedo.png |
