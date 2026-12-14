// ==UserScript==
// @name         Twitter DM to Obsidian
// @namespace    https://github.com/comicchang/tweet-obsidian
// @version      3.14.0.1
// @description  迁移过渡脚本（仓库更名占位）：自动跳转更新至 tweet-obsidian.user.js
// @author       comicchang
// @match        https://x.com/messages/*
// @match        https://x.com/i/chat/*
// @match        https://x.com/i/bookmarks*
// @match        https://x.com/i/history*
// @updateURL    https://raw.githubusercontent.com/comicchang/tweet-obsidian/main/tweet-obsidian.user.js
// @downloadURL  https://raw.githubusercontent.com/comicchang/tweet-obsidian/main/tweet-obsidian.user.js
// @run-at       document-idle
// ==/UserScript==

// 迁移 shim（v3.14.0.1，无运行时代码）
//
// 仓库更名后旧文件名 URL 的平滑迁移占位：
// - @name / @namespace 与新插件一致，Tampermonkey 识别为同一脚本
// - @version 3.14.0.1 > 本地已安装的 v3.14.0，且 < 新插件 v3.14.1
// - 检查更新 → 拉取此 shim（版本更高，替换完成）；
//   由于 @updateURL 已指向新文件名，再检查更新即拉取完整 tweet-obsidian.user.js
// 完成迁移后本文件仅作为兼容占位保留，不再提供功能。