#!/bin/bash

# 顏色定義
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}========================================${NC}"
echo -e "${BLUE}  Pimpl vs Traditional 編譯效能測試${NC}"
echo -e "${BLUE}========================================${NC}"

# 清理舊的建置
echo -e "\n${YELLOW}🧹 清理舊的建置目錄...${NC}"
rm -rf build_traditional build_pimpl
mkdir -p build_traditional build_pimpl

# ============================================
# 1. Traditional Version - Clean Build
# ============================================
echo -e "\n${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║  Traditional Version (Clean Build)  ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"

cd build_traditional
echo -e "${YELLOW}📝 執行 CMake...${NC}"
cmake .. -DCMAKE_BUILD_TYPE=Release > /dev/null 2>&1

echo -e "${YELLOW}🔨 編譯中...${NC}"
TRAD_CLEAN_TIME=$( { time make traditional_version -j1 > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' )
TRAD_SIZE=$(ls -lh traditional_version 2>/dev/null | awk '{print $5}')

echo -e "${GREEN}✅ 編譯完成${NC}"
echo -e "   ⏱️  編譯時間: ${GREEN}${TRAD_CLEAN_TIME}${NC}"
echo -e "   📦 檔案大小: ${TRAD_SIZE}"
cd ..

# ============================================
# 2. Pimpl Version - Clean Build
# ============================================
echo -e "\n${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║    Pimpl Version (Clean Build)      ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"

cd build_pimpl
echo -e "${YELLOW}📝 執行 CMake...${NC}"
cmake .. -DCMAKE_BUILD_TYPE=Release > /dev/null 2>&1

echo -e "${YELLOW}🔨 編譯中...${NC}"
PIMPL_CLEAN_TIME=$( { time make pimpl_version -j1 > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' )
PIMPL_SIZE=$(ls -lh pimpl_version 2>/dev/null | awk '{print $5}')

echo -e "${GREEN}✅ 編譯完成${NC}"
echo -e "   ⏱️  編譯時間: ${GREEN}${PIMPL_CLEAN_TIME}${NC}"
echo -e "   📦 檔案大小: ${PIMPL_SIZE}"
cd ..

# ============================================
# 3. Incremental Build Test
# ============================================
echo -e "\n${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║     Incremental Build 測試           ║${NC}"
echo -e "${BLUE}║  (修改 header 後重新編譯)            ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"

# Traditional incremental
echo -e "\n${YELLOW}📝 Traditional: touch header 後重新編譯${NC}"
cd build_traditional
touch ../src/traditional/image_processor.h
echo -e "   (會重新編譯所有 include 此 header 的檔案)"

# 同時測量時間和計算檔案數
TRAD_BUILD_OUTPUT=$(make traditional_version -j1 2>&1)
TRAD_REBUILD_COUNT=$(echo "$TRAD_BUILD_OUTPUT" | grep -c "Building CXX")

# 再執行一次測量時間（需要先 touch）
touch ../src/traditional/image_processor.h
TRAD_INC_TIME=$( { time make traditional_version -j1 > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' )

echo -e "${GREEN}✅ 重新編譯完成${NC}"
echo -e "   ⏱️  編譯時間: ${GREEN}${TRAD_INC_TIME}${NC}"
echo -e "   📄 重編譯檔案數: ${RED}${TRAD_REBUILD_COUNT} 個檔案${NC}"
cd ..

# Pimpl incremental
echo -e "\n${YELLOW}📝 Pimpl: touch header 後重新編譯${NC}"
cd build_pimpl
touch ../src/pimpl/image_processor_pimpl.h
echo -e "   (會重新編譯所有 include 此 header 的檔案)"

# 同時測量時間和計算檔案數
PIMPL_BUILD_OUTPUT=$(make pimpl_version -j1 2>&1)
PIMPL_REBUILD_COUNT=$(echo "$PIMPL_BUILD_OUTPUT" | grep -c "Building CXX")

# 再執行一次測量時間（需要先 touch）
touch ../src/pimpl/image_processor_pimpl.h
PIMPL_INC_TIME=$( { time make pimpl_version -j1 > /dev/null 2>&1; } 2>&1 | grep real | awk '{print $2}' )

echo -e "${GREEN}✅ 重新編譯完成${NC}"
echo -e "   ⏱️  編譯時間: ${GREEN}${PIMPL_INC_TIME}${NC}"
echo -e "   📄 重編譯檔案數: ${GREEN}${PIMPL_REBUILD_COUNT} 個檔案${NC}"
cd ..

# ============================================
# 4. Summary
# ============================================
echo -e "\n${BLUE}╔══════════════════════════════════════╗${NC}"
echo -e "${BLUE}║            📊 測試結果總結            ║${NC}"
echo -e "${BLUE}╚══════════════════════════════════════╝${NC}"

echo -e "\n${YELLOW}🔹 Clean Build (全新編譯)${NC}"
echo -e "   Traditional: ${TRAD_CLEAN_TIME}"
echo -e "   Pimpl:       ${PIMPL_CLEAN_TIME}"

echo -e "\n${YELLOW}🔹 Incremental Build (修改 header 後)${NC}"
echo -e "   Traditional: ${TRAD_INC_TIME} (${RED}${TRAD_REBUILD_COUNT} 個檔案${NC})"
echo -e "   Pimpl:       ${PIMPL_INC_TIME} (${GREEN}${PIMPL_REBUILD_COUNT} 個檔案${NC})"

echo -e "\n${YELLOW}🔹 二進位大小${NC}"
echo -e "   Traditional: ${TRAD_SIZE}"
echo -e "   Pimpl:       ${PIMPL_SIZE}"

echo -e "\n${GREEN}✨ 測試完成！${NC}\n"
