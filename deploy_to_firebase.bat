@echo off
echo ========================================
echo  DEPLOY TAILORING SHOP TO FIREBASE
echo ========================================
echo.

echo Step 1: Building web version...
flutter build web --release

echo.
echo Step 2: Deploying to Firebase Hosting...
firebase deploy --only hosting:el-tailor

echo.
echo Deployment complete! Your app will be available at:
echo https://el-tailor.web.app
echo.

pause
