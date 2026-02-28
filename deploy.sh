#!/bin/bash
set -e

# 設定專案名稱 (你可以修改這裡)
REPO_NAME="google-drive-share-guide"
GITHUB_USER=$(gh api user -q ".login")

echo "準備 index.html..."
cp 雲端硬碟共用教學.html index.html

# 檢查與初始化 Git
if [ ! -d .git ]; then
    echo "初始化 Git..."
    git init
    git branch -M main
fi

# 提交主分支
git add .
git commit -m "Update docs" || true

# 檢查或建立遠端儲存庫
if ! git remote | grep -q origin; then
    echo "建立 GitHub 儲存庫 $REPO_NAME..."
    gh repo create "$REPO_NAME" --public --source=. --remote=origin --push
else
    git push origin main
fi

# 部署至 gh-pages 分支
echo "發布到 gh-pages 分支..."
git switch --orphan gh-pages 2>/dev/null || git switch gh-pages
git add index.html 雲端硬碟共用教學.html
git commit -m "Deploy to GitHub Pages" || true
git push origin gh-pages --force
git switch main

# 設定 GitHub Pages
echo "正在設定 GitHub Pages 來源..."
gh api -X POST /repos/$GITHUB_USER/$REPO_NAME/pages -f source='{"branch":"gh-pages","path":"/"}' --silent 2>/dev/null || true

echo "✅ 部署完成！"
echo "🌐 您的網站將在幾分鐘後上線：https://$GITHUB_USER.github.io/$REPO_NAME/"
