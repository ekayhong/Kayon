import java.util.Properties
import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystorePropertiesFile.inputStream().use { keystoreProperties.load(it) }
}

fun getSigningValue(key: String, envKey: String): String? {
    val fromFile = keystoreProperties.getProperty(key)
    return if (!fromFile.isNullOrBlank()) fromFile else System.getenv(envKey)
}

val releaseStoreFile = getSigningValue("storeFile", "ANDROID_KEYSTORE_PATH")
val releaseStorePassword = getSigningValue("storePassword", "ANDROID_KEYSTORE_PASSWORD")
val releaseKeyAlias = getSigningValue("keyAlias", "ANDROID_KEY_ALIAS")
val releaseKeyPassword = getSigningValue("keyPassword", "ANDROID_KEY_PASSWORD")

fun resolveKeystoreFile(path: String): java.io.File {
    val rootCandidate = rootProject.file(path)
    return if (rootCandidate.exists()) rootCandidate else file(path)
}

val hasReleaseSigning = listOf(
    releaseStoreFile,
    releaseStorePassword,
    releaseKeyAlias,
    releaseKeyPassword,
).all { !it.isNullOrBlank() }

val releaseTaskRequested = gradle.startParameter.taskNames.any {
    it.contains("release", ignoreCase = true)
}

val applicationIdValue = providers
    .gradleProperty("KAYON_ANDROID_APPLICATION_ID")
    .orElse("com.example.kayon_mobile")
    .get()

android {
    namespace = "com.example.kayon_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = resolveKeystoreFile(releaseStoreFile!!)
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = applicationIdValue
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release") ?: signingConfigs.getByName("debug")

            if (!hasReleaseSigning && releaseTaskRequested) {
                throw GradleException(
                    "Release signing is not configured. Add android/key.properties or define ANDROID_KEYSTORE_PATH, ANDROID_KEYSTORE_PASSWORD, ANDROID_KEY_ALIAS, ANDROID_KEY_PASSWORD."
                )
            }
        }
    }

    lint {
        // Release lint on transitive plugins can hang/fail in CI; keep release build non-blocking.
        checkReleaseBuilds = false
        abortOnError = false
    }
}

kotlin {
    compilerOptions {
        jvmTarget.set(JvmTarget.JVM_17)
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
