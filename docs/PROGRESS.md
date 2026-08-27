# Progress: 의왕시 설화 탐험 프로젝트 진행 현황

> **최종 업데이트**: 2026-01-06
> 
> 이 문서는 프로젝트의 전체 진행 상황을 추적합니다. 기획, 모델링, 개발 모든 영역을 포함합니다.

---

## 1. 전체 진행률 요약

```
전체 진행률: █████████░░░░░░░░░░░ 45%

기획/설계:   █████████████████░░░ 85%  (문서 완료, 레벨 디자인 진행, 기믹/대화 완료)
에셋 준비:   ██████████████░░░░░░ 70%  (NPC 13개 완료, 환경/프롭 확보, 오디오 85%)
개발:        ██░░░░░░░░░░░░░░░░░░ 10%  (GameManager 완료, 나머지 대기)
테스트:      ░░░░░░░░░░░░░░░░░░░░ 0%
```

---

## 2. 마일스톤

| 마일스톤      | 상태    | 완료 기준            |
| --------- | ----- | ---------------- |
| M1: 기획 완료 | `진행중` | PRD, 아키텍처 문서 확정  |
| M2: 에셋 준비 | `진행중` | 모든 3D 모델, 텍스처 확보 |
| M3: 프로토타입 | `대기`  | 1개 구역 플레이 가능     |
| M4: 알파    | `대기`  | 전체 구역 플레이 가능     |
| M5: 베타    | `대기`  | 버그 수정, 밸런스 조정    |
| M6: 출시    | `대기`  | VIVEN 플랫폼 업로드    |

---

## 3. 기획/설계 진행 현황

### 3.1 문서 작업

| 문서                      | 상태   | 담당  | 비고        |
| ----------------------- | ---- | --- | --------- |
| 기획 초안 (draft.md)        | `완료` | 기획팀 | -         |
| NPC 디자인 (npc_design.md) | `완료` | 기획팀 | -         |
| NPC 대화 시나리오             | `완료` | 기획팀 | -         |
| PRD.md                  | `완료` | -   | 본 세션에서 생성 |
| ARCHITECTURE.md         | `완료` | -   | 본 세션에서 생성 |

### 3.2 구역별 설계 상태

| 구역           | 레벨 디자인 | 기믹 설계 | NPC 대화 | 담당자 |
| ------------ | ------ | ----- | ------ | --- |
| 입구 (튜토리얼)    | `수정`   | `완료`  | `완료`   |     |
| 모락산 (점프맵)    | `필요`   | `완료`  | `완료`   |     |
| 삼형제 바위 (퍼즐)  | `진행`   | `완료`  | `완료`   |     |
| 청계사 (탐색)     | `수정`   | `완료`  | `완료`   |     |
| 하우현 성당 (정화)  | `수정`   | `완료`  | `완료`   |     |
| 백운 호수 (산책로)  | `수정`   | `완료`  | `완료`   |     |
| 철도 박물관 (포토존) | `필요`   | `완료`  | `완료`   |     |

---

## 4. 에셋 진행 현황

### 4.1 3D 모델

#### 환경 에셋(완료)

| 에셋          | 상태   | 소스          | 비고                                 | 링크                                                                                              | 담당자 | 금액  |
| ----------- | ---- | ----------- | ---------------------------------- | ----------------------------------------------------------------------------------------------- | --- | --- |
| 한국 사찰 (청계사) | `확보` | Asset Store | TemplesKor                         | https://assetstore.unity.com/packages/3d/props/khs-korean-temples-268804                        |     |     |
| 구름          | `확보` | Asset Store | 3d photorealistic clouds           | https://assetstore.unity.com/packages/3d/environments/landscapes/3d-photorealistic-clouds-16574 |     |     |
| 호수 환경       | `확보` | Asset Store | Simple Water Shader + GrassFlowers | https://assetstore.unity.com/packages/3d/vegetation/nature-package-swa                          |     |     |
| 성당 모델       | `확보` | Asset Store | poly church                        | https://assetstore.unity.com/packages/3d/environments/poly-church-252294                        | 이지헌 | 10  |
| 철도/기차       | `확보` | Asset Store | Steam Locomotive                   | https://assetstore.unity.com/packages/3d/vehicles/land/steam-locomotive-72231                   |     |     |
|             |      |             |                                    |                                                                                                 |     |     |
|             |      |             |                                    |                                                                                                 |     |     |

#### 프롭 에셋(완료)

