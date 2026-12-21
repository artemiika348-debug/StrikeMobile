# Android APK build

## GitHub Actions
1. Open repository Settings → Secrets and variables → Actions.
2. Add repository secrets: `UNITY_LICENSE`, `UNITY_EMAIL`, `UNITY_PASSWORD`.
   - `UNITY_LICENSE` is the Unity license activation file contents expected by GameCI.
   - Email/password must belong to a Unity account with access to this editor version/license.
3. Go to Actions → **Build Android APK** → Run workflow.
4. Download the artifact **StrikeMobile-Android-APK** from the successful run.

Without Unity license activation, the workflow will fail before Unity can compile. No APK is currently committed to this repository.

## Local build
Install Unity 2022.3.62f1 with Android Build Support, SDK & NDK Tools, and OpenJDK. Open this repository as a Unity project, create a scene with an object carrying `ArenaBootstrap`, add that scene to Build Profiles/Build Settings, and build Android ARM64.

## Prototype limitations
Arena geometry is generated at runtime. NavMesh must be baked for the bot to navigate. Art assets, a proper menu scene, round system, bomb objective, networking, optimized mobile graphics, and device testing remain future development tasks.
