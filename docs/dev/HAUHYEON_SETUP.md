# 하우현 성당 퀘스트 설정 가이드

> **최종 업데이트**: 2026-01-08
>
> 하우현 성당 퀘스트 Lua 스크립트 재작성 완료 및 Unity 에디터 설정 가이드

---

## 1. 완료된 작업

### 1.1 스크립트 재작성 (삼형제 바위 패턴 적용)

모든 스크립트가 **삼형제 바위 (Three Brothers Rock)** 퀘스트와 동일한 패턴으로 재작성되었습니다.

| 파일 | 기반 패턴 | 상태 |
|------|-----------|------|
| `Items/HolyWater.lua` | CollectibleItem.lua | ✅ 완료 |
| `Items/BeanBasket.lua` | ThreeBrotherSocket.lua | ✅ 완료 |
| `Quests/HauhyeonQuest.lua` | ThreeBrothersQuest.lua | ✅ 완료 |

### 1.2 스크립트 구조

```
HolyWater (아이템)           BeanBasket (소켓)            HauhyeonQuest (퀘스트)
├── IsGrabbed()             ├── onTriggerEnter()        ├── BeanBasketObject (Injection)
├── GetItemType()           ├── onTriggerStay()         ├── ConnectSocketCallbacks()
├── PlaceInSocket()         ├── onTriggerExit()         ├── OnSocketItemPlaced()
├── HandleGrab()            ├── itemsInTrigger table    ├── OnSocketItemRemoved()
├── HandleRelease()         ├── SetCallbacks()          ├── StartQuest()
└── onPlayerEnter/Exit()    └── OnItemRemoved()         └── CompleteQuest()
```

### 1.3 작동 흐름

```
1. HauhyeonQuest.start()
   └── ConnectSocketCallbacks()
       └── BeanBasket.SetCallbacks(OnSocketItemPlaced, OnSocketItemRemoved)

2. 플레이어가 NPC와 대화 (NPCInteraction)
   └── HauhyeonQuest.StartQuest()
       └── isQuestActive = true

3. 플레이어가 HolyWater 잡음
   └── HandleGrab() → isGrabbed = true

4. HolyWater를 BeanBasket 트리거 안으로 이동
   └── onTriggerEnter() → itemsInTrigger에 등록

5. HolyWater 놓음
   └── HandleRelease() → isGrabbed = false
   └── onTriggerStay() 감지 → TryPlaceItem()
       └── HolyWater.PlaceInSocket() (스냅 위치로 이동)
       └── onItemPlacedCallback() 호출

6. HauhyeonQuest.OnSocketItemPlaced() 호출
   └── CompleteQuest(true)
       └── GameManager.AddBean(1) (콩 보상 지급)
       └── UI.ToastMessage("검은 콩이 정화되었습니다!")
```

---

## 2. Unity 에디터 설정

### 2.1 필요한 오브젝트

테스트를 위해 다음 3개 오브젝트가 씬에 필요합니다:

| 오브젝트 | 설명 | 필수 여부 |
|---------|------|----------|
| HolyWater | 성수병 (Grabbable 아이템) | ✅ 필수 |
| BeanBasket | 콩 바구니 (소켓) | ✅ 필수 |
| HauhyeonQuest | 퀘스트 관리자 | ✅ 필수 |

### 2.2 HolyWater (성수병) 설정

**GameObject 생성**: `Cube` 또는 원하는 3D 모델

**필수 컴포넌트:**

| 컴포넌트 | 설정 |
|---------|------|
| `VObject` | 네트워크 동기화용 |
| `VivenGrabbableModule` | 잡기 가능 |
| `VivenRigidbodyControlModule` | 물리 제어 |
| `VivenGrabbableRigidView` | 멀티플레이 동기화 |
| `Rigidbody` | Use Gravity: On |
| `Collider` | Is Trigger: **Off** |
| `OutlineModule` | 하이라이트 효과 (선택) |
| `VivenLuaBehaviour` | Script: **HolyWater.lua** |

**Inspector 설정:**
- VivenLuaBehaviour의 Lua Script 필드에 `HolyWater.lua` 연결

