using UnityEngine;
using UnityEngine.Rendering.Universal;

namespace Arene.Arena
{
    /// <summary>
    /// Choisit le niveau graphique selon la mémoire du téléphone, puis ajuste la résolution de calcul
    /// pour tenir 30 images/s. Les trois niveaux affichent les mêmes événements et les mêmes règles ;
    /// seule l'image change.
    /// </summary>
    [RequireComponent(typeof(Camera))]
    public class GraphicsTier : MonoBehaviour
    {
        public const int Accessible = 0;
        public const int Immersive = 1;
        public const int Advanced = 2;
        public const int TargetFps = 30;

        // Résolution de calcul (part de la résolution de l'écran) : minimum et maximum par niveau.
        static readonly float[] MinScale = { 0.5f, 0.6f, 0.7f };
        static readonly float[] MaxScale = { 0.7f, 0.85f, 1f };
        const float CheckEvery = 2f;
        const float Step = 0.05f;

        int frames;
        float elapsed;
        float comfortable;

        void Awake()
        {
            int level = PickLevel(SystemInfo.systemMemorySize);
            QualitySettings.SetQualityLevel(level, true);
            Apply(GetComponent<Camera>(), level);
            Application.targetFrameRate = TargetFps;
        }

        void Update()
        {
            frames++;
            elapsed += Time.unscaledDeltaTime;
            if (elapsed < CheckEvery) return;
            float fps = frames / elapsed;
            frames = 0;
            elapsed = 0f;
            Adapt(fps);
        }

        /// <param name="memoryMb">Mémoire vive du téléphone, en Mo (le téléphone de référence a 3 Go).</param>
        public static int PickLevel(int memoryMb) =>
            memoryMb <= 3500 ? Accessible : memoryMb <= 6500 ? Immersive : Advanced;

        /// <summary>Résolution de calcul du niveau actif (1 = pleine résolution de l'écran).</summary>
        public static float RenderScale =>
            UniversalRenderPipeline.asset != null ? UniversalRenderPipeline.asset.renderScale : 1f;

        public static void Apply(Camera camera, int level)
        {
            var data = camera.GetUniversalAdditionalCameraData();
            data.renderPostProcessing = level != Accessible;
            data.antialiasing = level == Advanced
                ? AntialiasingMode.SubpixelMorphologicalAntiAliasing
                : AntialiasingMode.None;
            HiddenBelowTier.ApplyAll(level);
        }

        /// <summary>
        /// Baisse la résolution de calcul si le téléphone peine, la remonte s'il est à l'aise.
        /// Pas dans l'éditeur : la modification serait enregistrée dans les réglages du projet.
        /// </summary>
        void Adapt(float fps)
        {
            var asset = UniversalRenderPipeline.asset;
            if (asset == null || Application.isEditor) return;
            int level = Mathf.Clamp(QualitySettings.GetQualityLevel(), Accessible, Advanced);
            if (fps < TargetFps - 2f)
            {
                comfortable = 0f;
                asset.renderScale = Mathf.Max(MinScale[level], asset.renderScale - Step);
            }
            else if (fps >= TargetFps - 0.5f && (comfortable += CheckEvery) >= 3f * CheckEvery)
            {
                comfortable = 0f;
                asset.renderScale = Mathf.Min(MaxScale[level], asset.renderScale + Step);
            }
        }
    }
}
