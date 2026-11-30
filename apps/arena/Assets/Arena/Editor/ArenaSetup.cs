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
            CaptureGift();
        }

        [MenuItem("Arène/Construire la scène")]
        public static void Build()
        {
            Directory.CreateDirectory(SettingsFolder);
            Directory.CreateDirectory(Path.GetDirectoryName(ScenePath));
            AssetDatabase.Refresh();

            ConfigureQualityLevels(
                Tier("Accessible", "Assets/Settings/Mobile_RPAsset.asset", 0.6f, hdr: false, msaa: 1, shadows: false, additionalLights: LightsOff),
                Tier("Immersif", "Assets/Settings/Mobile_RPAsset.asset", 0.75f, hdr: true, msaa: 1, shadows: false, additionalLights: LightsPerVertex),
                Tier("Avance", "Assets/Settings/PC_RPAsset.asset", 0.9f, hdr: true, msaa: 4, shadows: true, additionalLights: LightsPerPixel));

            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var arena = (GameObject)PrefabUtility.InstantiatePrefab(AssetDatabase.LoadAssetAtPath<GameObject>(ModelPath));
            arena.name = "Arena";
            foreach (var part in arena.GetComponentsInChildren<Transform>())
                if (part.name.StartsWith("Beam")) part.gameObject.AddComponent<HiddenBelowTier>();
            var camera = CreateCamera(arena.transform);
            var gift = CreateLegendaryGift(arena.transform, camera);
            CreateDiagnostics(gift);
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

        // Valeurs de LightRenderingMode dans l'asset URP.
        const int LightsOff = 0, LightsPerPixel = 1, LightsPerVertex = 2;

        static UniversalRenderPipelineAsset Tier(string name, string source, float renderScale, bool hdr, int msaa, bool shadows, int additionalLights)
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
            Field(so, "m_AdditionalLightsRenderingMode")?.SetInt(additionalLights);
            Field(so, "m_RequireDepthTexture")?.SetBool(false);
            Field(so, "m_RequireOpaqueTexture")?.SetBool(false);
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

        /// <summary>Filme le cadeau légendaire image par image (20 i/s) dans Captures/gift.</summary>
        [MenuItem("Arène/Capturer le cadeau légendaire")]
        public static void CaptureGift()
        {
            const int fps = 20;
            EditorSceneManager.OpenScene(ScenePath);
            QualitySettings.SetQualityLevel(GraphicsTier.Immersive, true);
            var camera = Object.FindFirstObjectByType<Camera>();
            GraphicsTier.Apply(camera, GraphicsTier.Immersive);
            var gift = Object.FindFirstObjectByType<LegendaryGift>();
            gift.Configure("Aïcha", Camp.B, "Lion royal");

            string folder = Path.GetFullPath(Path.Combine(Application.dataPath, "..", "Captures", "gift"));
            Directory.CreateDirectory(folder);
            foreach (var old in Directory.GetFiles(folder, "frame_*.png")) File.Delete(old);
            int frames = Mathf.CeilToInt((LegendaryGift.Duration + 0.5f) * fps);
            for (int i = 0; i < frames; i++)
            {
                gift.Evaluate(i / (float)fps - 0.25f);
                RenderToFile(camera, Path.Combine(folder, $"frame_{i:000}.png"), 960, 540);
            }
            gift.Evaluate(-1f);
            Debug.Log($"Arène : {frames} images du cadeau dans {folder}");
        }

        /// <summary>Pour l'APK de test : mesures à l'écran et cadeau rejoué toutes les 15 s.</summary>
        static void CreateDiagnostics(LegendaryGift gift)
        {
            var go = new GameObject("Diagnostics");
            go.AddComponent<PerfOverlay>();
            var loop = go.AddComponent<GiftDemoLoop>();
            var so = new SerializedObject(loop);
            so.FindProperty("gift").objectReferenceValue = gift;
            so.ApplyModifiedPropertiesWithoutUndo();

            // Nom fixe : Flutter adresse ses messages à cet objet.
            var bridge = new GameObject(FlutterBridge.ObjectName).AddComponent<FlutterBridge>();
            var bridgeSo = new SerializedObject(bridge);
            bridgeSo.FindProperty("gift").objectReferenceValue = gift;
            bridgeSo.FindProperty("demoLoop").objectReferenceValue = loop;
            bridgeSo.ApplyModifiedPropertiesWithoutUndo();
        }

        static LegendaryGift CreateLegendaryGift(Transform arena, Camera camera)
        {
            var root = new GameObject("LegendaryGift");
            var gift = root.AddComponent<LegendaryGift>();

            var sparks = new GameObject("Sparks").AddComponent<ParticleSystem>();
            sparks.transform.SetParent(root.transform, false);
            var main = sparks.main;
            main.playOnAwake = false;
            main.loop = false;
            main.startSpeed = 0f;
            main.maxParticles = 1200;
            main.simulationSpace = ParticleSystemSimulationSpace.World;
            var emission = sparks.emission;
            emission.enabled = false;
            var shape = sparks.shape;
            shape.enabled = false;
            var particles = sparks.GetComponent<ParticleSystemRenderer>();
            particles.sharedMaterial = GiftMaterial("GiftSpark", "Universal Render Pipeline/Particles/Unlit", SoftDot());
            particles.renderMode = ParticleSystemRenderMode.Stretch;
            particles.velocityScale = 0.06f;
            particles.lengthScale = 1f;
            particles.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;

            var shockwave = new GameObject("Shockwave");
            shockwave.transform.SetParent(root.transform, false);
            shockwave.AddComponent<MeshFilter>();
            var ring = shockwave.AddComponent<MeshRenderer>();
            ring.sharedMaterial = GiftMaterial("GiftRing", "Universal Render Pipeline/Unlit", null);
            ring.shadowCastingMode = UnityEngine.Rendering.ShadowCastingMode.Off;

            var so = new SerializedObject(gift);
            so.FindProperty("arenaCamera").objectReferenceValue = camera;
            so.FindProperty("screenA").objectReferenceValue = FindDeep(arena, "ScreenA");
            so.FindProperty("screenB").objectReferenceValue = FindDeep(arena, "ScreenB");
            so.FindProperty("crowd").objectReferenceValue = FindDeep(arena, "Crowd").GetComponent<Renderer>();
            so.FindProperty("sparks").objectReferenceValue = sparks;
            so.FindProperty("shockwave").objectReferenceValue = ring;
            so.FindProperty("donorLine").objectReferenceValue = CreateText(root.transform, "DonorLine", 0.26f);
            so.FindProperty("giftLine").objectReferenceValue = CreateText(root.transform, "GiftLine", 0.105f);
            so.ApplyModifiedPropertiesWithoutUndo();
            gift.Evaluate(-1f);
            return gift;
        }

        static TextMesh CreateText(Transform parent, string name, float characterSize)
        {
            var go = new GameObject(name);
            go.transform.SetParent(parent, false);
            var text = go.AddComponent<TextMesh>();
            var font = Resources.GetBuiltinResource<Font>("LegacyRuntime.ttf");
            text.font = font;
            text.fontSize = 120;
            text.characterSize = characterSize;
            text.anchor = TextAnchor.MiddleCenter;
            text.alignment = TextAlignment.Center;
            go.GetComponent<MeshRenderer>().sharedMaterial = font.material;
            return text;
        }

        /// <summary>Matériau additif transparent (les étincelles s'additionnent et brillent).</summary>
        static Material GiftMaterial(string name, string shader, Texture2D texture)
        {
            const string folder = "Assets/Arena/Materials";
            Directory.CreateDirectory(folder);
            string path = $"{folder}/{name}.mat";
            AssetDatabase.DeleteAsset(path);
            var material = new Material(Shader.Find(shader)) { name = name };
            if (texture != null) material.SetTexture("_BaseMap", texture);
            material.SetColor("_BaseColor", Color.white);
            material.SetFloat("_Surface", 1f);
            material.SetFloat("_Blend", 2f);
            material.SetFloat("_SrcBlend", (float)BlendMode.SrcAlpha);
            material.SetFloat("_DstBlend", (float)BlendMode.One);
            material.SetFloat("_ZWrite", 0f);
            material.SetFloat("_Cull", (float)CullMode.Off);
            material.EnableKeyword("_SURFACE_TYPE_TRANSPARENT");
            material.SetOverrideTag("RenderType", "Transparent");
            material.renderQueue = (int)RenderQueue.Transparent;
            AssetDatabase.CreateAsset(material, path);
            return material;
        }

        /// <summary>Petit point lumineux dégradé, texture des étincelles.</summary>
        static Texture2D SoftDot()
        {
            const string path = "Assets/Arena/Textures/SoftDot.png";
            if (!File.Exists(path))
            {
                Directory.CreateDirectory(Path.GetDirectoryName(path));
                var texture = new Texture2D(64, 64, TextureFormat.RGBA32, false);
                for (int y = 0; y < 64; y++)
                for (int x = 0; x < 64; x++)
                {
                    float d = Vector2.Distance(new Vector2(x + 0.5f, y + 0.5f), new Vector2(32f, 32f)) / 32f;
                    float a = Mathf.Clamp01(1f - d);
                    texture.SetPixel(x, y, new Color(1f, 1f, 1f, a * a));
                }
                File.WriteAllBytes(path, texture.EncodeToPNG());
                Object.DestroyImmediate(texture);
                AssetDatabase.ImportAsset(path);
                var importer = (TextureImporter)AssetImporter.GetAtPath(path);
                importer.alphaIsTransparency = true;
                importer.wrapMode = TextureWrapMode.Clamp;
                importer.SaveAndReimport();
            }
            return AssetDatabase.LoadAssetAtPath<Texture2D>(path);
        }

        static Camera CreateCamera(Transform arena)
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
            return camera;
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
            bloom.downscale.Override(BloomDownscaleMode.Quarter); // halo calculé au quart : gros gain sur mobile
            bloom.maxIterations.Override(5);
            bloom.highQualityFiltering.Override(false);
            profile.Add<Vignette>(true).intensity.Override(0.3f);
            foreach (var component in profile.components) AssetDatabase.AddObjectToAsset(component, profile);
            AssetDatabase.SaveAssets();

            var volume = new GameObject("PostProcess").AddComponent<Volume>();
            volume.isGlobal = true;
            volume.sharedProfile = profile;
        }

        static void RenderToFile(Camera camera, string file, int width = CaptureWidth, int height = CaptureHeight)
        {
            var target = new RenderTexture(width, height, 24, RenderTextureFormat.ARGB32);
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
            var image = new Texture2D(width, height, TextureFormat.RGB24, false);
            image.ReadPixels(new Rect(0, 0, width, height), 0, 0);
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