| 에셋       | 상태   | 소스         | 비고                                       | 담당자 | 링크                                                                                                      |
| -------- | ---- | ---------- | ---------------------------------------- | --- | ------------------------------------------------------------------------------------------------------- |
| 콩 (Bean) | `확보` | Meshy AI   | 주요 수집 아이템                                | 이지헌 |                                                                                                         |
| 부추       | `확보` | Meshy AI   | 퍼즐 아이템                                   | 이지헌 |                                                                                                         |
| 벌꿀       | `확보` | Meshy AI   | 퍼즐 아이템                                   | 이지헌 |                                                                                                         |
| 성수병      | `확보` | Meshy AI   | 정화 아이템                                   | 이지헌 |                                                                                                         |
| 표고버섯     | `확보` | sketchfab  | Shiitakes                                |     | https://sketchfab.com/3d-models/shiitakes-74be0edb747646b0b3a3a5a3b7555f8c                              |
| 불상       | `확보` | Meshy AI   |                                          | 이지헌 |                                                                                                         |
| 나무게시판    | `확보` | assetstore | WoodenBoard                              | 이까리 | https://assetstore.unity.com/packages/3d/props/woodenboard-292025                                       |
| 나무,벤치    | `확보` | assetstore | Modern Bench Pack                        | 이까리 | https://assetstore.unity.com/packages/3d/environments/modern-bench-pack-221011                          |
| 울타리      | `확보` | assetstore | Wooden Fence Garden modular outdoor prop | 이까리 | https://assetstore.unity.com/packages/3d/props/exterior/wooden-fence-garden-modular-outdoor-prop-297507 |
| 재단       | `확보` | assetstore | Stone Lantern Pack                       | 이영경 | https://assetstore.unity.com/packages/3d/environments/historic/stone-lantern-pack-139776                |
| 우투리 동상   | `확보` | Meshy AI   |                                          | 정수지 |                                                                                                         |
| 우투리동상 기둥 | `확보` | Meshy AI   |                                          | 정수지 |                                                                                                         |
| 갑옷       | `확보` | Meshy AI   |                                          | 정수지 |                                                                                                         |

### UI 에셋

| 에셋  | 에셋명                          | 링크                                                               |
| --- | ---------------------------- | ---------------------------------------------------------------- |
|     | Medieval Fantasy Game UI Kit | https://elements.envato.com/medieval-fantasy-game-ui-kit-L2YDP6T |
|     |                              |                                                                  |
|     |                              |                                                                  |

### 4.2 NPC 모델(완료)

| NPC 이름 | 파일명                         | 상태   | 비주얼 설명     | 담당자 | 위치     | 액팅                          |
| ------ | --------------------------- | ---- | ---------- | --- | ------ | --------------------------- |
| 박의왕    | MainGwangjang_Uiwang        | `완료` | 안내 가이드 스타일 | 정수지 | 메인광장   | X Bot@Talking(1)            |
| 모선생    | Moraksan_Moseonsaeng        | `완료` | 생활한복, 짚신   |     | 모락산    | X Bot@Closing               |
| 보라     | SamhyeongjeBawi_Bora        | `완료` | 삐삐머리, 멜빵치마 |     | 삼형제바위  | X Bot@Dismissing Gesture    |
| 혜안 스님  | Cheonggyesa_Hyeanseunim     | `완료` | 빡빡머리, 승복   |     | 청계사    | X Bot@Acknowledging         |
| 안나 수녀님 | HauhyeonChurch_Anna         | `완료` | 수녀복        |     | 하우현 성당 | X Bot@Talking(1)            |
| 박 기관사  | Cheoldo(PhotoZone)_Gigawnsa | `완료` | 역무원 제복     |     | 철도 포토존 | X Bot@Dismissing Gesture    |
| 찬미     | Baekunhosu_Chanmi           | `완료` | 티셔츠        |     | 백운호수   | X Bot@Pointing Forward      |
| 길운     | Baekunhosu_Girun            | `완료` | 티셔츠        |     | 백운호수   | X Bot@Thoughtful Head Nod   |
| 민수     | MainGwangjang_Minsu         | `완료` | 셔츠 + 슬랙스   |     | 메인광장   | X Bot@Nervously Look Around |
| 유리     | MainGwangjang_Yuri          | `완료` | 블레이저+슬랙스   |     | 메인광장   | X Bot@Pointing Forward      |
| 연서     | MainGwangjang_Yeonseo       | `완료` | 교복         |     | 메인광장   | X Bot@Thoughtful Head Nod   |
| 서연     | Meingwangjang_Seoyeon       | `완료` | 카메라        |     | 메인광장   | X Bot@Talking(2)            |
| 유준     | MainGwangjang_Yujun         | `완료` | 남자아이       |     | 메인광장   | X Bot@Thoughtful Head Nod   |

