# PRD: 의왕시 설화 탐험 - 우투리의 갑옷 복원 작전

## 1. 프로젝트 개요

### 1.1 기본 정보

| 항목            | 내용                         |
| ------------- | -------------------------- |
| **프로젝트명**     | 의왕시 설화 탐험 – 우투리의 갑옷 복원 작전  |
| **장르**        | 메타버스 오픈월드 / 수집형 어드벤처       |
| **플랫폼**       | VIVEN (Unity 기반 VR 메타버스)   |
| **시점**        | 1인칭 시점 (First Person View) |
| **타겟 플레이어**   | VR 기기 사용자, PC 사용자          |
| **예상 플레이 시간** | 30분 ~ 1시간                  |

### 1.2 프로젝트 비전

의왕시의 주요 명소를 VR 메타버스로 구현하여, 사용자들이 지역 설화(우투리 전설)를 체험하며 관광 콘텐츠와 교육적 가치를 동시에 경험할 수 있는 인터랙티브 어드벤처 게임을 제작한다.

### 1.3 핵심 목표

1. **문화 콘텐츠 전달**: 의왕시 우투리 설화를 현대적 게임 형식으로 재해석
2. **지역 홍보**: 의왕시 6개 주요 관광지를 가상 체험
3. **VR 몰입감**: 1인칭 시점과 직관적 상호작용으로 높은 몰입감 제공
4. **접근성**: VIVEN 플랫폼을 통한 다중 사용자 경험 지원

---

## 2. 게임 컨셉

### 2.1 스토리 배경

> 오래전 의왕 땅에 우투리라는 아이가 태어났다. 겨드랑이에 날개가 달린 비범한 아이였지만, 부모는 화를 부를까 두려워 아이를 묻기로 했다. 우투리는 "콩 한 말과 함께 묻어달라"고 부탁했고, 어머니는 아이를 콩과 함께 뒷산에 묻었다. 하지만 콩 한 알이 모자랐다.
> 
> 이후 임금의 군대가 쳐들어왔을 때, 우투리는 콩을 갑옷 삼아 맞섰지만, 완성되지 않은 겨드랑이 한 곳에 화살을 맞고 쓰러졌다. 사람들은 말한다. "콩 한 알, 그것이 영웅의 운명을 갈랐다"고.

### 2.2 플레이어 목표

**현대판 우투리가 되어 의왕시 곳곳에 흩어진 '전설의 콩'을 수집하고, 우투리의 갑옷을 완성하라!**

### 2.3 게임 루프

```
[탐험] → [발견] → [해결] → [수집] → [완성]
   │         │         │         │         │
   ▼         ▼         ▼         ▼         ▼
 구역 이동  기믹 발견  퍼즐/미니게임  콩 획득  갑옷 복원
```

1. **탐험**: 의왕시 7개 구역을 자유롭게 이동
2. **발견**: 각 구역의 고유한 기믹과 NPC 발견
3. **해결**: 점프, 퍼즐, 정화, 도구 사용 등 다양한 챌린지 해결
4. **수집**: 성공 보상으로 '콩' 또는 획득
5. **완성**: 일정 수량의 콩 수집 시 우투리 갑옷 복원 (게임 클리어)

---

## 3. 기술 스택

### 3.1 VIVEN SDK 아키텍처

```
TwentyOz.VivenSDK                    # SDK 코어 API
├── Scripts.Core.Lua                 # Lua 스크립팅 시스템
├── Twoz.Viven.Interactions          # 상호작용 컴포넌트
└── Twoz.Viven.HandTracking          # VR 손 추적 시스템
```

### 3.2 핵심 컴포넌트 구성

| 기능         | 필수 컴포넌트                                                                                |
| ---------- | -------------------------------------------------------------------------------------- |
| 네트워크 동기화   | VObject + VivenTransformView                                                           |
| 잡기 가능 오브젝트 | VObject + VivenGrabbableModule + VivenRigidbodyControlModule + VivenGrabbableRigidView |
| 앉기 가능      | VObject + VivenSittable + Collider                                                     |
| UI 캔버스     | VivenCanvasSetting + VivenGraphicRaycaster                                             |

