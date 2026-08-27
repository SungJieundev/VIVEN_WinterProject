# 엔딩 연출 설정 가이드 (우투리 동상 바꿔치기)

> **최종 업데이트**: 2026-01-08

콩 5개 수집 완료 시 실행되는 엔딩 연출 설정 가이드입니다.

---

## 개요

### 연출 순서

1. 플레이어가 우투리 동상과 상호작용
2. **텔레포트**: 플레이어를 광장 동상 앞으로 이동
3. **페이드 아웃/인**: 화면 전환 효과
4. **원본 동상 Dissolve**: 원본 우투리 동상이 사라짐
5. **황금 동상 Dissolve**: 황금 우투리 동상이 나타남
6. **파티클 재생**: 완료 파티클 효과
7. **효과음 재생**: 완료 효과음
8. **축하 메시지**: Toast 메시지 표시

---

## Unity 에디터 설정

### 1. StatueSwapEffect GameObject 생성

```
Hierarchy:
├── StatueSwapEffect (Empty GameObject)
│   ├── VivenLuaBehaviour
│   │   └── Script: Effects/StatueSwapEffect.lua
│   └── (선택) CompletionParticle (ParticleSystem)
```

**컴포넌트 설정:**
- **VivenLuaBehaviour** 추가
- **Script**: `Assets/01. Scripts/Effects/StatueSwapEffect.lua` 연결

### 2. Inspector Injection 설정

StatueSwapEffect의 Inspector에서 다음 필드 연결:

| 필드명 | 설명 | 필수 |
|--------|------|------|
| `OriginalStatueRenderer` | 원본 우투리 동상 (Renderer가 있는 오브젝트) | **필수** |
| `GoldenStatueRenderer` | 황금 우투리 동상 (Renderer가 있는 오브젝트) | **필수** |
| `TeleportDestination` | 텔레포트 목적지 (빈 Transform) | 선택 |
| `CompletionParticle` | 완료 파티클 시스템 | 선택 |
| `SoundManagerObject` | SoundManager 오브젝트 | 선택 (자동 검색됨) |

### 3. 동상 Material 설정

**원본 우투리 동상:**
```
Material:
├── Shader: Custom/URP_Dissolve
├── Base Map: (기존 텍스처)
├── Dissolve Amount: 0.0  ← 보이는 상태
├── Edge Color: (2, 0.5, 0.2, 1)  ← 붉은빛 (사라질 때)
└── Edge Width: 0.05
```

**황금 우투리 동상:**
```
Material:
├── Shader: Custom/URP_Dissolve
├── Base Map: (황금 텍스처)
├── Base Color: (1, 0.85, 0.4, 1)  ← 황금색
├── Dissolve Amount: 1.0  ← 숨겨진 상태 (시작 시)
├── Edge Color: (3, 2.4, 0.6, 1)  ← 황금빛 (나타날 때)
├── Edge Width: 0.05
├── Enable Golden Glow: ON
├── Glow Color: (3, 2.4, 0.3, 1)
└── Enable Shine Sweep: ON
```

### 4. 텔레포트 목적지 설정

```
Hierarchy:
├── TeleportDestination_EndingStatue (Empty GameObject)
│   └── Position: 동상 앞 적절한 위치
│   └── Rotation: 동상을 바라보는 방향
```

- 플레이어가 텔레포트 후 동상을 정면으로 바라볼 수 있는 위치로 설정

### 5. 파티클 시스템 설정 (선택)

```
CompletionParticle (ParticleSystem):
├── Play On Awake: OFF
├── Looping: OFF
├── Duration: 3~5초
├── Start Color: 황금색 그라데이션
├── Start Size: 적절히
└── Emission:
    └── Bursts: 시작 시 파티클 폭발
```

**추천 파티클 효과:**
- 황금 입자 폭발
- 빛 반짝임 (Sparkle)
- 원형 확산 파동

### 6. SoundManager 오디오 설정

SoundManager의 자식으로 엔딩 효과음 오브젝트 추가:

```
SoundManager
├── Audio_BGM_Main
├── Audio_BGM_Calm
├── Audio_SFX_Bean
├── Audio_SFX_Complete
└── Audio_SFX_Ending  ← 새로 추가
    └── VivenAudioEventInstance
        └── AudioClip: (엔딩 완료 효과음)
```

**권장 효과음:**
- 팡파레
- 오케스트라 스팅
- 마법 완성 사운드
- 종소리 + 반짝임 효과

---

## 계층 구조 예시