### 4.3 오디오 에셋 (완료)

| 구분  | 에셋명                          | 상태   | 비고                        | 담당자 | 링크                                                                                                         | 타이밍                                |
| --- | ---------------------------- | ---- | ------------------------- | --- | ---------------------------------------------------------------------------------------------------------- | ---------------------------------- |
| BGM | Cheonggyesa_Basic_bgm        | `확보` | 국악 (청계사)                  | 이영경 | https://pixabay.com/ko/music/%ed%8c%9d-black-box-south-korea-9498                                          | 청계사 엔피씨에게 말 걸  시 - 미니 퀘스트 종료시      |
| BGM | Samhyeongjebawi_Moraksan_bgm | `확보` | 신비로운 분위기(삼형제바위, 모락산)+바람소리 |     |                                                                                                            | 모락산, 삼형제 바위 엔피씨 말 걸시- 미니 퀘스트 끝날때까지 |
| BGM | Maingwangjang_bgm            | `확보` | 경쾌한 템포(메인광장,기본브금)         |     |                                                                                                            | 메인광장, 게임 진행 기본 브금                  |
| BGM | Hauhyun_Church_Bgm           | `확보` | 차분한 음악 (성당)               |     | https://pixabay.com/ko/music/%ed%98%84%eb%8c%80-%ea%b3%a0%ec%a0%84-joyful-pipes-in-the-sunlit-nave-461162/ | 성당 엔피씨 대화부터 성당 퀘스트 종료까지            |
| SFX | Magical-twinkle              | `확보` | 마법/정화                     |     | https://pixabay.com/ko/sound-effects/magical-twinkle-242245/                                               | 검은 콩 물에 씻겨 나갈 때                    |
| SFX | Servant Bell Ring            | `확보` | 오답 효과음                    |     | https://pixabay.com/ko/sound-effects/servant-bell-ring-2-211683/                                           | 삼형제 바위 퀘스트 진행 중 오답시                |
| SFX | Gain_bean                    | `확보` | 콩 획득                      |     | https://pixabay.com/ko/sound-effects/xp-gain-magic-tone-453274/                                            | 콩 획득 시                             |

### 4.4 VFX 에셋

| VFX ID          | 상태    | 용도      | 링크                                                              | 가격    |            |
| --------------- | ----- | ------- | --------------------------------------------------------------- | ----- | ---------- |
| VFX_Smoke_Black | `확보 ` | 검은 콩 연기 | https://assetstore.unity.com/packages/vfx/smoke-basic-fx-283897 | $4.99 | 1번째 줄, 5번째 |

## 5. 개발 진행 현황

### 5.1 코어 시스템

| 시스템          | 상태   | 파일               | 비고                            |
| ------------ | ---- | ---------------- | ----------------------------- |
| GameManager  | `완료` | GameManager.lua  | 콩 수집, 클리어 조건, 네트워크 동기화 (188줄) |
| ZoneManager  | `대기` | ZoneManager.lua  | 구역 전환, BGM                    |
| QuestManager | `대기` | QuestManager.lua | 퀘스트 상태                        |
| SoundManager | `대기` | SoundManager.lua | FMOD 연동                       |
| UIManager    | `대기` | UIManager.lua    | HUD, 인벤토리                     |

### 5.2 상호작용 시스템

| 기능     | 상태   | 비고                  |
| ------ | ---- | ------------------- |
| 아이템 수집 | `대기` | CollectibleItem.lua |
| 퍼즐 소켓  | `대기` | PuzzleSocket.lua    |
| NPC 대화 | `대기` | NPCDialog.lua       |
| 구름 점프  | `대기` | CloudPlatform.lua   |
| 정화 시스템 | `대기` | PurifySystem.lua    |

#### 5.2.1 수정 사항 개발 반영 현황

