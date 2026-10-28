using UnityEngine;
using UnityEngine.Rendering.Universal;

namespace Arene.Arena
{
    /// <summary>
    /// Choisit le niveau graphique selon la mémoire du téléphone. Les trois niveaux
    /// affichent les mêmes événements et les mêmes règles ; seule l'image change.
    /// </summary>
    [RequireComponent(typeof(Camera))]
    public class GraphicsTier : MonoBehaviour
    {
        public const int Accessible = 0;
        public const int Immersive = 1;
        public const int Advanced = 2;

        void Awake()
        {
            int level = PickLevel(SystemInfo.systemMemorySize);
            QualitySettings.SetQualityLevel(level, true);
            Apply(GetComponent<Camera>(), level);
            Application.targetFrameRate = 30;
        }

        /// <param name="memoryMb">Mémoire vive du téléphone, en Mo (le téléphone de référence a 3 Go).</param>
        public static int PickLevel(int memoryMb) =>
            memoryMb <= 3500 ? Accessible : memoryMb <= 6500 ? Immersive : Advanced;

        public static void Apply(Camera camera, int level)
        {
            var data = camera.GetUniversalAdditionalCameraData();
            data.renderPostProcessing = level != Accessible;
            data.antialiasing = level == Advanced
                ? AntialiasingMode.SubpixelMorphologicalAntiAliasing
                : AntialiasingMode.None;
        }
    }
}
