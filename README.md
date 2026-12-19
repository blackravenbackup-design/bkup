# bkup — AniPM CloudStream Extension

Custom CloudStream 3 extension repository for [anipm.pk](https://anipm.pk/) (with automatic fallback to `https://ani.pm`).

## Build Locally

```powershell
.\gradlew.bat :AniPM:make
.\gradlew.bat makePluginsJson
```

Artifacts are written to:
- `AniPM/build/AniPM.cs3`
- `build/plugins.json`

## Push to GitHub

1. Create a new empty repository named `bkup` on GitHub.
2. Update `setRepo(...)` in `build.gradle.kts` with your GitHub repository URL.
3. Push this folder:

```powershell
git remote add origin https://github.com/<your-username>/bkup.git
git branch -M main
git push -u origin main
```

4. Create an orphan `builds` branch (first time only) so GitHub Actions can publish `.cs3` and `plugins.json`:

```powershell
git checkout --orphan builds
git rm -rf .
git commit --allow-empty -m "init builds"
git push -u origin builds
git checkout main
```

5. Enable **Settings → Actions → General → Workflow permissions → Read and write permissions**.

## Attribution & License

Adapted from the GPLv3-licensed AniPM provider in `raghav-master`, cleaned of third-party Firebase domain helpers and donation dialogs, and updated for `https://anipm.pk/`.

Licensed under **GNU General Public License v3.0 or later**.