| 수정사항                                    | 상태   | 설명                                                                           | 담당자   |
| --------------------------------------- | ---- | ---------------------------------------------------------------------------- | ----- |
| NPC 대사 변경(메인광장 관광객 npc의 대사 중 킥보드 내용 변경) | `대기` | npc_naming_and_dialog.md 부분 중 메인광장 관광객 npc 대사 내용이 변경 됐기 때문에 해당 부분이 개발 되어야 함. | `개발자` |
|                                         |      |                                                                              |       |

### 5.3 구역별 개발

| 구역     | 씬 구성  | 오브젝트 배치 | 스크립트 | 테스트  |
| ------ | ----- | ------- | ---- | ---- |
| 메인광장   | `진행중` | `진행중`   | `대기` | `대기` |
| 모락산    | `진행중` | `진행중`   | `대기` | `대기` |
| 삼형제 바위 | `진행중` | `진행중`   | `대기` | `대기` |
| 청계사    | `진행중` | `진행중`   | `대기` | `대기` |
| 하우현 성당 | `진행중` | `진행중`   | `대기` | `대기` |
| 백운 호수  | `진행중` | `진행중`   | `대기` | `대기` |
| 철도 박물관 | `진행중` | `진행중`   | `대기` | `대기` |

---

## 6. 이슈 트래커

### 6.1 열린 이슈

| ID   | 우선순위 | 제목              | 상태   | 담당  |
| ---- | ---- | --------------- | ---- | --- |
| #001 | `높음` | 호수 환경 에셋 확보 필요  | `열림` | -   |
| #002 | `높음` | NPC 모델 전체 확보 필요 | `열림` | -   |
| #003 | `중간` | BGM/SFX 제작      | `열림` | -   |
| #004 | `중간` | VFX 에셋 제작       | `열림` | -   |

### 6.2 해결된 이슈

| ID  | 제목  | 해결일 |
| --- | --- | --- |
| -   | -   | -   |

---

## 7. 변경 로그

### 2026-01-06

- **[개발]** GameManager.lua 완성 - 콩 수집 시스템, 게임 상태 관리, 네트워크 동기화 (188줄)
- **[에셋]** 백운 호수 환경 에셋 추가 - Simple Water Shader, GrassFlowers
- **[씬]** Lake_Scene.unity 생성 - 백운 호수 씬 구성 시작
- **[에셋]** Terrain 시스템 추가 - 지형 편집 에셋
- **[문서]** PRD.md 생성 - 전체 기획 명세서
- **[문서]** ARCHITECTURE.md 생성 - 기술 아키텍처 문서
- **[문서]** PROGRESS.md 생성 - 진행 현황 트래킹 문서
- **[문서]** README.md 생성 - 프로젝트 소개

### 2026-01-05

- **[에셋]** Temple 에셋 임포트 (TemplesKor)

### 2026-01-04

- **[기획]** NPC 네이밍 및 대화 시나리오 작업 시작

---

## 8. 다음 단계 (Next Steps)

### 즉시 필요 작업

1. [ ] **에셋 확보**: 호수, 성당, 철도 환경 에셋 구매/확보
2. [ ] **NPC 모델**: Meshy AI 또는 Asset Store에서 NPC 모델 확보
3. [ ] **프롭 제작**: 콩, 부추, 벌꿀, 성수병 3D 모델 생성

### 개발 준비

1. [ ] **프로젝트 구조 생성**: Assets/01. Contents/ 폴더 구조 생성
2. [ ] **메인 씬 생성**: UiwangMap.unity 씬 파일 생성
3. [ ] **매니저 스크립트**: 코어 매니저 Lua 스크립트 작성

### 기획 마무리

1. [ ] **NPC 대화 완료**: 백운호수 NPC 대화 시나리오 완료
2. [ ] **사운드 기획**: 구체적인 BGM/SFX 스펙 확정

---

## 9. 담당자 및 연락처

| 역할       | 담당      | 비고             |
| -------- | ------- | -------------- |
| 기획       | 기획팀     | -              |
| NPC 시나리오 | 이용찡, 수쩡 | -              |
| 개발       | -       | Claude Code 활용 |
| 에셋       | -       | -              |

---

## 부록: 상태 정의

| 상태    | 설명           |
| ----- | ------------ |
| `완료`  | 작업 완료, 검토 통과 |
| `진행중` | 현재 작업 중      |
| `대기`  | 아직 시작하지 않음   |
| `필요`  | 에셋/리소스 확보 필요 |
| `확보`  | 에셋/리소스 확보 완료 |
| `열림`  | 이슈 해결 중      |
| `닫힘`  | 이슈 해결 완료     |
