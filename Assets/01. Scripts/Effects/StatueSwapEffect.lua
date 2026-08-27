--[[
    StatueSwapEffect.lua
    우투리 동상 바꿔치기 효과 스크립트

    사용법:
    1. 빈 GameObject에 VivenLuaBehaviour 추가
    2. 이 스크립트 연결
    3. Inspector에서 원본/황금 동상 Renderer 연결
    4. 두 동상 Material에 Custom/URP_Dissolve 셰이더 적용
    5. ParticleSystem GameObject 연결 (선택)
    6. 텔레포트 목적지 연결

    동작:
    - 게임 시작 시: 원본 동상 보임 (DissolveAmount = 0), 황금 동상 숨김 (DissolveAmount = 1)
    - PlaySwapEffect() 호출 시:
      1. 플레이어 텔레포트 (광장으로)
      2. 원본 동상 Dissolve로 사라짐 (0 → 1)
      3. 황금 동상 Dissolve로 나타남 (1 → 0)
      4. 파티클 재생
      5. 효과음 재생
]]

local util = require 'xlua.util'

--region Injection list
local _INJECTED_ORDER = 0
local function checkInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    assert(OBJECT, _INJECTED_ORDER .. "th object is missing")
    return OBJECT
end
local function NullableInject(OBJECT)
    _INJECTED_ORDER = _INJECTED_ORDER + 1
    if OBJECT == nil then
        Debug.Log(_INJECTED_ORDER .. "th object is missing")
    end
    return OBJECT
end

---@type GameObject
---@details 원본 우투리 동상 Renderer가 있는 오브젝트
OriginalStatueRenderer = checkInject(OriginalStatueRenderer)

---@type GameObject
---@details 황금 우투리 동상 Renderer가 있는 오브젝트
GoldenStatueRenderer = checkInject(GoldenStatueRenderer)

---@type GameObject
---@details 텔레포트 목적지 (동상 앞 위치)
TeleportDestination = NullableInject(TeleportDestination)

---@type GameObject
---@details 완료 파티클 시스템 (선택)
CompletionParticle = NullableInject(CompletionParticle)

---@type GameObject
---@details SoundManager 오브젝트 (선택)
SoundManagerObject = NullableInject(SoundManagerObject)
--endregion

--region Local Variables
-- Renderer 및 Material
---@type Renderer
local originalRenderer = nil
---@type Material
local originalMaterial = nil
---@type Renderer
local goldenRenderer = nil
---@type Material
local goldenMaterial = nil

-- SoundManager 참조
---@type table
local soundManager = nil

-- Dissolve 설정
local DISSOLVE_PROPERTY = "_DissolveAmount"
local EDGE_COLOR_PROPERTY = "_EdgeColor"

-- 애니메이션 설정
local swapCoroutine = nil
local disappearDuration = 2.0   -- 원본 사라지는 시간
local appearDuration = 2.5      -- 황금 나타나는 시간
local delayBetween = 0.5        -- 사라짐/나타남 사이 딜레이

-- 상태
local isSwapped = false
local currentOriginalDissolve = 0.0   -- 0 = 보임, 1 = 사라짐
local currentGoldenDissolve = 1.0     -- 1 = 사라짐, 0 = 보임
--endregion

--region Lifecycle
function awake()
    -- 원본 동상 Renderer 가져오기
    originalRenderer = GetRendererComponent(OriginalStatueRenderer)
    if originalRenderer ~= nil then
        originalMaterial = originalRenderer.material
        Debug.Log("[StatueSwapEffect] 원본 동상 Renderer 초기화 완료")
    else
        Debug.LogError("[StatueSwapEffect] 원본 동상 Renderer를 찾을 수 없습니다!")
    end

    -- 황금 동상 Renderer 가져오기
    goldenRenderer = GetRendererComponent(GoldenStatueRenderer)
    if goldenRenderer ~= nil then
        goldenMaterial = goldenRenderer.material
        Debug.Log("[StatueSwapEffect] 황금 동상 Renderer 초기화 완료")
    else
        Debug.LogError("[StatueSwapEffect] 황금 동상 Renderer를 찾을 수 없습니다!")
    end

    Debug.Log("[StatueSwapEffect] 초기화 완료")
