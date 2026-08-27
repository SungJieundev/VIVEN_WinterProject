using System;
using System.IO;
using System.Linq;
using System.Reflection;
using UnityEditor;
using UnityEngine;
using UnityEngine.UI;
using TMPro;

namespace FirstContent.Editor
{
    /// <summary>
    /// SCENE_SETUP.md 기반 TestScene 자동 설정 에디터
    /// </summary>
    public static class TestSceneSetupEditor
    {
        private const string SCRIPTS_PATH = "Assets/01. Scripts";

        [MenuItem("1st/Test Scene Setup/1. 전체 설정 실행", false, 0)]
        public static void SetupAll()
        {
            Debug.Log("=== TestScene 전체 설정 시작 ===");

            SetupGameManager();
            SetupGlobalQuestManager();  // 통합 QuestManager (QuestManager + TutorialQuest + CheonggeyesaQuest + 공용 UI)
            SetupZoneManager();         // 전역 ZoneManager 추가
            SetupUIManager();           // UIManager 추가
            SetupSoundManager();        // SoundManager 추가
            SetupZoneTriggers();        // ZoneTrigger 2개 추가
            SetupDialogueSystem();
            // SetupTutorialQuest();    // SetupGlobalQuestManager에서 통합 처리
            // SetupQuestManager();     // SetupGlobalQuestManager에서 통합 처리
            SetupNPC();
            SetupTutorialNPC();         // 튜토리얼 NPC 추가
            SetupStatues();
            SetupEnvironment();

            Debug.Log("=== TestScene 전체 설정 완료 ===");
            EditorUtility.DisplayDialog("완료",
                "TestScene 설정이 완료되었습니다!\n\n" +
                "새 구조:\n" +
                "QuestManager (통합)\n" +
                "├─ QuestManager.lua (공용 UI)\n" +
                "├─ TutorialQuest.lua\n" +
                "├─ CheonggeyesaQuest.lua\n" +
                "└─ QuestCanvas/QuestPanel",
                "확인");
        }

        [MenuItem("1st/Test Scene Setup/2. GameManager 설정", false, 100)]
        public static void SetupGameManager()
        {
            Debug.Log("[Setup] GameManager 설정 시작");

            // GameManager 찾기 또는 생성
            var gameManagerObj = GameObject.Find("GameManager");
            if (gameManagerObj == null)
            {
                gameManagerObj = new GameObject("GameManager");
                Debug.Log("[Setup] GameManager 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(gameManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Managers/GameManager.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] GameManager.lua 연결됨");
                }
                else
                {
                    Debug.LogWarning("[Setup] GameManager.lua를 찾을 수 없습니다.");
                }
            }

            // VObject 추가 (VivenCustomSyncView 필수 의존성)
            AddOrGetComponent<MonoBehaviour>(gameManagerObj, "Twoz.Viven.Interactions.VObject");

            // VivenCustomSyncView 추가
            AddOrGetComponent<MonoBehaviour>(gameManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenCustomSyncView");

            Debug.Log("[Setup] GameManager 설정 완료");
        }

        [MenuItem("1st/Test Scene Setup/2-1. Global QuestManager 설정 (통합)", false, 100)]
        public static void SetupGlobalQuestManager()
        {
            Debug.Log("[Setup] Global QuestManager 설정 시작 (통합 구조)");

            // QuestManager 찾기 또는 생성
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null)
            {
                questManagerObj = new GameObject("QuestManager");
                Debug.Log("[Setup] QuestManager 생성됨");
            }

            // 1. QuestManager.lua (공용 UI 관리 + 퀘스트 상태)
            var questManagerBehaviour = AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Managers/QuestManager.lua", "QuestManager");

            // VObject 추가 (VivenCustomSyncView 필수 의존성)
            AddOrGetComponent<MonoBehaviour>(questManagerObj, "Twoz.Viven.Interactions.VObject");

            // VivenCustomSyncView 추가 (네트워크 동기화)
            AddOrGetComponent<MonoBehaviour>(questManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenCustomSyncView");

            // 2. TutorialQuest.lua (같은 오브젝트에 추가)
            AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/TutorialQuest.lua", "TutorialQuest");

            // 3. CheonggeyesaQuest.lua (같은 오브젝트에 추가)
            AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/CheonggeyesaQuest.lua", "CheonggeyesaQuest");

            // 4. 공용 QuestCanvas/QuestPanel 생성
            var questCanvas = FindOrCreateChild(questManagerObj, "QuestCanvas");
            SetupQuestCanvas(questCanvas);

            var questPanel = FindOrCreateChild(questCanvas, "QuestPanel");
            SetupQuestPanel(questPanel);

            // 5. QuestManager.lua에 공용 UI Injection 연결
            if (questManagerBehaviour != null)
            {
                SetupGlobalQuestManagerInjection(questManagerBehaviour, questPanel);
            }

            Debug.Log("[Setup] Global QuestManager 설정 완료 (통합 구조)");
            Debug.Log("  - QuestManager.lua: 공용 UI 관리");
            Debug.Log("  - TutorialQuest.lua: 튜토리얼 퀘스트");
            Debug.Log("  - CheonggeyesaQuest.lua: 청계사 퀘스트");
            Debug.Log("  - QuestPanel: 공용 UI 패널");
        }

        // 같은 오브젝트에 여러 VivenLuaBehaviour 추가하는 헬퍼
        private static MonoBehaviour AddOrGetVivenLuaBehaviour(GameObject obj, string scriptPath, string scriptName)
        {
            var luaBehaviourType = FindType("TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviourType == null)
            {
                Debug.LogWarning("[Setup] VivenLuaBehaviour 타입을 찾을 수 없음");
                return null;
            }

            var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>(scriptPath);
            if (luaScript == null)
            {
                Debug.LogWarning($"[Setup] {scriptName}.lua를 찾을 수 없습니다: {scriptPath}");
                return null;
            }

            // 이미 해당 스크립트를 사용하는 VivenLuaBehaviour가 있는지 확인
            var existingBehaviours = obj.GetComponents(luaBehaviourType);
            foreach (var existing in existingBehaviours)
            {
                var existingScript = luaBehaviourType.GetField("luaScript", BindingFlags.Public | BindingFlags.Instance)?.GetValue(existing);
                if (existingScript == luaScript)
                {
                    Debug.Log($"[Setup] {scriptName}.lua 이미 연결됨");
                    return existing as MonoBehaviour;
                }
            }

            // 새로 추가
            var newBehaviour = obj.AddComponent(luaBehaviourType) as MonoBehaviour;
            SetFieldValue(newBehaviour, "luaScript", luaScript);
            Debug.Log($"[Setup] {scriptName}.lua 연결됨");
            return newBehaviour;
        }

        private static void SetupGlobalQuestManagerInjection(MonoBehaviour luaBehaviour, GameObject questPanel)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            var gameObjectValues = new[]
            {
                ("QuestPanel", questPanel),
                ("TitleText", FindChild(questPanel, "TitleText")),
                ("HintText", FindChild(questPanel, "HintText")),
                ("StatusText", FindChild(questPanel, "StatusText"))
            };

            SetGameObjectInjections(injection, gameObjectValues);

            Debug.Log("[Setup] QuestManager 공용 UI Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/2-2. Global ZoneManager 설정", false, 100)]
        public static void SetupZoneManager()
        {
            Debug.Log("[Setup] Global ZoneManager 설정 시작");

            // ZoneManager 찾기 또는 생성
            var zoneManagerObj = GameObject.Find("ZoneManager");
            if (zoneManagerObj == null)
            {
                zoneManagerObj = new GameObject("ZoneManager");
                Debug.Log("[Setup] ZoneManager 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(zoneManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Managers/ZoneManager.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] ZoneManager.lua 연결됨");
                }
                else
                {
                    Debug.LogWarning("[Setup] ZoneManager.lua를 찾을 수 없습니다.");
                }
            }

            // VObject 추가 (VivenCustomSyncView 필수 의존성)
            AddOrGetComponent<MonoBehaviour>(zoneManagerObj, "Twoz.Viven.Interactions.VObject");

            // VivenCustomSyncView 추가 (네트워크 동기화)
            AddOrGetComponent<MonoBehaviour>(zoneManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenCustomSyncView");

            Debug.Log("[Setup] Global ZoneManager 설정 완료");
        }

        [MenuItem("1st/Test Scene Setup/2-4. UIManager 설정", false, 100)]
        public static void SetupUIManager()
        {
            Debug.Log("[Setup] UIManager 설정 시작");

            // UIManager 찾기 또는 생성
            var uiManagerObj = GameObject.Find("UIManager");
            if (uiManagerObj == null)
            {
                uiManagerObj = new GameObject("UIManager");
                Debug.Log("[Setup] UIManager 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(uiManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Managers/UIManager.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] UIManager.lua 연결됨");
                }
                else
                {
                    Debug.LogWarning("[Setup] UIManager.lua를 찾을 수 없습니다.");
                }
            }

            // UICanvas 찾기 또는 생성
            var uiCanvas = uiManagerObj.transform.Find("UICanvas")?.gameObject;
            if (uiCanvas == null)
            {
                uiCanvas = new GameObject("UICanvas");
                uiCanvas.transform.SetParent(uiManagerObj.transform, false);

                var canvas = uiCanvas.AddComponent<Canvas>();
                canvas.renderMode = RenderMode.ScreenSpaceOverlay;

                var scaler = uiCanvas.AddComponent<CanvasScaler>();
                scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
                scaler.referenceResolution = new Vector2(1920, 1080);

                uiCanvas.AddComponent<GraphicRaycaster>();
                Debug.Log("[Setup] UICanvas 생성됨");
            }

            // BeanProgressPanel 찾기 또는 생성
            var beanProgressPanel = FindOrCreateChild(uiCanvas, "BeanProgressPanel");
            SetupBeanProgressPanel(beanProgressPanel);

            // Injection 연결 (BeanProgress만 사용, ZoneNotification은 Toast로 대체)
            SetupUIManagerInjection(luaBehaviour, beanProgressPanel);

            Debug.Log("[Setup] UIManager 설정 완료");
        }

        private static void SetupBeanProgressPanel(GameObject panel)
        {
            // Image 추가 (배경)
            var image = panel.GetComponent<Image>();
            if (image == null)
            {
                image = panel.AddComponent<Image>();
            }
            image.color = new Color(0, 0, 0, 0.6f);

            // RectTransform 설정 (좌측 상단으로 변경)
            var rect = panel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopLeft);
            rect.anchoredPosition = new Vector2(20, -20);
            rect.sizeDelta = new Vector2(320, 60);

