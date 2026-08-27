using System;
using System.Linq;
using System.Reflection;
using UnityEditor;
using UnityEngine;

namespace FirstContent.Editor
{
    /// <summary>
    /// 퀘스트 오브젝트 설정 에디터
    /// - 하우현 성당 퀘스트 설정
    /// - 엔딩 퀘스트 설정
    /// </summary>
    public static class QuestSetupEditor
    {
        private const string SCRIPTS_PATH = "Assets/01. Scripts";

        #region Menu Items

        // 하우현 성당 부모 오브젝트
        private static GameObject _hauhyeonParent = null;

        [MenuItem("1st/Quest Setup/6-1. 하우현 성당 전체 세팅", false, 1)]
        public static void SetupHauhyeonQuest()
        {
            Debug.Log("=== 하우현 성당 퀘스트 설정 시작 ===");

            // 부모 오브젝트 생성
            _hauhyeonParent = GameObject.Find("HauhyeonQuest_Zone");
            if (_hauhyeonParent == null)
            {
                _hauhyeonParent = new GameObject("HauhyeonQuest_Zone");
                Debug.Log("[Setup] HauhyeonQuest_Zone 부모 오브젝트 생성됨");
            }

            SetupHolyWater();
            SetupBeanBasket();
            SetupHauhyeonNPC();
            SetupHauhyeonQuestScript();

            _hauhyeonParent = null; // 초기화

            Debug.Log("=== 하우현 성당 퀘스트 설정 완료 ===");
            EditorUtility.DisplayDialog("완료",
                "하우현 성당 퀘스트 설정이 완료되었습니다!\n\n" +
                "생성된 오브젝트:\n" +
                "HauhyeonQuest_Zone\n" +
                "├─ HolyWater (Grabbable 아이템)\n" +
                "├─ BeanBasket (소켓 트리거)\n" +
                "├─ NPC_Hauhyeon (안나 수녀님)\n" +
                "└─ QuestManager + HauhyeonQuest.lua",
                "확인");
        }

        // 엔딩 퀘스트 부모 오브젝트
        private static GameObject _endingParent = null;

        [MenuItem("1st/Quest Setup/6-2. 엔딩 퀘스트 전체 세팅", false, 2)]
        public static void SetupEndingQuest()
        {
            Debug.Log("=== 엔딩 퀘스트 설정 시작 ===");

            // 부모 오브젝트 생성
            _endingParent = GameObject.Find("EndingQuest_Zone");
            if (_endingParent == null)
            {
                _endingParent = new GameObject("EndingQuest_Zone");
                Debug.Log("[Setup] EndingQuest_Zone 부모 오브젝트 생성됨");
            }

            SetupEndingQuestScript();
            SetupUturiStatue();

            _endingParent = null; // 초기화

            Debug.Log("=== 엔딩 퀘스트 설정 완료 ===");
            EditorUtility.DisplayDialog("완료",
                "엔딩 퀘스트 설정이 완료되었습니다!\n\n" +
                "생성된 오브젝트:\n" +
                "EndingQuest_Zone\n" +
                "├─ UturiStatue (동상)\n" +
                "└─ QuestManager + EndingQuest.lua",
                "확인");
        }

