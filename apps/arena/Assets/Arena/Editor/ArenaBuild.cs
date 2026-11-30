using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace Arene.Arena.EditorTools
{
    /// <summary>
    /// Construit l'arène pour Android, de deux façons :
    /// - APK de test du sprint 1 : l'arène seule, avec les mesures à l'écran.
    ///   Unity -batchmode -buildTarget Android -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaBuild.SceneAndAndroid -quit
    /// - Bibliothèque pour l'application Flutter (flutter_embed_unity), exportée dans apps/mobile/android/unityLibrary :
    ///   Unity -batchmode -buildTarget Android -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaBuild.FlutterLibrary -exportPath $PWD/apps/mobile/android/unityLibrary -quit
    /// </summary>
    public static class ArenaBuild
    {
        const string ApkPath = "Builds/arena-test.apk";
        /// <summary>Symbole de compilation de l'arène intégrée à l'application (masque l'encadré de mesures Unity).</summary>
        const string EmbeddedSymbol = "ARENE_EMBEDDED";

        public static void SceneAndAndroid()
        {
            ArenaSetup.Build();
            ArenaSetup.Capture();
            Android();
        }

        [MenuItem("Arène/Construire l'APK de test")]
        public static void Android()
        {
            ConfigurePlayer();
            // ARM64 seulement : l'émulateur du PC fait tourner ARM64 par traduction.
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.Android.applicationEntry = AndroidApplicationEntry.GameActivity;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            PlayerSettings.SetScriptingDefineSymbols(NamedBuildTarget.Android, "");
            EditorUserBuildSettings.exportAsGoogleAndroidProject = false;

            Directory.CreateDirectory(Path.GetDirectoryName(ApkPath));
            var report = BuildPipeline.BuildPlayer(new BuildPlayerOptions
            {
                scenes = new[] { "Assets/Arena/Scenes/Arena.unity" },
                locationPathName = ApkPath,
                target = BuildTarget.Android,
                options = BuildOptions.None,
            });
            var summary = report.summary;
            Debug.Log($"Arène : APK {summary.result}, {summary.totalSize / 1048576} Mo, {summary.totalTime.TotalSeconds:0} s, {ApkPath}");
            if (summary.result != BuildResult.Succeeded) EditorApplication.Exit(1);
        }

        /// <summary>
        /// Exporte l'arène comme bibliothèque Android pour Flutter. Le paquet flutter_embed_unity exige
        /// le point d'entrée « Activity », les architectures ARMv7 et ARM64 et l'export d'un projet Gradle ;
        /// son exportateur quitte Unity lui-même à la fin.
        /// </summary>
        public static void FlutterLibrary()
        {
            ArenaSetup.Build();
            ConfigurePlayer();
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARMv7 | AndroidArchitecture.ARM64;
            PlayerSettings.Android.applicationEntry = AndroidApplicationEntry.Activity;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.Portrait;
            PlayerSettings.SetScriptingDefineSymbols(NamedBuildTarget.Android, EmbeddedSymbol);
            EditorUserBuildSettings.exportAsGoogleAndroidProject = true;

            var exporter = System.Type.GetType("ProjectExporterBatchmode, FlutterEmbed.Editor");
            if (exporter == null)
            {
                Debug.LogError("Arène : paquet flutter_embed_unity introuvable (Packages/manifest.json).");
                EditorApplication.Exit(1);
                return;
            }
            exporter.GetMethod("ExportProjectAndroid").Invoke(null, null);
        }

        static void ConfigurePlayer()
        {
            var target = NamedBuildTarget.Android;
            PlayerSettings.companyName = "Arene";
            PlayerSettings.productName = "Arène";
            PlayerSettings.SetApplicationIdentifier(target, "com.arene.arena");
            PlayerSettings.SetScriptingBackend(target, ScriptingImplementation.IL2CPP);
            EditorUserBuildSettings.buildAppBundle = false;
        }
    }
}