            // 콩 슬롯 컨테이너 생성
            var slotsContainer = FindOrCreateChild(panel, "BeanSlotsContainer");
            var slotsRect = slotsContainer.GetComponent<RectTransform>();
            SetAnchorPreset(slotsRect, AnchorPresets.StretchAll);
            slotsRect.offsetMin = new Vector2(10, 10);
            slotsRect.offsetMax = new Vector2(-60, -10);

            // HorizontalLayoutGroup 추가
            var layoutGroup = slotsContainer.GetComponent<UnityEngine.UI.HorizontalLayoutGroup>();
            if (layoutGroup == null)
            {
                layoutGroup = slotsContainer.AddComponent<UnityEngine.UI.HorizontalLayoutGroup>();
            }
            layoutGroup.spacing = 5;
            layoutGroup.childAlignment = TextAnchor.MiddleLeft;
            layoutGroup.childForceExpandWidth = false;
            layoutGroup.childForceExpandHeight = false;
            layoutGroup.childControlWidth = false;
            layoutGroup.childControlHeight = false;

            // 5개의 콩 슬롯 생성
            for (int i = 0; i < 5; i++)
            {
                var slotObj = FindOrCreateChild(slotsContainer, $"BeanSlot_{i}");

                // 슬롯 배경 (빈 슬롯)
                var slotImage = slotObj.GetComponent<Image>();
                if (slotImage == null)
                {
                    slotImage = slotObj.AddComponent<Image>();
                }
                slotImage.color = new Color(0.3f, 0.3f, 0.3f, 0.8f); // 어두운 회색 (빈 슬롯)

                var slotRect = slotObj.GetComponent<RectTransform>();
                slotRect.sizeDelta = new Vector2(35, 35);

                // 채워진 콩 이미지 (자식)
                var fillObj = FindOrCreateChild(slotObj, "Fill");
                var fillImage = fillObj.GetComponent<Image>();
                if (fillImage == null)
                {
                    fillImage = fillObj.AddComponent<Image>();
                }
                fillImage.color = new Color(1f, 0.84f, 0f, 1f); // 황금색 (채워진 콩)

                var fillRect = fillObj.GetComponent<RectTransform>();
                SetAnchorPreset(fillRect, AnchorPresets.StretchAll);
                fillRect.offsetMin = new Vector2(3, 3);
                fillRect.offsetMax = new Vector2(-3, -3);

                // 초기 상태: 비활성화
                fillObj.SetActive(false);
            }

            // BeanProgressFill은 더 이상 사용하지 않지만 호환성 위해 숨김 처리
            var legacyFill = FindOrCreateChild(panel, "BeanProgressFill");
            legacyFill.SetActive(false);

