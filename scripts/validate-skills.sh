#!/bin/bash
# Swift Agent Skills 검증 스크립트
# 모든 스킬이 올바른 형식을 따르는지 검증합니다

set -e

# 색상
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "╔═══════════════════════════════════════╗"
echo "║   Swift Agent Skills Validator       ║"
echo "╚═══════════════════════════════════════╝"
echo ""

SKILLS_DIR="$(dirname "$0")/../skills"
ERRORS=0
WARNINGS=0
CHECKED=0

# SKILL.md 파일 검증
validate_skill_md() {
    local skill_file=$1
    local skill_name=$(basename $(dirname "$skill_file"))
    
    echo "🔍 Validating: $skill_name/SKILL.md"
    CHECKED=$((CHECKED + 1))
    
    # Frontmatter 확인
    if ! head -n 1 "$skill_file" | grep -q "^---$"; then
        echo -e "${RED}  ❌ Missing YAML frontmatter${NC}"
        ERRORS=$((ERRORS + 1))
        return
    fi
    
    # 필수 필드 확인
    if ! grep -q "^name:" "$skill_file"; then
        echo -e "${RED}  ❌ Missing 'name' field${NC}"
        ERRORS=$((ERRORS + 1))
    fi
    
    if ! grep -q "^description:" "$skill_file"; then
        echo -e "${RED}  ❌ Missing 'description' field${NC}"
        ERRORS=$((ERRORS + 1))
    fi
    
    # 메타데이터 확인 (선택사항)
    if ! grep -q "^metadata:" "$skill_file"; then
        echo -e "${YELLOW}  ⚠️  Missing 'metadata' section (optional)${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
    
    # 파일 크기 확인 (5000 단어 = 약 30KB)
    local filesize=$(wc -c < "$skill_file")
    if [ "$filesize" -gt 30000 ]; then
        echo -e "${YELLOW}  ⚠️  File size is large (${filesize} bytes)${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
    
    echo -e "${GREEN}  ✅ Valid${NC}"
}

# rules 파일 검증
validate_rule_md() {
    local rule_file=$1
    local rule_name=$(basename "$rule_file")
    
    # 템플릿 및 섹션 파일 제외
    if [[ "$rule_name" == "_"* ]]; then
        return
    fi
    
    CHECKED=$((CHECKED + 1))
    
    # Frontmatter 확인
    if ! head -n 1 "$rule_file" | grep -q "^---$"; then
        echo -e "${YELLOW}  ⚠️  $rule_name: Missing frontmatter${NC}"
        WARNINGS=$((WARNINGS + 1))
        return
    fi
    
    # 필수 필드 확인
    if ! grep -q "^title:" "$rule_file"; then
        echo -e "${YELLOW}  ⚠️  $rule_name: Missing 'title'${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
    
    if ! grep -q "^impact:" "$rule_file"; then
        echo -e "${YELLOW}  ⚠️  $rule_name: Missing 'impact'${NC}"
        WARNINGS=$((WARNINGS + 1))
    fi
}

# 스킬 디렉토리 탐색
if [ ! -d "$SKILLS_DIR" ]; then
    echo -e "${RED}❌ Skills directory not found: $SKILLS_DIR${NC}"
    echo ""
    echo "This script should be run from the repository root or scripts directory."
    echo "Expected directory structure:"
    echo "  repository-root/"
    echo "    ├── skills/"
    echo "    └── scripts/"
    echo ""
    echo "Current working directory: $(pwd)"
    exit 1
fi

# 디렉토리 읽기 권한 확인
if [ ! -r "$SKILLS_DIR" ]; then
    echo -e "${RED}❌ Cannot read skills directory: $SKILLS_DIR${NC}"
    echo "Please check directory permissions."
    exit 1
fi

for skill_dir in "$SKILLS_DIR"/*/; do
    skill_name=$(basename "$skill_dir")
    
    # SKILL.md 검증
    if [ -f "$skill_dir/SKILL.md" ]; then
        validate_skill_md "$skill_dir/SKILL.md"
    else
        echo -e "${RED}❌ $skill_name: Missing SKILL.md${NC}"
        ERRORS=$((ERRORS + 1))
    fi
    
    # rules/ 디렉토리 검증
    if [ -d "$skill_dir/rules" ]; then
        echo "  📂 Validating rules..."
        for rule_file in "$skill_dir/rules"/*.md; do
            if [ -f "$rule_file" ]; then
                validate_rule_md "$rule_file"
            fi
        done
    fi
    
    echo ""
done

# 결과 출력
echo "╔═══════════════════════════════════════╗"
echo "║   Validation Results                  ║"
echo "╚═══════════════════════════════════════╝"
echo ""
echo "Checked: $CHECKED files"
echo -e "${RED}Errors: $ERRORS${NC}"
echo -e "${YELLOW}Warnings: $WARNINGS${NC}"
echo ""

if [ $ERRORS -eq 0 ]; then
    echo -e "${GREEN}✅ All skills are valid!${NC}"
    exit 0
else
    echo -e "${RED}❌ Found $ERRORS errors${NC}"
    echo "Please fix the errors and try again."
    exit 1
fi