        [MenuItem("1st/Quest Setup/6-1-1. HolyWater 설정", false, 11)]
        public static void SetupHolyWater()
        {
            Debug.Log("[Setup] HolyWater 설정 시작");

            // HolyWater 찾기 또는 생성
            var holyWaterObj = GameObject.Find("HolyWater");
            if (holyWaterObj == null)
            {
                holyWaterObj = GameObject.CreatePrimitive(PrimitiveType.Cube);
                holyWaterObj.name = "HolyWater";
                holyWaterObj.transform.localScale = new Vector3(0.2f, 0.3f, 0.2f);
                holyWaterObj.transform.position = new Vector3(0, 1, 0);
                Debug.Log("[Setup] HolyWater 생성됨");
            }

            // 부모 오브젝트에 연결
            if (_hauhyeonParent != null && holyWaterObj.transform.parent == null)
            {
                holyWaterObj.transform.SetParent(_hauhyeonParent.transform);
            }

            // VObject 추가
            AddOrGetComponent<MonoBehaviour>(holyWaterObj, "Twoz.Viven.Interactions.VObject");

            // VivenGrabbableModule 추가
            AddOrGetComponent<MonoBehaviour>(holyWaterObj, "Twoz.Viven.Interactions.VivenGrabbableModule");

            // VivenRigidbodyControlModule 추가
            AddOrGetComponent<MonoBehaviour>(holyWaterObj, "Twoz.Viven.Interactions.VivenRigidbodyControlModule");

            // VivenGrabbableRigidView 추가 (멀티플레이 동기화)
            AddOrGetComponent<MonoBehaviour>(holyWaterObj, "TwentyOz.VivenSDK.Scripts.Core.Lua.VivenGrabbableRigidView");

            // Rigidbody 추가 (없으면)
            if (holyWaterObj.GetComponent<Rigidbody>() == null)
            {
                var rb = holyWaterObj.AddComponent<Rigidbody>();
                rb.mass = 0.5f;
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(holyWaterObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VivenLuaBehaviour + CollectibleItem.lua (삼형제 바위와 동일)
            var luaBehaviour = AddOrGetVivenLuaBehaviour(holyWaterObj, $"{SCRIPTS_PATH}/Items/CollectibleItem.lua", "CollectibleItem");
            if (luaBehaviour != null)
            {
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetStringInjection(injection, "ItemType", "holywater");
                    Debug.Log("[Setup] HolyWater ItemType = holywater 설정됨");
                }
            }

            Debug.Log("[Setup] HolyWater 설정 완료");
        }

        [MenuItem("1st/Quest Setup/6-1-2. BeanBasket 설정", false, 12)]
        public static void SetupBeanBasket()
        {
            Debug.Log("[Setup] BeanBasket 설정 시작");

            // BeanBasket 찾기 또는 생성
            var beanBasketObj = GameObject.Find("BeanBasket");
            if (beanBasketObj == null)
            {
                beanBasketObj = GameObject.CreatePrimitive(PrimitiveType.Cube);
                beanBasketObj.name = "BeanBasket";
                beanBasketObj.transform.localScale = new Vector3(0.5f, 0.3f, 0.5f);
                beanBasketObj.transform.position = new Vector3(1, 0.5f, 0);
                Debug.Log("[Setup] BeanBasket 생성됨");
            }

            // 부모 오브젝트에 연결
            if (_hauhyeonParent != null && beanBasketObj.transform.parent == null)
            {
                beanBasketObj.transform.SetParent(_hauhyeonParent.transform);
            }

            // Collider 설정 - Is Trigger ON (크기 키움)
            var boxCollider = beanBasketObj.GetComponent<BoxCollider>();
            if (boxCollider == null)
            {
                boxCollider = beanBasketObj.AddComponent<BoxCollider>();
                Debug.Log("[Setup] BoxCollider 추가됨");
            }
            boxCollider.isTrigger = true;
            boxCollider.size = new Vector3(1.5f, 1.5f, 1.5f);  // 트리거 영역 확대
            boxCollider.center = new Vector3(0, 0.5f, 0);      // 위로 살짝 올림
            Debug.Log("[Setup] BeanBasket Collider Is Trigger = true, 크기 확대됨");

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(beanBasketObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VivenLuaBehaviour + ThreeBrotherSocket.lua (삼형제 바위와 동일)
            var luaBehaviour = AddOrGetVivenLuaBehaviour(beanBasketObj, $"{SCRIPTS_PATH}/Quests/ThreeBrotherSocket.lua", "ThreeBrotherSocket");
            if (luaBehaviour != null)
            {
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    SetTwoStringInjections(injection, "SocketId", "Basket", "RequiredItemType", "holywater");
                    Debug.Log("[Setup] BeanBasket SocketId=Basket, RequiredItemType=holywater 설정됨");
                }
            }

            Debug.Log("[Setup] BeanBasket 설정 완료");
        }

        [MenuItem("1st/Quest Setup/6-1-3. HauhyeonNPC 설정 (안나 수녀님)", false, 13)]
        public static void SetupHauhyeonNPC()
        {
            Debug.Log("[Setup] HauhyeonNPC 설정 시작");

            // NPC 찾기 또는 생성
            var npcObj = GameObject.Find("NPC_Hauhyeon");
            if (npcObj == null)
            {
                npcObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                npcObj.name = "NPC_Hauhyeon";
                npcObj.transform.position = new Vector3(2, 1, 2);
                Debug.Log("[Setup] NPC_Hauhyeon 생성됨");
            }

            // 부모 오브젝트에 연결
            if (_hauhyeonParent != null && npcObj.transform.parent == null)
            {
                npcObj.transform.SetParent(_hauhyeonParent.transform);
            }

            // Collider 확인 (플레이어 감지용)
            var collider = npcObj.GetComponent<Collider>();
            if (collider == null)
            {
                collider = npcObj.AddComponent<CapsuleCollider>();
            }
            collider.isTrigger = true;

            // VivenLuaBehaviour + NPCInteraction.lua
            var luaBehaviour = AddOrGetVivenLuaBehaviour(npcObj, $"{SCRIPTS_PATH}/NPCs/NPCInteraction.lua", "NPCInteraction");

            // Injection 설정
            if (luaBehaviour != null)
            {
                var injection = GetOrCreateInjection(luaBehaviour);
                if (injection != null)
                {
                    // NpcId 설정
                    SetStringInjection(injection, "NpcId", "npc_hauhyeon_anna");

                    // GameObject Injection
                    var dialogueSystemObj = GameObject.Find("DialogueSystem");
                    var questManagerObj = GameObject.Find("QuestManager");

                    // HauhyeonQuest VivenLuaBehaviour 찾기
                    GameObject questObj = null;
                    if (questManagerObj != null)
                    {
                        var luaBehaviourType = FindType("TwentyOz.VivenSDK.Scripts.Core.Lua.VivenLuaBehaviour");
                        if (luaBehaviourType != null)
                        {
                            var behaviours = questManagerObj.GetComponents(luaBehaviourType);
                            foreach (var b in behaviours)
                            {
                                var script = luaBehaviourType.GetField("luaScript", BindingFlags.Public | BindingFlags.Instance)?.GetValue(b);
                                if (script != null && script.ToString().Contains("HauhyeonQuest"))
                                {
                                    questObj = questManagerObj;
                                    break;
                                }
                            }
                        }
                    }

                    SetGameObjectInjections(injection, new[]
                    {
                        ("DialogueSystemObject", dialogueSystemObj),
                        ("QuestObject", questObj ?? questManagerObj)
                    });

                    Debug.Log("[Setup] HauhyeonNPC Injection 연결 완료");
                }
            }

            Debug.Log("[Setup] HauhyeonNPC 설정 완료");
        }

        [MenuItem("1st/Quest Setup/6-1-4. HauhyeonQuest 스크립트 설정", false, 14)]
        public static void SetupHauhyeonQuestScript()
        {
            Debug.Log("[Setup] HauhyeonQuest 설정 시작");

            // QuestManager 찾기
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null)
            {
                Debug.LogWarning("[Setup] QuestManager가 없습니다. 먼저 Test Scene Setup을 실행해주세요.");
                return;
            }

            // HauhyeonQuest.lua 추가
            var hauhyeonBehaviour = AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/HauhyeonQuest.lua", "HauhyeonQuest");

            // BeanBasket Injection 연결
            if (hauhyeonBehaviour != null)
            {
                var beanBasketObj = GameObject.Find("BeanBasket");
                if (beanBasketObj != null)
                {
                    var injection = GetOrCreateInjection(hauhyeonBehaviour);
                    if (injection != null)
                    {
                        SetGameObjectInjections(injection, new[]
                        {
                            ("BeanBasketObject", beanBasketObj)
                        });
                        Debug.Log("[Setup] HauhyeonQuest Injection 연결 완료 (BeanBasketObject)");
                    }
                }
                else
                {
                    Debug.LogWarning("[Setup] BeanBasket이 없습니다. Injection 연결 생략됨.");
                }
            }

            Debug.Log("[Setup] HauhyeonQuest 설정 완료");
        }

