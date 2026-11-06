plugins {
    id("com.android.application")
    id("com.google.gms.google-services")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val facebookAppId = System.getenv("ARENE_FACEBOOK_APP_ID").orEmpty()
val facebookClientToken = System.getenv("ARENE_FACEBOOK_CLIENT_TOKEN").orEmpty()
val effectiveFacebookAppId = facebookAppId.ifBlank { "0" }
val effectiveFacebookClientToken = facebookClientToken.ifBlank { "0" }

android {
    namespace = "com.arene.arene_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    // Le plugin Android 9 désactive par défaut les resValue (identifiants Facebook ci-dessous).
    buildFeatures {
        resValues = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.arene.arene_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        resValue("string", "facebook_app_id", effectiveFacebookAppId)
        resValue("string", "facebook_client_token", effectiveFacebookClientToken)
        manifestPlaceholders["facebookAppId"] = effectiveFacebookAppId
        manifestPlaceholders["facebookClientToken"] = effectiveFacebookClientToken
        manifestPlaceholders["facebookAutoInit"] =
            (facebookAppId.isNotBlank() && facebookClientToken.isNotBlank()).toString()
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // Agora ships every optional extension. Keep only the core SDK, image
    // enhancement (clear_vision: low light, denoise, colour) and noise/echo
    // cancellation; drop the rest to stay near the 40 MB target (CLAUDE.md).
    packaging {
        jniLibs {
            // Compressed libraries: a much smaller download on mobile data.
            useLegacyPackaging = true
            excludes += listOf(
                "**/libagora_lip_sync_extension.so",
                "**/libagora_spatial_audio_extension.so",
                "**/libagora_face_capture_extension.so",
                "**/libagora_face_detection_extension.so",
                "**/libagora_segmentation_extension.so",
                "**/libagora_content_inspect_extension.so",
                "**/libagora_video_quality_analyzer_extension.so",
                "**/libagora_video_av1_encoder_extension.so",
                "**/libagora_screen_capture_extension.so",
                "**/libagora_audio_beauty_extension.so",
                // Media player, CDN push and voice effects: unused by a live battle.
                "**/libagora-ffmpeg.so",
                "**/libagora-fdkaac.so",
                "**/libagora-soundtouch.so",
                "**/libagora_ai_echo_cancellation_extension.so",
            )
        }
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Détourage de la personne (Studio Arène), appelé directement depuis Kotlin (StudioSegmenter).
    implementation("com.google.mlkit:segmentation-selfie:16.0.0-beta6")
}
