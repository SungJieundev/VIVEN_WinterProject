--region Variables
local util = require 'xlua.util'

---@type SoundManager
local Instance = nil

-- 오디오 캐시 (자식 오브젝트에서 자동 검색)
local bgmCache = {}      -- BGM 오디오 클립 캐시 { key = VivenAudioEventInstance }
local sfxCache = {}      -- SFX 오디오 클립 캐시 { key = VivenAudioEventInstance }

-- 현재 상태
local currentBgmKey = nil           -- 현재 재생 중인 BGM 키
local currentBgmInstance = nil      -- 현재 재생 중인 BGM 인스턴스
local currentVolume = 1.0           -- 현재 BGM 볼륨
local isMuted = false               -- 음소거 여부

-- 설정
local DEFAULT_VOLUME = 0.7              -- 기본 BGM 볼륨

-- 접두사 상수
local BGM_PREFIX = "Audio_BGM_"
local SFX_PREFIX = "Audio_SFX_"
--endregion

--region Lifecycle
function awake()
    -- 싱글톤 설정
    if Instance == nil then
        Instance = self
        Debug.Log("[SoundManager] 초기화 시작")
    else
        Debug.Log("[SoundManager] 이미 인스턴스가 존재합니다!")
        self.gameObject:SetActive(false)
        return
    end

    -- 기본 볼륨 설정
    currentVolume = DEFAULT_VOLUME

    -- 자식 오브젝트에서 오디오 인스턴스 캐싱
    CacheAudioInstances()
end

function start()
    Debug.Log("[SoundManager] 시작 완료 - BGM: " .. GetCacheCount(bgmCache) .. "개, SFX: " .. GetCacheCount(sfxCache) .. "개")

    -- 시작 시 기본 BGM 자동 재생
    PlayDefaultBGM()
end

-- 기본 BGM 재생 (시작 시 호출)
function PlayDefaultBGM()
    local bgmCount = GetCacheCount(bgmCache)

    if bgmCount == 0 then
        Debug.Log("[SoundManager] 캐시된 BGM이 없습니다!")
        return
    end

    -- Main BGM이 있으면 자동 재생
    if bgmCache["Main"] ~= nil then
        PlayBGM("Main")
        Debug.Log("[SoundManager] 기본 BGM 자동 재생: Main")
    else
        -- Main이 없으면 첫 번째 BGM 재생
        for key, _ in pairs(bgmCache) do
            PlayBGM(key)
            Debug.Log("[SoundManager] 기본 BGM 자동 재생: " .. key)
            break
        end
    end
end

function onDisable()
    -- BGM 정지
    StopBGM()
end
--endregion

