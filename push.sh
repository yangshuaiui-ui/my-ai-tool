#!/bin/bash
# 每日一键传图脚本 · 用法： bash push.sh <子文件夹名>
# 例： bash push.sh 2026-06-28-ai-six-pits
# 作用：把 gzh-img 下该子文件夹的图提交 + 推到 GitHub，并打印每张的归档 raw 链接。
# 同时同步到已上线 Pages 产品 ai-tryon/gzh-img，并打印产品预览 URL。
# 注意：外链只做归档/预览，公众号最终粘贴必须跑 tools/wechat_html.py 内嵌图片。
set -e
REPO="$(cd "$(dirname "$0")" && pwd)"
PRODUCT_REPO="/Users/yangyangshuai/Desktop/项目/ai换装"
SUB="$1"
[ -z "$SUB" ] && echo "用法: bash push.sh <子文件夹名>" && exit 1
cd "$REPO"
git add -A
git -c user.name="yangshuaiui-ui" -c user.email="yangshuaiui-ui@users.noreply.github.com" \
    commit -q -m "传图 $SUB

Co-Authored-By: Claude Opus 4.8 <noreply@anthropic.com>" 2>/dev/null || echo "(无新改动，直接推)"
git push -u origin main

if [ -d "$PRODUCT_REPO/.git" ]; then
  mkdir -p "$PRODUCT_REPO/gzh-img/$SUB"
  cp -p "$SUB"/*.png "$SUB"/*.jpg "$SUB"/*.jpeg "$PRODUCT_REPO/gzh-img/$SUB/" 2>/dev/null || true
  git -C "$PRODUCT_REPO" add "gzh-img/$SUB"
  git -C "$PRODUCT_REPO" -c user.name="yangshuaiui-ui" -c user.email="yangshuaiui-ui@users.noreply.github.com" \
    commit -q -m "同步公众号配图 $SUB" 2>/dev/null || echo "(产品图目录无新改动)"
  git -C "$PRODUCT_REPO" push -u origin main
else
  echo "(未找到已上线产品仓库：$PRODUCT_REPO)"
fi

echo ""
echo "===== raw 归档链接（只做预览/备份，禁止当公众号最终粘贴图源）====="
for f in "$SUB"/*.png "$SUB"/*.jpg "$SUB"/*.jpeg; do
  [ -f "$f" ] && echo "https://raw.githubusercontent.com/yangshuaiui-ui/my-ai-tool/main/$f"
done
echo ""
echo "===== 已上线产品预览 URL（只做预览/备份，最终复制仍以内嵌图为准）====="
for f in "$SUB"/*.png "$SUB"/*.jpg "$SUB"/*.jpeg; do
  [ -f "$f" ] && echo "https://yangshuaiui-ui.github.io/ai-tryon/gzh-img/$f"
done
echo ""
echo "公众号成稿请跑 build_html.py，让 tools/wechat_html.py 生成隐藏正文 base64 图片。"
