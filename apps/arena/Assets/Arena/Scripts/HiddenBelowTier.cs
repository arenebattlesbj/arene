using UnityEngine;

namespace Arene.Arena
{
    /// <summary>Décor facultatif (faisceaux…) : masqué sous un niveau graphique donné.</summary>
    public class HiddenBelowTier : MonoBehaviour
    {
        public int minimumTier = GraphicsTier.Immersive;

        public static void ApplyAll(int level)
        {
            var all = FindObjectsByType<HiddenBelowTier>(FindObjectsInactive.Include, FindObjectsSortMode.None);
            foreach (var item in all) item.gameObject.SetActive(level >= item.minimumTier);
        }
    }
}
