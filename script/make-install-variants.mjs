// 生成两份可直接安装的脚本：
//   1) main.selfhost.user.js  —— @require 指向本仓库（版本锁定），避免依赖上游分支
//   2) main.offline.user.js   —— 内联词库，零网络依赖（raw 被墙/代理不稳时用）
import fs from 'node:fs';
import path from 'node:path';

import { fileURLToPath } from 'node:url';
const dir = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..');
const read = (f) => fs.readFileSync(path.join(dir, f), 'utf8');

const main = read('main.user.js');
const locals = read('locals.js');
const OUR = 'https://raw.githubusercontent.com/jjff123/github-chinese/main/locals.js?v1.9.4.6-2026-11-29';

const mark = main.indexOf('// ==/UserScript==');
if (mark < 0) throw new Error('找不到 UserScript 头结束标记');
const head = main.slice(0, mark);
const body = main.slice(mark + '// ==/UserScript=='.length);

// 1) 自托管版：只改 @require
let selfHostHead = head.replace(
  /^\/\/ @require .*$/m,
  `// @require      ${OUR}`
);
if (!/^\/\/ @require .*$/m.test(head)) throw new Error('原脚本没有 @require 行');
fs.writeFileSync(path.join(dir, 'main.selfhost.user.js'), selfHostHead + '// ==/UserScript==' + body);

// 2) 离线版：去掉 @require，把词库整段塞进去
let offlineHead = head.replace(/^\/\/ @require .*\n?/m, '');
offlineHead = offlineHead.replace(/^\/\/ @name .*$/m, (m) => `${m}`).replace(
  /^\/\/ @version .*$/m,
  (m) => `${m}\n// @description  离线版：词库已内联，无需 @require`
);
const offline = offlineHead + '// ==/UserScript==' + '\n\n/* ===== 内联词库 locals.js ===== */\n' + locals + '\n/* ===== 内联词库结束 ===== */\n' + body;
fs.writeFileSync(path.join(dir, 'main.offline.user.js'), offline);

for (const f of ['main.selfhost.user.js', 'main.offline.user.js']) {
  const s = fs.statSync(path.join(dir, f));
  console.log(f, (s.size / 1024 / 1024).toFixed(2) + 'MB');
}