end

function start()
    -- 초기 상태 설정
    -- 원본: 보임 (Dissolve = 0)
    SetOriginalDissolve(0.0)
    -- 황금: 숨김 (Dissolve = 1)
    SetGoldenDissolve(1.0)

    -- 파티클 비활성화
    if CompletionParticle ~= nil then
        CompletionParticle:SetActive(false)
    end

    -- SoundManager 찾기
    if SoundManagerObject ~= nil then
        soundManager = SoundManagerObject:GetLuaComponent("SoundManager")
    end
    if soundManager == nil then
        local soundManagerObj = GameObject.Find("SoundManager")
        if soundManagerObj ~= nil then
            soundManager = soundManagerObj:GetLuaComponent("SoundManager")
        end
    end

    if soundManager ~= nil then
        Debug.Log("[StatueSwapEffect] SoundManager 연동 완료")
    end

    Debug.Log("[StatueSwapEffect] start 완료")
end

function onDisable()
    -- 코루틴 정리
    if swapCoroutine ~= nil then
        self:StopCoroutine(swapCoroutine)
        swapCoroutine = nil
    end
end
--endregion

--region Utility Functions
-- Renderer 컴포넌트 가져오기
---@param gameObject GameObject
---@return Renderer|nil
function GetRendererComponent(gameObject)
    if gameObject == nil then
        return nil
    end

    local renderer = gameObject:GetComponent(typeof(CS.UnityEngine.Renderer))
    if renderer == nil then
        renderer = gameObject:GetComponent(typeof(CS.UnityEngine.SkinnedMeshRenderer))
    end
    if renderer == nil then
        renderer = gameObject:GetComponent(typeof(CS.UnityEngine.MeshRenderer))
    end

    return renderer
end
--endregion

--region Dissolve Control
-- 원본 동상 Dissolve 설정
---@param amount number 0 = 보임, 1 = 사라짐
function SetOriginalDissolve(amount)
    if originalMaterial == nil then return end

    currentOriginalDissolve = Mathf.Clamp01(amount)
    originalMaterial:SetFloat(DISSOLVE_PROPERTY, currentOriginalDissolve)
end

-- 황금 동상 Dissolve 설정
---@param amount number 0 = 보임, 1 = 사라짐
function SetGoldenDissolve(amount)
    if goldenMaterial == nil then return end

    currentGoldenDissolve = Mathf.Clamp01(amount)
    goldenMaterial:SetFloat(DISSOLVE_PROPERTY, currentGoldenDissolve)
end

-- Edge 색상 설정
---@param material Material
---@param color Color
function SetEdgeColor(material, color)
    if material == nil then return end
    material:SetColor(EDGE_COLOR_PROPERTY, color)
end
--endregion