--region Initialization
-- 자식 오브젝트에서 오디오 인스턴스 캐싱
function CacheAudioInstances()
    local childCount = self.transform.childCount
    Debug.Log("[SoundManager] 자식 오브젝트 수: " .. childCount)

    for i = 0, childCount - 1 do
        local child = self.transform:GetChild(i)
        local childName = child.gameObject.name
        Debug.Log("[SoundManager] 자식 확인: " .. childName)

        -- BGM 오디오 찾기 (Audio_BGM_XXX)
        if string.sub(childName, 1, #BGM_PREFIX) == BGM_PREFIX then
            local key = string.sub(childName, #BGM_PREFIX + 1)
            local audioInstance = child:GetComponent(typeof(CS.Twoz.Viven.Audio.Data.VivenAudioEventInstance))
            if audioInstance ~= nil then
                bgmCache[key] = audioInstance
                Debug.Log("[SoundManager] BGM 캐시 완료: " .. key)
            else
                Debug.Log("[SoundManager] BGM 컴포넌트 없음: " .. childName)
            end
        end

        -- SFX 오디오 찾기 (Audio_SFX_XXX)
        if string.sub(childName, 1, #SFX_PREFIX) == SFX_PREFIX then
            local key = string.sub(childName, #SFX_PREFIX + 1)
            local audioInstance = child:GetComponent(typeof(CS.Twoz.Viven.Audio.Data.VivenAudioEventInstance))
            if audioInstance ~= nil then
                sfxCache[key] = audioInstance
                Debug.Log("[SoundManager] SFX 캐시 완료: " .. key)
            else
                Debug.Log("[SoundManager] SFX 컴포넌트 없음: " .. childName)
            end
        end
    end
end

-- 캐시 개수 반환
function GetCacheCount(cache)
    local count = 0
    for _ in pairs(cache) do
        count = count + 1
    end
    return count
end
--endregion

--region Public API - BGM Control
-- BGM 재생 (캐시된 인스턴스에서 직접 재생)
---@param key string BGM 키 (예: "Main", "Calm")
function PlayBGM(key)
    if key == nil or key == "" then
        Debug.Log("[SoundManager] 유효하지 않은 BGM 키")
        return
    end

    -- 같은 BGM이면 무시
    if currentBgmKey == key then
        Debug.Log("[SoundManager] 이미 재생 중: " .. key)
        return
    end

    -- BGM 인스턴스 찾기
    local bgmInstance = bgmCache[key]
    if bgmInstance == nil then
        Debug.Log("[SoundManager] BGM을 찾을 수 없음: " .. key)
        -- 사용 가능한 BGM 목록 출력
        Debug.Log("[SoundManager] 사용 가능한 BGM:")
        for k, _ in pairs(bgmCache) do
            Debug.Log("  - " .. k)
        end
        return
    end

    -- 이전 BGM 정지
    if currentBgmInstance ~= nil then
        currentBgmInstance:Stop()
        Debug.Log("[SoundManager] 이전 BGM 정지")
    end

    -- 새 BGM 재생 (루프 모드)
    -- 방법 1: Play(true) - 명시적 루프 요청
    local playSuccess, playErr = pcall(function()
        bgmInstance:Play(true)  -- true = loop
    end)

    if playSuccess then
        currentBgmKey = key
        currentBgmInstance = bgmInstance
        Debug.Log("[SoundManager] BGM 재생 시작 (루프): " .. key)
    else
        Debug.Log("[SoundManager] Play(true) 실패, Play() 시도: " .. tostring(playErr))
        -- 방법 2: Play() 파라미터 없이
        local play2Success, play2Err = pcall(function()
            bgmInstance:Play()
        end)
        if play2Success then
            currentBgmKey = key
            currentBgmInstance = bgmInstance
            Debug.Log("[SoundManager] BGM 재생 시작: " .. key)
        else
            Debug.Log("[SoundManager] Play()도 실패: " .. tostring(play2Err))
        end
    end
end

-- BGM 크로스페이드 전환 (간소화: 즉시 전환)
---@param key string BGM 키
---@param duration number|nil 크로스페이드 시간 (초) - 현재 미사용
function CrossFadeBGM(key, duration)
    -- 프로토타입에서는 즉시 전환 (FMOD가 내부적으로 처리)
    Debug.Log("[SoundManager] CrossFadeBGM 호출: " .. tostring(key))
    PlayBGM(key)
end

-- BGM 정지
function StopBGM()
    if currentBgmInstance ~= nil then
        currentBgmInstance:Stop()
        Debug.Log("[SoundManager] BGM 정지: " .. tostring(currentBgmKey))
    end

    currentBgmKey = nil
    currentBgmInstance = nil
end

-- BGM 일시정지
function PauseBGM()
    Debug.Log("[SoundManager] BGM 일시정지 (미지원)")
end

-- BGM 재개
function ResumeBGM()
    if currentBgmKey ~= nil then
        PlayBGM(currentBgmKey)
    end
end
--endregion

--region Public API - SFX Control
-- 효과음 재생
---@param key string SFX 키 (예: "Bean", "Complete")
function PlaySFX(key)
    if key == nil or key == "" then
        return
    end

    local sfxInstance = sfxCache[key]
    if sfxInstance ~= nil then
        sfxInstance:PlayOneShot()
        Debug.Log("[SoundManager] SFX 재생: " .. key)
    else
        Debug.Log("[SoundManager] SFX를 찾을 수 없음: " .. key)
    end
end

-- 콩 획득 효과음
function PlayBeanCollectSFX()
    PlaySFX("Bean")
end

-- 퀘스트 완료 효과음
function PlayQuestCompleteSFX()
    PlaySFX("Complete")
end

-- 오답 효과음
function PlayWrongSFX()
    PlaySFX("Wrong")
end

-- 엔딩 완료 효과음 (우투리 동상 바꿔치기)
function PlayEndingSFX()
    PlaySFX("Ending")
end
--endregion

--region Public API - Volume Control
-- 볼륨 설정
---@param volume number 볼륨 (0.0 ~ 1.0)
function SetVolume(volume)
    currentVolume = Mathf.Clamp01(volume)
    Debug.Log("[SoundManager] 볼륨 설정: " .. tostring(currentVolume))
end

-- 현재 볼륨 반환
---@return number
function GetVolume()
    return currentVolume
end

-- 음소거 설정
---@param mute boolean
function SetMute(mute)
    isMuted = mute
    Debug.Log("[SoundManager] 음소거: " .. tostring(isMuted))
end

-- 음소거 상태 반환
---@return boolean
function IsMuted()
    return isMuted
end

-- 음소거 토글
function ToggleMute()
    SetMute(not isMuted)
end
--endregion

--region Public API - Query
-- 현재 재생 중인 BGM 키 반환
---@return string|nil
function GetCurrentBGMKey()
    return currentBgmKey
end

-- 사용 가능한 BGM 목록 반환
---@return table
function GetAvailableBGMs()
    local keys = {}
    for key, _ in pairs(bgmCache) do
        table.insert(keys, key)
    end
    return keys
end

-- 사용 가능한 SFX 목록 반환
---@return table
function GetAvailableSFXs()
    local keys = {}
    for key, _ in pairs(sfxCache) do
        table.insert(keys, key)
    end
    return keys
end
--endregion

--region Singleton Access
---@return SoundManager
function GetInstance()
    return Instance
end
--endregion
