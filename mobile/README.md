# BHARAT AI Android app

This Flutter source provides the first installable Android app milestone: an English/Hindi studio, project creation form, and drafts saved locally on the phone. AI video/music generation, account login, cloud sync, and downloads are not connected yet.

## Get an APK from GitHub Actions

The APK workflow builds the app from this folder and uploads a 30-day artifact. Since this repository is public, the workflow can run on GitHub's hosted runners within the current free Actions quota.

1. Push the repository's `main` branch to GitHub.
2. Open the repository's **Actions** tab and select **Build Android APK**.
3. If needed, choose **Run workflow**. The workflow also runs after changes to `mobile/**` are pushed to `main`.
4. Open the completed run and download the `bharat-ai-android-apk` artifact.
5. On your Android phone, extract the ZIP, tap `app-release.apk`, and approve installation from that source if Android asks.

The APK is built with Flutter's generated debug signing configuration for direct testing/install on your own Android device; it is not signed for Play Store release. Keep APK installation restricted to builds from this repository's Actions runs. Free GitHub Actions limits may change.

**हिंदी:** GitHub पर `main` branch push करने के बाद **Actions → Build Android APK** खोलें। पूरा हुआ run चुनें और `bharat-ai-android-apk` डाउनलोड करें। ZIP खोलकर `app-release.apk` पर tap करें। Android अनुमति मांगे तो installation को मंज़ूरी दें। यह testing APK है, Play Store पर publish करने के लिए signed नहीं है।

## Build locally (computer required)

Install Flutter stable and Android Studio/Android SDK, then run from the repository root:

```bash
cd mobile
flutter create --project-name bharat_ai --org in.bharat --platforms android .
flutter pub get
flutter build apk --release
```

The generated APK is at `build/app/outputs/flutter-apk/app-release.apk`.
