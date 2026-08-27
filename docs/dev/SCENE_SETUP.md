# TestScene 구성 가이드

이 문서는 프로토타입 게임 루프를 테스트하기 위한 Unity 씬 구성 가이드입니다.

## 📋 목차

1. [새 씬 생성](#1-새-씬-생성)
2. [GameManager 설정](#2-gamemanager-설정)
3. [DialogueSystem + UI 구성](#3-dialoguesystem--ui-구성)
4. [QuestManager + UI 구성](#4-questmanager--ui-구성)
5. [NPC 설정](#5-npc-설정)
6. [불상 설정](#6-불상-설정)
7. [환경 설정](#7-환경-설정)
8. [최종 체크리스트](#8-최종-체크리스트)

---

## 1. 새 씬 생성

### 1-1. 씬 생성
```
Unity Editor 메뉴:
File → New Scene → Basic (Built-in) 또는 URP
File → Save As → Assets/00. Scenes/TestScene.unity
```

---

## 2. GameManager 설정

### 2-1. GameObject 생성
```
Hierarchy 우클릭 → Create Empty
이름: "GameManager"
```

### 2-2. 컴포넌트 추가
```
Inspector:
1. Add Component → VivenLuaBehaviour
   - Lua Script: GameManager.lua 선택

2. Add Component → VivenCustomSyncView
```

**완료 확인:**
- [ ] GameManager GameObject 존재
- [ ] VivenLuaBehaviour 컴포넌트 추가
- [ ] GameManager.lua 연결
- [ ] VivenCustomSyncView 컴포넌트 추가

---

## 3. DialogueSystem + UI 구성

### 3-1. DialogueSystem GameObject
```
Hierarchy 우클릭 → Create Empty
이름: "DialogueSystem"

Add Component → VivenLuaBehaviour
  - Lua Script: DialogueSystem.lua 선택
```

### 3-2. DialogueCanvas (자식)
```
DialogueSystem 선택 → 우클릭 → UI → Canvas
이름: "DialogueCanvas"

Inspector - Canvas:
  - Render Mode: Screen Space - Overlay

Inspector - Canvas Scaler:
  - UI Scale Mode: Scale With Screen Size
  - Reference Resolution: 1920 x 1080
```

### 3-3. DialoguePanel (DialogueCanvas의 자식)
```
DialogueCanvas 선택 → 우클릭 → UI → Image
이름: "DialoguePanel"

Inspector - Image:
  - Color: RGBA(0, 0, 0, 200) - 반투명 검은색

Inspector - RectTransform:
  - Anchor Presets: Bottom (Shift+Alt 클릭으로 Position 함께 설정)
  - Height: 200
  - Left: 0, Right: 0

Add Component → Button
  - Transition: None
  - Navigation: None
```

### 3-4. NpcNameText (DialoguePanel의 자식)
```
DialoguePanel 선택 → 우클릭 → UI → Text - TextMeshPro
⚠️ 처음이면 "Import TMP Essentials" 버튼 클릭

이름: "NpcNameText"

Inspector - TextMeshPro - Text Input:
  - Text: "NPC 이름"
  - Font Size: 28
  - Vertex Color: Yellow (255, 255, 0, 255)

Inspector - TextMeshPro - Font Style:
  - Font Style: Bold

Inspector - TextMeshPro - Alignment:
  - Alignment: Left, Top

Inspector - RectTransform:
  - Anchor: Top-Left
  - Pos X: 30, Pos Y: -30
  - Width: 300, Height: 40
```

### 3-5. DialogueText (DialoguePanel의 자식)
```
DialoguePanel 선택 → 우클릭 → UI → Text - TextMeshPro
이름: "DialogueText"

Inspector - TextMeshPro:
  - Text: "대화 내용이 여기에 표시됩니다..."
  - Font Size: 24
  - Vertex Color: White
  - Alignment: Left, Top

Inspector - TextMeshPro - Extra Settings:
  - Wrapping: Enabled

Inspector - RectTransform:
  - Anchor: Stretch-Stretch (좌상단에서 우하단 아이콘)
  - Left: 30, Right: 30
  - Top: 80, Bottom: 50
```

### 3-6. ContinueHint (DialoguePanel의 자식)
```
DialoguePanel 선택 → 우클릭 → UI → Text - TextMeshPro
이름: "ContinueHint"

Inspector - TextMeshPro:
  - Text: "스페이스바 또는 클릭으로 계속..."
  - Font Size: 18
  - Vertex Color: Gray (180, 180, 180, 255)
  - Alignment: Right, Bottom

Inspector - RectTransform:
  - Anchor: Bottom-Right
  - Pos X: -30, Pos Y: 20
  - Width: 400, Height: 30
```

### 3-7. ChoicePanel (DialogueCanvas의 자식)
```
DialogueCanvas 선택 → 우클릭 → UI → Image
이름: "ChoicePanel"

Inspector - Image:
  - Color: RGBA(128, 128, 128, 150) - 반투명 회색

Inspector - RectTransform:
  - Anchor: Center
  - Pos X: 0, Pos Y: 0
  - Width: 600, Height: 100

⚠️ CRITICAL: Inspector 최상단에서 GameObject Active 체크 해제!
```

### 3-8. AcceptButton (ChoicePanel의 자식)
```
ChoicePanel 선택 → 우클릭 → UI → Button - TextMeshPro
이름: "AcceptButton"

Inspector - Button:
  - Navigation: None

Inspector - Image (Button 배경):
  - Color: Green (0, 200, 0, 255)

Inspector - RectTransform:
  - Pos X: -150, Pos Y: 0
  - Width: 200, Height: 60

자식 "Text (TMP)" GameObject 선택:
  - Text: "수락"
  - Font Size: 28
  - Vertex Color: White
  - Alignment: Center, Middle
```

### 3-9. DeclineButton (ChoicePanel의 자식)
```
ChoicePanel 선택 → 우클릭 → UI → Button - TextMeshPro
이름: "DeclineButton"

Inspector - Button:
  - Navigation: None

Inspector - Image:
  - Color: Red (200, 0, 0, 255)

Inspector - RectTransform:
  - Pos X: 150, Pos Y: 0
  - Width: 200, Height: 60

자식 "Text (TMP)" GameObject 선택:
  - Text: "거절"
  - Font Size: 28
  - Vertex Color: White
  - Alignment: Center, Middle
```

### 3-10. DialogueSystem Inspector 연결 ⭐

```
DialogueSystem GameObject 선택 → Inspector → VivenLuaBehaviour

드래그 앤 드롭으로 연결:
✓ Dialogue Panel: DialoguePanel 드래그
✓ Choice Panel: ChoicePanel 드래그
✓ Npc Name Text: NpcNameText 드래그
✓ Dialogue Text: DialogueText 드래그
✓ Continue Hint: ContinueHint 드래그
✓ Accept Button: AcceptButton 드래그
✓ Decline Button: DeclineButton 드래그
```

### 3-11. DialoguePanel Button 이벤트 연결 ⭐

```
DialoguePanel 선택 → Inspector → Button 컴포넌트

On Click () 영역:
  1. "+" 버튼 클릭
  2. None (Object) 필드에 DialogueSystem GameObject 드래그
  3. 함수 드롭다운: DialogueSystem → OnPanelClicked() 선택
```

**완료 확인:**
- [ ] DialogueSystem GameObject 존재
- [ ] DialogueCanvas 생성
- [ ] DialoguePanel 생성 (Button 컴포넌트 포함)
- [ ] NpcNameText, DialogueText, ContinueHint 생성
- [ ] ChoicePanel 생성 (Active 해제!)
- [ ] AcceptButton, DeclineButton 생성
- [ ] DialogueSystem Inspector 7개 필드 모두 연결
- [ ] DialoguePanel Button OnClick 이벤트 연결

---

## 4. QuestManager + UI 구성

### 4-1. QuestManager GameObject
```
Hierarchy 우클릭 → Create Empty
이름: "QuestManager_Cheonggyesa"

Add Component → VivenLuaBehaviour
  - Lua Script: CheonggeyesaQuest.lua 선택
```

### 4-2. QuestCanvas (자식)
```
QuestManager_Cheonggyesa 선택 → 우클릭 → UI → Canvas
이름: "QuestCanvas"

Inspector - Canvas:
  - Render Mode: Screen Space - Overlay

Inspector - Canvas Scaler:
  - UI Scale Mode: Scale With Screen Size
  - Reference Resolution: 1920 x 1080
```

### 4-3. QuestPanel (QuestCanvas의 자식)
```
QuestCanvas 선택 → 우클릭 → UI → Image
이름: "QuestPanel"

Inspector - Image:
  - Color: RGBA(0, 100, 200, 180) - 반투명 파란색

Inspector - RectTransform:
  - Anchor: Top-Right
  - Pos X: -20, Pos Y: -20
  - Width: 300, Height: 150

⚠️ CRITICAL: Inspector 최상단에서 GameObject Active 체크 해제!
```

### 4-4. TitleText (QuestPanel의 자식)
```
QuestPanel → 우클릭 → UI → Text - TextMeshPro
이름: "TitleText"

Inspector - TextMeshPro:
  - Text: "숨은 불상 찾기"
  - Font Size: 26
  - Font Style: Bold
  - Vertex Color: White
  - Alignment: Center, Top

Inspector - RectTransform:
  - Anchor: Top-Stretch (상단 중앙)
  - Pos Y: -20
  - Height: 40
  - Left: 10, Right: 10
```

### 4-5. HintText (QuestPanel의 자식)
```
QuestPanel → 우클릭 → UI → Text - TextMeshPro
이름: "HintText"

Inspector - TextMeshPro:
  - Text: "진짜 불상을 찾으세요"
  - Font Size: 18
  - Vertex Color: White
  - Alignment: Center, Middle

Inspector - RectTransform:
  - Anchor: Middle-Stretch (중앙)
  - Pos Y: 0
  - Height: 50
  - Left: 10, Right: 10
```

### 4-6. StatusText (QuestPanel의 자식)
```
QuestPanel → 우클릭 → UI → Text - TextMeshPro
이름: "StatusText"

Inspector - TextMeshPro:
  - Text: "" (빈 문자열)
  - Font Size: 20
  - Vertex Color: Yellow
  - Alignment: Center, Bottom

Inspector - RectTransform:
  - Anchor: Bottom-Stretch (하단)
  - Pos Y: 20
  - Height: 30
  - Left: 10, Right: 10
```

### 4-7. CheonggeyesaQuest Inspector 연결 ⭐

```
QuestManager_Cheonggyesa 선택 → Inspector → VivenLuaBehaviour

드래그 앤 드롭:
✓ Quest Panel: QuestPanel 드래그
✓ Title Text: TitleText 드래그
✓ Hint Text: HintText 드래그
✓ Status Text: StatusText 드래그
```

**완료 확인:**
- [ ] QuestManager_Cheonggyesa GameObject 존재
- [ ] QuestCanvas 생성
- [ ] QuestPanel 생성 (Active 해제!)
- [ ] TitleText, HintText, StatusText 생성
- [ ] CheonggeyesaQuest Inspector 4개 필드 모두 연결

---

## 5. NPC 설정

### 5-1. NPC GameObject 생성
```
Hierarchy 우클릭 → 3D Object → Capsule
이름: "NPC_Monk"

Inspector - Transform:
  - Position: (0, 1, 5)
  - Rotation: (0, 0, 0)
  - Scale: (1, 1, 1)
```

### 5-2. 컴포넌트 추가
```
1. Add Component → VivenLuaBehaviour
   - Lua Script: NPCInteraction.lua 선택

2. Add Component → OutlineModule
   - Outline Mode: OutlineAll
   - Outline Color: Yellow
   - Outline Width: 5

3. Capsule Collider (이미 있음) 설정:
   - Is Trigger: ✓ 체크
   - Radius: 2
   - Height: 2

4. Add Component → VObject
```

### 5-3. NPCInteraction Inspector 연결 ⭐

```
NPC_Monk 선택 → Inspector → VivenLuaBehaviour

입력 및 드래그:
✓ Npc Id: "npc_cheonggyesa_monk" (정확히 입력!)
✓ Dialogue System Object: DialogueSystem GameObject 드래그
✓ Quest Object: QuestManager_Cheonggyesa GameObject 드래그
```

**완료 확인:**
- [ ] NPC_Monk GameObject 존재
- [ ] Position (0, 1, 5)
- [ ] VivenLuaBehaviour + NPCInteraction.lua
- [ ] OutlineModule 추가
- [ ] Capsule Collider Is Trigger 체크
- [ ] VObject 컴포넌트 추가
- [ ] Npc Id: `"npc_cheonggyesa_monk"` 입력
- [ ] Dialogue System Object 연결
- [ ] Quest Object 연결

---

## 6. 불상 설정

### 6-1. Statue_1 (오답)
```
Hierarchy 우클릭 → 3D Object → Cube
이름: "Statue_1"

Inspector - Transform:
  - Position: (-3, 0.5, 2)
  - Rotation: (0, 0, 0)
  - Scale: (0.5, 1, 0.5)

Add Component → VivenLuaBehaviour
  - Lua Script: StatueInteractable.lua 선택

Add Component → OutlineModule
  - Outline Mode: OutlineAll
  - Outline Color: White
  - Outline Width: 5

Box Collider (이미 있음) 설정:
  - Is Trigger: ✓ 체크
  - Size: (1.2, 1.2, 1.2)
```

**Statue_1 Inspector 설정:**
```
VivenLuaBehaviour:
✓ Is Target: false (체크 해제!) ← 오답 불상
```

### 6-2. Statue_2 (정답) ⭐⭐⭐
```
Statue_1을 복제: Ctrl+D
이름: "Statue_2"

Inspector - Transform:
  - Position: (0, 0.5, 2)
```

**Statue_2 Inspector 설정:**
```
VivenLuaBehaviour:
✓ Is Target: true (체크!) ← ⭐⭐⭐ 정답 불상!
```

### 6-3. Statue_3 (오답)
```
Statue_1을 복제: Ctrl+D
이름: "Statue_3"

Inspector - Transform:
  - Position: (3, 0.5, 2)
```

**Statue_3 Inspector 설정:**
```
VivenLuaBehaviour:
✓ Is Target: false (체크 해제!) ← 오답 불상
```

**완료 확인:**
- [ ] Statue_1 생성 (Position: -3, 0.5, 2, Is Target: false)
- [ ] Statue_2 생성 (Position: 0, 0.5, 2, Is Target: **true**)
- [ ] Statue_3 생성 (Position: 3, 0.5, 2, Is Target: false)
- [ ] 모든 불상 Collider Is Trigger 체크
- [ ] 모든 불상 VivenLuaBehaviour + StatueInteractable.lua
- [ ] 모든 불상 OutlineModule 추가

---

## 7. 환경 설정

### 7-1. Ground
```
Hierarchy → 3D Object → Plane
이름: "Ground"

Transform:
  - Position: (0, 0, 0)
  - Rotation: (0, 0, 0)
  - Scale: (10, 1, 10)
```

### 7-2. Camera 조정
```
Main Camera (이미 존재):
Transform:
  - Position: (0, 5, -10)
  - Rotation: (30, 0, 0)
  - Scale: (1, 1, 1)
```

### 7-3. Lighting
```
Directional Light (이미 존재):
Transform:
  - Rotation: (50, -30, 0)
```

**완료 확인:**
- [ ] Ground 생성 (Scale: 10, 1, 10)
- [ ] Main Camera Position/Rotation 조정
- [ ] Directional Light 존재

---

## 8. 최종 체크리스트

### ⚠️ Critical 항목
- [ ] **ChoicePanel Active 체크 해제** (초기 비활성)
- [ ] **QuestPanel Active 체크 해제** (초기 비활성)
- [ ] **NPC Collider Is Trigger 체크**
- [ ] **불상 Colliders Is Trigger 체크** (3개 모두)
- [ ] **Statue_2 Is Target = true** (정답!)
- [ ] **DialoguePanel Button 컴포넌트 추가**
- [ ] **DialoguePanel Button OnClick 이벤트 연결**

### Inspector 연결 확인
- [ ] **DialogueSystem** 7개 필드 연결
  - Dialogue Panel
  - Choice Panel
  - Npc Name Text
  - Dialogue Text
  - Continue Hint
  - Accept Button
  - Decline Button

- [ ] **CheonggeyesaQuest** 4개 필드 연결
  - Quest Panel
  - Title Text
  - Hint Text
  - Status Text

- [ ] **NPCInteraction** 3개 필드 설정
  - Npc Id: `"npc_cheonggyesa_monk"`
  - Dialogue System Object
  - Quest Object

### GameObject 이름 정확성
- [ ] **GameManager** (정확히)
- [ ] **QuestManager_Cheonggyesa** (정확히)
- [ ] **DialogueSystem** (정확히)

### Hierarchy 구조 확인
```
TestScene
├─ GameManager
├─ DialogueSystem
│   └─ DialogueCanvas
│       ├─ DialoguePanel
│       │   ├─ NpcNameText
│       │   ├─ DialogueText
│       │   └─ ContinueHint
│       └─ ChoicePanel (Active: false)
│           ├─ AcceptButton
│           └─ DeclineButton
├─ QuestManager_Cheonggyesa
│   └─ QuestCanvas
│       └─ QuestPanel (Active: false)
│           ├─ TitleText
│           ├─ HintText
│           └─ StatusText
├─ NPC_Monk
├─ Statue_1
├─ Statue_2
├─ Statue_3
├─ Ground
├─ Main Camera
└─ Directional Light
```

---

## 🎉 완료!

모든 체크리스트 항목을 확인했다면 씬 구성이 완료되었습니다!

**다음 단계:**
- [테스트 가이드](./TESTING_GUIDE.md)를 참고하여 프로토타입 테스트 진행
- 문제 발생 시 [트러블슈팅 가이드](./TROUBLESHOOTING.md) 참조

---

## 📝 선택사항: Hierarchy 정리

가독성을 위해 빈 GameObject로 그룹화:

```
NPCs (Create Empty)
└─ NPC_Monk

Statues (Create Empty)
├─ Statue_1
├─ Statue_2
└─ Statue_3

Environment (Create Empty)
├─ Ground
└─ Directional Light
```

그룹화 방법:
1. Hierarchy 우클릭 → Create Empty
2. 이름 지정 (예: "NPCs")
3. 해당 GameObject들을 드래그하여 자식으로 이동

---

## 📝 부록: 튜토리얼 NPC 설정 (입구 구역)

> **참고**: 이 섹션은 입구 구역의 튜토리얼 NPC "박의왕" 설정을 위한 가이드입니다.

### 박의왕 NPC 특수 설정

박의왕은 **튜토리얼 전용 NPC**로, 일반 NPC와 다른 동작을 합니다:

| 구분 | 일반 NPC | 박의왕 (튜토리얼) |
|------|----------|------------------|
| 대화 시작 | E 키 입력 필요 | **자동 시작** (접근 시) |
| 트리거 | onTriggerStay + 입력 | **onTriggerEnter** |
| 대화 스킵 | 가능 | 불가능 (첫 대화 필수) |
| 완료 효과 | 퀘스트 시작 | **Progress Bar 활성화** |

### NPC_ParkUiwang GameObject 설정

```
Hierarchy 우클릭 → 3D Object → Capsule
이름: "NPC_ParkUiwang"

Inspector - Transform:
  - Position: (입구 광장 중앙)
  - Rotation: (0, 0, 0)
  - Scale: (1, 1, 1)

Add Component → VivenLuaBehaviour
  - Lua Script: TutorialNPCInteraction.lua 선택

Add Component → OutlineModule
  - Outline Mode: OutlineAll
  - Outline Color: Yellow
  - Outline Width: 5

Capsule Collider 설정:
  - Is Trigger: ✓ 체크
  - Radius: 3  ← 일반 NPC보다 넓은 범위 (자동 대화 시작용)
  - Height: 2

Add Component → VObject
```

### TutorialNPCInteraction Inspector 연결

```
NPC_ParkUiwang 선택 → Inspector → VivenLuaBehaviour

입력 및 드래그:
✓ Npc Id: "npc_tutorial_parkuiwang"
✓ Dialogue System Object: DialogueSystem GameObject 드래그
✓ UI Manager Object: UIManager GameObject 드래그 (Progress Bar 활성화용)
```

### Progress Bar 활성화 플로우

```
1. 플레이어가 박의왕에게 접근
   ↓
2. onTriggerEnter → 자동 대화 시작
   ↓
3. 튜토리얼 대화 진행 (스킵 불가)
   ↓
4. 대화 완료 → OnTutorialComplete()
   ↓
5. UIManager.ActivateBeanProgress() 호출
   ↓
6. 콩 Progress Bar UI 활성화 (페이드 인)
   ↓
7. Room.SetRoomProp("Tutorial_Completed", "true")
```

### ⚠️ 주의사항

- **Progress Bar는 튜토리얼 완료 전까지 숨김 상태**입니다.
- 박의왕과의 대화를 완료해야만 Progress Bar가 활성화됩니다.
- 멀티플레이어 환경에서는 각 플레이어별로 튜토리얼 완료 상태를 관리해야 합니다.
