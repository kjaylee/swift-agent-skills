#!/bin/bash
# Swift Agent Skills 패키징 스크립트
# 각 스킬을 ZIP 파일로 패키징합니다

set -e

# 색상
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "╔═══════════════════════════════════════╗"
echo "║   Swift Agent Skills Packager        ║"
echo "╚═══════════════════════════════════════╝"
echo ""

SKILLS_DIR="$(dirname "$0")/../skills"
PACKAGED=0

cd "$SKILLS_DIR"

for skill_dir in */; do
    skill_name=${skill_dir%/}
    
    # SKILL.md 존재 확인
    if [ ! -f "$skill_name/SKILL.md" ]; then
        echo -e "${YELLOW}⏭️  Skipping $skill_name (no SKILL.md)${NC}"
        continue
    fi
    
    echo "📦 Packaging: $skill_name"
    
    # ZIP 파일 생성
    zip -r "${skill_name}.zip" "$skill_name/" \
        -x "*.zip" \
        -x "*.DS_Store" \
        -x "*/.git/*" \
        -x "*/node_modules/*" \
        -q
    
    # ZIP을 스킬 디렉토리로 이동
    mv "${skill_name}.zip" "$skill_name/"
    
    # 파일 크기 확인
    size=$(du -h "$skill_name/${skill_name}.zip" | cut -f1)
    echo -e "${GREEN}  ✅ Created: ${skill_name}.zip (${size})${NC}"
    
    PACKAGED=$((PACKAGED + 1))
done

echo ""
echo -e "${GREEN}✅ Packaged $PACKAGED skills${NC}"
echo ""
echo "ZIP files are located in their respective skill directories."

exit 0
