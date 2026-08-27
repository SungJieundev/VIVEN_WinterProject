--[[
    ArmorDissolve.lua
    우투리 동상 갑옷 Dissolve 효과 스크립트

    사용법:
    1. 갑옷 오브젝트에 VivenLuaBehaviour 추가
    2. 이 스크립트 연결
    3. ArmorRenderer에 갑옷 Renderer 연결
    4. 갑옷 Material에 Custom/URP_Dissolve 셰이더 적용

    동작:
    - 게임 시작 시: 갑옷이 완전히 사라진 상태 (DissolveAmount = 1)
    - 콩 5개 수집 완료 시: 갑옷이 나타남 (DissolveAmount 1 → 0)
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
---@details 갑옷 Renderer가 있는 오브젝트 (MeshRenderer 또는 SkinnedMeshRenderer)
ArmorRenderer = checkInject(ArmorRenderer)

---@type GameObject
---@details GameManager 오브젝트 (게임 클리어 콜백용, Optional)
GameManagerObject = NullableInject(GameManagerObject)
--endregion

--region Local Variables
---@type Renderer
local renderer = nil
---@type Material
local material = nil

-- Dissolve 설정
local DISSOLVE_PROPERTY = "_DissolveAmount"
local EDGE_COLOR_PROPERTY = "_EdgeColor"
local EDGE_EMISSION_PROPERTY = "_EdgeEmission"

-- 애니메이션 설정
local dissolveCoroutine = nil
local appearDuration = 2.5   -- 등장 시간 (초)
local disappearDuration = 1.5 -- 사라지는 시간 (초)

-- 상태
local isVisible = false
local currentDissolveAmount = 1.0  -- 1 = 완전히 사라짐, 0 = 완전히 보임
--endregion

--region Lifecycle
function awake()
    -- Renderer 컴포넌트 가져오기
    renderer = ArmorRenderer:GetComponent(typeof(CS.UnityEngine.Renderer))
    if renderer == nil then
        renderer = ArmorRenderer:GetComponent(typeof(CS.UnityEngine.SkinnedMeshRenderer))
    end
    if renderer == nil then
        renderer = ArmorRenderer:GetComponent(typeof(CS.UnityEngine.MeshRenderer))
    end

    if renderer == nil then
        Debug.LogError("[ArmorDissolve] Renderer를 찾을 수 없습니다!")
        return
    end

    -- Material 가져오기 (인스턴스화)
    material = renderer.material

    Debug.Log("[ArmorDissolve] 초기화 완료")
end

function start()
    -- 게임 시작 시 갑옷 숨김 (Dissolve = 1)
    SetDissolveAmount(1.0)
    isVisible = false

    -- GameManager에서 클리어 이벤트 등록
    if GameManagerObject ~= nil then
        local gameManager = GameManagerObject:GetLuaComponent("GameManager")
        if gameManager ~= nil and gameManager.RegisterOnGameCleared ~= nil then
            gameManager.RegisterOnGameCleared(OnGameCleared)
            Debug.Log("[ArmorDissolve] GameManager 클리어 콜백 등록 완료")
        end
    end
end

function onDisable()
    -- 코루틴 정리
    if dissolveCoroutine ~= nil then
        self:StopCoroutine(dissolveCoroutine)
        dissolveCoroutine = nil
    end
end
--endregion

--region Dissolve Control
--- Dissolve 값 직접 설정
---@param amount number 0 = 보임, 1 = 사라짐
function SetDissolveAmount(amount)
    if material == nil then return end

    currentDissolveAmount = Mathf.Clamp01(amount)
    material:SetFloat(DISSOLVE_PROPERTY, currentDissolveAmount)
end

--- Edge 색상 설정
---@param color Color
function SetEdgeColor(color)
    if material == nil then return end
    material:SetColor(EDGE_COLOR_PROPERTY, color)
end

--- Edge Emission 설정 (HDR)
---@param color Color
function SetEdgeEmission(color)
    if material == nil then return end
    material:SetColor(EDGE_EMISSION_PROPERTY, color)
end

--- 갑옷 등장 애니메이션 (Dissolve 1 → 0)
---@param duration number|nil 애니메이션 시간 (기본 2.5초)
---@param onComplete function|nil 완료 콜백
function AppearArmor(duration, onComplete)
    if isVisible then
        Debug.Log("[ArmorDissolve] 이미 갑옷이 보이는 상태입니다")
        return
    end

    duration = duration or appearDuration

    -- 기존 코루틴 중지
    if dissolveCoroutine ~= nil then
        self:StopCoroutine(dissolveCoroutine)
    end

    dissolveCoroutine = self:StartCoroutine(util.cs_generator(function()
        Debug.Log("[ArmorDissolve] 갑옷 등장 시작!")

        -- Edge Emission을 황금색으로 설정
        SetEdgeEmission(Color(3, 2.4, 0.6, 1))

        local startAmount = currentDissolveAmount
        local targetAmount = 0.0
        local elapsed = 0.0

        while elapsed < duration do
            elapsed = elapsed + Time.deltaTime

            -- Ease Out Cubic (부드럽게 감속)
            local t = elapsed / duration
            t = 1 - (1 - t) * (1 - t) * (1 - t)

            local newAmount = Mathf.Lerp(startAmount, targetAmount, t)
            SetDissolveAmount(newAmount)

            coroutine.yield(nil)
        end

        SetDissolveAmount(0.0)
        isVisible = true
        dissolveCoroutine = nil

        Debug.Log("[ArmorDissolve] 갑옷 등장 완료!")

        if onComplete ~= nil then
            onComplete()
        end
    end))
end

--- 갑옷 사라짐 애니메이션 (Dissolve 0 → 1)
---@param duration number|nil 애니메이션 시간 (기본 1.5초)
---@param onComplete function|nil 완료 콜백
function DisappearArmor(duration, onComplete)
    if not isVisible then
        Debug.Log("[ArmorDissolve] 이미 갑옷이 사라진 상태입니다")
        return
    end

    duration = duration or disappearDuration

    -- 기존 코루틴 중지
    if dissolveCoroutine ~= nil then
        self:StopCoroutine(dissolveCoroutine)
    end

    dissolveCoroutine = self:StartCoroutine(util.cs_generator(function()
        Debug.Log("[ArmorDissolve] 갑옷 사라짐 시작!")

        local startAmount = currentDissolveAmount
        local targetAmount = 1.0
        local elapsed = 0.0

        while elapsed < duration do
            elapsed = elapsed + Time.deltaTime

            -- Ease In Cubic (부드럽게 가속)
            local t = elapsed / duration
            t = t * t * t

            local newAmount = Mathf.Lerp(startAmount, targetAmount, t)
            SetDissolveAmount(newAmount)

            coroutine.yield(nil)
        end

        SetDissolveAmount(1.0)
        isVisible = false
        dissolveCoroutine = nil

        Debug.Log("[ArmorDissolve] 갑옷 사라짐 완료!")

        if onComplete ~= nil then
            onComplete()
        end
    end))
end

--- 갑옷 토글
function ToggleArmor()
    if isVisible then
        DisappearArmor()
    else
        AppearArmor()
    end
end
--endregion

--region Callbacks
--- 게임 클리어 시 호출됨 (GameManager에서)
function OnGameCleared()
    Debug.Log("[ArmorDissolve] 게임 클리어! 갑옷 등장!")

    -- 살짝 딜레이 후 갑옷 등장
    self:StartCoroutine(util.cs_generator(function()
        coroutine.yield(WaitForSeconds(0.5))

        -- Toast 메시지
        UI.ToastMessage("우투리가 갑옷을 입었습니다!")

        -- 갑옷 등장
        AppearArmor(3.0, function()
            UI.ToastMessage("우투리 설화 탐험 완료!")
        end)
    end))
end
--endregion

--region Public API
--- 현재 보이는 상태인지
---@return boolean
function IsVisible()
    return isVisible
end

--- 현재 Dissolve 값
---@return number
function GetDissolveAmount()
    return currentDissolveAmount
end
--endregion
