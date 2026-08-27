--region Variables
local util = require 'xlua.util'

---@type UIManager
local Instance = nil

-- Injection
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

---- Injection (Inspector에서 연결)
---@type GameObject
---@details 콩 Progress Bar 패널
BeanProgressPanel = checkInject(BeanProgressPanel)
---@type GameObject
---@details Progress Bar Fill 이미지 (레거시, 슬롯 방식에서는 사용 안함)
BeanProgressFill = NullableInject(BeanProgressFill)
---@type GameObject
---@details 콩 개수 텍스트 (X/5)
BeanCountText = checkInject(BeanCountText)

-- TMP 컴포넌트
---@type TMP_Text
local beanCountTmp = nil

-- 슬롯 시스템
local beanSlots = {}           -- 콩 슬롯 Fill 오브젝트 배열
local beanSlotsContainer = nil -- 슬롯 컨테이너

-- 상태
local currentBeanCount = 0
local targetBeanCount = 5

-- 애니메이션 코루틴
local slotAnimCoroutine = nil

-- 설정
local SLOT_ANIM_DURATION = 0.3      -- 슬롯 채움 애니메이션 시간
local SLOT_SHAKE_DURATION = 0.4     -- 흔들림 애니메이션 시간
local SLOT_SHAKE_ANGLE = 15         -- 흔들림 각도 (도)
--endregion

