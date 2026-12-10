#!/usr/bin/env bash
set -e

export ANDROID_HOME=$PWD/android-sdk
mkdir -p $ANDROID_HOME/cmdline-tools
curl -sSL https://dl.google.com/android/repository/commandlinetools-linux-11076708_latest.zip -o cmdline-tools.zip
unzip -q cmdline-tools.zip -d $ANDROID_HOME/cmdline-tools
mv $ANDROID_HOME/cmdline-tools/cmdline-tools $ANDROID_HOME/cmdline-tools/latest
export PATH=$ANDROID_HOME/cmdline-tools/latest/bin:$ANDROID_HOME/platform-tools:$PATH

yes | sdkmanager --licenses >/dev/null
sdkmanager "platforms;android-34" "build-tools;34.0.0" >/dev/null

curl -sSL https://services.gradle.org/distributions/gradle-8.5-bin.zip -o gradle.zip
unzip -q gradle.zip
export PATH=$PWD/gradle-8.5/bin:$PATH

keytool -genkeypair -v -keystore android.keystore -alias android \
  -keyalg RSA -keysize 2048 -validity 10000 \
  -storepass SouqDZ2026! -keypass SouqDZ2026! \
  -dname "CN=Souq DZ, OU=Mobile, O=Souq DZ, L=Algiers, S=Algiers, C=DZ"

keytool -list -v -keystore android.keystore -alias android -storepass SouqDZ2026! | grep "SHA256:" > sha256.txt

mkdir -p app/src/main/java/dz/souq/marketplace app/src/main/res/values

cat << 'EOF' > settings.gradle
rootProject.name = "SouqDZ"
include ':app'
EOF

cat << 'EOF' > build.gradle
buildscript {
    repositories {
        google()
        mavenCentral()
    }
    dependencies {
        classpath 'com.android.tools.build:gradle:8.2.2'
    }
}
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}
EOF

cat << 'EOF' > app/build.gradle
plugins {
    id 'com.android.application'
}

android {
    namespace 'dz.souq.marketplace'
    compileSdk 34

    defaultConfig {
        applicationId "dz.souq.marketplace"
        minSdk 21
        targetSdk 34
        versionCode 1
        versionName "1.0.0"
    }

    buildTypes {
        release {
            minifyEnabled false
        }
    }

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_17
        targetCompatibility JavaVersion.VERSION_17
    }
}

dependencies {
    implementation 'androidx.browser:browser:1.7.0'
}
EOF

cat << 'EOF' > app/src/main/res/values/strings.xml
<resources>
    <string name="app_name">سوق DZ</string>
</resources>
EOF

cat << 'EOF' > app/src/main/AndroidManifest.xml
<?xml version="1.0" encoding="utf-8"?>
<manifest xmlns:android="http://schemas.android.com/apk/res/android">
    <uses-permission android:name="android.permission.INTERNET" />
    <application
        android:label="@string/app_name"
        android:usesCleartextTraffic="true"
        android:theme="@android:style/Theme.DeviceDefault.NoActionBar">
        <activity
            android:name=".MainActivity"
            android:exported="true">
            <intent-filter>
                <action android:name="android.intent.action.MAIN" />
                <category android:name="android.intent.category.LAUNCHER" />
            </intent-filter>
        </activity>
    </application>
</manifest>
EOF

cat << 'EOF' > app/src/main/java/dz/souq/marketplace/MainActivity.java
package dz.souq.marketplace;

import android.app.Activity;
import android.net.Uri;
import android.os.Bundle;
import androidx.browser.customtabs.CustomTabsIntent;

public class MainActivity extends Activity {
    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        CustomTabsIntent intent = new CustomTabsIntent.Builder().build();
        intent.launchUrl(this, Uri.parse("https://lucent-paprenjak-f25a1b.netlify.app/"));
        finish();
    }
}
EOF

gradle bundleRelease --no-daemon \
  -Pandroid.injected.signing.store.file=$PWD/android.keystore \
  -Pandroid.injected.signing.store.password=SouqDZ2026! \
  -Pandroid.injected.signing.key.alias=android \
  -Pandroid.injected.signing.key.password=SouqDZ2026!

cp app/build/outputs/bundle/release/app-release.aab app-release-bundle.aab