### 3.3 스크립팅 언어

- **Lua** (VivenLuaBehaviour)
- 의존성 주입 패턴 사용
- 생명주기: `awake()` → `start()` → `onEnable()` → `update()` / `fixedUpdate()` → `onDisable()`

---

## 4. 시스템 설계

### 4.1 조작 체계

| 조작    | VR 컨트롤러       | PC     |
| ----- | ------------- | ------ |
| 이동    | 스틱 / Teleport | WASD   |
| 시점 회전 | 컨트롤러 방향       | 마우스    |
| 상호작용  | 트리거 버튼        | 마우스 클릭 |
| 잡기    | Grip 버튼       | E 키    |
| 점프    | A/B 버튼        | Space  |

### 4.2 UI/UX 시스템

#### HUD (Head Up Display)

- **콩 Progress Bar**: 화면 우측 상단
  - **초기 상태: 숨김** (튜토리얼 완료 전)
  - **활성화 조건: NPC "박의왕"과의 튜토리얼 대화 완료 후**
  - 5칸 슬롯 형태의 진행 바
  - 각 슬롯: 빈 상태 (회색) → 획득 시 (황금색)
  - 숫자 표시: "0/5" ~ "5/5"
  - 애니메이션: DOTween 펄스 효과 (획득 시)
- **현재 목표**: 화면 하단 텍스트
- **구역 이름**: 구역 진입 시 화면 중앙 상단에 페이드 표시

#### 콩 Progress Bar 상세

```
┌─────────────────────────────────────┐
│  🫘 Progress                    0/5 │
│  [○][○][○][○][○]                   │
└─────────────────────────────────────┘

획득 후:
┌─────────────────────────────────────┐
│  🫘 Progress                    3/5 │
│  [●][●][●][○][○]                   │
└─────────────────────────────────────┘
```

#### 인벤토리

- **형태**: Screen Space UI (화면 고정)
- **사용**: 클릭 방식

> **참고**: PC 화면 전용으로 개발하며, VR 손목 UI는 지원하지 않습니다.

### 4.3 재화 시스템

```lua
-- 콩 수집 시스템
BeanCount = 0           -- 현재 수집한 콩 개수
TARGET_BEAN_COUNT = 5   -- 목표 콩 개수 (퀘스트 구역당 1개)

function OnBeanCollected()
    BeanCount = BeanCount + 1
    UpdateUI()
    if BeanCount >= TARGET_BEAN_COUNT then
        TriggerGameClear()
    end
end
```

### 4.4 사운드 시스템

| 구분  | 파일             | 사용처              |
| --- | -------------- | ---------------- |
| BGM | `bgm_main`     | 입구, 이동로 (국악 퓨전)  |
| BGM | `bgm_dungeon`  | 삼형제 바위, 청계사 (신비) |
| BGM | `bgm_upbeat`   | 모락산 점프맵 (경쾌)     |
| SFX | `sfx_get_bean` | 콩 획득             |
| SFX | `sfx_magic`    | 퍼즐 성공/정화         |
| SFX | `sfx_splash`   | 백운호수 물 상호작용      |

### 4.5 이펙트 시스템

| VFX ID              | 효과      | 사용처         |
| ------------------- | ------- | ----------- |
| VFX_Sparkle         | 반짝이는 입자 | 아이템 가시성 표시  |
| VFX_Explosion_Light | 빛 폭발    | 퀘스트 완료      |
| VFX_Smoke_Black     | 검은 연기   | 하우현 성당 검은 콩 |
| VFX_Water_Ripple    | 물결 파동   | 백운호수        |

---

## 5. 구역별 상세 명세

### 5.1 입구 (Entrance) - 튜토리얼 존

| 항목     | 내용                   |
| ------ | -------------------- |
| **목적** | 게임 시작점, 조작법 및 세계관 소개 |
| **환경** | 개방된 광장, 전체 맵 조망 가능   |
| **기믹** | 없음 (튜토리얼)            |

#### NPC: 박의왕 (이야기꾼) - 튜토리얼 전용

