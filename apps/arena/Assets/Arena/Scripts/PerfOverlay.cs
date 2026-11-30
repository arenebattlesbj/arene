using UnityEngine;

namespace Arene.Arena
{
    /// <summary>
    /// Mesures du test du sprint 1 : images par seconde, pire image, niveau et résolution de calcul,
    /// affichés à l'écran et écrits dans le journal Android toutes les 5 s (adb logcat -s Unity | grep ARENE_PERF).
    /// Toucher l'encadré change de niveau graphique. Le texte n'est recalculé qu'à chaque relevé,
    /// pour ne pas créer de déchets mémoire à chaque image.
    /// </summary>
    public class PerfOverlay : MonoBehaviour
    {
        const float ReportEvery = 5f;

        Camera arenaCamera;
        GUIStyle style;
        string label = "Mesure en cours…";
        int frames;
        float elapsed;
        float sinceStart;
        float worstFrame;

        void Start() => arenaCamera = Camera.main;

        void Update()
        {
            float dt = Time.unscaledDeltaTime;
            frames++;
            elapsed += dt;
            sinceStart += dt;
            worstFrame = Mathf.Max(worstFrame, dt);
            if (elapsed < ReportEvery) return;
            Report(frames / elapsed, worstFrame * 1000f);
            frames = 0;
            elapsed = 0f;
            worstFrame = 0f;
        }

        void Report(float fps, float worstMs)
        {
            string tier = QualitySettings.names[QualitySettings.GetQualityLevel()];
            int scale = Mathf.RoundToInt(GraphicsTier.RenderScale * 100f);
            Debug.Log($"ARENE_PERF t={sinceStart:0} fps={fps:0.0} worst_ms={worstMs:0} tier={tier} scale={scale}");
            FlutterBridge.SendPerf(fps, worstMs, tier, scale);
            label = $"{fps:0} i/s · pire image {worstMs:0} ms\n{tier} · résolution {scale} %\nToucher pour changer de niveau";
        }

#if !ARENE_EMBEDDED // dans l'application, c'est Flutter qui affiche les mesures (ARENA_PERF)
        void OnGUI()
        {
            style ??= new GUIStyle(GUI.skin.button) { fontSize = Screen.height / 32, alignment = TextAnchor.UpperLeft };
            if (!GUI.Button(new Rect(24, 24, Screen.width * 0.34f, Screen.height * 0.17f), label, style)) return;
            int next = (QualitySettings.GetQualityLevel() + 1) % QualitySettings.names.Length;
            QualitySettings.SetQualityLevel(next, true);
            GraphicsTier.Apply(arenaCamera, next);
            label = $"Niveau : {QualitySettings.names[next]}\nMesure dans 5 s…";
        }
#endif
    }
}
