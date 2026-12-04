# 安装到 GitHub（个人仓库 + 一键安装页）

> **已部署**（2026-12-04）
> - 仓库：<https://github.com/jjff123/github-chinese>
> - 一键安装页：<https://jjff123.github.io/github-chinese/>
> - 脚本直链：<https://raw.githubusercontent.com/jjff123/github-chinese/main/main.user.js>


本目录是 [github-chinese](https://github.com/maboloshi/github-chinese)（GitHub 中文化插件）的安装副本，
已额外加入 **Pages 安装页** 与 **一键安装脚本**，便于装到自己的 GitHub 账号并给他人分享安装链接。

## 产物结构

| 路径 | 作用 |
| --- | --- |
| `main.user.js` | 简体中文主脚本（Tampermonkey / Violentmonkey 安装对象） |
| `locals.js` | 词库，由 `@require` 自动拉取 |
| `main_zh-TW.user.js` / `locals_zh-TW.js` | 繁體中文版 |
| `docs/index.html` | 一键安装页（Pages 站点首页） |
| `docs/.nojekyll` | 关闭 Jekyll，避免 Pages 处理静态资源 |
| `scripts/install-to-github.ps1` | Windows 一键：建仓库 → 推送 → 开 Pages |
| `scripts/install-to-github.sh` | macOS / Linux / Git-Bash 同上 |

## 方式 A：一条命令（推荐）

需要 GitHub PAT（classic 勾 `repo`；fine-grained 勾 Contents、Pages、Administration 读写）。

```powershell
cd D:\工作\GitHubChinese\github-chinese-gh-pages
powershell -ExecutionPolicy Bypass -File .\scripts\install-to-github.ps1 -Token "ghp_你的token"
```

```bash
cd /d/工作/GitHubChinese/github-chinese-gh-pages
TOKEN=ghp_你的token ./scripts/install-to-github.sh
```

结束后会打印：

- 仓库地址 `https://github.com/<你>/github-chinese`
- 安装页 `https://<你>.github.io/github-chinese/`（1-2 分钟生效）
- 脚本直链 `https://raw.githubusercontent.com/<你>/github-chinese/main/main.user.js`

## 方式 B：手动

```bash
cd /d/工作/GitHubChinese/github-chinese-gh-pages
git init -b main && git add -A
git commit -m "install github-chinese"
git remote add origin https://github.com/<你>/github-chinese.git
git push -u origin main
```

然后在仓库 **Settings → Pages → Build and deployment**：Source 选 `Deploy from a branch`，
Branch 选 `main`、目录选 `/docs`，Save。等 1-2 分钟打开 `https://<你>.github.io/github-chinese/`。

## 装到浏览器

1. 先装脚本管理器：[Tampermonkey](https://www.tampermonkey.net/) 或 [Violentmonkey](https://violentmonkey.github.io/get-it/)。
2. 打开安装页点「一键安装脚本」，管理器弹窗里点「安装」。
3. 打开 github.com，界面即为中文；管理器菜单里可开关「正则替换 / 简介翻译 / 漏译词条」。

## 本副本与原仓库的差异

- 新增 `docs/index.html`、`docs/.nojekyll`、`scripts/`、本文件。
- `.github/workflows/ai-review.yml`：注释掉 `*/15` 定时触发（个人仓库无需，也避免消耗 Actions 额度）。
- 其余文件与原仓库一致。自带测试：`node --test test/*.test.cjs`（115/117 通过，2 项失败与上游
  `main(nju.edu).user.js` 同步状态有关，属上游现状）。