- 역할: 우투리 설화 전달, 게임 목표 안내
- 대사 키워드: "콩 한 알이 영웅의 운명을 갈랐다"
- **특수 동작**: 플레이어 접근 시 **자동으로 대화 시작** (E 키 입력 불필요)
- **완료 효과**:
  1. **콩 Progress Bar 활성화**
  2. **첫 번째 콩 획득** (튜토리얼 보상)

#### 인터랙션

```lua
-- 박의왕은 일반 NPC와 달리 자동으로 대화 시작
function onTriggerEnter(other)
    if IsPlayer(other) and not tutorialCompleted then
        -- 튜토리얼 다이얼로그 시퀀스 시작
        DialogManager:ShowSequence("tutorial_intro")
    end
end

function OnTutorialComplete()
    tutorialCompleted = true
    -- 1. Progress Bar 활성화
    UIManager:ActivateBeanProgress()
    -- 2. 첫 번째 콩 획득 (튜토리얼 보상)
    GameManager:AddBean(1)
end
```

---

### 5.2 모락산 (Moraksan) - 점프맵 액션

| 항목     | 내용                       |
| ------ | ------------------------ |
| **목적** | 플랫포밍 챌린지                 |
| **환경** | 높은 산 지형, 구름 발판 배열        |
| **기믹** | 구름 점프 (VR 점프 + Teleport) |

#### NPC: 모선생 (등산 마니아)

- 역할: 퀘스트 설명, 모락산 유래 전달
- 대사 키워드: "구름들 사이에 숨겨진 콩을 찾아라"

#### 오브젝트

- 구름 발판 (Collider + 점프 트리거)
- 정상 깃발 (목표 지점)
- 보물상자 (콩 획득)

#### 게임플레이 로직

```lua
-- 구름 발판 상호작용
function onTriggerEnter(other)
    if other.tag == "Player" then
        -- 점프 부스트 적용
        Player.Mine.AddMoveInput(Vector2(0, JUMP_FORCE))
    end
end

-- 낙사 처리
function onFallDetected()
    Player.Mine.TeleportPlayer(checkpointPosition, Quaternion.identity)
end
```

---

### 5.3 삼형제 바위 (Three Brothers Rock) - 퍼즐

| 항목     | 내용                       |
| ------ | ------------------------ |
| **목적** | 짝 맞추기 퍼즐                 |
| **환경** | 거대한 바위 3개, 제단(Socket) 3개 |
| **기믹** | 아이템 수집 + 올바른 배치          |

#### NPC: 보라 (아이)

- 역할: 퍼즐 힌트 제공
- 대사 키워드: "의왕 특산물로 삼형제를 배불리 해줘"

#### 수집 아이템

| 아이템    | 대응 바위 |
| ------ | ----- |
| 월암 부추  | 바위 A  |
| 청계산 벌꿀 | 바위 B  |
| 표고버섯   | 바위 C  |

#### 퍼즐 로직

```lua
local puzzleState = { A = nil, B = nil, C = nil }
local SOLUTION = { A = "Chives", B = "Honey", C = "Mushroom" }

function OnItemPlaced(rock, item)
    puzzleState[rock] = item
    CheckPuzzleSolved()
end

function CheckPuzzleSolved()
    if puzzleState.A == SOLUTION.A
       and puzzleState.B == SOLUTION.B
       and puzzleState.C == SOLUTION.C then
        -- 성공 연출
        PlayVFX("VFX_Explosion_Light")
        SpawnBean()
    end
end
```

---

### 5.4 청계사 (Cheonggyesa) - 탐색

| 항목     | 내용               |
| ------ | ---------------- |
| **목적** | 숨은 불상 찾기         |
| **환경** | 전통 사찰, 다수의 불상 배치 |
| **기믹** | 터치 탐색 (정답 불상 찾기) |

#### NPC: 혜안 스님

- 역할: 청계사 역사 설명, 퀘스트 안내
- 대사 키워드: "우담바라 전설", "불상에 빛을 밝혀라"

#### 오브젝트

- Dummy 불상 (오답)
- Target 불상 (정답) - 터치 시 황금빛 VFX

#### 탐색 로직

