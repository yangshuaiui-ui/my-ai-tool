#!/bin/bash
# 每日一键传图脚本 · 用法： bash push.sh <子文件夹名>
# 例： bash push.sh 2026-06-28-ai-six-pits
# 作用：把 gzh-img 下该子文件夹的图提交 + 推到 GitHub，并打印每张的 raw 直链（直接贴进 HTML）
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
SUB="$1"
[ -z "$SUB" ] && echo "用法: bash push.sh <子文件夹名>" && exit 1
cd "$REPO"
git add -A
git -c user.name="yangshuaiui-ui" -c user.email="yangshuaiui-ui@users.noreply.github.com" \
    commit -q -m "传图 $SUB

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>" 2>/dev/null || echo "(无新改动，直接推)"
git push -u origin main
echo ""
echo "===== raw 直链（贴进 build_html.py 的 IMG 常量）====="
for f in "$SUB"/*.png "$SUB"/*.jpg "$SUB"/*.jpeg; do
  [ -f "$f" ] && echo "https://raw.githubusercontent.com/yangshuaiui-ui/my-ai-tool/main/$f"
done
