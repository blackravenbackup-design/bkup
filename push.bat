@echo off
setlocal enabledelayedexpansion
cd /d "%~dp0"

echo === bkup AniPM Extension - GitHub Push Helper ===
echo Make sure you already created an empty repo named "bkup" on GitHub.
echo.

set /p GH_USER="Enter your GitHub username: "
if "%GH_USER%"=="" (
    echo GitHub username cannot be empty.
    pause
    exit /b 1
)

set "REPO_URL=https://github.com/%GH_USER%/bkup"
set "REMOTE_URL=%REPO_URL%.git"

:: Update build.gradle.kts repo URL if still using placeholder
powershell -NoProfile -Command "$p='build.gradle.kts'; $c=Get-Content $p -Raw; if($c -match 'https://github\.com/user/bkup'){ $c=$c -replace 'https://github\.com/user/bkup','%REPO_URL%'; Set-Content -Path $p -Value $c -NoNewline }"

git diff --quiet build.gradle.kts
if errorlevel 1 (
    git add build.gradle.kts
    git -c user.name="%GH_USER%" -c user.email="%GH_USER%@users.noreply.github.com" commit -m "chore: set repository URL"
)

git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin "%REMOTE_URL%"
) else (
    git remote set-url origin "%REMOTE_URL%"
)

echo.
echo Pushing main branch...
git branch -M main
git push -u origin main
if errorlevel 1 (
    echo.
    echo Push was rejected (your GitHub repo probably has an initial README/commit).
    set /p FORCE_PUSH="Overwrite remote main branch with local extension? (y/n): "
    if /i "!FORCE_PUSH!"=="y" (
        git push -u origin main --force
        if errorlevel 1 (
            echo Force push failed.
            pause
            exit /b 1
        )
    ) else (
        echo Cancelled.
        pause
        exit /b 1
    )
)

echo.
echo Checking builds branch...
git ls-remote --exit-code --heads origin builds >nul 2>&1
if errorlevel 1 (
    echo Creating initial builds branch for GitHub Actions...
    git checkout --orphan builds
    git rm -rf . >nul 2>&1
    git -c user.name="%GH_USER%" -c user.email="%GH_USER%@users.noreply.github.com" commit --allow-empty -m "init builds"
    git push -u origin builds
    git checkout main
) else (
    echo builds branch already exists on origin.
)

echo.
echo Done! Next step on GitHub:
echo   Repo Settings ^> Actions ^> General ^> Workflow permissions ^> Read and write permissions ^> Save
echo.
pause
