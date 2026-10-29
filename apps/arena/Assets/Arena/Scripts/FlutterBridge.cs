using System.Globalization;
using Arene.Contracts;
using UnityEngine;

namespace Arene.Arena
{
    /// <summary>
    /// Passerelle avec l'application Flutter (paquet flutter_embed_unity).
    /// Flutter transmet les événements du serveur, en JSON du contrat, par
    /// sendToUnity("FlutterBridge", "OnArenaEvent", json). L'arène répond par SendToFlutter.Send :
    /// ARENA_READY au démarrage, puis ARENA_PERF à chaque relevé de PerfOverlay.
    /// L'arène n'invente rien : elle n'affiche que ce que le serveur a décidé.
    /// </summary>
    public class FlutterBridge : MonoBehaviour
    {
        public const string ObjectName = "FlutterBridge";

        [SerializeField] LegendaryGift gift;
        [SerializeField] GiftDemoLoop demoLoop;

        void Start()
        {
            int startupMs = Mathf.RoundToInt(Time.realtimeSinceStartup * 1000f);
            SendToFlutter.Send($"{{\"type\":\"ARENA_READY\",\"startupMs\":{startupMs}}}");
        }

        /// <summary>Appelé par Flutter avec un événement du contrat.</summary>
        public void OnArenaEvent(string json)
        {
            // Dès que l'application parle, la boucle de démonstration s'arrête : c'est elle qui pilote.
            if (demoLoop) demoLoop.enabled = false;
            switch (ArenaEvents.Parse(json))
            {
                case GiftConfirmed g when g.giftTier == GiftTier.Legendary:
                    gift.Play(g.donorName, g.side == Side.B ? Camp.B : Camp.A, "Lion royal");
                    break;
            }
        }

        /// <summary>Relevé de performance, transmis à Flutter pour l'afficher et le journaliser.</summary>
        public static void SendPerf(float fps, float worstMs, string tier, int scale)
        {
            string fpsText = fps.ToString("0.0", CultureInfo.InvariantCulture);
            SendToFlutter.Send($"{{\"type\":\"ARENA_PERF\",\"fps\":{fpsText},\"worstMs\":{Mathf.RoundToInt(worstMs)},\"tier\":\"{tier}\",\"scale\":{scale}}}");
        }
    }
}