### 2.3 BeanBasket (콩 바구니) 설정

**GameObject 생성**: `Cube` 또는 바구니 모델

**필수 컴포넌트:**

| 컴포넌트 | 설정 |
|---------|------|
| `Collider` | Is Trigger: **On** ⚠️ 중요! |
| `OutlineModule` | 하이라이트 효과 (선택) |
| `VivenLuaBehaviour` | Script: **BeanBasket.lua** |

**Inspector 설정:**
- Collider의 `Is Trigger` 체크박스가 **반드시** 활성화되어야 함
- 트리거 크기를 HolyWater가 들어갈 수 있을 만큼 설정

### 2.4 HauhyeonQuest (퀘스트 관리자) 설정

**GameObject 생성**: 빈 GameObject (`Create Empty`)

**필수 컴포넌트:**

| 컴포넌트 | 설정 |
|---------|------|
| `VivenLuaBehaviour` | Script: **HauhyeonQuest.lua** |

**Inspector 필드 연결:**

| 필드명 | 연결할 오브젝트 | 설명 |
|--------|---------------|------|
| `BeanBasketObject` | BeanBasket GameObject | 콩 바구니 소켓 |

> **참고**: `BeanBasketObject`가 Inspector에서 연결되지 않아도, 씬에 "BeanBasket"이라는 이름의 오브젝트가 있으면 `GameObject.Find()`로 자동 검색됩니다.

### 2.5 NPC (안나 수녀님) 설정 - 선택사항

퀘스트를 NPC 대화로 시작하려면:

**GameObject 생성**: Capsule 또는 NPC 모델

**필수 컴포넌트:**

| 컴포넌트 | 설정 |
|---------|------|
| `Collider` | 플레이어 감지용 |
| `VivenLuaBehaviour` | Script: **NPCInteraction.lua** |

**Inspector 필드:**

| 필드명 | 값 | 설명 |
|--------|-----|------|
| `NpcId` | `"npc_hauhyeon_anna"` | NPC 식별자 |
| `DialogueSystemObject` | DialogueSystem GameObject | 대화 시스템 |
| `QuestObject` | HauhyeonQuest GameObject | 퀘스트 스크립트 |

### 2.6 기타 필요 오브젝트

| 오브젝트 | 스크립트 | 필수 여부 |
|---------|----------|----------|
| GameManager | GameManager.lua | ✅ (콩 보상용) |
| QuestManager | QuestManager.lua | 선택 (UI 표시용) |
| DialogueSystem | DialogueSystem.lua | 선택 (NPC 대화용) |

---

## 3. 테스트 방법

### 3.1 최소 테스트 (스크립트만 테스트)

NPC 없이 직접 퀘스트 시작:

1. Unity Play 모드 진입
2. Console에서 확인할 로그:
   ```
   [HauhyeonQuest] 초기화 완료
   [HauhyeonQuest] BeanBasket을 GameObject.Find로 찾음
   [HauhyeonQuest] 콩 바구니 콜백 연결 성공
   ```
3. HolyWater 잡기 (VR 컨트롤러 또는 PC 모드)
4. BeanBasket 위로 이동 후 놓기
5. 예상 로그:
   ```
   [BeanBasket] 아이템 진입 (잡힌 상태): holywater
   [BeanBasket] 아이템 놓인 상태 감지!
   [BeanBasket] 배치 완료: holywater
   [HauhyeonQuest] 퀘스트가 활성화되지 않음 - 무시
   ```

### 3.2 전체 테스트 (NPC 대화 포함)

1. NPC (안나 수녀님) 근처로 이동
2. `[E]` 키 또는 VR 컨트롤러로 대화 시작
3. 퀘스트 수락
4. 예상 로그:
   ```
   [HauhyeonQuest] 퀘스트 시작 (보상 지급: true)
   ```
5. HolyWater 잡기 → BeanBasket에 놓기
6. 예상 로그:
   ```
   [HauhyeonQuest] 소켓 Basket 업데이트 - 아이템: holywater
   [HauhyeonQuest] 퀘스트 완료!
   [HauhyeonQuest] 콩 보상 지급
   ```