--region Public API
--- 바꿔치기 효과 실행 (메인 함수)
---@param onComplete function|nil 완료 콜백
function PlaySwapEffect(onComplete)
    if isSwapped then
        Debug.Log("[StatueSwapEffect] 이미 바꿔치기 완료됨")
        return
    end

    -- 기존 코루틴 중지
    if swapCoroutine ~= nil then
        self:StopCoroutine(swapCoroutine)
    end

    swapCoroutine = self:StartCoroutine(util.cs_generator(function()
        Debug.Log("[StatueSwapEffect] === 바꿔치기 효과 시작 ===")

        -- 1. 텔레포트 (광장으로)
        if TeleportDestination ~= nil then
            Debug.Log("[StatueSwapEffect] 텔레포트 실행")
            local targetPos = TeleportDestination.transform.position
            local targetRot = TeleportDestination.transform.rotation
            Player.Mine.TeleportPlayer(targetPos, targetRot)

            -- 텔레포트 후 잠시 대기
            coroutine.yield(WaitForSeconds(0.5))
        end

        -- 2. 페이드 아웃 (화면 어두워짐)
        UI.FadeOut(0.5, nil, false)
        coroutine.yield(WaitForSeconds(0.6))

        -- 3. 원본 동상 사라짐 시작
        Debug.Log("[StatueSwapEffect] 원본 동상 사라짐 시작")
        -- Edge 색상 설정 (황금빛 → 붉은빛)
        if originalMaterial ~= nil then
            SetEdgeColor(originalMaterial, Color(2, 0.5, 0.2, 1))
        end

        -- 페이드 인 (화면 밝아짐)
        UI.FadeIn(0.5, nil)

        -- 원본 Dissolve 애니메이션 (0 → 1)
        local elapsed = 0.0
        while elapsed < disappearDuration do
            elapsed = elapsed + Time.deltaTime

            -- Ease In Cubic
            local t = elapsed / disappearDuration
            t = t * t * t

            SetOriginalDissolve(Mathf.Lerp(0.0, 1.0, t))
            coroutine.yield(nil)
        end
        SetOriginalDissolve(1.0)

        Debug.Log("[StatueSwapEffect] 원본 동상 사라짐 완료")

        -- 4. 딜레이
        coroutine.yield(WaitForSeconds(delayBetween))

        -- 5. 황금 동상 나타남 시작
        Debug.Log("[StatueSwapEffect] 황금 동상 나타남 시작")
        -- Edge 색상 설정 (황금빛)
        if goldenMaterial ~= nil then
            SetEdgeColor(goldenMaterial, Color(3, 2.4, 0.6, 1))
        end

        -- 파티클 시작
        if CompletionParticle ~= nil then
            CompletionParticle:SetActive(true)
            local particleSystem = CompletionParticle:GetComponent(typeof(ParticleSystem))
            if particleSystem ~= nil then
                particleSystem:Play()
            end
        end

        -- 효과음 재생
        PlayCompletionSFX()

        -- 황금 Dissolve 애니메이션 (1 → 0)
        elapsed = 0.0
        while elapsed < appearDuration do
            elapsed = elapsed + Time.deltaTime

            -- Ease Out Cubic
            local t = elapsed / appearDuration
            t = 1 - (1 - t) * (1 - t) * (1 - t)

            SetGoldenDissolve(Mathf.Lerp(1.0, 0.0, t))
            coroutine.yield(nil)
        end
        SetGoldenDissolve(0.0)

        Debug.Log("[StatueSwapEffect] 황금 동상 나타남 완료")

        -- 6. 완료 처리
        isSwapped = true
        swapCoroutine = nil

        -- VR 햅틱 피드백
        XR.StartControllerVibration(false, 0.8, 0.5)
        XR.StartControllerVibration(true, 0.8, 0.5)

        Debug.Log("[StatueSwapEffect] === 바꿔치기 효과 완료 ===")

        -- 콜백 호출
        if onComplete ~= nil then
            onComplete()
        end
    end))
end

--- 효과음 재생
function PlayCompletionSFX()
    if soundManager ~= nil then
        soundManager.PlaySFX("Ending")
        Debug.Log("[StatueSwapEffect] 완료 효과음 재생")
    else
        Debug.Log("[StatueSwapEffect] SoundManager 없음 - 효과음 스킵")
    end
end

--- 바꿔치기 완료 여부
---@return boolean
function IsSwapped()
    return isSwapped
end

--- 리셋 (테스트용)
function Reset()
    isSwapped = false
    SetOriginalDissolve(0.0)
    SetGoldenDissolve(1.0)

    if CompletionParticle ~= nil then
        CompletionParticle:SetActive(false)
    end

    Debug.Log("[StatueSwapEffect] 리셋 완료")
end

--- 애니메이션 시간 설정
---@param disappear number|nil 원본 사라지는 시간
---@param appear number|nil 황금 나타나는 시간
---@param delay number|nil 사이 딜레이
function SetDurations(disappear, appear, delay)
    if disappear ~= nil then disappearDuration = disappear end
    if appear ~= nil then appearDuration = appear end
    if delay ~= nil then delayBetween = delay end
end
--endregion
