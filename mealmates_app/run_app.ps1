# PowerShell script to run MealMates Flutter app
# This script ensures we're in the correct directory and runs the app

Write-Host "Starting MealMates Flutter App..." -ForegroundColor Green

# Change to the correct directory
Set-Location -Path "C:\MealMates_App\mealmates_app"

# Check if we're in the right directory
if (Test-Path "pubspec.yaml") {
    Write-Host "✓ Found pubspec.yaml - Running Flutter app..." -ForegroundColor Green
    
    # Run the Flutter app
    flutter run -d chrome --debug
} else {
    Write-Host "✗ Error: pubspec.yaml not found!" -ForegroundColor Red
    Write-Host "Current directory: $(Get-Location)" -ForegroundColor Yellow
    Write-Host "Please run this script from the MealMates_App directory" -ForegroundColor Yellow
}

