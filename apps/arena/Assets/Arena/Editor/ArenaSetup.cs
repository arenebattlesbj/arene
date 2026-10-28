using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.Rendering;
using UnityEngine.Rendering.Universal;

namespace Arene.Arena.EditorTools
{
    /// <summary>
    /// Construit la scène de l'arène et ses trois niveaux graphiques, puis capture chaque niveau
    /// dans apps/arena/Captures. En ligne de commande :
    ///   Unity -batchmode -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaSetup.BuildAndCapture -quit
    /// </summary>
    public static class ArenaSetup
    {
        const string ModelPath = "Assets/Arena/Models/Arena.fbx";
        const string ScenePath = "Assets/Arena/Scenes/Arena.unity";
        const string SettingsFolder = "Assets/Arena/Settings";
        const int CaptureWidth = 1600;
        const int CaptureHeight = 900;

        public static void BuildAndCapture()
        {
            Build();
            Capture();
        }

        [MenuItem("Arène/Construire la scène")]
        public static void Build()
        {
            Directory.CreateDirectory(SettingsFolder);
            Directory.CreateDirectory(Path.GetDirectoryName(ScenePath));
            AssetDatabase.Refresh();

            ConfigureQualityLevels(
                Tier("Accessible", "Assets/Settings/Mobile_RPAsset.asset", 0.75f, hdr: false, msaa: 1, shadows: false),
                Tier("Immersif", "Assets/Settings/Mobile_RPAsset.asset", 1f, hdr: true, msaa: 1, shadows: false),
                Tier("Avance", "Assets/Settings/PC_RPAsset.asset", 1f, hdr: true, msaa: 4, shadows: true));

            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var arena = (GameObject)PrefabUtility.InstantiatePrefab(AssetDatabase.LoadAssetAtPath<GameObject>(ModelPath));
            arena.name = "Arena";
            CreateCamera(arena.transform);
            CreateLights();
            CreateVolume();
            RenderSettings.skybox = null;
            RenderSettings.ambientMode = AmbientMode.Flat;
            RenderSettings.ambientLight = ArenaPalette.Night;

            EditorSceneManager.SaveScene(scene, ScenePath);
            EditorBuildSettings.scenes = new[] { new EditorBuildSettingsScene(ScenePath, true) };
            AssetDatabase.SaveAssets();
            Debug.Log($"Arène : scène construite, dimensions {BoundsOf(arena).size} m");
        }

        [MenuItem("Arène/Capturer les trois niveaux")]
        public static void Capture()
        {
            EditorSceneManager.OpenScene(ScenePath);
            var camera = Object.FindFirstObjectByType<Camera>();
            string folder = Path.GetFullPath(Path.Combine(Application.dataPath, "..", "Captures"));
            Directory.CreateDirectory(folder);
            for (int level = 0; level < QualitySettings.names.Length; level++)
            {
                QualitySettings.SetQualityLevel(level, true);
                GraphicsTier.Apply(camera, level);
                string file = Path.Combine(folder, $"arena-{level}-{QualitySettings.names[level]}.png");
                RenderToFile(camera, file);
                Debug.Log($"Arène : capture {file}");
            }
        }

        static UniversalRenderPipelineAsset Tier(string name, string source, float renderScale, bool hdr, int msaa, bool shadows)
        {
            string path = $"{SettingsFolder}/{name}_RPAsset.asset";
            if (AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(path) == null)
                AssetDatabase.CopyAsset(source, path);
            var asset = AssetDatabase.LoadAssetAtPath<UniversalRenderPipelineAsset>(path);
            var so = new SerializedObject(asset);
            Field(so, "m_RenderScale")?.SetFloat(renderScale);
            Field(so, "m_SupportsHDR")?.SetBool(hdr);
            Field(so, "m_MSAA")?.SetInt(msaa);
            Field(so, "m_MainLightShadowsSupported")?.SetBool(shadows);
            so.ApplyModifiedPropertiesWithoutUndo();
            return asset;
        }

        static void ConfigureQualityLevels(params UniversalRenderPipelineAsset[] tiers)
        {
            string[] names = { "Accessible", "Immersif", "Avancé" };
            var so = new SerializedObject(AssetDatabase.LoadAllAssetsAtPath("ProjectSettings/QualitySettings.asset")[0]);
            var levels = so.FindProperty("m_QualitySettings");
            while (levels.arraySize < tiers.Length) levels.InsertArrayElementAtIndex(0);
            while (levels.arraySize > tiers.Length) levels.DeleteArrayElementAtIndex(levels.arraySize - 1);
            for (int i = 0; i < tiers.Length; i++)
            {
                var level = levels.GetArrayElementAtIndex(i);
                level.FindPropertyRelative("name").stringValue = names[i];
                level.FindPropertyRelative("customRenderPipeline").objectReferenceValue = tiers[i];
                level.FindPropertyRelative("vSyncCount").intValue = 0;
            }
            // Par défaut : Immersif sur Android (GraphicsTier affine selon la mémoire), Avancé ailleurs.
            var defaults = so.FindProperty("m_PerPlatformDefaultQuality");
            for (int i = 0; i < defaults.arraySize; i++)
            {
                var entry = defaults.GetArrayElementAtIndex(i);
                bool android = entry.FindPropertyRelative("first").stringValue == "Android";
                entry.FindPropertyRelative("second").intValue = android ? GraphicsTier.Immersive : GraphicsTier.Advanced;
            }
            so.FindProperty("m_CurrentQuality").intValue = GraphicsTier.Advanced;
            so.ApplyModifiedPropertiesWithoutUndo();
        }