            // BeanCountText (우측에 텍스트 표시)
            var textObj = FindOrCreateTMPText(panel, "BeanCountText");
            var tmp = textObj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "0/5";
                tmp.fontSize = 20;
                tmp.color = Color.white;
                tmp.alignment = TextAlignmentOptions.MidlineRight;
            }
            var textRect = textObj.GetComponent<RectTransform>();
            SetAnchorPreset(textRect, AnchorPresets.MiddleRight);
            textRect.anchoredPosition = new Vector2(-10, 0);
            textRect.sizeDelta = new Vector2(45, 40);
        }

        private static void SetupZoneNotificationPanel(GameObject panel)
        {
            // Image 추가
            var image = panel.GetComponent<Image>();
            if (image == null)
            {
                image = panel.AddComponent<Image>();
            }
            image.color = new Color(0, 0, 0, 0.7f);

            // CanvasGroup 추가 (페이드용)
            var canvasGroup = panel.GetComponent<CanvasGroup>();
            if (canvasGroup == null)
            {
                canvasGroup = panel.AddComponent<CanvasGroup>();
            }
            canvasGroup.alpha = 0f;

            // RectTransform 설정 (상단 중앙)
            var rect = panel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopCenter);
            rect.anchoredPosition = new Vector2(0, -100);
            rect.sizeDelta = new Vector2(400, 100);

            // ZoneNameText 생성
            var nameObj = FindOrCreateTMPText(panel, "ZoneNameText");
            var nameTmp = nameObj.GetComponent<TextMeshProUGUI>();
            if (nameTmp != null)
            {
                nameTmp.text = "구역 이름";
                nameTmp.fontSize = 32;
                nameTmp.fontStyle = FontStyles.Bold;
                nameTmp.color = Color.white;
                nameTmp.alignment = TextAlignmentOptions.Center;
            }
            var nameRect = nameObj.GetComponent<RectTransform>();
            SetAnchorPreset(nameRect, AnchorPresets.TopStretch);
            nameRect.anchoredPosition = new Vector2(0, -10);
            nameRect.sizeDelta = new Vector2(-20, 40);

            // ZoneDescriptionText 생성
            var descObj = FindOrCreateTMPText(panel, "ZoneDescriptionText");
            var descTmp = descObj.GetComponent<TextMeshProUGUI>();
            if (descTmp != null)
            {
                descTmp.text = "구역 설명";
                descTmp.fontSize = 20;
                descTmp.color = new Color(0.8f, 0.8f, 0.8f, 1f);
                descTmp.alignment = TextAlignmentOptions.Center;
            }
            var descRect = descObj.GetComponent<RectTransform>();
            SetAnchorPreset(descRect, AnchorPresets.BottomStretch);
            descRect.anchoredPosition = new Vector2(0, 10);
            descRect.sizeDelta = new Vector2(-20, 40);

            // 초기 비활성화
            panel.SetActive(false);
        }

        private static void SetupUIManagerInjection(MonoBehaviour luaBehaviour, GameObject beanProgressPanel)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // BeanProgress 관련 Injection만 설정 (ZoneNotification은 Toast 사용)
            var gameObjectValues = new[]
            {
                ("BeanProgressPanel", beanProgressPanel),
                ("BeanProgressFill", FindChild(beanProgressPanel, "BeanProgressFill")),
                ("BeanCountText", FindChild(beanProgressPanel, "BeanCountText"))
            };

            SetGameObjectInjections(injection, gameObjectValues);

            Debug.Log("[Setup] UIManager Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/2-5. SoundManager 설정", false, 100)]
        public static void SetupSoundManager()
        {
            Debug.Log("[Setup] SoundManager 설정 시작");

            // SoundManager 찾기 또는 생성
            var soundManagerObj = GameObject.Find("SoundManager");
            if (soundManagerObj == null)
            {
                soundManagerObj = new GameObject("SoundManager");
                Debug.Log("[Setup] SoundManager 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(soundManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Managers/SoundManager.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] SoundManager.lua 연결됨");
                }
                else
                {
                    Debug.LogWarning("[Setup] SoundManager.lua를 찾을 수 없습니다.");
                }
            }

            // 크로스페이드용 BGM 인스턴스 A, B 생성
            var bgmInstanceA = CreateAudioChild(soundManagerObj, "BGM_A", true);
            var bgmInstanceB = CreateAudioChild(soundManagerObj, "BGM_B", true);

            // Injection 연결
            if (luaBehaviour != null)
            {
                SetupSoundManagerInjection(luaBehaviour, bgmInstanceA, bgmInstanceB);
            }

            // 테스트용 오디오 자식 오브젝트 생성 (BGM 2개, SFX 1개)
            CreateAudioChild(soundManagerObj, "Audio_BGM_Main", true);
            CreateAudioChild(soundManagerObj, "Audio_BGM_Calm", true);
            CreateAudioChild(soundManagerObj, "Audio_SFX_Bean", false);

            Debug.Log("[Setup] SoundManager 설정 완료");
            EditorUtility.DisplayDialog("SoundManager 설정 완료",
                "SoundManager 구조가 생성되었습니다!\n\n" +
                "구조:\n" +
                "- BGM_A (크로스페이드용)\n" +
                "- BGM_B (크로스페이드용)\n" +
                "- Audio_BGM_Main (테스트 BGM 1)\n" +
                "- Audio_BGM_Calm (테스트 BGM 2)\n" +
                "- Audio_SFX_Bean (콩 획득 효과음)\n\n" +
                "각 오브젝트의 VivenAudioEventInstance에\n" +
                "AudioClip을 수동으로 연결해주세요.",
                "확인");
        }

        // VivenAudioEventInstance 자식 오브젝트 생성
        private static GameObject CreateAudioChild(GameObject parent, string name, bool isBgm)
        {
            // 기존 자식 찾기
            var existingChild = parent.transform.Find(name);
            if (existingChild != null)
            {
                Debug.Log($"[Setup] {name} 이미 존재함");
                return existingChild.gameObject;
            }

            // 새 자식 생성
            var child = new GameObject(name);
            child.transform.SetParent(parent.transform);
            child.transform.localPosition = Vector3.zero;

            // VivenAudioEventInstance 추가
            var audioType = FindType("Twoz.Viven.Audio.Data.VivenAudioEventInstance");

            if (audioType != null)
            {
                var audioComp = child.AddComponent(audioType);

                // BGM인 경우 groupType을 Bgm으로 설정
                var groupTypeField = audioType.GetField("groupType");
                if (groupTypeField != null)
                {
                    var mixerType = FindType("Twoz.Viven.Audio.VivenAudioMixerGroupType");
                    if (mixerType != null)
                    {
                        // Bgm = 3, Sfx = 2
                        var enumValue = System.Enum.ToObject(mixerType, isBgm ? 3 : 2);
                        groupTypeField.SetValue(audioComp, enumValue);
                    }
                }

                // BGM인 경우 루프 설정
                var loopField = audioType.GetField("isLoopingOnStart");
                if (loopField != null)
                {
                    loopField.SetValue(audioComp, isBgm);
                }

                Debug.Log($"[Setup] {name} 생성됨 (VivenAudioEventInstance 추가)");
            }
            else
            {
                Debug.LogWarning($"[Setup] VivenAudioEventInstance 타입을 찾을 수 없음 - {name}");
            }

            return child;
        }

        // SoundManager Injection 설정
        private static void SetupSoundManagerInjection(MonoBehaviour luaBehaviour, GameObject bgmA, GameObject bgmB)
        {
            var injectionField = luaBehaviour.GetType().GetField("injection",
                System.Reflection.BindingFlags.Public | System.Reflection.BindingFlags.Instance);

            if (injectionField == null)
            {
                Debug.LogWarning("[Setup] injection 필드를 찾을 수 없음");
                return;
            }

            var injection = injectionField.GetValue(luaBehaviour);
            if (injection == null)
            {
                Debug.LogWarning("[Setup] injection이 null임");
                return;
            }

            // VivenAudioEventInstance 타입 찾기
            var audioType = FindType("Twoz.Viven.Audio.Data.VivenAudioEventInstance");
            if (audioType == null)
            {
                Debug.LogWarning("[Setup] VivenAudioEventInstance 타입을 찾을 수 없음");
                return;
            }

            Component compA = bgmA?.GetComponent(audioType);
            Component compB = bgmB?.GetComponent(audioType);

            if (compA == null || compB == null)
            {
                Debug.LogWarning("[Setup] BGM 인스턴스 컴포넌트를 찾을 수 없음");
                return;
            }

            // gameObjects 배열에 추가 (VivenAudioEventInstance → Component로 처리)
            var gameObjectsField = injection.GetType().GetField("gameObjects");
            if (gameObjectsField != null)
            {
                var currentArray = gameObjectsField.GetValue(injection) as System.Array;
                var elementType = gameObjectsField.FieldType.GetElementType();

                if (elementType != null)
                {
                    int existingLength = currentArray?.Length ?? 0;
                    var newArray = System.Array.CreateInstance(elementType, existingLength + 2);

                    if (currentArray != null)
                    {
                        System.Array.Copy(currentArray, newArray, existingLength);
                    }

                    var nameField = elementType.GetField("name");
                    var valueField = elementType.GetField("value");

                    var itemA = System.Activator.CreateInstance(elementType);
                    nameField?.SetValue(itemA, "BgmInstanceA");
                    valueField?.SetValue(itemA, compA);
                    newArray.SetValue(itemA, existingLength);

                    var itemB = System.Activator.CreateInstance(elementType);
                    nameField?.SetValue(itemB, "BgmInstanceB");
                    valueField?.SetValue(itemB, compB);
                    newArray.SetValue(itemB, existingLength + 1);

                    gameObjectsField.SetValue(injection, newArray);

                    EditorUtility.SetDirty(luaBehaviour);
                    Debug.Log("[Setup] SoundManager Injection 설정 완료 (BgmInstanceA, BgmInstanceB)");
                }
            }
        }

        [MenuItem("1st/Test Scene Setup/2-3. ZoneTrigger 설정 (입구 + 청계사)", false, 100)]
        public static void SetupZoneTriggers()
        {
            Debug.Log("[Setup] ZoneTrigger 설정 시작 (2개)");

            // ZoneTriggers 컨테이너 찾기 또는 생성
            var container = GameObject.Find("ZoneTriggers");
            if (container == null)
            {
                container = new GameObject("ZoneTriggers");
                Debug.Log("[Setup] ZoneTriggers 컨테이너 생성됨");
            }

            // 1. 입구 광장 Zone Trigger
            SetupZoneTriggerAsChild(
                container,
                "Entrance",
                "Entrance",
                new Vector3(0, 5, 0),      // 입구 위치 (스폰 포인트 근처)
                new Vector3(30, 10, 30)    // 크기
            );

            // 2. 청계사 Zone Trigger
            SetupZoneTriggerAsChild(
                container,
                "Cheonggyesa",
                "Cheonggyesa",
                new Vector3(50, 5, 50),    // 청계사 위치 (입구에서 떨어진 곳)
                new Vector3(40, 10, 40)    // 크기
            );

            Debug.Log("[Setup] ZoneTrigger 설정 완료 (2개)");
            EditorUtility.DisplayDialog("완료",
                "ZoneTrigger 2개가 설정되었습니다!\n\n" +
                "구조:\n" +
                "ZoneTriggers/\n" +
                "  ├─ Entrance (입구 광장)\n" +
                "  └─ Cheonggyesa (청계사)\n\n" +
                "각 트리거의 위치와 크기를 씬에 맞게 조정하세요.",
                "확인");
        }

        private static void SetupZoneTriggerAsChild(GameObject parent, string name, string zoneName, Vector3 position, Vector3 size)
        {
            // 기존 자식 찾기
            var existingChild = parent.transform.Find(name);
            GameObject triggerObj;

            if (existingChild != null)
            {
                triggerObj = existingChild.gameObject;
                Debug.Log($"[Setup] {name} 이미 존재함");
            }
            else
            {
                triggerObj = new GameObject(name);
                triggerObj.transform.SetParent(parent.transform);
                triggerObj.transform.position = position;
                Debug.Log($"[Setup] {name} 생성됨");
            }

            // Box Collider 추가
            var boxCollider = triggerObj.GetComponent<BoxCollider>();
            if (boxCollider == null)
            {
                boxCollider = triggerObj.AddComponent<BoxCollider>();
            }
            boxCollider.isTrigger = true;
            boxCollider.size = size;

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(triggerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Zones/ZoneTrigger.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log($"[Setup] {name}: ZoneTrigger.lua 연결됨");
                }

                // String Injection: ZoneName
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetStringInjection(injection, "ZoneName", zoneName);
                    Debug.Log($"[Setup] {name}: ZoneName = {zoneName}");
                }
            }
        }

        private static void SetupZoneTrigger(string name, string zoneName, Vector3 position, Vector3 size)
        {
            var triggerObj = GameObject.Find(name);
            if (triggerObj == null)
            {
                triggerObj = new GameObject(name);
                triggerObj.transform.position = position;
                Debug.Log($"[Setup] {name} 생성됨");
            }

            // Box Collider 추가
            var boxCollider = triggerObj.GetComponent<BoxCollider>();
            if (boxCollider == null)
            {
                boxCollider = triggerObj.AddComponent<BoxCollider>();
            }
            boxCollider.isTrigger = true;
            boxCollider.size = size;

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(triggerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Zones/ZoneTrigger.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log($"[Setup] {name}: ZoneTrigger.lua 연결됨");
                }

                // String Injection: ZoneName
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetStringInjection(injection, "ZoneName", zoneName);
                    Debug.Log($"[Setup] {name}: ZoneName = {zoneName}");
                }
            }
        }

        [MenuItem("1st/Test Scene Setup/3. DialogueSystem 설정", false, 101)]
        public static void SetupDialogueSystem()
        {
            Debug.Log("[Setup] DialogueSystem 설정 시작");

            // DialogueSystem 찾기 또는 생성
            var dialogueSystemObj = GameObject.Find("DialogueSystem");
            if (dialogueSystemObj == null)
            {
                dialogueSystemObj = new GameObject("DialogueSystem");
                Debug.Log("[Setup] DialogueSystem 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(dialogueSystemObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Systems/DialogueSystem.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] DialogueSystem.lua 연결됨");
                }
            }

            // DialogueCanvas 찾기 또는 생성
            var dialogueCanvas = GameObject.Find("DialogueCanvas");
            if (dialogueCanvas == null)
            {
                dialogueCanvas = CreateCanvas("DialogueCanvas", null);
            }

            // Canvas 설정
            var canvas = dialogueCanvas.GetComponent<Canvas>();
            if (canvas != null)
            {
                canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            }

            var canvasScaler = dialogueCanvas.GetComponent<CanvasScaler>();
            if (canvasScaler != null)
            {
                canvasScaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
                canvasScaler.referenceResolution = new Vector2(1920, 1080);
            }

            // DialoguePanel 찾기 또는 생성
            var dialoguePanel = FindOrCreateChild(dialogueCanvas, "DialoguePanel");
            SetupDialoguePanel(dialoguePanel);

            // ChoicePanel 찾기 또는 생성
            var choicePanel = FindOrCreateChild(dialogueCanvas, "ChoicePanel");
            SetupChoicePanel(choicePanel);

            // Injection 연결
            SetupDialogueSystemInjection(luaBehaviour, dialoguePanel, choicePanel);

            Debug.Log("[Setup] DialogueSystem 설정 완료");
        }

        private static void SetupDialoguePanel(GameObject dialoguePanel)
        {
            // Image 추가
            var image = dialoguePanel.GetComponent<Image>();
            if (image == null)
            {
                image = dialoguePanel.AddComponent<Image>();
            }
            image.color = new Color(0, 0, 0, 0.78f); // 반투명 검은색

            // RectTransform 설정
            var rect = dialoguePanel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.BottomStretch);
            rect.sizeDelta = new Vector2(0, 200);
            rect.anchoredPosition = new Vector2(0, 100);

            // Button 컴포넌트 추가
            var button = dialoguePanel.GetComponent<Button>();
            if (button == null)
            {
                button = dialoguePanel.AddComponent<Button>();
            }
            button.transition = Selectable.Transition.None;

            // 자식 UI 생성
            var npcNameText = FindOrCreateTMPText(dialoguePanel, "NpcNameText");
            SetupNpcNameText(npcNameText);

            var dialogueText = FindOrCreateTMPText(dialoguePanel, "DialogueText");
            SetupDialogueText(dialogueText);

            var continueHint = FindOrCreateTMPText(dialoguePanel, "ContinueHint");
            SetupContinueHint(continueHint);
        }

        private static void SetupNpcNameText(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "NPC Name";
                tmp.fontSize = 28;
                tmp.color = Color.yellow;
                tmp.fontStyle = FontStyles.Bold;
                tmp.alignment = TextAlignmentOptions.TopLeft;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopLeft);
            rect.anchoredPosition = new Vector2(30, -30);
            rect.sizeDelta = new Vector2(300, 40);
        }

        private static void SetupDialogueText(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "Dialogue text will appear here...";
                tmp.fontSize = 24;
                tmp.color = Color.white;
                tmp.alignment = TextAlignmentOptions.TopLeft;
                tmp.enableWordWrapping = true;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.StretchAll);
            rect.offsetMin = new Vector2(30, 50);
            rect.offsetMax = new Vector2(-30, -80);
        }

        private static void SetupContinueHint(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "Press SPACE or click to continue...";
                tmp.fontSize = 18;
                tmp.color = new Color(0.7f, 0.7f, 0.7f, 1f);
                tmp.alignment = TextAlignmentOptions.BottomRight;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.BottomRight);
            rect.anchoredPosition = new Vector2(-30, 20);
            rect.sizeDelta = new Vector2(400, 30);
        }

        private static void SetupChoicePanel(GameObject choicePanel)
        {
            // Image 추가
            var image = choicePanel.GetComponent<Image>();
            if (image == null)
            {
                image = choicePanel.AddComponent<Image>();
            }
            image.color = new Color(0.5f, 0.5f, 0.5f, 0.6f); // 반투명 회색

            // RectTransform 설정
            var rect = choicePanel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.MiddleCenter);
            rect.sizeDelta = new Vector2(600, 100);
            rect.anchoredPosition = Vector2.zero;

            // 버튼 생성
            var acceptButton = FindOrCreateButton(choicePanel, "AcceptButton", "Accept", new Color(0, 0.78f, 0, 1));
            var acceptRect = acceptButton.GetComponent<RectTransform>();
            acceptRect.anchoredPosition = new Vector2(-150, 0);
            acceptRect.sizeDelta = new Vector2(200, 60);

            var declineButton = FindOrCreateButton(choicePanel, "DeclineButton", "Decline", new Color(0.78f, 0, 0, 1));
            var declineRect = declineButton.GetComponent<RectTransform>();
            declineRect.anchoredPosition = new Vector2(150, 0);
            declineRect.sizeDelta = new Vector2(200, 60);

            // 비활성화
            choicePanel.SetActive(false);
        }

        private static void SetupDialogueSystemInjection(MonoBehaviour luaBehaviour, GameObject dialoguePanel, GameObject choicePanel)
        {
            if (luaBehaviour == null) return;

            // injection 필드 가져오기
            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // GameObject Injection 설정
            var gameObjectValues = new[]
            {
                new { name = "DialoguePanel", value = dialoguePanel },
                new { name = "ChoicePanel", value = choicePanel },
                new { name = "NpcNameText", value = FindChild(dialoguePanel, "NpcNameText") },
                new { name = "DialogueText", value = FindChild(dialoguePanel, "DialogueText") },
                new { name = "ContinueHint", value = FindChild(dialoguePanel, "ContinueHint") },
                new { name = "AcceptButton", value = FindChild(choicePanel, "AcceptButton") },
                new { name = "DeclineButton", value = FindChild(choicePanel, "DeclineButton") }
            };

            SetGameObjectInjections(injection, gameObjectValues.Select(x => (x.name, x.value)).ToArray());

            // VivenScript Injection: DialogueDataScript
            var dialogueDataScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Data/DialogueData.lua");
            if (dialogueDataScript != null)
            {
                SetVivenScriptInjection(injection, "DialogueDataScript", dialogueDataScript);
                Debug.Log("[Setup] DialogueDataScript 연결됨");
            }

            Debug.Log("[Setup] DialogueSystem Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/4. QuestManager 설정", false, 102)]
        public static void SetupQuestManager()
        {
            Debug.Log("[Setup] QuestManager 설정 시작");

            // QuestManager_Cheonggyesa 찾기 또는 생성
            var questManagerObj = GameObject.Find("QuestManager_Cheonggyesa");
            if (questManagerObj == null)
            {
                questManagerObj = new GameObject("QuestManager_Cheonggyesa");
                Debug.Log("[Setup] QuestManager_Cheonggyesa 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(questManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Quests/CheonggeyesaQuest.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] CheonggeyesaQuest.lua 연결됨");
                }
            }

            // QuestCanvas 찾기 또는 생성
            var questCanvas = FindOrCreateChild(questManagerObj, "QuestCanvas");
            SetupQuestCanvas(questCanvas);

            // QuestPanel 찾기 또는 생성
            var questPanel = FindOrCreateChild(questCanvas, "QuestPanel");
            SetupQuestPanel(questPanel);

            // Injection 연결
            SetupQuestManagerInjection(luaBehaviour, questPanel);

            Debug.Log("[Setup] QuestManager 설정 완료");
        }

        private static void SetupQuestCanvas(GameObject questCanvas)
        {
            // Canvas 컴포넌트 추가
            var canvas = questCanvas.GetComponent<Canvas>();
            if (canvas == null)
            {
                canvas = questCanvas.AddComponent<Canvas>();
            }
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;

            // CanvasScaler 추가
            var canvasScaler = questCanvas.GetComponent<CanvasScaler>();
            if (canvasScaler == null)
            {
                canvasScaler = questCanvas.AddComponent<CanvasScaler>();
            }
            canvasScaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            canvasScaler.referenceResolution = new Vector2(1920, 1080);

            // GraphicRaycaster 추가
            if (questCanvas.GetComponent<GraphicRaycaster>() == null)
            {
                questCanvas.AddComponent<GraphicRaycaster>();
            }
        }

        private static void SetupQuestPanel(GameObject questPanel)
        {
            // Image 추가
            var image = questPanel.GetComponent<Image>();
            if (image == null)
            {
                image = questPanel.AddComponent<Image>();
            }
            image.color = new Color(0, 0.4f, 0.8f, 0.7f); // 반투명 파란색

            // RectTransform 설정
            var rect = questPanel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopRight);
            rect.anchoredPosition = new Vector2(-20, -20);
            rect.sizeDelta = new Vector2(300, 150);

            // 자식 UI 생성
            var titleText = FindOrCreateTMPText(questPanel, "TitleText");
            SetupQuestTitleText(titleText);

            var hintText = FindOrCreateTMPText(questPanel, "HintText");
            SetupQuestHintText(hintText);

            var statusText = FindOrCreateTMPText(questPanel, "StatusText");
            SetupQuestStatusText(statusText);

            // 비활성화
            questPanel.SetActive(false);
        }

        private static void SetupQuestTitleText(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "Find Hidden Statue";
                tmp.fontSize = 26;
                tmp.fontStyle = FontStyles.Bold;
                tmp.color = Color.white;
                tmp.alignment = TextAlignmentOptions.Top;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopStretch);
            rect.anchoredPosition = new Vector2(0, -20);
            rect.sizeDelta = new Vector2(-20, 40);
        }

        private static void SetupQuestHintText(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "Find the real statue";
                tmp.fontSize = 18;
                tmp.color = Color.white;
                tmp.alignment = TextAlignmentOptions.Center;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.MiddleStretch);
            rect.anchoredPosition = Vector2.zero;
            rect.sizeDelta = new Vector2(-20, 50);
        }

        private static void SetupQuestStatusText(GameObject obj)
        {
            var tmp = obj.GetComponent<TextMeshProUGUI>();
            if (tmp != null)
            {
                tmp.text = "";
                tmp.fontSize = 20;
                tmp.color = Color.yellow;
                tmp.alignment = TextAlignmentOptions.Bottom;
            }

            var rect = obj.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.BottomStretch);
            rect.anchoredPosition = new Vector2(0, 20);
            rect.sizeDelta = new Vector2(-20, 30);
        }

        private static void SetupQuestManagerInjection(MonoBehaviour luaBehaviour, GameObject questPanel)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            var gameObjectValues = new[]
            {
                ("QuestPanel", questPanel),
                ("TitleText", FindChild(questPanel, "TitleText")),
                ("HintText", FindChild(questPanel, "HintText")),
                ("StatusText", FindChild(questPanel, "StatusText"))
            };

            SetGameObjectInjections(injection, gameObjectValues);

            Debug.Log("[Setup] QuestManager Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/5. NPC 설정 (혜안 스님)", false, 103)]
        public static void SetupNPC()
        {
            Debug.Log("[Setup] NPC 설정 시작");

            // NPC_Monk 찾기 또는 생성
            var npcObj = GameObject.Find("NPC_Monk");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_Monk";
                npcObj.transform.position = new Vector3(0, 1, 5);
                Debug.Log("[Setup] NPC_Monk 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] NPCInteraction.lua 연결됨");
                }
            }

            // OutlineModule 추가 (있으면)
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VObject 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.VObject");

            // Collider 설정
            var collider = npcObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 2f;
                collider.height = 2f;
            }

            // Injection 연결
            SetupNPCInjection(luaBehaviour);

            Debug.Log("[Setup] NPC 설정 완료");
        }

        private static void SetupNPCInjection(MonoBehaviour luaBehaviour)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // String Injection: NpcId
            SetStringInjection(injection, "NpcId", "npc_cheonggyesa_monk");

            // GameObject Injection
            var dialogueSystemObj = GameObject.Find("DialogueSystem");
            var questObj = GameObject.Find("QuestManager_Cheonggyesa");

            var gameObjectValues = new[]
            {
                ("DialogueSystemObject", dialogueSystemObj),
                ("QuestObject", questObj)
            };

            SetGameObjectInjections(injection, gameObjectValues);

            Debug.Log("[Setup] NPC Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/4-1. TutorialQuest 설정", false, 102)]
        public static void SetupTutorialQuest()
        {
            Debug.Log("[Setup] TutorialQuest 설정 시작");

            // QuestManager_Tutorial 찾기 또는 생성
            var questManagerObj = GameObject.Find("QuestManager_Tutorial");
            if (questManagerObj == null)
            {
                questManagerObj = new GameObject("QuestManager_Tutorial");
                Debug.Log("[Setup] QuestManager_Tutorial 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(questManagerObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Quests/TutorialQuest.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] TutorialQuest.lua 연결됨");
                }
            }

            // QuestCanvas 찾기 또는 생성 (기존 것 재사용 또는 새로 생성)
            var questCanvas = FindOrCreateChild(questManagerObj, "TutorialQuestCanvas");
            SetupTutorialQuestCanvas(questCanvas);

            // QuestPanel 찾기 또는 생성
            var questPanel = FindOrCreateChild(questCanvas, "TutorialQuestPanel");
            SetupTutorialQuestPanel(questPanel);

            // Injection 연결
            SetupTutorialQuestInjection(luaBehaviour, questPanel);

            Debug.Log("[Setup] TutorialQuest 설정 완료");
        }

        private static void SetupTutorialQuestCanvas(GameObject questCanvas)
        {
            // Canvas 컴포넌트 추가
            var canvas = questCanvas.GetComponent<Canvas>();
            if (canvas == null)
            {
                canvas = questCanvas.AddComponent<Canvas>();
            }
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = 5;  // 다른 UI보다 앞에 표시

            // CanvasScaler 추가
            var canvasScaler = questCanvas.GetComponent<CanvasScaler>();
            if (canvasScaler == null)
            {
                canvasScaler = questCanvas.AddComponent<CanvasScaler>();
            }
            canvasScaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            canvasScaler.referenceResolution = new Vector2(1920, 1080);

            // GraphicRaycaster 추가
            if (questCanvas.GetComponent<GraphicRaycaster>() == null)
            {
                questCanvas.AddComponent<GraphicRaycaster>();
            }
        }

        private static void SetupTutorialQuestPanel(GameObject questPanel)
        {
            // Image 추가
            var image = questPanel.GetComponent<Image>();
            if (image == null)
            {
                image = questPanel.AddComponent<Image>();
            }
            image.color = new Color(0.2f, 0.6f, 0.2f, 0.8f);  // 녹색 계열 (튜토리얼 구분)

            // RectTransform 설정 (우측 상단)
            var rect = questPanel.GetComponent<RectTransform>();
            SetAnchorPreset(rect, AnchorPresets.TopRight);
            rect.anchoredPosition = new Vector2(-20, -20);
            rect.sizeDelta = new Vector2(320, 120);

            // 자식 UI 생성
            var titleText = FindOrCreateTMPText(questPanel, "TitleText");
            var titleTmp = titleText.GetComponent<TextMeshProUGUI>();
            if (titleTmp != null)
            {
                titleTmp.text = "튜토리얼";
                titleTmp.fontSize = 24;
                titleTmp.fontStyle = FontStyles.Bold;
                titleTmp.color = Color.white;
                titleTmp.alignment = TextAlignmentOptions.Top;
            }
            var titleRect = titleText.GetComponent<RectTransform>();
            SetAnchorPreset(titleRect, AnchorPresets.TopStretch);
            titleRect.anchoredPosition = new Vector2(0, -15);
            titleRect.sizeDelta = new Vector2(-20, 35);

            var hintText = FindOrCreateTMPText(questPanel, "HintText");
            var hintTmp = hintText.GetComponent<TextMeshProUGUI>();
            if (hintTmp != null)
            {
                hintTmp.text = "메인광장 NPC와 대화하기";
                hintTmp.fontSize = 18;
                hintTmp.color = Color.white;
                hintTmp.alignment = TextAlignmentOptions.Center;
            }
            var hintRect = hintText.GetComponent<RectTransform>();
            SetAnchorPreset(hintRect, AnchorPresets.MiddleStretch);
            hintRect.anchoredPosition = Vector2.zero;
            hintRect.sizeDelta = new Vector2(-20, 40);

            var statusText = FindOrCreateTMPText(questPanel, "StatusText");
            var statusTmp = statusText.GetComponent<TextMeshProUGUI>();
            if (statusTmp != null)
            {
                statusTmp.text = "";
                statusTmp.fontSize = 18;
                statusTmp.color = Color.yellow;
                statusTmp.alignment = TextAlignmentOptions.Bottom;
            }
            var statusRect = statusText.GetComponent<RectTransform>();
            SetAnchorPreset(statusRect, AnchorPresets.BottomStretch);
            statusRect.anchoredPosition = new Vector2(0, 15);
            statusRect.sizeDelta = new Vector2(-20, 25);

            // 초기 비활성화 (스크립트에서 활성화)
            questPanel.SetActive(false);
        }

        private static void SetupTutorialQuestInjection(MonoBehaviour luaBehaviour, GameObject questPanel)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            var gameObjectValues = new[]
            {
                ("QuestPanel", questPanel),
                ("TitleText", FindChild(questPanel, "TitleText")),
                ("HintText", FindChild(questPanel, "HintText")),
                ("StatusText", FindChild(questPanel, "StatusText"))
            };

            SetGameObjectInjections(injection, gameObjectValues);

            Debug.Log("[Setup] TutorialQuest Injection 연결 완료");
        }

        [MenuItem("1st/Test Scene Setup/5-1. 튜토리얼 NPC 설정 (박의왕)", false, 103)]
        public static void SetupTutorialNPC()
        {
            Debug.Log("[Setup] 튜토리얼 NPC (박의왕) 설정 시작");

            // NPC_ParkUiwang 찾기 또는 생성
            var npcObj = GameObject.Find("NPC_ParkUiwang");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_ParkUiwang";
                npcObj.transform.position = new Vector3(0, 1, 0); // 입구 위치 (나중에 조정)
                Debug.Log("[Setup] NPC_ParkUiwang 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] NPCInteraction.lua 연결됨");
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VObject 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.VObject");

            // Collider 설정 (Trigger로 설정)
            var collider = npcObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 2f;  // 플레이어 접근 감지 범위
                collider.height = 2f;
            }

            // Injection 연결 (튜토리얼 전용)
            SetupTutorialNPCInjection(luaBehaviour);

            Debug.Log("[Setup] 튜토리얼 NPC (박의왕) 설정 완료");
            EditorUtility.DisplayDialog("완료", "박의왕 NPC가 설정되었습니다!\n\n위치를 입구(의왕 메인광장)로 이동해주세요.", "확인");
        }

        private static void SetupTutorialNPCInjection(MonoBehaviour luaBehaviour)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // String Injection: NpcId (튜토리얼 NPC ID)
            SetStringInjection(injection, "NpcId", "npc_entrance_parkuiwang");

            // Bool Injection: AutoStartDialogue (자동 대화 시작)
            SetBoolInjection(injection, "AutoStartDialogue", true);

            // GameObject Injection
            var dialogueSystemObj = GameObject.Find("DialogueSystem");
            // 통합된 QuestManager 오브젝트 (TutorialQuest.lua가 붙어 있음)
            var questManagerObj = GameObject.Find("QuestManager");

            // TutorialQuestObject 연결 (통합 QuestManager 사용)
            SetTutorialNPCGameObjectInjections(injection, dialogueSystemObj, questManagerObj);

            Debug.Log("[Setup] 튜토리얼 NPC Injection 연결 완료");
            Debug.Log($"  - NpcId: npc_entrance_parkuiwang");
            Debug.Log($"  - AutoStartDialogue: true");
            Debug.Log($"  - DialogueSystemObject: {(dialogueSystemObj != null ? "연결됨" : "없음")}");
            Debug.Log($"  - TutorialQuestObject: {(questManagerObj != null ? "연결됨 (통합 QuestManager)" : "없음")}");
        }

        private static void SetTutorialNPCGameObjectInjections(object injection, GameObject dialogueSystem, GameObject tutorialQuest)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("gameObjectValues", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();

            // 튜토리얼 NPC에 필요한 injection만 설정
            var valuesList = new System.Collections.Generic.List<(string name, GameObject value)>
            {
                ("DialogueSystemObject", dialogueSystem)
            };

            // TutorialQuestObject 추가 (null 아닌 경우만)
            if (tutorialQuest != null)
                valuesList.Add(("TutorialQuestObject", tutorialQuest));

            var array = Array.CreateInstance(elementType, valuesList.Count);

            for (int i = 0; i < valuesList.Count; i++)
            {
                var element = Activator.CreateInstance(elementType);
                elementType.GetField("name").SetValue(element, valuesList[i].name);
                elementType.GetField("value").SetValue(element, valuesList[i].value);
                array.SetValue(element, i);
            }

            field.SetValue(injection, array);
        }

        [MenuItem("1st/Test Scene Setup/5-2. 모락산 입구 NPC 설정 (산악 안내원)", false, 103)]
        public static void SetupMoraksanGuideNPC() => SetupMoraksanGuideNPC(null);

        public static void SetupMoraksanGuideNPC(Transform parent)
        {
            Debug.Log("[Setup] 모락산 입구 NPC (산악 안내원) 설정 시작");

            // NPC_MoraksanGuide 찾기 또는 생성
            var npcObj = GameObject.Find("NPC_MoraksanGuide");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_MoraksanGuide";
                npcObj.transform.position = new Vector3(10, 1, 0); // 모락산 입구 위치 (나중에 조정)
                Debug.Log("[Setup] NPC_MoraksanGuide 생성됨");
            }

            // 부모 설정
            if (parent != null && npcObj.transform.parent != parent)
            {
                npcObj.transform.SetParent(parent, true);
                Debug.Log("[Setup] NPC_MoraksanGuide를 " + parent.name + " 자식으로 설정");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] NPCInteraction.lua 연결됨");
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VObject 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.VObject");

            // Collider 설정 (Trigger로 설정)
            var collider = npcObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 2f;
                collider.height = 2f;
            }

            // Injection 연결
            SetupMoraksanGuideNPCInjection(luaBehaviour);

            Debug.Log("[Setup] 모락산 입구 NPC (산악 안내원) 설정 완료");
            EditorUtility.DisplayDialog("완료", "산악 안내원 NPC가 설정되었습니다!\n\n위치를 모락산 입구로 이동해주세요.", "확인");
        }

        private static void SetupMoraksanGuideNPCInjection(MonoBehaviour luaBehaviour)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // String Injection: NpcId (모락산 입구 NPC ID)
            SetStringInjection(injection, "NpcId", "npc_moraksan_guide");

            // Bool Injection: AutoStartDialogue (자동 대화 시작 안함)
            SetBoolInjection(injection, "AutoStartDialogue", false);

            // GameObject Injection
            var dialogueSystemObj = GameObject.Find("DialogueSystem");
            var questManagerObj = GameObject.Find("QuestManager");

            SetMoraksanNPCGameObjectInjections(injection, dialogueSystemObj, questManagerObj);

            Debug.Log("[Setup] 모락산 입구 NPC Injection 연결 완료");
            Debug.Log($"  - NpcId: npc_moraksan_guide");
            Debug.Log($"  - AutoStartDialogue: false");
        }

        [MenuItem("1st/Test Scene Setup/5-3. 모락산 정상 NPC 설정 (산지기 어르신)", false, 103)]
        public static void SetupMoraksanHermitNPC() => SetupMoraksanHermitNPC(null);

        public static void SetupMoraksanHermitNPC(Transform parent)
        {
            Debug.Log("[Setup] 모락산 정상 NPC (산지기 어르신) 설정 시작");

            // NPC_MoraksanHermit 찾기 또는 생성
            var npcObj = GameObject.Find("NPC_MoraksanHermit");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_MoraksanHermit";
                npcObj.transform.position = new Vector3(20, 1, 10); // 모락산 정상 위치 (테스트용 - 나중에 실제 정상으로 조정)
                Debug.Log("[Setup] NPC_MoraksanHermit 생성됨");
            }

            // 부모 설정
            if (parent != null && npcObj.transform.parent != parent)
            {
                npcObj.transform.SetParent(parent, true);
                Debug.Log("[Setup] NPC_MoraksanHermit을 " + parent.name + " 자식으로 설정");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log("[Setup] NPCInteraction.lua 연결됨");
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VObject 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.VObject");

            // Collider 설정 (Trigger로 설정)
            var collider = npcObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 2f;
                collider.height = 2f;
            }

            // Injection 연결
            SetupMoraksanHermitNPCInjection(luaBehaviour);

            Debug.Log("[Setup] 모락산 정상 NPC (산지기 어르신) 설정 완료");
            EditorUtility.DisplayDialog("완료", "산지기 어르신 NPC가 설정되었습니다!\n\n위치를 모락산 정상으로 이동해주세요.", "확인");
        }

        private static void SetupMoraksanHermitNPCInjection(MonoBehaviour luaBehaviour)
        {
            if (luaBehaviour == null) return;

            var injection = GetOrCreateInjection(luaBehaviour);
            if (injection == null) return;

            // String Injection: NpcId (모락산 정상 NPC ID)
            SetStringInjection(injection, "NpcId", "npc_moraksan_hermit");

            // Bool Injection: AutoStartDialogue (자동 대화 시작 안함)
            SetBoolInjection(injection, "AutoStartDialogue", false);

            // GameObject Injection
            var dialogueSystemObj = GameObject.Find("DialogueSystem");
            var questManagerObj = GameObject.Find("QuestManager");

            SetMoraksanNPCGameObjectInjections(injection, dialogueSystemObj, questManagerObj);

            Debug.Log("[Setup] 모락산 정상 NPC Injection 연결 완료");
            Debug.Log($"  - NpcId: npc_moraksan_hermit");
            Debug.Log($"  - AutoStartDialogue: false");
        }

        private static void SetMoraksanNPCGameObjectInjections(object injection, GameObject dialogueSystem, GameObject questManager)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("gameObjectValues", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();

            var valuesList = new System.Collections.Generic.List<(string name, GameObject value)>
            {
                ("DialogueSystemObject", dialogueSystem)
            };

            if (questManager != null)
                valuesList.Add(("QuestObject", questManager));

            var array = Array.CreateInstance(elementType, valuesList.Count);

            for (int i = 0; i < valuesList.Count; i++)
            {
                var element = Activator.CreateInstance(elementType);
                elementType.GetField("name").SetValue(element, valuesList[i].name);
                elementType.GetField("value").SetValue(element, valuesList[i].value);
                array.SetValue(element, i);
            }

            field.SetValue(injection, array);
        }

        [MenuItem("1st/Test Scene Setup/5-4. 모락산 전체 세팅", false, 103)]
        public static void SetupMoraksanComplete()
        {
            Debug.Log("[Setup] 모락산 전체 세팅 시작");

            // 1. QuestManager에 MoraksanQuest.lua 추가
            AddMoraksanQuestScript();

            // 2. Moraksan_Zone 부모 오브젝트 생성
            var moraksanZone = GameObject.Find("Moraksan_Zone");
            if (moraksanZone == null)
            {
                moraksanZone = new GameObject("Moraksan_Zone");
                Debug.Log("[Setup] Moraksan_Zone 생성됨");
            }

            // 3. 입구 NPC 설정 (Moraksan_Zone 자식으로)
            SetupMoraksanGuideNPC(moraksanZone.transform);

            // 4. 정상 NPC 설정 (Moraksan_Zone 자식으로)
            SetupMoraksanHermitNPC(moraksanZone.transform);

            // 5. ZoneTriggers에 Moraksan 트리거 추가
            SetupMoraksanZoneTrigger();

            Debug.Log("[Setup] 모락산 전체 세팅 완료");
            EditorUtility.DisplayDialog("모락산 세팅 완료",
                "모락산 퀘스트 구조가 설정되었습니다!\n\n" +
                "구조:\n" +
                "- QuestManager/MoraksanQuest.lua\n" +
                "- Moraksan_Zone/\n" +
                "  ├─ NPC_MoraksanGuide (산악 안내원)\n" +
                "  └─ NPC_MoraksanHermit (산지기 어르신)\n" +
                "- ZoneTriggers/Moraksan (존 트리거)\n\n" +
                "각 NPC 위치를 씬에 맞게 조정하세요.",
                "확인");
        }

        private static void SetupMoraksanZoneTrigger()
        {
            // ZoneTriggers 컨테이너 찾기 또는 생성
            var container = GameObject.Find("ZoneTriggers");
            if (container == null)
            {
                container = new GameObject("ZoneTriggers");
                Debug.Log("[Setup] ZoneTriggers 컨테이너 생성됨");
            }

            // Moraksan Zone Trigger 추가
            SetupZoneTriggerAsChild(
                container,
                "Moraksan",
                "Moraksan",
                new Vector3(15, 5, 5),      // 모락산 구역 위치
                new Vector3(30, 10, 30)     // 크기
            );

            Debug.Log("[Setup] Moraksan ZoneTrigger 추가됨");
        }

        private static void AddMoraksanQuestScript()
        {
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null)
            {
                Debug.LogWarning("[Setup] QuestManager를 찾을 수 없습니다. 먼저 Global QuestManager를 설정하세요.");
                return;
            }

            // MoraksanQuest.lua 추가
            AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/MoraksanQuest.lua", "MoraksanQuest");
            Debug.Log("[Setup] QuestManager에 MoraksanQuest.lua 추가됨");
        }

        [MenuItem("1st/Test Scene Setup/6. Statues 설정", false, 104)]
        public static void SetupStatues()
        {
            Debug.Log("[Setup] Statues 설정 시작");

            // Statue_1 (오답)
            SetupStatue("Statue_1", new Vector3(-3, 0.5f, 2), false);

            // Statue_2 (정답)
            SetupStatue("Statue_2", new Vector3(0, 0.5f, 2), true);

            // Statue_3 (오답)
            SetupStatue("Statue_3", new Vector3(3, 0.5f, 2), false);

            Debug.Log("[Setup] Statues 설정 완료");
        }

        private static void SetupStatue(string name, Vector3 position, bool isTarget)
        {
            var statueObj = GameObject.Find(name);
            if (statueObj == null)
            {
                statueObj = GameObject.CreatePrimitive(PrimitiveType.Cube);
                statueObj.name = name;
                statueObj.transform.position = position;
                statueObj.transform.localScale = new Vector3(0.5f, 1f, 0.5f);
                Debug.Log($"[Setup] {name} 생성됨");
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(statueObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                // Lua 스크립트 연결
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Quests/StatueInteractable.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                    Debug.Log($"[Setup] {name}: StatueInteractable.lua 연결됨");
                }

                // Bool Injection: IsTarget
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetBoolInjection(injection, "IsTarget", isTarget);
                    Debug.Log($"[Setup] {name}: IsTarget = {isTarget}");
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(statueObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // Collider 설정
            var collider = statueObj.GetComponent<BoxCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.size = new Vector3(1.2f, 1.2f, 1.2f);
            }
        }

        [MenuItem("1st/Test Scene Setup/7. Environment 설정", false, 105)]
        public static void SetupEnvironment()
        {
            Debug.Log("[Setup] Environment 설정 시작");

            // Ground 찾기 또는 생성
            var ground = GameObject.Find("Ground");
            if (ground == null)
            {
                var plane = GameObject.Find("Plane");
                if (plane != null)
                {
                    plane.name = "Ground";
                    ground = plane;
                }
                else
                {
                    ground = GameObject.CreatePrimitive(PrimitiveType.Plane);
                    ground.name = "Ground";
                }
            }
            ground.transform.position = Vector3.zero;
            ground.transform.localScale = new Vector3(10, 1, 10);

            // Camera 설정
            var mainCamera = Camera.main;
            if (mainCamera != null)
            {
                mainCamera.transform.position = new Vector3(0, 5, -10);
                mainCamera.transform.rotation = Quaternion.Euler(30, 0, 0);
            }

            // Directional Light 설정
            var lights = UnityEngine.Object.FindObjectsOfType<Light>();
            var directionalLight = lights.FirstOrDefault(l => l.type == LightType.Directional);
            if (directionalLight != null)
            {
                directionalLight.transform.rotation = Quaternion.Euler(50, -30, 0);
            }

            Debug.Log("[Setup] Environment 설정 완료");
        }

        [MenuItem("1st/Test Scene Setup/--- 상태 확인 ---", false, 200)]
        public static void Separator() { }

        [MenuItem("1st/Test Scene Setup/현재 씬 상태 확인", false, 201)]
        public static void CheckSceneStatus()
        {
            Debug.Log("=== 현재 씬 상태 확인 ===");

            CheckObject("GameManager", true, "VivenLuaBehaviour", "VivenCustomSyncView");
            CheckObject("QuestManager", true, "VivenLuaBehaviour", "VivenCustomSyncView");  // 전역 QuestManager
            CheckObject("ZoneManager", true, "VivenLuaBehaviour", "VivenCustomSyncView");   // 전역 ZoneManager
            CheckObject("DialogueSystem", true, "VivenLuaBehaviour");
            CheckObject("DialogueCanvas", false);
            CheckObject("QuestManager_Tutorial", true, "VivenLuaBehaviour");  // 튜토리얼 퀘스트
            CheckObject("QuestManager_Cheonggyesa", true, "VivenLuaBehaviour");
            CheckObject("NPC_Monk", true, "VivenLuaBehaviour", "OutlineModule", "VObject");
            CheckObject("NPC_ParkUiwang", true, "VivenLuaBehaviour", "OutlineModule", "VObject");  // 튜토리얼 NPC
            CheckObject("Statue_1", true, "VivenLuaBehaviour", "OutlineModule");
            CheckObject("Statue_2", true, "VivenLuaBehaviour", "OutlineModule");
            CheckObject("Statue_3", true, "VivenLuaBehaviour", "OutlineModule");
            CheckObject("ZoneTriggers", false);  // 컨테이너
            CheckChildObject("ZoneTriggers", "Entrance", true, "VivenLuaBehaviour", "BoxCollider");
            CheckChildObject("ZoneTriggers", "Cheonggyesa", true, "VivenLuaBehaviour", "BoxCollider");

            Debug.Log("=== 상태 확인 완료 ===");
        }

        private static void CheckObject(string name, bool checkComponents, params string[] componentNames)
        {
            var obj = GameObject.Find(name);
            if (obj == null)
            {
                Debug.LogWarning($"[Missing] {name}");
                return;
            }

            var status = $"[OK] {name}";

            if (checkComponents)
            {
                foreach (var compName in componentNames)
                {
                    var hasComponent = HasComponent(obj, compName);
                    status += hasComponent ? $" [{compName}:O]" : $" [{compName}:X]";
                }
            }

            Debug.Log(status);
        }

        private static void CheckChildObject(string parentName, string childName, bool checkComponents, params string[] componentNames)
        {
            var parent = GameObject.Find(parentName);
            if (parent == null)
            {
                Debug.LogWarning($"[Missing] {parentName}/{childName} (부모 없음)");
                return;
            }

            var childTransform = parent.transform.Find(childName);
            if (childTransform == null)
            {
                Debug.LogWarning($"[Missing] {parentName}/{childName}");
                return;
            }

            var obj = childTransform.gameObject;
            var status = $"[OK] {parentName}/{childName}";

            if (checkComponents)
            {
                foreach (var compName in componentNames)
                {
                    var hasComponent = HasComponent(obj, compName);
                    status += hasComponent ? $" [{compName}:O]" : $" [{compName}:X]";
                }
            }

            Debug.Log(status);
        }

        #region Helper Methods

        private static MonoBehaviour AddOrGetComponent<T>(GameObject obj, string typeName) where T : Component
        {
            var type = FindType(typeName);
            if (type == null)
            {
                Debug.LogWarning($"[Setup] 타입을 찾을 수 없음: {typeName}");
                return null;
            }

            var component = obj.GetComponent(type);
            if (component == null)
            {
                component = obj.AddComponent(type);
                Debug.Log($"[Setup] {typeName} 추가됨");
            }

            return component as MonoBehaviour;
        }

        private static bool HasComponent(GameObject obj, string typeName)
        {
            var type = FindType(typeName);
            if (type == null) return false;
            return obj.GetComponent(type) != null;
        }

        private static Type FindType(string typeName)
        {
            // 전체 이름으로 검색
            var type = Type.GetType(typeName);
            if (type != null) return type;

            // 모든 어셈블리에서 검색
            foreach (var assembly in AppDomain.CurrentDomain.GetAssemblies())
            {
                type = assembly.GetType(typeName);
                if (type != null) return type;

                // 짧은 이름으로도 검색
                var shortName = typeName.Split('.').Last();
                type = assembly.GetTypes().FirstOrDefault(t => t.Name == shortName);
                if (type != null) return type;
            }

            return null;
        }

        private static void SetFieldValue(object obj, string fieldName, object value)
        {
            var type = obj.GetType();
            var field = type.GetField(fieldName, BindingFlags.Public | BindingFlags.Instance);
            if (field != null)
            {
                field.SetValue(obj, value);
            }
            else
            {
                Debug.LogWarning($"[Setup] 필드를 찾을 수 없음: {fieldName}");
            }
        }

        private static object GetOrCreateInjection(MonoBehaviour luaBehaviour)
        {
            var type = luaBehaviour.GetType();
            var field = type.GetField("injection", BindingFlags.Public | BindingFlags.Instance);
            if (field == null)
            {
                Debug.LogWarning("[Setup] injection 필드를 찾을 수 없음");
                return null;
            }

            var injection = field.GetValue(luaBehaviour);
            if (injection == null)
            {
                var injectionType = field.FieldType;
                injection = Activator.CreateInstance(injectionType);
                field.SetValue(luaBehaviour, injection);
            }

            return injection;
        }

        private static void SetGameObjectInjections(object injection, (string name, GameObject value)[] values)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("gameObjectValues", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, values.Length);

            for (int i = 0; i < values.Length; i++)
            {
                var element = Activator.CreateInstance(elementType);
                elementType.GetField("name").SetValue(element, values[i].name);
                elementType.GetField("value").SetValue(element, values[i].value);
                array.SetValue(element, i);
            }

            field.SetValue(injection, array);
        }

        private static void SetStringInjection(object injection, string name, string value)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("stringValue", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, 1);

            var element = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element, name);
            elementType.GetField("value").SetValue(element, value);
            array.SetValue(element, 0);

            field.SetValue(injection, array);
        }

        private static void SetBoolInjection(object injection, string name, bool value)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("boolValue", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, 1);

            var element = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element, name);
            elementType.GetField("value").SetValue(element, value);
            array.SetValue(element, 0);

            field.SetValue(injection, array);
        }

        private static void SetVivenScriptInjection(object injection, string name, UnityEngine.Object scriptAsset)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("vivenScriptValue", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, 1);

            var element = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element, name);
            elementType.GetField("value").SetValue(element, scriptAsset);
            array.SetValue(element, 0);

            field.SetValue(injection, array);
        }

        private static GameObject CreateCanvas(string name, Transform parent)
        {
            var canvasObj = new GameObject(name);
            if (parent != null)
            {
                canvasObj.transform.SetParent(parent);
            }

            var canvas = canvasObj.AddComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;

            canvasObj.AddComponent<CanvasScaler>();
            canvasObj.AddComponent<GraphicRaycaster>();

            return canvasObj;
        }

        private static GameObject FindOrCreateChild(GameObject parent, string childName)
        {
            var child = parent.transform.Find(childName)?.gameObject;
            if (child == null)
            {
                child = new GameObject(childName);
                child.transform.SetParent(parent.transform, false);
                child.AddComponent<RectTransform>();
            }
            return child;
        }

        private static GameObject FindChild(GameObject parent, string childName)
        {
            return parent.transform.Find(childName)?.gameObject;
        }

        private static GameObject FindOrCreateTMPText(GameObject parent, string name)
        {
            var obj = parent.transform.Find(name)?.gameObject;
            if (obj == null)
            {
                obj = new GameObject(name);
                obj.transform.SetParent(parent.transform, false);
                obj.AddComponent<RectTransform>();
                obj.AddComponent<TextMeshProUGUI>();
            }
            else if (obj.GetComponent<TextMeshProUGUI>() == null)
            {
                obj.AddComponent<TextMeshProUGUI>();
            }
            return obj;
        }

        private static GameObject FindOrCreateButton(GameObject parent, string name, string text, Color bgColor)
        {
            var obj = parent.transform.Find(name)?.gameObject;
            if (obj == null)
            {
                obj = new GameObject(name);
                obj.transform.SetParent(parent.transform, false);
                obj.AddComponent<RectTransform>();

                var image = obj.AddComponent<Image>();
                image.color = bgColor;

                var button = obj.AddComponent<Button>();
                button.targetGraphic = image;

                // 텍스트 자식 생성
                var textObj = new GameObject("Text (TMP)");
                textObj.transform.SetParent(obj.transform, false);
                var textRect = textObj.AddComponent<RectTransform>();
                SetAnchorPreset(textRect, AnchorPresets.StretchAll);
                textRect.offsetMin = Vector2.zero;
                textRect.offsetMax = Vector2.zero;

                var tmp = textObj.AddComponent<TextMeshProUGUI>();
                tmp.text = text;
                tmp.fontSize = 28;
                tmp.color = Color.white;
                tmp.alignment = TextAlignmentOptions.Center;
            }
            return obj;
        }

        private enum AnchorPresets
        {
            TopLeft, TopCenter, TopRight, TopStretch,
            MiddleLeft, MiddleCenter, MiddleRight, MiddleStretch,
            BottomLeft, BottomCenter, BottomRight, BottomStretch,
            StretchLeft, StretchCenter, StretchRight, StretchAll
        }
        // Note: TopCenter case added in SetAnchorPreset switch

        private static void SetAnchorPreset(RectTransform rect, AnchorPresets preset)
        {
            switch (preset)
            {
                case AnchorPresets.TopLeft:
                    rect.anchorMin = new Vector2(0, 1);
                    rect.anchorMax = new Vector2(0, 1);
                    rect.pivot = new Vector2(0, 1);
                    break;
                case AnchorPresets.TopRight:
                    rect.anchorMin = new Vector2(1, 1);
                    rect.anchorMax = new Vector2(1, 1);
                    rect.pivot = new Vector2(1, 1);
                    break;
                case AnchorPresets.TopCenter:
                    rect.anchorMin = new Vector2(0.5f, 1);
                    rect.anchorMax = new Vector2(0.5f, 1);
                    rect.pivot = new Vector2(0.5f, 1);
                    break;
                case AnchorPresets.TopStretch:
                    rect.anchorMin = new Vector2(0, 1);
                    rect.anchorMax = new Vector2(1, 1);
                    rect.pivot = new Vector2(0.5f, 1);
                    break;
                case AnchorPresets.MiddleCenter:
                    rect.anchorMin = new Vector2(0.5f, 0.5f);
                    rect.anchorMax = new Vector2(0.5f, 0.5f);
                    rect.pivot = new Vector2(0.5f, 0.5f);
                    break;
                case AnchorPresets.MiddleStretch:
                    rect.anchorMin = new Vector2(0, 0.5f);
                    rect.anchorMax = new Vector2(1, 0.5f);
                    rect.pivot = new Vector2(0.5f, 0.5f);
                    break;
                case AnchorPresets.BottomRight:
                    rect.anchorMin = new Vector2(1, 0);
                    rect.anchorMax = new Vector2(1, 0);
                    rect.pivot = new Vector2(1, 0);
                    break;
                case AnchorPresets.BottomStretch:
                    rect.anchorMin = new Vector2(0, 0);
                    rect.anchorMax = new Vector2(1, 0);
                    rect.pivot = new Vector2(0.5f, 0);
                    break;
                case AnchorPresets.StretchAll:
                    rect.anchorMin = Vector2.zero;
                    rect.anchorMax = Vector2.one;
                    rect.pivot = new Vector2(0.5f, 0.5f);
                    break;
            }
        }

        #endregion

        #region Three Brothers Quest Setup

        [MenuItem("1st/Test Scene Setup/5-5. 삼형제 바위 전체 세팅", false, 104)]
        public static void SetupThreeBrothersComplete()
        {
            Debug.Log("[Setup] 삼형제 바위 전체 세팅 시작");

            // 1. QuestManager에 ThreeBrothersQuest.lua 추가
            AddThreeBrothersQuestScript();

            // 2. ThreeBrothers_Zone 부모 오브젝트 생성
            var brothersZone = GameObject.Find("ThreeBrothers_Zone");
            if (brothersZone == null)
            {
                brothersZone = new GameObject("ThreeBrothers_Zone");
                Debug.Log("[Setup] ThreeBrothers_Zone 생성됨");
            }

            // 3. NPC 설정 (보라)
            SetupThreeBrothersNPC(brothersZone.transform);

            // 4. 소켓 3개 생성
            SetupThreeBrotherSocket(brothersZone.transform, "Socket_A", "A", "chives", new Vector3(0, 1, 5));
            SetupThreeBrotherSocket(brothersZone.transform, "Socket_B", "B", "honey", new Vector3(3, 1, 5));
            SetupThreeBrotherSocket(brothersZone.transform, "Socket_C", "C", "mushroom", new Vector3(6, 1, 5));

            // 5. 아이템 3개 생성
            SetupCollectibleItem(brothersZone.transform, "Item_Chives", "chives", new Vector3(-3, 1.5f, 0));
            SetupCollectibleItem(brothersZone.transform, "Item_Honey", "honey", new Vector3(0, 1.5f, 0));
            SetupCollectibleItem(brothersZone.transform, "Item_Mushroom", "mushroom", new Vector3(3, 1.5f, 0));

            // 6. ThreeBrothersQuest에 소켓 연결
            ConnectThreeBrothersQuestSockets();

            Debug.Log("[Setup] 삼형제 바위 전체 세팅 완료");
            EditorUtility.DisplayDialog("삼형제 바위 세팅 완료",
                "삼형제 바위 퀘스트 구조가 설정되었습니다!\n\n" +
                "구조:\n" +
                "- QuestManager/ThreeBrothersQuest.lua\n" +
                "- ThreeBrothers_Zone/\n" +
                "  ├─ NPC_Bora (보라)\n" +
                "  ├─ Socket_A (부추)\n" +
                "  ├─ Socket_B (벌꿀)\n" +
                "  ├─ Socket_C (버섯)\n" +
                "  ├─ Item_Chives (월암 부추)\n" +
                "  ├─ Item_Honey (청계산 벌꿀)\n" +
                "  └─ Item_Mushroom (표고버섯)\n\n" +
                "각 오브젝트 위치를 씬에 맞게 조정하세요.",
                "확인");
        }

        private static void AddThreeBrothersQuestScript()
        {
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null)
            {
                Debug.LogWarning("[Setup] QuestManager를 찾을 수 없습니다. 먼저 Global QuestManager를 설정하세요.");
                return;
            }

            // ThreeBrothersQuest.lua 추가
            AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/ThreeBrothersQuest.lua", "ThreeBrothersQuest");
            Debug.Log("[Setup] QuestManager에 ThreeBrothersQuest.lua 추가됨");
        }

        private static void SetupThreeBrothersNPC(Transform parent)
        {
            Debug.Log("[Setup] 삼형제 바위 NPC (보라) 설정 시작");

            var npcObj = GameObject.Find("NPC_Bora");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_Bora";
                npcObj.transform.position = new Vector3(-5, 1, 3);
                Debug.Log("[Setup] NPC_Bora 생성됨");
            }

            if (parent != null && npcObj.transform.parent != parent)
            {
                npcObj.transform.SetParent(parent);
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                }

                // Injection 설정
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetStringInjection(injection, "NpcId", "npc_brothers_bora");
                    SetBoolInjection(injection, "AutoStartDialogue", false);
                }
            }

            // VObject, OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(npcObj, "Twoz.Viven.Interactions.VObject");
            AddOrGetComponent<MonoBehaviour>(npcObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // Collider를 Trigger로 설정
            var collider = npcObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 1.5f;
            }

            Debug.Log("[Setup] NPC_Bora 설정 완료");
        }

        private static void SetupThreeBrotherSocket(Transform parent, string name, string socketId, string acceptedType, Vector3 position)
        {
            Debug.Log($"[Setup] 소켓 {name} 설정 시작");

            var socketObj = GameObject.Find(name);
            if (socketObj == null)
            {
                socketObj = GameObject.CreatePrimitive(PrimitiveType.Cylinder);
                socketObj.name = name;
                socketObj.transform.position = position;
                socketObj.transform.localScale = new Vector3(1, 0.1f, 1);
                Debug.Log($"[Setup] {name} 생성됨");
            }

            if (parent != null && socketObj.transform.parent != parent)
            {
                socketObj.transform.SetParent(parent);
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(socketObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Quests/ThreeBrotherSocket.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                }

                // Injection 설정
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetTwoStringInjections(injection, "SocketId", socketId, "RequiredItemType", acceptedType);
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(socketObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // Collider를 Trigger로 설정
            var collider = socketObj.GetComponent<CapsuleCollider>();
            if (collider != null)
            {
                collider.isTrigger = true;
                collider.radius = 1f;
                collider.height = 2f;
            }

            Debug.Log($"[Setup] {name} 설정 완료 - SocketId: {socketId}, AcceptedType: {acceptedType}");
        }

        private static void SetupCollectibleItem(Transform parent, string name, string itemType, Vector3 position)
        {
            Debug.Log($"[Setup] 아이템 {name} 설정 시작");

            var itemObj = GameObject.Find(name);
            if (itemObj == null)
            {
                itemObj = GameObject.CreatePrimitive(PrimitiveType.Sphere);
                itemObj.name = name;
                itemObj.transform.position = position;
                itemObj.transform.localScale = new Vector3(0.3f, 0.3f, 0.3f);
                Debug.Log($"[Setup] {name} 생성됨");
            }

            if (parent != null && itemObj.transform.parent != parent)
            {
                itemObj.transform.SetParent(parent);
            }

            // VObject 추가 (Grabbable 필수 의존성)
            AddOrGetComponent<MonoBehaviour>(itemObj, "Twoz.Viven.Interactions.VObject");

            // VivenGrabbableModule 추가
            AddOrGetComponent<MonoBehaviour>(itemObj, "Twoz.Viven.Interactions.VivenGrabbableModule");

            // VivenRigidbodyControlModule 추가
            AddOrGetComponent<MonoBehaviour>(itemObj, "Twoz.Viven.Interactions.VivenRigidbodyControlModule");

            // VivenGrabbableRigidView 추가 (멀티플레이 동기화)
            AddOrGetComponent<MonoBehaviour>(itemObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenGrabbableRigidView");

            // Rigidbody 추가 (없으면)
            if (itemObj.GetComponent<Rigidbody>() == null)
            {
                var rb = itemObj.AddComponent<Rigidbody>();
                rb.mass = 0.5f;
            }

            // VivenLuaBehaviour 추가
            var luaBehaviour = AddOrGetComponent<MonoBehaviour>(itemObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
            if (luaBehaviour != null)
            {
                var luaScript = AssetDatabase.LoadAssetAtPath<UnityEngine.Object>($"{SCRIPTS_PATH}/Items/CollectibleItem.lua");
                if (luaScript != null)
                {
                    SetFieldValue(luaBehaviour, "luaScript", luaScript);
                }

                // Injection 설정
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetStringInjection(injection, "ItemType", itemType);
                }
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(itemObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // Collider를 Trigger로 변경하지 않음 (물리 충돌 필요)
            var collider = itemObj.GetComponent<SphereCollider>();
            if (collider != null)
            {
                collider.isTrigger = false;
            }

            Debug.Log($"[Setup] {name} 설정 완료 - ItemType: {itemType}");
        }

        private static void ConnectThreeBrothersQuestSockets()
        {
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null) return;

            // ThreeBrothersQuest VivenLuaBehaviour 찾기
            var luaBehaviours = questManagerObj.GetComponents<MonoBehaviour>();
            MonoBehaviour threeBrothersQuestBehaviour = null;

            foreach (var behaviour in luaBehaviours)
            {
                if (behaviour.GetType().Name == "VivenLuaBehaviour")
                {
                    var luaScriptField = behaviour.GetType().GetField("luaScript", BindingFlags.Public | BindingFlags.Instance);
                    if (luaScriptField != null)
                    {
                        var luaScript = luaScriptField.GetValue(behaviour) as UnityEngine.Object;
                        if (luaScript != null && luaScript.name == "ThreeBrothersQuest")
                        {
                            threeBrothersQuestBehaviour = behaviour;
                            break;
                        }
                    }
                }
            }

            if (threeBrothersQuestBehaviour == null)
            {
                Debug.LogWarning("[Setup] ThreeBrothersQuest.lua를 찾을 수 없습니다.");
                return;
            }

            // 소켓 오브젝트 찾기
            var socketA = GameObject.Find("Socket_A");
            var socketB = GameObject.Find("Socket_B");
            var socketC = GameObject.Find("Socket_C");

            // Injection에 소켓 연결
            var injection = GetOrCreateInjection(threeBrothersQuestBehaviour);
            if (injection != null)
            {
                SetThreeGameObjectInjections(injection,
                    ("SocketA", socketA),
                    ("SocketB", socketB),
                    ("SocketC", socketC));
            }

            Debug.Log("[Setup] ThreeBrothersQuest에 소켓 연결 완료");
        }

        private static void SetTwoStringInjections(object injection, string name1, string value1, string name2, string value2)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("stringValue", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, 2);

            var element1 = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element1, name1);
            elementType.GetField("value").SetValue(element1, value1);
            array.SetValue(element1, 0);

            var element2 = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element2, name2);
            elementType.GetField("value").SetValue(element2, value2);
            array.SetValue(element2, 1);

            field.SetValue(injection, array);
        }

        private static void SetThreeGameObjectInjections(object injection, (string name, GameObject value) v1, (string name, GameObject value) v2, (string name, GameObject value) v3)
        {
            var injectionType = injection.GetType();
            var field = injectionType.GetField("gameObjectValues", BindingFlags.Public | BindingFlags.Instance);
            if (field == null) return;

            var elementType = field.FieldType.GetElementType();
            var array = Array.CreateInstance(elementType, 3);

            var element1 = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element1, v1.name);
            elementType.GetField("value").SetValue(element1, v1.value);
            array.SetValue(element1, 0);

            var element2 = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element2, v2.name);
            elementType.GetField("value").SetValue(element2, v2.value);
            array.SetValue(element2, 1);

            var element3 = Activator.CreateInstance(elementType);
            elementType.GetField("name").SetValue(element3, v3.name);
            elementType.GetField("value").SetValue(element3, v3.value);
            array.SetValue(element3, 2);

            field.SetValue(injection, array);
        }

        #endregion
    }
}
