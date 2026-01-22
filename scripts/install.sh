#!/bin/bash
# Swift Agent Skills 설치 스크립트
# 다양한 AI 코딩 에이전트에 스킬을 설치합니다

set -e

# 색상 정의
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 로고 출력
echo "╔═══════════════════════════════════════╗"
echo "║   Swift Agent Skills Installer       ║"
echo "║   v1.0.0                              ║"
echo "╚═══════════════════════════════════════╝"
echo ""

# 사용법
usage() {
    echo "Usage: $0 [agent-name]"
    echo ""
    echo "Supported agents:"
    echo "  claude-code    - Claude Code (Anthropic)"
    echo "  copilot        - GitHub Copilot"
    echo "  cursor         - Cursor Editor"
    echo "  opencode       - OpenCode"
    echo ""
    echo "Example:"
    echo "  $0 claude-code"
    exit 1
}

# 인자 확인
if [ $# -eq 0 ]; then
    usage
fi

AGENT=$1
INSTALL_DIR=""
SKILLS_SOURCE="$(dirname "$0")/../skills"

# 에이전트별 설치 경로 결정
case $AGENT in
    "claude-code")
        INSTALL_DIR="$HOME/.claude/skills"
        echo -e "${GREEN}Installing for Claude Code${NC}"
        ;;
    "copilot")
        INSTALL_DIR=".github/skills"
        echo -e "${GREEN}Installing for GitHub Copilot${NC}"
        echo -e "${YELLOW}Note: This installs to the current directory${NC}"
        ;;
    "cursor")
        INSTALL_DIR=".cursor/skills"
        echo -e "${GREEN}Installing for Cursor${NC}"
        echo -e "${YELLOW}Note: This installs to the current directory${NC}"
        ;;
    "opencode")
        INSTALL_DIR=".opencode/skills"
        echo -e "${GREEN}Installing for OpenCode${NC}"
        echo -e "${YELLOW}Note: This installs to the current directory${NC}"
        ;;
    *)
        echo -e "${RED}Error: Unknown agent '$AGENT'${NC}"
        echo ""
        usage
        ;;
esac

# 설치 디렉토리 생성
echo ""
echo "📁 Creating installation directory..."
if ! mkdir -p "$INSTALL_DIR"; then
    echo -e "${RED}Error: Failed to create directory '$INSTALL_DIR'${NC}"
    echo "Please check if you have write permissions for this location."
    exit 1
fi

# 디렉토리 쓰기 권한 확인
if [ ! -w "$INSTALL_DIR" ]; then
    echo -e "${RED}Error: No write permission for directory '$INSTALL_DIR'${NC}"
    echo "Please check directory permissions and try again."
    exit 1
fi

# 스킬 복사
echo "📦 Copying skills..."
if ! cp -r "$SKILLS_SOURCE"/* "$INSTALL_DIR/"; then
    echo -e "${RED}Error: Failed to copy skills to '$INSTALL_DIR'${NC}"
    echo "Please check if the source directory exists and you have necessary permissions."
    exit 1
fi

# 설치 확인
INSTALLED_SKILLS=$(ls -d "$INSTALL_DIR"/*/ 2>/dev/null | wc -l | tr -d ' ')

echo ""
echo -e "${GREEN}✅ Installation complete!${NC}"
echo ""
echo "Installed skills: $INSTALLED_SKILLS"
echo "Installation path: $INSTALL_DIR"
echo ""

# 에이전트별 추가 안내
case $AGENT in
    "claude-code")
        echo "Next steps:"
        echo "1. Restart Claude Code"
        echo "2. Try asking: 'Review this Swift code'"
        ;;
    "copilot")
        echo "Next steps:"
        echo "1. Commit .github/skills to your repository"
        echo "2. Create .github/copilot-settings.json:"
        echo '   {"skills": {"enabled": true, "path": ".github/skills"}}'
        echo "3. Restart your editor"
        ;;
    "cursor")
        echo "Next steps:"
        echo "1. Add to .cursor/settings.json:"
        echo '   {"cursor.skills.enabled": true, "cursor.skills.path": ".cursor/skills"}'
        echo "2. Restart Cursor"
        ;;
    "opencode")
        echo "Next steps:"
        echo "1. Restart OpenCode"
        echo "2. Skills should be automatically detected"
        ;;
esac

echo ""
echo "For more information, see: AGENTS.md"

exit 0
