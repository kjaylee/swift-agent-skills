#!/bin/bash
# Version Bumping Script for Swift Agent Skills
# Usage: ./scripts/bump-version.sh [major|minor|patch]

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Usage
usage() {
    echo "Usage: $0 [major|minor|patch]"
    echo ""
    echo "Examples:"
    echo "  $0 patch   # 1.0.0 -> 1.0.1"
    echo "  $0 minor   # 1.0.0 -> 1.1.0"
    echo "  $0 major   # 1.0.0 -> 2.0.0"
    exit 1
}

# Check arguments
if [ $# -ne 1 ]; then
    usage
fi

BUMP_TYPE=$1
VERSION_FILE="VERSION"
PROJECT_ROOT="$(dirname "$0")/.."

# Check if VERSION file exists
if [ ! -f "$PROJECT_ROOT/$VERSION_FILE" ]; then
    echo -e "${RED}Error: VERSION file not found${NC}"
    exit 1
fi

# Read current version
CURRENT_VERSION=$(cat "$PROJECT_ROOT/$VERSION_FILE" | tr -d '[:space:]')
echo -e "${BLUE}Current version: ${CURRENT_VERSION}${NC}"

# Parse version
IFS='.' read -r MAJOR MINOR PATCH <<< "$CURRENT_VERSION"

# Bump version
case $BUMP_TYPE in
    "major")
        MAJOR=$((MAJOR + 1))
        MINOR=0
        PATCH=0
        ;;
    "minor")
        MINOR=$((MINOR + 1))
        PATCH=0
        ;;
    "patch")
        PATCH=$((PATCH + 1))
        ;;
    *)
        echo -e "${RED}Error: Invalid bump type '$BUMP_TYPE'${NC}"
        usage
        ;;
esac

NEW_VERSION="${MAJOR}.${MINOR}.${PATCH}"
echo -e "${GREEN}New version: ${NEW_VERSION}${NC}"

# Confirm
read -p "Update version from ${CURRENT_VERSION} to ${NEW_VERSION}? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Cancelled${NC}"
    exit 0
fi

echo ""
echo -e "${BLUE}Updating files...${NC}"

# Update VERSION file
echo "$NEW_VERSION" > "$PROJECT_ROOT/$VERSION_FILE"
echo -e "${GREEN}✓${NC} Updated VERSION"

# Update SKILL.md
SKILL_FILE="$PROJECT_ROOT/skills/swift-best-practices/SKILL.md"
if [ -f "$SKILL_FILE" ]; then
    sed -i '' "s/version: \".*\"/version: \"$NEW_VERSION\"/" "$SKILL_FILE"
    echo -e "${GREEN}✓${NC} Updated SKILL.md"
fi

# Update install.sh
INSTALL_FILE="$PROJECT_ROOT/scripts/install.sh"
if [ -f "$INSTALL_FILE" ]; then
    sed -i '' "s/v[0-9]\+\.[0-9]\+\.[0-9]\+/v$NEW_VERSION/g" "$INSTALL_FILE"
    echo -e "${GREEN}✓${NC} Updated install.sh"
fi

# Update CHANGELOG.md header
CHANGELOG_FILE="$PROJECT_ROOT/CHANGELOG.md"
if [ -f "$CHANGELOG_FILE" ]; then
    TODAY=$(date +%Y-%m-%d)
    # Check if Unreleased section exists
    if grep -q "## \[Unreleased\]" "$CHANGELOG_FILE"; then
        echo -e "${YELLOW}⚠${NC}  CHANGELOG.md has [Unreleased] section"
        echo -e "${YELLOW}   Please manually update it to [${NEW_VERSION}] - ${TODAY}${NC}"
    fi
fi

echo ""
echo -e "${GREEN}✅ Version bump complete!${NC}"
echo ""
echo -e "${BLUE}Next steps:${NC}"
echo "1. Review changes: git diff"
echo "2. Update CHANGELOG.md manually if needed"
echo "3. Commit changes: git add -A && git commit -m \"chore: bump version to ${NEW_VERSION}\""
echo "4. Create tag: git tag v${NEW_VERSION}"
echo "5. Push: git push origin main --tags"
echo ""
echo -e "${YELLOW}Note: After pushing the tag, GitHub Actions will automatically create a release${NC}"

exit 0
