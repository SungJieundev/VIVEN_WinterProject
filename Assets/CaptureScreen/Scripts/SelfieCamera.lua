--region Injection list
local _INJECTED_ORDER = 0
local function checkInject(OBJECT) _INJECTED_ORDER = _INJECTED_ORDER+1 assert(OBJECT, _INJECTED_ORDER .. "th object is missing") return OBJECT end
local function NullableInject(OBJECT) _INJECTED_ORDER = _INJECTED_ORDER+1 if OBJECT == nil then Debug.Log(_INJECTED_ORDER .. "th object is missing") end return OBJECT end

--[[ 
---@type TYPE_OF_VARIABLE
---@details : 
OBJECT = checkInject(OBJECT) -- {displayName}
]]
-- ... 

---@type GameObject
-- 미리보기 캔버스 오브젝트
PreviewCanvasObject = checkInject(PreviewCanvasObject) -- Canvas

---@type GameObject
-- 오디오 소스 오브젝트
AudioObject = checkInject(AudioObject) -- AudioSource

---@type GameObject
-- 찍은 사진을 전체 화면으로 보여주는 캔버스 오브젝트
CameraCanvasObject = checkInject(CameraCanvasObject) -- CameraCanvas

---@type GameObject
-- 플래시 이미지 오브젝트
FlashCanvasObject = checkInject(FlashCanvasObject) -- FlashImage

_INJECTED_ORDER = 0

local util = require 'xlua.util'

--endregion

local Keyboard = CS.UnityEngine.InputSystem.Keyboard

local width = 1920
local height = 1080

---@type VivenAudioEventInstance
local audio

---@type Camera
local CameraComponent

---@type Texture2D
CapturedImage = nil

---@type CanvasGroup
local flashCanvasGroup = nil

---@type RawImage
local cameraRawImage = nil

local FLASH_DURATION = 0.2  -- 플래시 지속 시간 (초)

---@type boolean
-- 사진 촬영 중인지 여부 (연속 클릭 방지)
local isCapturing = false

---@type boolean
-- 카메라가 켜져 있는지 여부
local isCameraOn = false

function awake()
    audio = AudioObject:GetComponent(typeof(VivenAudioEventInstance))
    CameraComponent = self:GetComponent(typeof(Camera))
    -- FlashImage CanvasGroup 초기화
    flashCanvasGroup = FlashCanvasObject:GetComponent(typeof(CS.UnityEngine.CanvasGroup))
    -- CameraCanvas의 Raw Image 가져오기
    cameraRawImage = CameraCanvasObject:GetComponentInChildren(typeof(CS.UnityEngine.UI.RawImage))
end

--#region Unity Lifecycle Functions

function start()
    flashCanvasGroup.alpha = 0
    FlashCanvasObject:SetActive(false)  -- 평소에는 비활성화, 플래시 효과 때만 활성화
end

function update()
    -- I 키: 사진 촬영 (카메라가 켜져 있을 때만)
    if isCameraOn and Keyboard.current.iKey.wasPressedThisFrame then
        TryCapture()
    end
    
    -- 카메라 위치 조정 (카메라가 켜져 있을 때만)
    if isCameraOn then
        local moveSpeed = 1.0  -- 초당 이동 속도
        local moveAmount = moveSpeed * Time.deltaTime
        local pos = self.transform.position
        
        -- K 키: 왼쪽 이동
        if Keyboard.current.kKey.isPressed then
            self.transform.position = Vector3(pos.x - moveAmount, pos.y, pos.z)
        end
        
        -- 세미콜론(;) 키: 오른쪽 이동
        if Keyboard.current.semicolonKey.isPressed then
            self.transform.position = Vector3(pos.x + moveAmount, pos.y, pos.z)
        end
        
        -- O 키: 위로 이동
        if Keyboard.current.oKey.isPressed then
            self.transform.position = Vector3(pos.x, pos.y + moveAmount, pos.z)
        end
        
        -- L 키: 아래로 이동
        if Keyboard.current.lKey.isPressed then
            self.transform.position = Vector3(pos.x, pos.y - moveAmount, pos.z)
        end
    end
end


--#endregion

--#region Camera Toggle

function TurnOnCamera()
    isCameraOn = true
    -- 카메라 켜기: Preview Canvas 활성화
    PreviewCanvasObject:SetActive(true)
    CameraCanvasObject:SetActive(false)
    Debug.Log("Camera ON - Preview mode")
end

function TurnOffCamera()
    isCameraOn = false
    Debug.Log("Camera OFF")