```lua
function OnStatueTouched(statue)
    if statue.isTarget then
        PlayVFX("VFX_Explosion_Light")
        statue:SetGlowing(true)
        targetCount = targetCount + 1
        if targetCount >= TOTAL_TARGETS then
            SpawnBean()
        end
    else
        PlaySFX("sfx_wrong")
        ShowMessage("텅 비었습니다...")
    end
end
```

---

### 5.5 하우현 성당 (Hauhyeon Church) - 정화

| 항목     | 내용                    |
| ------ | --------------------- |
| **목적** | 오염된 콩 정화              |
| **환경** | 100년 역사 성당, 한양 절충식 건축 |
| **기믹** | 성수로 검은 콩 정화           |

#### NPC: 안나 수녀님

- 역할: 성당 역사 설명, 정화 방법 안내
- 대사 키워드: "검게 변한 콩을 성수로 정화해주세요"

#### 오브젝트

- 성수병 (Holy Water) - Grabbable
- 검은 콩 (Black Bean) - 정화 대상

#### 정화 로직

```lua
function onTriggerEnter(other)
    if self.tag == "BlackBean" and other.tag == "HolyWater" then
        -- 정화 연출
        PlayVFX("VFX_Smoke_Black")  -- 검은 연기 사라짐
        self:SetMaterial(goldenMaterial)
        self.tag = "PurifiedBean"
        self.isCollectable = true
    end
end
```

---

### 5.6 백운 호수 (Baegun Lake) - 힐링 존

| 항목     | 내용             |
| ------ | -------------- |
| **목적** | 힐링/관람 (퀘스트 없음) |
| **환경** | 넓은 호수, 데크(산책로) |
| **기믹** | 없음             |

#### NPC: 찬미 & 길운 (커플 관광객)

- 역할: 백운호수 분위기 연출
- 대사 키워드: "도심 바로 옆인데 공기 다르다"

> **참고**: 백운호수는 퀘스트가 없는 휴식/힐링 구역입니다. 콩 획득 불가.

---

### 5.7 철도 박물관 (Railway Museum) - 힐링/포토존

| 항목     | 내용                      |
| ------ | ----------------------- |
| **목적** | 힐링/관람, 스크린샷 촬영 (퀘스트 없음) |
| **환경** | 철도길, 기차 전시              |
| **기믹** | 포토존 트리거                 |

#### NPC: 박 기관사 (역무원)

- 역할: 의왕 철도 역사 소개, 포토존 안내
- 대사 키워드: "우리나라 최초의 철도 특구 도시"

> **참고**: 철도 박물관은 퀘스트가 없는 힐링/포토존입니다. 콩 획득 불가.

#### 포토존 로직

```lua
function onTriggerEnter(other)
    if other.tag == "Player" then
        UI.ToastMessage("사진 찍기 좋은 곳입니다!")
        -- 카메라 UI 활성화 (선택적)
        ScreenRecording.SetOutputFileName("Railway_" .. os.date("%Y%m%d_%H%M%S"))
    end
end
```

---

## 6. NPC 목록

### 6.1 퀘스트 NPC (콩 획득 가능)

| 이름     | 위치     | 역할          | 콩           | 비주얼        |
| ------ | ------ | ----------- | ----------- | ---------- |
| 박의왕    | 메인광장   | 튜토리얼, 설화 전달 | O (튜토리얼 완료) | 이야기꾼       |
| 모선생    | 모락산    | 점프맵 퀘스트     | O           | 생활한복, 짚신   |
| 보라     | 삼형제 바위 | 퍼즐 퀘스트      | O           | 삐삐머리, 멜빵치마 |
| 혜안 스님  | 청계사    | 탐색 퀘스트      | O           | 빡빡머리, 승복   |
| 안나 수녀님 | 하우현 성당 | 정화 퀘스트      | O           | 수녀복        |

### 6.2 안내 NPC (콩 획득 불가)

| 이름    | 위치     | 역할     | 비주얼    |
| ----- | ------ | ------ | ------ |
| 박 기관사 | 철도 박물관 | 포토존 안내 | 역무원 제복 |

### 6.3 관광객 NPC

