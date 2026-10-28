using UnityEngine;

namespace Arene.Arena
{
    /// <summary>
    /// Mesures du test du sprint 1 : images par seconde, pire image et niveau graphique, affichés à
    /// l'écran et écrits dans le journal Android toutes les 5 s (adb logcat -s Unity | grep ARENE_PERF).
    /// Toucher l'encadré change de niveau graphique, pour tester les trois sur le même téléphone.
    /// </summary>
    public class PerfOverlay : MonoBehaviour
    {
        const float ReportEvery = 5f;

        Camera arenaCamera;
        GUIStyle style;
        int frames;
        float elapsed;
        float sinceStart;
        float worstFrame;
        float fps;
        float worstMs;

        void Start() => arenaCamera = Camera.main;

        void Update()
        {
            float dt = Time.unscaledDeltaTime;
            frames++;
            elapsed += dt;
            sinceStart += dt;
            worstFrame = Mathf.Max(worstFrame, dt);
            if (elapsed < ReportEvery) return;
            fps = frames / elapsed;
            worstMs = worstFrame * 1000f;
            Debug.Log($"ARENE_PERF t={sinceStart:0} fps={fps:0.0} worst_ms={worstMs:0} tier={TierName}");
            frames = 0;
            elapsed = 0f;
            worstFrame = 0f;
        }

        void OnGUI()
        {
            style ??= new GUIStyle(GUI.skin.button) { fontSize = Screen.height / 32, alignment = TextAnchor.UpperLeft };
            string text = $"{fps:0} i/s · pire image {worstMs:0} ms\nNiveau : {TierName}\nToucher pour changer de niveau";
            if (!GUI.Button(new Rect(24, 24, Screen.width * 0.34f, Screen.height * 0.17f), text, style)) return;
            int next = (QualitySettings.GetQualityLevel() + 1) % QualitySettings.names.Length;
            QualitySettings.SetQualityLevel(next, true);
            GraphicsTier.Apply(arenaCamera, next);
        }

        static string TierName => QualitySettings.names[QualitySettings.GetQualityLevel()];
    }
}
