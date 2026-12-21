using System.IO;
using UnityEditor;
using UnityEditor.SceneManagement;
using UnityEngine;
using UnityEngine.SceneManagement;

namespace StrikeMobile.Editor {
    public static class BuildScript {
        [MenuItem("StrikeMobile/Prepare Arena Scene")]
        public static void PrepareScene() {
            if (!Directory.Exists("Assets/StrikeMobile/Scenes")) Directory.CreateDirectory("Assets/StrikeMobile/Scenes");
            var scene = EditorSceneManager.NewScene(NewSceneSetup.EmptyScene, NewSceneMode.Single);
            var bootstrap = new GameObject("StrikeMobile Bootstrap");
            bootstrap.AddComponent<ArenaBootstrap>();
            EditorSceneManager.SaveScene(scene, "Assets/StrikeMobile/Scenes/Arena.unity");
            AssetDatabase.SaveAssets();
            Debug.Log("StrikeMobile Arena scene prepared.");
        }

        public static void BuildAndroid() {
            PrepareScene();
            PlayerSettings.companyName = "StrikeMobile";
            PlayerSettings.productName = "StrikeMobile";
            PlayerSettings.applicationIdentifier = "com.strikemobile.fps";
            PlayerSettings.defaultScreenOrientation = UnityEngine.ScreenOrientation.LandscapeLeft;
            PlayerSettings.Android.targetArchitectures = AndroidArchitecture.ARM64;
            PlayerSettings.SetScriptingBackend(BuildTargetGroup.Android, ScriptingImplementation.IL2CPP);
            PlayerSettings.Android.minSdkVersion = Android最低Sdk();
            var options = new BuildPlayerOptions {
                scenes = new[] { "Assets/StrikeMobile/Scenes/Arena.unity" },
                locationPathName = "build/Android/StrikeMobile.apk",
                target = BuildTarget.Android,
                options = BuildOptions.None
            };
            Directory.CreateDirectory("build/Android");
            var report = BuildPipeline.BuildPlayer(options);
            Debug.Log("Android build result: " + report.summary.result + ", errors: " + report.summary.totalErrors);
            if (report.summary.result != BuildResult.Succeeded) throw new System.Exception("Android build failed: " + report.summary.result);
        }

        static Android最低Sdk() { return AndroidSdkVersions.AndroidApiLevelAuto; }
    }
}