| 이름      | 위치   | 설명        |
| ------- | ---- | --------- |
| 찬미 & 길운 | 백운호수 | 데이트 커플    |
| 민수      | 메인광장 | 가족여행 온 아빠 |
| 유리      | 메인광장 | 여자 직장인    |
| 연서      | 메인광장 | 여고생       |

---

## 7. 에셋 리소스

### 7.1 환경 에셋

| 카테고리        | 에셋             | 용도        |
| ----------- | -------------- | --------- |
| Environment | Lake Pack      | 백운호수      |
| Environment | Nature Package | 숲, 나무, 바위 |
| Environment | Korean Temples | 청계사       |
| Environment | Church 3D      | 하우현 성당    |

### 7.2 프롭 에셋

| 카테고리  | 에셋               | 용도            |
| ----- | ---------------- | ------------- |
| Props | Steam Locomotive | 철도 박물관        |
| Props | Landing Net      | 뜰채 (백운호수)     |
| Props | Shiitakes        | 표고버섯 (삼형제 바위) |
| Props | Rocks            | 바위            |

### 7.3 생성형 AI 제작 에셋

| 유형        | 대상            | 방법          |
| --------- | ------------- | ----------- |
| 3D Models | 불상, 부추, 벌꿀, 콩 | Meshy AI    |
| Textures  | NPC 의상, 콩 텍스처 | Image-to-3D |

---

## 8. 성공 지표

### 8.1 필수 완료 조건

- [ ] 7개 구역 모두 탐험 가능
- [ ] 4개 퀘스트 구역 기믹 동작 (모락산, 삼형제, 청계사, 하우현)
- [ ] 콩 5개 수집 시 게임 클리어 연출 (튜토리얼 1 + 퀘스트 4)
- [ ] 모든 NPC 대화 구현
- [ ] VR/PC 양방향 플레이 지원

### 8.2 품질 지표

- 프레임 레이트: 72 FPS 이상 (VR)
- 로딩 시간: 30초 이내
- 크래시율: 1% 미만

---

## 9. 개발 참고 사항

### 9.1 Claude Code 활용 가이드

> **To Claude Code:**
> 스크립트 생성 시 아래 구조를 따르세요.

#### Managers

- `GameManager.lua`: 전체 콩 개수, 게임 클리어 조건
- `SoundManager.lua`: 구역별 BGM, SFX 재생
- `UIManager.lua`: HUD 갱신

#### Interactables

- `InteractableObject.lua`: 기본 상호작용 (클릭/그랩)
- `CollectionItem.lua`: 수집 아이템
- `ZonePuzzle.lua`: 구역별 퍼즐 로직

#### Player

- VIVEN Player Prefab 사용

### 9.2 VIVEN SDK 필수 패턴

```lua
--region Injection list
local _INJECTED_ORDER = 0
local function checkInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    assert(OBJECT, _INJECTED_ORDER .. "th object is missing")
    return OBJECT
end

---@type GameObject
TargetObject = checkInject(TargetObject)
--endregion

function awake()
    -- GetComponent 호출
end

function start()
    -- 초기 설정
end

function onEnable()
    -- 이벤트 리스너 등록
end

function onDisable()
    -- 이벤트 리스너 해제
end
```

---

## 부록 A: 용어 정의

| 용어                   | 설명                          |
| -------------------- | --------------------------- |
| VObject              | VIVEN SDK의 네트워크 동기화 기반 오브젝트 |
| VivenGrabbableModule | VR에서 잡을 수 있는 오브젝트 컴포넌트      |
| VivenLuaBehaviour    | Lua 스크립트 실행 컴포넌트            |
| 콩 (Bean)             | 게임 내 주요 수집 재화               |

## 부록 B: 참고 문서

- [VIVEN SDK Wiki](https://wiki.viven.app/developer)
- [VIVEN API Reference](https://sdkdoc.viven.app/api/SDK/TwentyOz.VivenSDK)
- [VObject 가이드](https://wiki.viven.app/developer/contents/vobject)
- [Grabbable 가이드](https://wiki.viven.app/developer/contents/grabbable)