--region Lifecycle
function awake()
    -- 싱글톤 설정
    if Instance == nil then
        Instance = self
        Debug.Log("[UIManager] 초기화 완료")
    else
        Debug.Log("[UIManager] 이미 인스턴스가 존재합니다!")
        self.gameObject:SetActive(false)
        return
    end

    -- TMP 컴포넌트 가져오기
    beanCountTmp = BeanCountText:GetComponent(typeof(TMP_Text))

    -- 슬롯 컨테이너 찾기
    local containerTransform = BeanProgressPanel.transform:Find("BeanSlotsContainer")
    if containerTransform ~= nil then
        beanSlotsContainer = containerTransform.gameObject

        -- 5개의 슬롯 Fill 오브젝트 찾기
        for i = 0, 4 do
            local slotTransform = containerTransform:Find("BeanSlot_" .. i)
            if slotTransform ~= nil then
                local fillTransform = slotTransform:Find("Fill")
                if fillTransform ~= nil then
                    beanSlots[i + 1] = fillTransform.gameObject
                end
            end
        end
        Debug.Log("[UIManager] 슬롯 시스템 초기화: " .. #beanSlots .. "개 슬롯")
    else
        Debug.Log("[UIManager] 슬롯 컨테이너 없음 - 레거시 모드")
    end

    -- 초기 UI 상태 설정
    InitializeUI()
end

function start()
    -- GameManager 연결하여 초기 콩 개수 가져오기
    local gameManagerObj = GameObject.Find("GameManager")
    if gameManagerObj ~= nil then
        local gameManager = gameManagerObj:GetLuaComponent("GameManager")
        if gameManager ~= nil then
            currentBeanCount = gameManager.GetBeanCount()
            targetBeanCount = gameManager.GetTargetBeanCount()
            UpdateBeanUI(false)  -- 애니메이션 없이 즉시 업데이트
            Debug.Log("[UIManager] GameManager 연동 완료")
        end
    end
end

function onDisable()
    -- 코루틴 정리
    StopAllUICoroutines()
end
--endregion

--region Initialization
-- UI 초기화
function InitializeUI()
    -- 모든 슬롯 비활성화
    for i = 1, #beanSlots do
        if beanSlots[i] ~= nil then
            beanSlots[i]:SetActive(false)
        end
    end

    -- 콩 개수 텍스트 초기화
    if beanCountTmp ~= nil then
        beanCountTmp.text = "0/" .. tostring(targetBeanCount)
    end

    Debug.Log("[UIManager] UI 초기화 완료")
end
--endregion

--region Public API - Bean Progress
-- 콩 개수 업데이트 (GameManager에서 호출)
---@param count number 현재 콩 개수
---@param animate boolean|nil 애니메이션 여부 (기본 true)
function UpdateBeanCount(count, animate)
    local previousCount = currentBeanCount
    currentBeanCount = count or 0

    -- 목표치 초과 방지
    if currentBeanCount > targetBeanCount then
        currentBeanCount = targetBeanCount
    end

    -- 애니메이션 여부 결정
    local shouldAnimate = (animate ~= false) and (previousCount ~= currentBeanCount)

    UpdateBeanUI(shouldAnimate, previousCount)

    Debug.Log(string.format("[UIManager] 콩 업데이트: %d -> %d", previousCount, currentBeanCount))
end

-- 목표 콩 개수 설정
---@param target number 목표 개수
function SetTargetBeanCount(target)
    targetBeanCount = target or 5
    UpdateBeanUI(false, 0)
end

-- 현재 콩 개수 반환
---@return number
function GetCurrentBeanCount()
    return currentBeanCount
end
--endregion

--region Internal - Bean UI
-- 콩 UI 업데이트
---@param animate boolean 애니메이션 여부
---@param previousCount number 이전 콩 개수
function UpdateBeanUI(animate, previousCount)
    -- 텍스트 업데이트
    if beanCountTmp ~= nil then
        beanCountTmp.text = string.format("%d/%d", currentBeanCount, targetBeanCount)
    end

    -- 슬롯 시스템 사용
    if #beanSlots > 0 then
        UpdateBeanSlots(animate, previousCount or 0)
    end
end

-- 슬롯 업데이트
---@param animate boolean 애니메이션 여부
---@param previousCount number 이전 콩 개수
function UpdateBeanSlots(animate, previousCount)
    for i = 1, #beanSlots do
        local slot = beanSlots[i]
        if slot ~= nil then
            local shouldBeActive = (i <= currentBeanCount)
            local wasActive = slot.activeSelf

            if shouldBeActive and not wasActive then
                -- 새로 채워지는 슬롯
                if animate and i > previousCount then
                    -- 애니메이션으로 활성화
                    AnimateSlotFill(slot, i)
                else
                    -- 즉시 활성화
                    slot:SetActive(true)
                end
            elseif not shouldBeActive and wasActive then
                -- 비활성화 (리셋 시)
                slot:SetActive(false)
            end
        end
    end
end

-- 슬롯 채움 애니메이션
---@param slot GameObject 슬롯 Fill 오브젝트
---@param slotIndex number 슬롯 인덱스
function AnimateSlotFill(slot, slotIndex)
    -- 이전 애니메이션이 있으면 일단 슬롯 활성화
    slot:SetActive(true)

    -- 스케일 + 흔들림 애니메이션
    self:StartCoroutine(util.cs_generator(function()
        local slotTransform = slot.transform
        local elapsed = 0

        -- 작게 시작
        slotTransform.localScale = Vector3(0.1, 0.1, 1)

        -- 1단계: 스케일 애니메이션
        while elapsed < SLOT_ANIM_DURATION do
            elapsed = elapsed + Time.deltaTime
            local t = elapsed / SLOT_ANIM_DURATION

            -- Ease Out Back (약간 튀어나왔다 돌아오는 느낌)
            local c1 = 1.70158
            local c3 = c1 + 1
            t = 1 + c3 * ((t - 1) ^ 3) + c1 * ((t - 1) ^ 2)

            local scale = Mathf.Lerp(0.1, 1, t)
            slotTransform.localScale = Vector3(scale, scale, 1)

            coroutine.yield(nil)
        end

        -- 최종 스케일 보장
        slotTransform.localScale = Vector3(1, 1, 1)

        -- 2단계: 흔들림 애니메이션 (띠링띠링!)
        elapsed = 0
        while elapsed < SLOT_SHAKE_DURATION do
            elapsed = elapsed + Time.deltaTime
            local t = elapsed / SLOT_SHAKE_DURATION

            -- 2번 흔들림 (sin 파형 * 2)
            local shakeProgress = Mathf.Sin(t * Mathf.PI * 4) -- 4 = 2번 왕복
            -- 감쇠 효과 (시간이 지날수록 작아짐)
            local damping = 1 - t
            local angle = SLOT_SHAKE_ANGLE * shakeProgress * damping

            slotTransform.localRotation = Quaternion.Euler(0, 0, angle)

            coroutine.yield(nil)
        end

        -- 최종 회전 초기화
        slotTransform.localRotation = Quaternion.identity

        Debug.Log("[UIManager] 슬롯 " .. slotIndex .. " 채움 완료")
    end))
end
--endregion

--region Utility
-- 모든 UI 코루틴 중단
function StopAllUICoroutines()
    if slotAnimCoroutine ~= nil then
        self:StopCoroutine(slotAnimCoroutine)
        slotAnimCoroutine = nil
    end
end
--endregion

--region Singleton Access
-- 다른 스크립트에서 UIManager 접근
---@return UIManager
function GetInstance()
    return Instance
end
--endregion
