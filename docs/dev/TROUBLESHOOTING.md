# 트러블슈팅 가이드

이 문서는 프로토타입 개발 중 발생할 수 있는 문제와 해결 방법을 정리합니다.

## 📋 목차

1. [일반적인 문제](#1-일반적인-문제)
2. [대화 시스템 문제](#2-대화-시스템-문제)
3. [퀘스트 시스템 문제](#3-퀘스트-시스템-문제)
4. [NPC 문제](#4-npc-문제)
5. [불상 문제](#5-불상-문제)
6. [UI 문제](#6-ui-문제)
7. [스크립트 에러](#7-스크립트-에러)
8. [성능 문제](#8-성능-문제)

---

## 1. 일반적인 문제

### 1-1. Play 시 아무것도 작동하지 않음

**증상:**
- 콘솔에 메시지 없음
- 게임이 시작되지 않음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| GameManager 없음 | Hierarchy에 "GameManager" GameObject 추가 |
| VivenLuaBehaviour 없음 | GameManager에 컴포넌트 추가 |
| GameManager.lua 미연결 | Inspector에서 Lua Script 선택 |
| VivenCustomSyncView 없음 | 컴포넌트 추가 |

**확인 방법:**
```
1. Hierarchy에서 "GameManager" 검색
2. Inspector에서 VivenLuaBehaviour 확인
3. Lua Script가 GameManager.lua인지 확인
4. VivenCustomSyncView 컴포넌트 존재 확인
```

---

### 1-2. 콘솔에 "XthObject is missing" 에러

**증상:**
```
LuaException: 1th object is missing
```

**원인:**
- Inspector에서 필수 필드가 연결되지 않음
- checkInject() 함수가 null 체크 중 실패

**해결:**
```
1. 에러 메시지의 숫자 확인 (몇 번째 필드인지)
2. 해당 스크립트의 Injection 필드 순서 확인
3. Inspector에서 누락된 필드 연결
```

**스크립트별 필드 순서:**

DialogueSystem.lua:
```
1. DialoguePanel
2. ChoicePanel
3. NpcNameText
4. DialogueText
5. ContinueHint (Nullable)
6. AcceptButton
7. DeclineButton
```

NPCInteraction.lua:
```
1. NpcId
2. DialogueSystemObject
3. QuestObject (Nullable)
```

CheonggeyesaQuest.lua:
```
1. QuestPanel
2. TitleText
3. HintText
4. StatusText (Nullable)
```

---

### 1-3. GameObject.Find() 실패

**증상:**
```
LuaException: attempt to index a nil value
```

**원인:**
- Find()로 찾는 GameObject 이름이 다름
- GameObject가 비활성화 상태 (Find는 비활성 오브젝트 못 찾음)

**해결:**

| 찾는 이름 | 정확한 이름 |
|----------|------------|
| GameManager | GameManager |
| QuestManager_Cheonggyesa | QuestManager_Cheonggyesa |

**확인 방법:**
```
1. Hierarchy에서 정확한 이름 복사
2. 대소문자, 공백, 언더스코어 정확히 일치
3. 오브젝트 Active 상태 확인
```

---

## 2. 대화 시스템 문제

### 2-1. 대화창이 표시되지 않음

**증상:**
- E 키를 눌러도 대화창 없음
- 콘솔에 에러 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| DialoguePanel 미연결 | DialogueSystem Inspector 확인 |
| DialogueCanvas 비활성 | Canvas Active 체크 확인 |
| DialoguePanel Active가 false인 상태로 시작 | 초기 Active는 false여야 하지만 스크립트가 활성화해야 함 |

**확인 방법:**
```
1. DialogueSystem → Inspector → 모든 필드 연결 확인
2. Play 중 DialoguePanel Active 상태 확인
3. 콘솔에서 "[DialogueSystem] 대화 시작" 메시지 확인
```

---

### 2-2. 타이핑 효과가 없음

**증상:**
- 대화 텍스트가 한 번에 모두 표시됨
- 타이핑 애니메이션 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| DialogueText TMP 컴포넌트 못 찾음 | DialogueText에 TMP_Text 컴포넌트 확인 |
| 코루틴 시작 실패 | 콘솔 에러 확인 |

**확인 방법:**
```
1. DialogueText GameObject에 TextMeshPro - Text (UI) 컴포넌트 있는지 확인
2. 콘솔에서 에러 확인
3. DialogueSystem.lua의 TypeText() 함수 확인
```

---

### 2-3. 스페이스바/클릭이 안됨

**증상:**
- 스페이스바를 눌러도 대화가 진행되지 않음
- 패널 클릭해도 반응 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| DialoguePanel에 Button 없음 | Button 컴포넌트 추가 |
| Button OnClick 미연결 | OnPanelClicked 함수 연결 |
| EventSystem 없음 | Hierarchy에 EventSystem 확인 |

**확인 방법:**
```
1. DialoguePanel → Inspector → Button 컴포넌트 확인
2. Button → On Click () → DialogueSystem.OnPanelClicked 연결 확인
3. Hierarchy에 EventSystem 존재 확인
```

---

### 2-4. 선택지가 표시되지 않음

**증상:**
- 4개 대사 완료 후 선택지 없음
- 바로 대화 종료

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| ChoicePanel 미연결 | DialogueSystem Inspector 확인 |
| showChoice가 false | DialogueData.lua에서 showChoice = true 확인 |

**확인 방법:**
```
1. DialogueData.lua에서 npc_cheonggyesa_monk의 showChoice = true 확인
2. DialogueSystem Inspector에서 Choice Panel 연결 확인
3. ChoicePanel이 Play 중 활성화되는지 확인
```

---

## 3. 퀘스트 시스템 문제

### 3-1. 퀘스트 UI가 표시되지 않음

**증상:**
- 수락 후 퀘스트 UI 없음
- 우상단에 아무것도 안 보임

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| QuestPanel 미연결 | CheonggeyesaQuest Inspector 확인 |
| QuestCanvas 비활성 | Canvas Active 확인 |
| QuestPanel 초기 Active가 true | 초기에는 false여야 함 |

**확인 방법:**
```
1. QuestManager_Cheonggyesa → Inspector → 4개 필드 연결 확인
2. QuestCanvas가 Play 중 활성 상태인지 확인
3. 콘솔에서 "[CheonggeyesaQuest] 퀘스트 시작" 메시지 확인
```

---

### 3-2. 콩이 지급되지 않음

**증상:**
- 정답 불상 찾아도 콩 카운트 안됨
- 토스트 메시지 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| GameManager 없음 | "GameManager" GameObject 존재 확인 |
| GameManager.lua 미연결 | VivenLuaBehaviour 확인 |
| AddBean 함수 호출 안됨 | 콘솔 메시지 확인 |

**확인 방법:**
```
1. Hierarchy에서 "GameManager" 검색
2. 콘솔에서 "[GameManager] 콩 획득" 메시지 확인
3. CheonggeyesaQuest.lua의 CompleteQuest 함수 확인
```

---

## 4. NPC 문제

### 4-1. NPC Outline이 표시되지 않음

**증상:**
- NPC에 접근해도 Outline 없음
- 상호작용 안내 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| OutlineModule 없음 | NPC에 컴포넌트 추가 |
| Collider Is Trigger 미체크 | Capsule Collider 설정 확인 |
| Collider Radius가 작음 | Radius 2 이상으로 설정 |
| VObject 없음 | VObject 컴포넌트 추가 |

**확인 방법:**
```
1. NPC_Monk → Inspector → OutlineModule 확인
2. Capsule Collider → Is Trigger ✓ 확인
3. Capsule Collider → Radius: 2 확인
4. VObject 컴포넌트 존재 확인
```

---

### 4-2. E 키로 대화가 시작되지 않음

**증상:**
- Outline은 보이지만 E 키 무반응
- 토스트 메시지만 표시됨

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| NPCInteraction.lua 미연결 | VivenLuaBehaviour 확인 |
| DialogueSystemObject 미연결 | Inspector에서 연결 |
| NpcId 미입력 | 정확한 ID 입력 |

**확인 방법:**
```
1. NPC_Monk → VivenLuaBehaviour → NPCInteraction.lua 확인
2. Dialogue System Object 필드에 DialogueSystem 연결 확인
3. Npc Id: "npc_cheonggyesa_monk" 정확히 입력 확인
```

---

### 4-3. NpcId 관련 에러

**증상:**
```
[NPCInteraction] 대화 데이터 없음: [잘못된ID]
```

**원인:**
- NpcId가 DialogueData.lua에 정의된 ID와 다름

**해결:**
```
1. NPCInteraction Inspector에서 Npc Id 확인
2. DialogueData.lua에서 정확한 키 확인
3. 정확히 일치하도록 수정

정확한 ID:
- npc_cheonggyesa_monk (청계사 스님)
```

---

## 5. 불상 문제

### 5-1. 불상 Outline이 표시되지 않음

**증상:**
- 불상에 접근해도 Outline 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| OutlineModule 없음 | 컴포넌트 추가 |
| Box Collider Is Trigger 미체크 | Is Trigger 체크 |
| StatueInteractable.lua 미연결 | VivenLuaBehaviour 확인 |

---

### 5-2. 불상 조사가 안됨

**증상:**
- E 키 눌러도 아무 반응 없음
- 토스트 메시지 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| QuestManager_Cheonggyesa 못 찾음 | GameObject 이름 정확히 확인 |
| CheonggeyesaQuest.lua 미연결 | VivenLuaBehaviour 확인 |
| 퀘스트 미활성화 | 먼저 NPC에서 퀘스트 수락 |

**확인 방법:**
```
1. Hierarchy에서 "QuestManager_Cheonggyesa" 이름 정확히 확인
2. StatueInteractable.lua의 start() 함수에서 Find 확인
3. 퀘스트 수락 후 테스트
```

---

### 5-3. 모든 불상이 정답으로 판정됨

**증상:**
- 어떤 불상을 조사해도 "진짜 불상 찾았습니다"

**원인:**
- 모든 불상의 IsTarget이 true로 설정됨

**해결:**
```
정확한 설정:
- Statue_1: Is Target = false (체크 해제)
- Statue_2: Is Target = true (체크!)
- Statue_3: Is Target = false (체크 해제)

Statue_2만 true!
```

---

### 5-4. 정답 불상이 황금색으로 안 변함

**증상:**
- 정답 판정은 되지만 색상 변화 없음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| Renderer 없음 | Cube에 MeshRenderer 확인 |
| Material 없음 | Default Material 할당 |

**확인 방법:**
```
1. Statue_2 → MeshRenderer 컴포넌트 확인
2. Materials → Element 0에 Material 존재 확인
3. 콘솔에서 "[CheonggeyesaQuest] 황금빛 효과 적용" 메시지 확인
```

---

## 6. UI 문제

### 6-1. 버튼 클릭이 안됨

**증상:**
- 수락/거절 버튼 클릭 무반응

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| EventSystem 없음 | Hierarchy에 추가 |
| Button Interactable 해제됨 | Interactable 체크 |
| Canvas Raycast Target 해제됨 | Image → Raycast Target 체크 |
| 다른 UI가 위에 있음 | Canvas Sorting Order 확인 |

**확인 방법:**
```
1. Hierarchy → UI → EventSystem 존재 확인
2. AcceptButton/DeclineButton → Button → Interactable ✓
3. Image → Raycast Target ✓
4. Canvas Sorting Order 확인
```

---

### 6-2. 텍스트가 보이지 않음

**증상:**
- UI 요소는 있지만 텍스트가 안 보임

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| TMP Font 없음 | TMP Essentials Import |
| Font Size가 0 | Font Size 조정 |
| Color Alpha가 0 | Color Alpha 255로 설정 |
| RectTransform 크기가 0 | Width/Height 확인 |

**확인 방법:**
```
1. TextMeshPro → Font Asset 존재 확인
2. Font Size > 0 확인
3. Vertex Color Alpha = 255 확인
4. RectTransform Width/Height > 0 확인
```

---

### 6-3. UI가 화면을 벗어남

**증상:**
- UI 요소가 잘리거나 보이지 않음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| Anchor 설정 잘못됨 | 올바른 Anchor 선택 |
| Canvas Scaler 설정 오류 | Scale With Screen Size 확인 |
| Position 값 잘못됨 | Position 조정 |

**권장 설정:**
```
Canvas Scaler:
- UI Scale Mode: Scale With Screen Size
- Reference Resolution: 1920 x 1080
- Match: 0.5

DialoguePanel:
- Anchor: Bottom Stretch
- Height: 200

QuestPanel:
- Anchor: Top-Right
- Pos X: -20, Pos Y: -20
```

---

## 7. 스크립트 에러

### 7-1. "attempt to index a nil value"

**증상:**
```
LuaException: attempt to index a nil value (field 'xxx')
```

**원인:**
- 해당 변수가 nil인데 속성에 접근 시도
- Inspector 연결 미완료
- GetComponent 실패

**해결:**
```
1. 에러 메시지에서 파일명과 줄 번호 확인
2. 해당 줄에서 사용하는 변수 확인
3. 해당 변수가 nil이 아닌지 확인
4. Inspector 연결 또는 GetComponent 확인
```

---

### 7-2. "attempt to call a nil value"

**증상:**
```
LuaException: attempt to call a nil value (method 'xxx')
```

**원인:**
- 해당 함수가 존재하지 않음
- GetLuaComponent 실패

**해결:**
```
1. 에러 메시지에서 메서드 이름 확인
2. 해당 스크립트에 함수 정의 확인
3. GetLuaComponent로 가져온 객체가 nil인지 확인
4. 스크립트 이름 정확히 확인
```

---

### 7-3. "module 'xxx' not found"

**증상:**
```
LuaException: module 'DialogueData' not found
```

**원인:**
- ImportLuaScript 실패
- 파일명 또는 경로 오류

**해결:**
```
1. Assets/01. Scripts/Data/DialogueData.lua 파일 존재 확인
2. 파일명 정확히 확인 (대소문자 포함)
3. 스크립트 내 문법 에러 확인
```

---

## 8. 성능 문제

### 8-1. 프레임 레이트 저하

**증상:**
- 게임이 느리게 실행됨
- FPS가 낮음

**원인 및 해결:**

| 원인 | 해결 |
|------|------|
| 과도한 Debug.Log | 프로덕션에서 제거 |
| Update에서 무거운 연산 | 최적화 |
| 메모리 누수 | Profiler로 확인 |

**확인 방법:**
```
1. Window → Analysis → Profiler 열기
2. CPU Usage 확인
3. 병목 지점 파악
```

---

### 8-2. 콘솔에 경고 과다

**증상:**
- 노란색 경고 메시지 많음

**일반적인 경고 (무시 가능):**
```
⚠️ "Some objects were not cleaned up when closing the scene"
⚠️ "Material doesn't have a texture property '_MainTex'"
⚠️ "Shader Unsupported: ..."
```

**수정이 필요한 경고:**
```
⚠️ "MissingReferenceException" → 삭제된 오브젝트 참조
⚠️ "NullReferenceException" → null 참조 오류
```

---

## 🔧 빠른 문제 해결 체크리스트

### 문제 발생 시 순서

1. **콘솔 확인**
   - 빨간색 에러 메시지 확인
   - 파일명과 줄 번호 확인

2. **Inspector 확인**
   - 모든 필드 연결 확인
   - 컴포넌트 존재 확인

3. **GameObject 이름 확인**
   - "GameManager"
   - "QuestManager_Cheonggyesa"
   - "DialogueSystem"

4. **Active 상태 확인**
   - Canvas Active
   - Panel 초기 Active 설정

5. **Collider 설정 확인**
   - Is Trigger 체크
   - Radius/Size 적절한지

6. **필수 컴포넌트 확인**
   - VivenLuaBehaviour
   - OutlineModule
   - VObject
   - Button (UI용)

---

## 📞 도움 요청

문제가 해결되지 않으면:

1. **콘솔 에러 메시지 전체 복사**
2. **해당 GameObject Inspector 스크린샷**
3. **Hierarchy 구조 스크린샷**
4. **문제 재현 단계 정리**

위 정보와 함께 도움 요청!