end

--#endregion

--#region Photo Capture and Save

function TryCapture()
    -- 연속 클릭 방지: 이미 촬영 중이면 무시
    if isCapturing then
        Debug.Log("Already capturing photo, please wait...")
        return
    end
    
    -- 촬영 효과음 재생
    audio:PlayOneShot()

    -- 사진 촬영 및 저장 코루틴 실행
    self:StartCoroutine(SaveCapture())
end

-- 캡쳐한 이미지를 저장하고 화면에 표시한다.
---@see VivenClient : Assets/0. Twoz Project/Twoz/Viven/Interactions/InteractiveContents/VivenStreamingPhone.cs/SaveCapture
function SaveCapture()
    return util.cs_generator(function()
        isCapturing = true

        coroutine.yield(WaitForEndOfFrame())
        
        -- 카메라의 Texture를 Target으로 설정
        local tgtTexture = CameraComponent.targetTexture
        local texWidth = tgtTexture.width
        local texHeight = tgtTexture.height
        
        ---@type Texture2D
        -- linear=true로 설정하여 색 공간 문제 해결
        CapturedImage = CS.UnityEngine.Texture2D(texWidth, texHeight, CS.UnityEngine.TextureFormat.RGBA32, false, true)
        
        local desc = tgtTexture.descriptor
        local tempTexture = CS.UnityEngine.RenderTexture.GetTemporary(desc)
        CS.UnityEngine.Graphics.Blit(tgtTexture, tempTexture)
        
        local previousRT = CS.UnityEngine.RenderTexture.active
        CS.UnityEngine.RenderTexture.active = tempTexture

        -- 카메라에서 캡쳐한 이미지를 Texture2D에 저장
        CapturedImage:ReadPixels(Rect(0, 0, texWidth, texHeight), 0, 0)
        CapturedImage:Apply()
        
        CS.UnityEngine.RenderTexture.active = previousRT
        CS.UnityEngine.RenderTexture.ReleaseTemporary(tempTexture)
        
        Debug.Log("Showing captured photo on CameraCanvas")
        
        -- Preview Canvas 숨기고 촬영한 사진을 CameraCanvas에 전체 화면으로 표시
        PreviewCanvasObject:SetActive(false)
        
        -- Raw Image에 캡쳐한 Texture2D 할당
        if cameraRawImage ~= nil then
            cameraRawImage.texture = CapturedImage
        end
        
        CameraCanvasObject:SetActive(true)
        
        -- 1초 대기
        coroutine.yield(WaitForSeconds(1))
        
        -- 플래시 효과 시작: FlashCanvas 활성화
        FlashCanvasObject:SetActive(true)
        flashCanvasGroup.alpha = 0
        
        -- 플래시 효과: 페이드 인/아웃
        local flashTimer = 0
        local halfDuration = FLASH_DURATION / 2
        
        while flashTimer < FLASH_DURATION do
            flashTimer = flashTimer + Time.deltaTime
            
            if flashTimer <= halfDuration then
                -- 페이드 인: 투명 -> 불투명
                flashCanvasGroup.alpha = flashTimer / halfDuration
            else
                -- 페이드 아웃: 불투명 -> 투명
                local fadeOutProgress = (flashTimer - halfDuration) / halfDuration
                flashCanvasGroup.alpha = 1 - fadeOutProgress
            end
            
            coroutine.yield(nil)
        end
        
        
        -- Raw Image를 다시 RenderTexture로 되돌리기
        if cameraRawImage ~= nil then
            cameraRawImage.texture = CameraComponent.targetTexture
        end
        
        -- 플래시 효과 완료: FlashCanvas 비활성화
        flashCanvasGroup.alpha = 0
        FlashCanvasObject:SetActive(false)
        
        -- CameraCanvas 숨기고 다시 Preview로 돌아가기
        CameraCanvasObject:SetActive(false)
        CapturedImage = nil
        
        if isCameraOn then
            PreviewCanvasObject:SetActive(true)
            Debug.Log("Returned to preview mode")
        end
        
        -- 촬영 완료
        isCapturing = false
    end)
end

--#endregion

--#region Grab and Release Handlers

function onGrab()
    IsGrabbed = true
    CameraCanvasObject:SetActive(true)
end

function onRelease()
    IsGrabbed = false
    CameraObject.transform.localRotation = Quaternion.Euler(0, 0, 90)
    CanvasObject:SetActive(false)
    CameraCanvasObject:SetActive(false)
end

--#endregion