### 3.3 Console 로그 확인 포인트

| 상황 | 정상 로그 | 오류 시 확인 |
|-----|----------|------------|
| 초기화 | `[HauhyeonQuest] 콩 바구니 콜백 연결 성공` | BeanBasket 오브젝트 이름/스크립트 확인 |
| 잡기 | `[HolyWater] === 성수병 잡음 ===` | VivenGrabbableModule 확인 |
| 트리거 진입 | `[BeanBasket] 아이템 진입 (잡힌 상태)` | Collider Is Trigger 확인 |
| 배치 | `[BeanBasket] 배치 완료` | 놓기 동작 확인 |
| 퀘스트 완료 | `[HauhyeonQuest] 퀘스트 완료!` | StartQuest() 호출 여부 확인 |

---

## 4. 트러블슈팅

### Q1. 콜백이 연결되지 않음

**증상**: `[HauhyeonQuest] ERROR: BeanBasketObject Injection이 nil입니다!`

**해결**:
1. HauhyeonQuest Inspector에서 `BeanBasketObject` 필드에 BeanBasket 연결
2. 또는 BeanBasket 오브젝트 이름을 정확히 `"BeanBasket"`으로 설정

### Q2. 트리거가 감지되지 않음

**증상**: `[BeanBasket] 아이템 진입` 로그 없음

**해결**:
1. BeanBasket의 Collider → `Is Trigger` 체크
2. HolyWater에 Collider + Rigidbody 있는지 확인
3. 두 오브젝트가 같은 레이어에 있는지 확인

### Q3. 잡히지 않은 상태로 진입 무시됨

**증상**: `[BeanBasket] 아이템이 잡히지 않은 상태로 진입 - 무시`

**설명**: 이것은 정상 동작입니다. 성수가 굴러서 들어온 경우를 무시합니다.
**해결**: 성수를 **손으로 잡은 상태**에서 바구니 안으로 이동해야 합니다.

### Q4. 퀘스트가 활성화되지 않음

**증상**: `[HauhyeonQuest] 퀘스트가 활성화되지 않음 - 무시`

**해결**:
1. NPC와 대화하여 퀘스트 수락
2. 또는 직접 테스트: Console에서 `HauhyeonQuest.StartQuest(true, nil)` 호출

### Q5. 콩 보상이 지급되지 않음

**증상**: `[HauhyeonQuest] GameManager가 없어 콩을 지급할 수 없습니다!`

**해결**:
1. 씬에 "GameManager"라는 이름의 오브젝트 생성
2. GameManager.lua 스크립트 추가

---

## 5. 삼형제 바위와의 차이점

| 항목 | 삼형제 바위 | 하우현 성당 |
|-----|------------|------------|
| 소켓 수 | 3개 (A, B, C) | **1개** (Basket) |
| 아이템 수 | 3개 (부추, 꿀, 버섯) | **1개** (성수) |
| 검증 방식 | ItemType 매칭 (각 소켓별 정답) | 항상 정답 (holywater 하나뿐) |
| 완료 조건 | 3개 모두 정답 배치 | **1회 배치** |
| 스크립트명 | CollectibleItem + ThreeBrotherSocket | HolyWater + BeanBasket |

---

## 6. 관련 파일

```
Assets/01. Scripts/
├── Items/
│   ├── HolyWater.lua      # 성수병 아이템
│   └── BeanBasket.lua     # 콩 바구니 소켓
├── Quests/
│   └── HauhyeonQuest.lua  # 퀘스트 관리
└── NPCs/
    └── NPCInteraction.lua # NPC 대화 (quest_hauhyeon 매핑 포함)
```

---

## 7. 변경 이력

| 날짜 | 내용 |
|------|------|
| 2026-01-08 | 삼형제 바위 패턴으로 전체 재작성 |
| 2026-01-08 | SetCallbacks() 콜백 시스템 적용 |
| 2026-01-08 | itemsInTrigger 테이블 패턴 적용 |
