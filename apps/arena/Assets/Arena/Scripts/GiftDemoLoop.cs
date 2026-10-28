using UnityEngine;

namespace Arene.Arena
{
    /// <summary>
    /// Version de test uniquement : rejoue le cadeau légendaire toutes les 15 s, en alternant les camps,
    /// pour mesurer les images par seconde au pire moment. Le vrai déclencheur sera le serveur.
    /// </summary>
    public class GiftDemoLoop : MonoBehaviour
    {
        const float Every = 15f;

        [SerializeField] LegendaryGift gift;

        float next = 6f;
        bool campB = true;

        void Update()
        {
            if (Time.time < next) return;
            next = Time.time + Every;
            gift.Play(campB ? "Aïcha" : "Koffi", campB ? Camp.B : Camp.A, "Lion royal");
            campB = !campB;
        }
    }
}
