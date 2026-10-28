using System.IO;
using UnityEditor;
using UnityEditor.Build;
using UnityEditor.Build.Reporting;
using UnityEngine;

namespace Arene.Arena.EditorTools
{
    /// <summary>
    /// Construit l'APK de test du sprint 1 : l'arène seule, avec les mesures à l'écran.
    ///   Unity -batchmode -buildTarget Android -projectPath apps/arena -executeMethod Arene.Arena.EditorTools.ArenaBuild.SceneAndAndroid -quit
    /// </summary>
    public static class ArenaBuild
    {
        const string ApkPath = "Builds/arena-test.apk";

        public static void SceneAndAndroid()
        {
            ArenaSetup.Build();
            ArenaSetup.Capture();
            Android();
        }

        [MenuItem("Arène/Construire l'APK de test")]
        public static void Android()
        {
            var target = NamedBuildTarget.Android;
            PlayerSettings.companyName = "Arene";
            PlayerSettings.productName = "Arène";
            PlayerSettings.SetApplicationIdentifier(target, "com.arene.arena");
            PlayerSettings.SetScriptingBackend(target, ScriptingImplementation.IL2CPP);
            // ARM64 seulement : l'émulateur du PC fait tourner ARM64 par traduction.
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.defaultInterfaceOrientation = UIOrientation.LandscapeLeft;
            EditorUserBuildSettings.buildAppBundle = false;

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
    }
}