        static void CreateCamera(Transform arena)
        {
            var screenA = FindDeep(arena, "ScreenA");
            var screenB = FindDeep(arena, "ScreenB");
            var centerA = screenA.GetComponent<Renderer>().bounds.center;
            var centerB = screenB.GetComponent<Renderer>().bounds.center;

            // Les écrans regardent la caméra de Blender : on se place du même côté, camp A à gauche.
            var normal = screenA.TransformDirection(screenA.GetComponent<MeshFilter>().sharedMesh.normals[0]);
            normal.y = 0f;
            normal.Normalize();
            if (Vector3.Dot(centerB - centerA, Vector3.Cross(Vector3.up, -normal)) < 0f) normal = -normal;
            var stage = (centerA + centerB) / 2f;
            stage.y = 0f;

            var go = new GameObject("Camera") { tag = "MainCamera" };
            var camera = go.AddComponent<Camera>();
            go.transform.position = stage + normal * 54f + Vector3.up * 25f;
            go.transform.LookAt(stage - normal * 4f + Vector3.up * 3f);
            camera.fieldOfView = 46f;
            camera.nearClipPlane = 0.5f;
            camera.farClipPlane = 400f;
            camera.clearFlags = CameraClearFlags.SolidColor;
            camera.backgroundColor = ArenaPalette.Sky;
            camera.allowHDR = true;
            go.AddComponent<GraphicsTier>();
            GraphicsTier.Apply(camera, GraphicsTier.Advanced);
        }

        static void CreateLights()
        {
            var moon = new GameObject("Moon").AddComponent<Light>();
            moon.type = LightType.Directional;
            moon.color = ArenaPalette.Hex("#8FA3FF");
            moon.intensity = 0.12f;
            moon.shadows = LightShadows.None;
            moon.transform.rotation = Quaternion.Euler(50f, -30f, 0f);

            var key = new GameObject("StageKey").AddComponent<Light>();
            key.type = LightType.Spot;
            key.color = ArenaPalette.Ivory;
            key.intensity = 6f;
            key.range = 30f;
            key.spotAngle = 70f;
            key.transform.SetPositionAndRotation(new Vector3(0f, 16f, 0f), Quaternion.Euler(90f, 0f, 0f));
        }

        static void CreateVolume()
        {
            string path = $"{SettingsFolder}/ArenaVolume.asset";
            AssetDatabase.DeleteAsset(path);
            var profile = ScriptableObject.CreateInstance<VolumeProfile>();
            AssetDatabase.CreateAsset(profile, path);

            var bloom = profile.Add<Bloom>(true);
            bloom.threshold.Override(0.55f);
            bloom.intensity.Override(1.6f);
            bloom.scatter.Override(0.75f);
            profile.Add<Vignette>(true).intensity.Override(0.3f);
            foreach (var component in profile.components) AssetDatabase.AddObjectToAsset(component, profile);
            AssetDatabase.SaveAssets();

            var volume = new GameObject("PostProcess").AddComponent<Volume>();
            volume.isGlobal = true;
            volume.sharedProfile = profile;
        }

        static void RenderToFile(Camera camera, string file)
        {
            var target = new RenderTexture(CaptureWidth, CaptureHeight, 24, RenderTextureFormat.ARGB32);
            var request = new RenderPipeline.StandardRequest { destination = target };
            if (RenderPipeline.SupportsRenderRequest(camera, request))
            {
                RenderPipeline.SubmitRenderRequest(camera, request);
            }
            else
            {
                camera.targetTexture = target;
                camera.Render();
                camera.targetTexture = null;
            }

            var previous = RenderTexture.active;
            RenderTexture.active = target;
            var image = new Texture2D(CaptureWidth, CaptureHeight, TextureFormat.RGB24, false);
            image.ReadPixels(new Rect(0, 0, CaptureWidth, CaptureHeight), 0, 0);
            image.Apply();
            RenderTexture.active = previous;
            File.WriteAllBytes(file, image.EncodeToPNG());
            Object.DestroyImmediate(image);
            target.Release();
            Object.DestroyImmediate(target);
        }

        static Bounds BoundsOf(GameObject root)
        {
            var renderers = root.GetComponentsInChildren<Renderer>();
            var bounds = renderers.Length > 0 ? renderers[0].bounds : new Bounds();
            foreach (var r in renderers) bounds.Encapsulate(r.bounds);
            return bounds;
        }

        static Transform FindDeep(Transform parent, string name)
        {
            foreach (Transform child in parent)
            {
                if (child.name == name) return child;
                var found = FindDeep(child, name);
                if (found != null) return found;
            }
            return null;
        }

        static SerializedProperty Field(SerializedObject so, string name)
        {
            var property = so.FindProperty(name);
            if (property == null) Debug.LogWarning($"Arène : réglage URP introuvable « {name} »");
            return property;
        }

        static void SetFloat(this SerializedProperty p, float value) => p.floatValue = value;
        static void SetBool(this SerializedProperty p, bool value) => p.boolValue = value;
        static void SetInt(this SerializedProperty p, int value) => p.intValue = value;
    }
}