```
Main_Scene
├── Managers
│   ├── GameManager
│   ├── QuestManager
│   │   └── EndingQuest (VivenLuaBehaviour)
│   ├── SoundManager
│   │   ├── Audio_BGM_Main
│   │   ├── Audio_SFX_Bean
│   │   └── Audio_SFX_Ending  ← 새로 추가
│   └── UIManager
├── Effects
│   └── StatueSwapEffect  ← 새로 추가
│       └── CompletionParticle (ParticleSystem)
├── Environment
│   └── MainPlaza
│       ├── UturiStatue_Original  ← 원본 동상
│       │   └── Material: URP_Dissolve
│       ├── UturiStatue_Golden    ← 황금 동상 (처음엔 숨김)
│       │   └── Material: URP_Dissolve
│       └── TeleportDestination_EndingStatue  ← 텔레포트 위치
└── Player
```

---

## 테스트 방법

### 치트 명령어

CheatManager가 있다면 다음 테스트 함수 추가 가능:

```lua
-- 바꿔치기 효과 테스트
function TestSwapEffect()
    local swapObj = GameObject.Find("StatueSwapEffect")
    if swapObj ~= nil then
        local swap = swapObj:GetLuaComponent("StatueSwapEffect")
        if swap ~= nil then
            swap.PlaySwapEffect()
        end
    end
end

-- 리셋 테스트
function ResetSwapEffect()
    local swapObj = GameObject.Find("StatueSwapEffect")
    if swapObj ~= nil then
        local swap = swapObj:GetLuaComponent("StatueSwapEffect")
        if swap ~= nil then
            swap.Reset()
        end
    end
end
```

### 체크리스트

- [ ] 원본 동상 Material에 URP_Dissolve 셰이더 적용
- [ ] 황금 동상 Material에 URP_Dissolve 셰이더 적용
- [ ] 황금 동상 초기 DissolveAmount = 1.0 확인
- [ ] StatueSwapEffect Inspector 필드 모두 연결
- [ ] TeleportDestination 위치/회전 확인
- [ ] Audio_SFX_Ending 오브젝트 생성 및 AudioClip 연결
- [ ] ParticleSystem Play On Awake = OFF 확인
- [ ] EndingQuest가 StatueSwapEffect를 찾을 수 있는지 확인

---

## 스크립트 연동 관계

```
GameManager
    ↓ OnGameCleared()
EndingQuest
    ↓ OnAllBeansCollected()
    ↓ AutoStartQuest()
    ↓ [플레이어가 UturiStatue와 상호작용]
UturiStatue
    ↓ OnStatueInteracted()
EndingQuest
    ↓ CompleteQuest()
    ↓ PlayClearEffect()
StatueSwapEffect
    ↓ PlaySwapEffect()
    ├── TeleportPlayer()
    ├── Dissolve 원본 동상 (0→1)
    ├── Dissolve 황금 동상 (1→0)
    ├── ParticleSystem.Play()
    └── SoundManager.PlaySFX("Ending")
```

---

## 문제 해결

### Dissolve가 작동하지 않음

1. Material의 Shader가 `Custom/URP_Dissolve`인지 확인
2. Material이 공유되지 않는지 확인 (각 동상에 별도 Material 인스턴스 필요)
3. Renderer 컴포넌트가 올바르게 연결되었는지 확인

### 텔레포트가 작동하지 않음

1. TeleportDestination이 연결되었는지 확인
2. Player.Mine.TeleportPlayer가 호출되는지 로그 확인

### 효과음이 재생되지 않음

1. SoundManager 자식에 `Audio_SFX_Ending` 오브젝트가 있는지 확인
2. VivenAudioEventInstance 컴포넌트가 있는지 확인
3. AudioClip이 연결되었는지 확인

### 파티클이 재생되지 않음

1. CompletionParticle이 Inspector에 연결되었는지 확인
2. ParticleSystem의 Play On Awake가 OFF인지 확인
3. 초기에 GameObject가 비활성화되어 있는지 확인

---

## 관련 파일

| 파일 | 경로 | 설명 |
|------|------|------|
| StatueSwapEffect.lua | `Assets/01. Scripts/Effects/` | 바꿔치기 효과 메인 스크립트 |
| EndingQuest.lua | `Assets/01. Scripts/Quests/` | 엔딩 퀘스트 관리 |
| UturiStatue.lua | `Assets/01. Scripts/Quests/` | 우투리 동상 상호작용 |
| ArmorDissolve.lua | `Assets/01. Scripts/Effects/` | Dissolve 효과 참고용 |
| URP_Dissolve.shader | `Assets/08. Shaders/` | Dissolve 셰이더 |
| SoundManager.lua | `Assets/01. Scripts/Managers/` | 오디오 관리 |
