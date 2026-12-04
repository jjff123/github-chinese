#!/usr/bin/env bash
# 把本仓库安装到你自己的 GitHub 账号（新建仓库 → 推送 → 开启 Pages 安装页）
# 用法： TOKEN=ghp_xxx ./scripts/install-to-github.sh [OWNER] [REPO]
set -euo pipefail

TOKEN="${TOKEN:?需要设置环境变量 TOKEN=你的 GitHub PAT（需要 repo 权限）}"
OWNER="${1:-}"
REPO="${2:-github-chinese}"
API="https://api.github.com"

api() { # api METHOD PATH [BODY]
  local m="$1" p="$2" body="${3:-}"
  if [ -n "$body" ]; then
    curl -sS -X "$m" -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" -H "User-Agent: ghc-installer" \
      -d "$body" "$API$p"
  else
    curl -sS -X "$m" -H "Authorization: Bearer $TOKEN" -H "Accept: application/vnd.github+json" \
      -H "X-GitHub-Api-Version: 2022-11-28" -H "User-Agent: ghc-installer" "$API$p"
  fi
}

[ -z "$OWNER" ] && OWNER="$(api GET /user | grep -o '"login"[[:space:]]*:[[:space:]]*"[^"]*"' | head -1 | sed 's/.*"\([^"]*\)"$/\1/')"
echo "==> 身份：$OWNER   目标仓库：$OWNER/$REPO"

if curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $TOKEN" "$API/repos/$OWNER/$REPO" | grep -q '^200$'; then
  echo "==> 仓库已存在，直接推送"
else
  api POST /user/repos "{\"name\":\"$REPO\",\"description\":\"GitHub 中文化插件（个人安装副本）\",\"private\":false}" >/dev/null
  echo "==> 已创建仓库 https://github.com/$OWNER/$REPO"
fi

[ -d .git ] || git init -b main >/dev/null
git add -A
git -c user.name="YG" -c user.email="yg@users.noreply.github.com" commit -m "chore: 安装 GitHub 中文化插件（含 Pages 安装页）" --quiet || true
git remote remove origin 2>/dev/null || true
git remote add origin "https://github.com/$OWNER/$REPO.git"
echo "==> 推送 main …"
git -c credential.helper= push "https://x-access-token:$TOKEN@github.com/$OWNER/$REPO.git" main:main
git remote set-url origin "https://github.com/$OWNER/$REPO.git"

echo "==> 开启 Pages（main /docs）…"
code=$(curl -s -o /dev/null -w '%{http_code}' -X POST -H "Authorization: Bearer $TOKEN" \
  -H "Accept: application/vnd.github+json" "$API/repos/$OWNER/$REPO/pages")
if [ "$code" = "409" ] || [ "$code" = "422" ]; then
  api PUT /repos/$OWNER/$REPO/pages '{"source":{"branch":"main","path":"/docs"}}' >/dev/null || true
else
  api POST /repos/$OWNER/$REPO/pages '{"source":{"branch":"main","path":"/docs"}}' >/dev/null || true
fi

echo
echo "完成："
echo "  仓库：    https://github.com/$OWNER/$REPO"
echo "  安装页：  https://$OWNER.github.io/$REPO/   （首次生效约 1-2 分钟）"
echo "  脚本直链：https://raw.githubusercontent.com/$OWNER/$REPO/main/main.user.js"
