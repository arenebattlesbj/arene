using System.Collections.Generic;
using UnityEditor;
using UnityEditor.AssetImporters;
using UnityEngine;
using UnityEngine.Rendering;

namespace Arene.Arena.EditorTools
{
    /// <summary>
    /// Importe l'arène exportée par art/blender/arena.py. Les émissions de Blender ne passent pas
    /// par le FBX : chaque matériau est refait en URP d'après son nom. Les lumières utilisent le
    /// shader Unlit avec la couleur exacte de la palette (au plus 1, sinon la teinte dérive en saturant) ;
    /// le halo (bloom), réglé sous ce seuil, les fait briller. C'est léger sur mobile.
    /// </summary>
    public class ArenaModelPostprocessor : AssetPostprocessor
    {
        const string Folder = "Assets/Arena/Models/";

        enum Kind { Surface, Glow, Beam }

        readonly struct Look
        {
            public readonly Kind Kind;
            public readonly Color Color;
            public readonly float Value; // lissage d'une surface, intensité d'une lumière, opacité d'un faisceau
            public readonly float Metallic;

            public Look(Kind kind, Color color, float value, float metallic = 0f)
            {
                Kind = kind;
                Color = color;
                Value = value;
                Metallic = metallic;
            }
        }

        static readonly Dictionary<string, Look> Looks = new()
        {
            ["stands"] = new Look(Kind.Surface, ArenaPalette.Surface, 0.35f),
            ["floor"] = new Look(Kind.Surface, ArenaPalette.Surface, 0.85f, 0.6f),
            ["stage"] = new Look(Kind.Surface, ArenaPalette.Night, 0.8f, 0.4f),
            ["board"] = new Look(Kind.Surface, ArenaPalette.Night, 0.5f),
            ["silhouette"] = new Look(Kind.Surface, ArenaPalette.Night, 0f),
            ["screen_a"] = new Look(Kind.Glow, ArenaPalette.CampA, 0.85f),
            ["screen_b"] = new Look(Kind.Glow, ArenaPalette.CampB, 0.85f),
            ["camp_a_strong"] = new Look(Kind.Glow, ArenaPalette.CampA, 1f),
            ["camp_b_strong"] = new Look(Kind.Glow, ArenaPalette.CampB, 1f),
            ["camp_a_text"] = new Look(Kind.Glow, ArenaPalette.CampA, 1f),
            ["camp_b_text"] = new Look(Kind.Glow, ArenaPalette.CampB, 1f),
            ["camp_a_ring"] = new Look(Kind.Glow, ArenaPalette.CampA, 0.6f),
            ["camp_b_ring"] = new Look(Kind.Glow, ArenaPalette.CampB, 0.6f),
            ["crowd_a"] = new Look(Kind.Glow, ArenaPalette.CampA, 0.7f),
            ["crowd_a_bright"] = new Look(Kind.Glow, ArenaPalette.CampA, 1f),
            ["crowd_b"] = new Look(Kind.Glow, ArenaPalette.CampB, 0.7f),
            ["crowd_b_bright"] = new Look(Kind.Glow, ArenaPalette.CampB, 1f),
            ["crowd_flash"] = new Look(Kind.Glow, ArenaPalette.Ivory, 0.9f),
            ["gold_strong"] = new Look(Kind.Glow, ArenaPalette.Gold, 1f),
            ["gold_soft"] = new Look(Kind.Glow, ArenaPalette.Gold, 0.7f),
            ["ivory"] = new Look(Kind.Glow, ArenaPalette.Ivory, 0.9f),
            ["beam_a"] = new Look(Kind.Beam, ArenaPalette.CampA, 0.035f),
            ["beam_b"] = new Look(Kind.Beam, ArenaPalette.CampB, 0.035f),
        };

        // Après le préprocesseur FBX de l'URP, pour avoir le dernier mot sur les matériaux.
        public override int GetPostprocessOrder() => 100;

        // À incrémenter à chaque changement de Looks : Unity réimporte alors le modèle.
        public override uint GetVersion() => 3;

        void OnPreprocessModel()
        {
            if (!assetPath.StartsWith(Folder)) return;
            var importer = (ModelImporter)assetImporter;
            importer.materialImportMode = ModelImporterMaterialImportMode.ImportViaMaterialDescription;
            importer.materialLocation = ModelImporterMaterialLocation.InPrefab;
            importer.importCameras = false;
            importer.importLights = false;
            importer.importAnimation = false;
            importer.useFileScale = true;
            importer.globalScale = 1f;
        }

        void OnPreprocessMaterialDescription(MaterialDescription description, Material material, AnimationClip[] clips)
        {
            if (!assetPath.StartsWith(Folder)) return;
            if (!Looks.TryGetValue(description.materialName, out var look))
            {
                Debug.LogWarning($"Arène : matériau inconnu « {description.materialName} », laissé par défaut.");
                return;
            }
            Apply(material, look);
        }

        static void Apply(Material material, Look look)
        {
            switch (look.Kind)
            {
                case Kind.Surface:
                    // Simple Lit : éclairage simplifié, bien moins coûteux sur mobile que Lit.
                    material.shader = Shader.Find("Universal Render Pipeline/Simple Lit");
                    material.SetColor("_BaseColor", look.Color);
                    material.SetFloat("_Smoothness", look.Value);
                    if (look.Metallic > 0f)
                    {
                        material.SetColor("_SpecColor", Color.Lerp(Color.black, ArenaPalette.Ivory, look.Metallic * 0.5f));
                        material.EnableKeyword("_SPECULAR_COLOR");
                    }
                    break;
                case Kind.Glow:
                    material.shader = Shader.Find("Universal Render Pipeline/Unlit");
                    material.SetColor("_BaseColor", look.Color * look.Value);
                    break;
                case Kind.Beam:
                    material.shader = Shader.Find("Universal Render Pipeline/Unlit");
                    var color = look.Color;
                    color.a = look.Value;
                    material.SetColor("_BaseColor", color);
                    material.SetFloat("_Surface", 1f); // transparent
                    material.SetFloat("_Blend", 2f);   // additif
                    material.SetFloat("_SrcBlend", (float)BlendMode.SrcAlpha);
                    material.SetFloat("_DstBlend", (float)BlendMode.One);
                    material.SetFloat("_ZWrite", 0f);
                    material.SetFloat("_Cull", (float)CullMode.Off);
                    material.EnableKeyword("_SURFACE_TYPE_TRANSPARENT");
                    material.SetOverrideTag("RenderType", "Transparent");
                    material.renderQueue = (int)RenderQueue.Transparent;
                    break;
            }
        }
    }
}
