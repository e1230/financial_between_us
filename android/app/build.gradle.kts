import java.net.URI

plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.e1230.fbu.financial_between_us"
    // flutter_local_notifications 23 (and its androidx core) compile
    // against API 37. Only the compile SDK; targetSdk/minSdk stay Flutter's.
    compileSdk = maxOf(flutter.compileSdkVersion, 37)
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications uses java.time on older Android.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.e1230.fbu.financial_between_us"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        // Host of the group invitation links (see AndroidManifest.xml).
        manifestPlaceholders["inviteHost"] = inviteHost()
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

/**
 * Host of NOTIFICATIONS_WORKER_URL in the project's .env, which also serves
 * the invitation links. Read here so the URL never enters the repository.
 */
fun inviteHost(): String {
    val env = rootProject.file("../.env")
    val url = if (env.exists()) {
        env.readLines()
            .map { it.trim() }
            .firstOrNull { it.startsWith("NOTIFICATIONS_WORKER_URL=") }
            ?.substringAfter("=")
            ?.trim()
            ?.trim('"', '\'')
    } else {
        null
    }
    return url?.let { runCatching { URI(it).host }.getOrNull() } ?: "invites.invalid"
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
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
