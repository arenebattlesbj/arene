using UnityEngine;

namespace Arene.Arena
{
    /// <summary>Palette « nuit de stade » (D-017). La couleur appartient aux camps.</summary>
    public static class ArenaPalette
    {
        public static readonly Color Night = Hex("#10121B");
        public static readonly Color Surface = Hex("#1A1D2A");
        public static readonly Color Line = Hex("#2C3042");
        public static readonly Color Ivory = Hex("#F5F0E6");
        public static readonly Color Muted = Hex("#A3A6B5");
        public static readonly Color CampA = Hex("#F29A38");
        public static readonly Color CampB = Hex("#4BA3F2");
        public static readonly Color Gold = Hex("#F2C14E");
        public static readonly Color Sky = Hex("#0B0C14");

        public static Color Hex(string hex) =>
            ColorUtility.TryParseHtmlString(hex, out var color) ? color : Color.magenta;
    }
}
