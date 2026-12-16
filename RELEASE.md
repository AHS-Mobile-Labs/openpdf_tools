# OpenPDF Tools — Release & Build Process

This document explains how multi-platform releases are triggered, built, published on GitHub Actions, and surfaced in the Web Downloads page.

---

## 1. How Release Triggers Work

Multi-platform builds are managed by [.github/workflows/multi-platform-builds.yml](.github/workflows/multi-platform-builds.yml) together with [scripts/parse_version.py](scripts/parse_version.py).

- **Normal commits to `main`** (e.g. `feat: ...`, `fix: ...`, `chore: ...` without a build marker):
  - `prepare` sets `IS_RELEASE=false`.
  - All 6 platform build jobs (`build-android`, `build-windows`, `build-linux`, `build-macos`, `build-ios`, `build-web`) and `publish-release` are **skipped**.
  - [.github/workflows/ci.yml](.github/workflows/ci.yml) (`flutter analyze` + `flutter test --coverage`) and [.github/workflows/deploy-pages.yml](.github/workflows/deploy-pages.yml) (live Web app deployment) still run on pushes to `main`.
- **Release builds** run when any of these triggers occur:
  1. **Commit message marker**: The commit message pushed to `main` contains `build:vX.Y.Z` (or `build:X.Y.Z`, case-insensitive, inline or on its own line), for example:
     ```bash
     git commit -m "release: prepare v1.0.0 build:v1.0.0"
     git push origin main
     ```
  2. **GitHub Release published**: Publishing a release with a semver tag such as `v1.0.0` triggers the workflow with `IS_RELEASE=true`.
  3. **Manual dispatch (`workflow_dispatch`)**: Running **Multi-Platform Builds & Release** in GitHub Actions with `version` (e.g. `1.0.0` or `v1.0.0`) or `force_release=true`.

> Markdown (`**.md`), `asset/github-img/**`, `.gitignore`, and `LICENSE` changes are excluded via `paths-ignore` so documentation updates do not run release workflows.

---

## 2. CI & Multi-Platform Build Pipeline

All three workflows pin Flutter `3.41.6` (`channel: stable`) so static analysis, Gradle (`8.14`), desktop toolchains, and Web builds match the project toolchain.

When `IS_RELEASE=true`, the `prepare` job outputs `version` (e.g. `1.0.0`) and `tag` (e.g. `v1.0.0`), and runs 6 parallel build jobs:

| Job | Runner | Output Artifact | Notes |
| :--- | :--- | :--- | :--- |
| `build-android` | `ubuntu-latest` | `OpenPDF-Tools-v<version>-Android.apk`<br>`OpenPDF-Tools-v<version>-Android.aab` | Uses release keystore if `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS`, `ANDROID_KEY_PASSWORD` repository secrets are set; otherwise falls back to unsigned/debug signing config. |
| `build-windows` | `windows-latest` | `OpenPDF-Tools-v<version>-Windows.zip` | Compiles native runner with `_SILENCE_EXPERIMENTAL_COROUTINE_DEPRECATION_WARNINGS` in [windows/CMakeLists.txt](windows/CMakeLists.txt) for MSVC compatibility with `permission_handler_windows`. |
| `build-linux` | `ubuntu-latest` | `OpenPDF-Tools-v<version>-Linux.tar.gz` | Installs GTK3, Clang, CMake, Ninja, LZMA, and `libstdc++` dev packages. |
| `build-macos` | `macos-latest` | `OpenPDF-Tools-v<version>-macOS.zip` | Packages `OpenPDF Tools.app` via `ditto`. |
| `build-ios` | `macos-latest` | `OpenPDF-Tools-v<version>-iOS-unsigned.zip` | Built with `--no-codesign`; requires Apple Developer signing, AltStore, or TestFlight for device install. |
| `build-web` | `ubuntu-latest` | `OpenPDF-Tools-v<version>-Web.zip` | Built with `--release --base-href "/openpdf_tools/"` plus `.nojekyll` and `404.html`. |

### Publishing Step (`publish-release`)

- Runs when `(!cancelled()) && needs.prepare.outputs.is_release == 'true'`.
- Downloads all built artifacts into `release_assets/`.
- Generates release notes dynamically via [scripts/generate_release_notes.py](scripts/generate_release_notes.py) from the actual artifacts present.
- Publishes or updates the GitHub Release for `tag` via `softprops/action-gh-release@v2`.

---

## 3. How In-App Release Downloads Work (Web Only)

- **Web-only visibility**: Release download links and `DownloadsScreen` are gated behind `kIsWeb` in [lib/main.dart](lib/main.dart), [lib/widgets/workspace_components.dart](lib/widgets/workspace_components.dart), [lib/screens/dashboard_home_screen.dart](lib/screens/dashboard_home_screen.dart), and [lib/screens/settings_screen.dart](lib/screens/settings_screen.dart). Native builds (Android, iOS, macOS, Windows, Linux) hide the release download screen.
- **Live release lookup**: [lib/services/release_download_service.dart](lib/services/release_download_service.dart) fetches `https://api.github.com/repos/AHS-Mobile-Labs/openpdf_tools/releases/latest` (and falls back to `/releases?per_page=1`), caches results for 10 minutes, and matches real uploaded assets by filename/extension (`.apk`, `.aab`, `windows.zip`, `linux.tar.gz`, `macos.zip`, `ios.zip`/`.ipa`).
- **Offline / pre-release fallback**: If GitHub has no published release yet or the client is offline, it falls back to [asset/releases.json](asset/releases.json), keeping unavailable platform buttons disabled and linking `View on GitHub` / `View All Releases` to `https://github.com/AHS-Mobile-Labs/openpdf_tools/releases` instead of dead 404 URLs.

---

## 4. Verifying Version Parsing Locally

Test any commit message against [scripts/parse_version.py](scripts/parse_version.py):

```bash
# Non-release commit (IS_RELEASE=false)
python3 scripts/parse_version.py "fix: improve PDF viewer scroll performance"

# Release commit (IS_RELEASE=true, VERSION=1.0.0, TAG=v1.0.0)
python3 scripts/parse_version.py "release: publish v1.0.0 build:v1.0.0"
```
