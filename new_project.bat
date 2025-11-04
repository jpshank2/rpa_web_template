@echo off
REM Quick script to create a new project from this template
REM Usage: new_project.bat MyNewProjectName

setlocal enabledelayedexpansion

if "%~1"=="" (
    echo.
    echo ERROR: Project name required
    echo.
    echo Usage: new_project.bat MyNewProjectName
    echo.
    echo Example: new_project.bat CompanyDirectory_Scraper
    echo.
    pause
    exit /b 1
)

set PROJECT_NAME=%~1
set TEMPLATE_DIR=%~dp0
set NEW_PROJECT_DIR=%TEMPLATE_DIR%..\%PROJECT_NAME%

echo.
echo ========================================
echo  Creating New Project: %PROJECT_NAME%
echo ========================================
echo.

REM Check if project already exists
if exist "%NEW_PROJECT_DIR%" (
    echo ERROR: Project directory already exists: %NEW_PROJECT_DIR%
    echo.
    pause
    exit /b 1
)

echo Creating project directory...
mkdir "%NEW_PROJECT_DIR%"

echo Copying template files...
xcopy /E /I /Y "%TEMPLATE_DIR%\*.robot" "%NEW_PROJECT_DIR%\"
xcopy /E /I /Y "%TEMPLATE_DIR%\*.py" "%NEW_PROJECT_DIR%\"
xcopy /E /I /Y "%TEMPLATE_DIR%\*.txt" "%NEW_PROJECT_DIR%\"
xcopy /E /I /Y "%TEMPLATE_DIR%\*.md" "%NEW_PROJECT_DIR%\"
xcopy /E /I /Y "%TEMPLATE_DIR%\.gitignore" "%NEW_PROJECT_DIR%\"

echo.
echo ========================================
echo  Project Created Successfully!
echo ========================================
echo.
echo Location: %NEW_PROJECT_DIR%
echo.
echo Next steps:
echo   1. cd ..\%PROJECT_NAME%
echo   2. pip install -r requirements_web.txt
echo   3. Edit LoginResource.robot with your site details
echo   4. See TEMPLATE_GUIDE.md for full customization checklist
echo.
echo Quick start:
echo   - Follow QUICK_START.md for 1-minute setup
echo   - Read README.md for comprehensive documentation
echo.

pause