        [MenuItem("1st/Quest Setup/6-2-1. EndingQuest 스크립트 설정", false, 21)]
        public static void SetupEndingQuestScript()
        {
            Debug.Log("[Setup] EndingQuest 설정 시작");

            // QuestManager 찾기
            var questManagerObj = GameObject.Find("QuestManager");
            if (questManagerObj == null)
            {
                Debug.LogWarning("[Setup] QuestManager가 없습니다. 먼저 Test Scene Setup을 실행해주세요.");
                return;
            }

            // EndingQuest.lua 추가
            AddOrGetVivenLuaBehaviour(questManagerObj, $"{SCRIPTS_PATH}/Quests/EndingQuest.lua", "EndingQuest");

            Debug.Log("[Setup] EndingQuest 설정 완료");
        }

        [MenuItem("1st/Quest Setup/6-2-2. UturiStatue 설정", false, 22)]
        public static void SetupUturiStatue()
        {
            Debug.Log("[Setup] UturiStatue 설정 시작");

            // 선택된 오브젝트가 있으면 사용, 없으면 테스트용 생성
            var statueObj = Selection.activeGameObject;
            if (statueObj == null)
            {
                statueObj = GameObject.CreatePrimitive(PrimitiveType.Capsule);
                statueObj.name = "UturiStatue";
                statueObj.transform.localScale = new Vector3(1f, 2f, 1f);
                statueObj.transform.position = new Vector3(0, 1, 5);
                Debug.Log("[Setup] UturiStatue 테스트용 오브젝트 생성됨");
            }
            else
            {
                Debug.Log($"[Setup] 선택된 오브젝트 사용: {statueObj.name}");
            }

            // 부모 오브젝트에 연결
            if (_endingParent != null && statueObj.transform.parent == null)
            {
                statueObj.transform.SetParent(_endingParent.transform);
            }

            // Collider 확인/추가
            var collider = statueObj.GetComponent<Collider>();
            if (collider == null)
            {
                // 적절한 크기의 BoxCollider 추가
                var boxCollider = statueObj.AddComponent<BoxCollider>();
                boxCollider.size = new Vector3(2f, 3f, 2f);
                boxCollider.center = new Vector3(0, 1.5f, 0);
                Debug.Log("[Setup] BoxCollider 추가됨 (플레이어 감지용)");
            }

            // OutlineModule 추가
            AddOrGetComponent<MonoBehaviour>(statueObj, "TwentyOz.VivenSDK.Client.OutlineModule");

            // VivenLuaBehaviour + UturiStatue.lua
            AddOrGetVivenLuaBehaviour(statueObj, $"{SCRIPTS_PATH}/Quests/UturiStatue.lua", "UturiStatue");

            Debug.Log("[Setup] UturiStatue 설정 완료");
        }

        #endregion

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

        #endregion
    }
}
