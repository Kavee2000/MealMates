@echo off
echo Starting MealMates Flutter App...
cd /d "C:\MealMates_App\mealmates_app"
if exist pubspec.yaml (
    echo Found pubspec.yaml - Running Flutter app...
    flutter run -d chrome --debug
) else (
    echo Error: pubspec.yaml not found!
    echo Current directory: %CD%
    echo Please run this script from the MealMates_App directory
    pause
)

