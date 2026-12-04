# 把本仓库安装到你自己的 GitHub 账号（新建仓库 → 推送 → 开启 Pages 安装页）
#
# 用法（在本目录下）：
#   powershell -ExecutionPolicy Bypass -File .\scripts\install-to-github.ps1 -Token "ghp_xxx"
#   可选：-Owner 你的用户名  -Repo 仓库名(默认 github-chinese)  -Private  不建 Pages
#
# Token 需要 repo 权限（classic PAT: 勾 repo；fine-grained: Contents=Read/Write、Pages=Read/Write、Administration=Read/Write）

param(
  [Parameter(Mandatory=$true)][string]$Token,
  [string]$Owner = "",
  [string]$Repo  = "github-chinese",
  [switch]$Private,
  [switch]$NoPages
)

$ErrorActionPreference = "Stop"
$api = "https://api.github.com"
$hdr = @{
  Authorization          = "Bearer $Token"
  Accept                 = "application/vnd.github+json"
  "X-GitHub-Api-Version" = "2022-11-28"
  "User-Agent"           = "github-chinese-installer"
}

function Say($m, $c = "Gray") { Write-Host "==> $m" -ForegroundColor $c }

# 0. 校验 token
$me = Invoke-RestMethod -Uri "$api/user" -Headers $hdr
if (-not $Owner) { $Owner = $me.login }
Say "身份：$($me.login)  目标仓库：$Owner/$Repo" Green

# 1. 建仓库（已存在则跳过）
$exists = $true
try { Invoke-RestMethod -Uri "$api/repos/$Owner/$Repo" -Headers $hdr | Out-Null }
catch { $exists = $false }

if (-not $exists) {
  $body = @{ name = $Repo; description = "GitHub 中文化插件（个人安装副本）"; private = [bool]$Private; has_issues = $true } | ConvertTo-Json
  Invoke-RestMethod -Uri "$api/user/repos" -Method Post -Headers $hdr -Body $body -ContentType "application/json" | Out-Null
  Say "已创建仓库 https://github.com/$Owner/$Repo" Green
} else {
  Say "仓库已存在，直接推送"
}

# 2. 推送 main
if (-not (Test-Path .git)) { git init -b main | Out-Null }
git add -A
git -c user.name="YG" -c user.email="yg@users.noreply.github.com" commit -m "chore: 安装 GitHub 中文化插件（含 Pages 安装页）" --quiet 2>$null
git remote remove origin 2>$null
git remote add origin "https://github.com/$Owner/$Repo.git"
Say "推送 main …"
git -c credential.helper= push "https://x-access-token:$Token@github.com/$Owner/$Repo.git" main:main
git remote set-url origin "https://github.com/$Owner/$Repo.git"

# 3. 开启 Pages（源 = main 的 /docs）
if (-not $NoPages -and -not $Private) {
  $pagesBody = @{ source = @{ branch = "main"; path = "/docs" } } | ConvertTo-Json
  try {
    Invoke-RestMethod -Uri "$api/repos/$Owner/$Repo/pages" -Method Post -Headers $hdr -Body $pagesBody -ContentType "application/json" | Out-Null
    Say "已开启 GitHub Pages（main /docs）" Green
  } catch {
    try {
      Invoke-RestMethod -Uri "$api/repos/$Owner/$Repo/pages" -Method Put -Headers $hdr -Body $pagesBody -ContentType "application/json" | Out-Null
      Say "已更新 GitHub Pages 源为 main /docs" Green
    } catch { Say "Pages 设置失败：$($_.Exception.Message)" Yellow }
  }
}

Say ""
Say "完成。" Green
Say "仓库：   https://github.com/$Owner/$Repo"
if (-not $NoPages -and -not $Private) { Say "安装页： https://$Owner.github.io/$Repo/  （首次生效约 1-2 分钟）" }
Say "脚本直链： https://raw.githubusercontent.com/$Owner/$Repo/main/main.user.js"
