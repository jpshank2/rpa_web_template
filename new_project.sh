#!/bin/bash
# Quick script to create a new project from this template
# Usage: ./new_project.sh MyNewProjectName

if [ -z "$1" ]; then
    echo ""
    echo "ERROR: Project name required"
    echo ""
    echo "Usage: ./new_project.sh MyNewProjectName"
    echo ""
    echo "Example: ./new_project.sh CompanyDirectory_Scraper"
    echo ""
    exit 1
fi

PROJECT_NAME="$1"
TEMPLATE_DIR="$(cd "$(dirname "$0")" && pwd)"
NEW_PROJECT_DIR="$(dirname "$TEMPLATE_DIR")/$PROJECT_NAME"

echo ""
echo "========================================"
echo " Creating New Project: $PROJECT_NAME"
echo "========================================"
echo ""

# Check if project already exists
if [ -d "$NEW_PROJECT_DIR" ]; then
    echo "ERROR: Project directory already exists: $NEW_PROJECT_DIR"
    echo ""
    exit 1
fi

echo "Creating project directory..."
mkdir -p "$NEW_PROJECT_DIR"

echo "Copying template files..."
cp "$TEMPLATE_DIR"/*.robot "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp "$TEMPLATE_DIR"/*.py "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp "$TEMPLATE_DIR"/*.txt "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp "$TEMPLATE_DIR"/*.md "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp "$TEMPLATE_DIR"/.gitignore "$NEW_PROJECT_DIR/" 2>/dev/null || true
cp "$TEMPLATE_DIR"/*.sh "$NEW_PROJECT_DIR/" 2>/dev/null || true
chmod +x "$NEW_PROJECT_DIR"/*.sh 2>/dev/null || true

echo ""
echo "========================================"
echo " Project Created Successfully!"
echo "========================================"
echo ""
echo "Location: $NEW_PROJECT_DIR"
echo ""
echo "Next steps:"
echo "  1. cd ../$PROJECT_NAME"
echo "  2. pip install -r requirements_web.txt"
echo "  3. Edit LoginResource.robot with your site details"
echo "  4. See TEMPLATE_GUIDE.md for full customization checklist"
echo ""
echo "Quick start:"
echo "  - Follow QUICK_START.md for 1-minute setup"
echo "  - Read README.md for comprehensive documentation"
echo ""

