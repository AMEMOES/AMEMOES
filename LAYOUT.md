# 萌芽の资料库 · 页面布局与视觉基线

> **基准确认日期**：2026-12-31

> **站点版本**：v1.0.9正式版（最近更新 2026-12-31）

> **当前界面基线**：v1.0.9 · 2026-12-31（保留 v 前缀、动态短哈希与快速更新机制；日志为固定标签列与统一分隔行，友链为紧凑卡片与宽屏三列网格，不再显示英文眉题）

本文件是三个运行时页面（`index.html`、`links.html`、`changelog.html`）的**布局与视觉单一基线**。上下文压缩、换人维护或隔一段时间再改时，先读本文件，再对照 `README.md` 的功能与主题说明；不要凭记忆重写样式。

## 0. 维护约定（必须遵守）

1. **先读后改**：改页面结构、CSS、间距、字号、圆角、断点、页脚、主题/外观控件或其交互状态前，先读本文件相关章节。
2. **何处改**：基础变量在页面内联 `<style>`；三套主题的完整变量、共享装饰与页脚主题控件在 `appearance.css`；状态与交互在 `appearance.js`。不要用重复的内联样式压过共享样式。
3. **同提交更新**：每次可见的布局、样式或相关交互变化，都在同一提交修正本文件对应章节、开头基准确认日期/提交及最后的维护记录。只改文案而影响尺寸、换行或计数时，也要核对本文件所列内容基线。
4. **复用已有体系**：优先使用下面的 `--shell`、`--gap`、`--radius-*`、`--ink*`、`--surface*`、`--accent*`、`--gold*`、`--warm*`、`--hero-*` 变量和现有组件类；不要引入孤立色值、别的字体、别的圆角体系或第三方 UI 库。
5. **三页同步**：页脚主题控件在三页使用同一套 DOM 顺序与共享 CSS；修改一处必须同步另外两页。`changelog.html` 的页脚按钮是「返回首页」，另外两页是历史记录徽标，其余结构一致。
6. **验收**：至少回归 1440、768、390、320px；确认无横向溢出、页脚无重叠、主题菜单可点击/键盘操作、深浅开关状态正确、默认仍跟随系统。改完执行 `git diff --check`。

已明确移除、**不要复活**的设计：首页底部独立「友情链接」大卡片（`.card.friend-links` 及「查看友链页」入口，首页只在左侧页脚保留文字链接）；把资料入口与群组入口拆回两张独立卡片；右下角悬浮调色盘按钮/大弹窗；三枚颜色圆球；主题选项中的颜色代码或「默认」文字；「测试版本归档」小字；独立的「正式版归档」区块（全部正式版日志现已合并到当前正式版卡片，不得拆回）；部署短哈希、`v` 前缀及旧的 `vMAJOR.MINOR.PATCH` 当前版本格式。

---

## 1. 文件与样式层

| 文件 | 负责内容 |
| --- | --- |
| `index.html` | 首页主体结构 + 首页内联基础变量/样式 |
| `links.html` | 友链页主体结构 + 该页内联基础变量/样式 |
| `changelog.html` | 版本历史页主体结构 + 该页内联基础变量/样式 |
| `appearance.css` | 三套主题完整变量、渐变与首屏纹样、动效、共享好友链接卡片、首页合并卡的上下暖色渐变、页脚主题控件 |
| `appearance.js` | 主题/外观状态读写、首屏前应用、主题下拉与深浅开关交互、同步、View Transitions |
| `README.md` | 功能、主题与本地预览说明 |
| `CHANGELOG.md` / `changelog.html` | 人可读版本历史；页面结构见第 5.3 节 |
| `LAYOUT.md` | 本文件，布局与视觉基线 |

加载顺序：每页内联 `<style>` → `appearance.css` → 页首脚本 `appearance.js`。脚本会给 `<html>` 写 `data-palette`、`data-appearance`、`data-mode`。无脚本时，控件带 `hidden` 不显示，页面仍使用内联基础主题和系统深色变量。

## 2. 全局基础

### 2.1 尺寸与字体

| Token | 首页 | 友链页 / 版本历史页 |
| --- | --- | --- |
| `--shell` | `62rem`（约 992px） | `60rem`（960px） |
| `--gap` | `clamp(0.7rem, 1.6vw, 0.9rem)` | `clamp(0.85rem, 2vw, 1.15rem)` |
| `--radius-page` | `clamp(1.6rem, 4vw, 2.5rem)` | 同左 |
| `--radius-card` | `clamp(1.2rem, 2.6vw, 1.65rem)` | 同左 |

- 基础字号 16px，正文行高 1.75；`--font-sans` 使用平台中文界面字体栈，`--font-mono` 只用于域名、版本号（如 `v1.0.9`）、色值等短文本。
- `.page-shell`：`display:flex; flex-direction:column; gap:var(--gap)`，宽度 `min(calc(100% - 2rem), var(--shell))` 并水平居中；上下内边距分别为 `clamp(1rem,3vw,2rem)`、`clamp(1.5rem,3vw,2.25rem)`。`≤400px` 时宽度改为 `calc(100% - 1.25rem)`。
- 没有任何 `position:fixed` 的常驻外观控件，页脚控件在正常文档流中；不要为它们额外加底部占位。

### 2.2 色彩与表面

- 主题：**霜地 `#E2F0CB`（默认）**、**霞绯 `#FF6B6B`**、**梨花白 `#F8F5F0`**；每套均有浅色、深色变量。实际主题由 `data-palette` 决定。
- 外观状态：`data-appearance="system|light|dark"`（默认 `system`），最终生效值由 `data-mode="light|dark"` 表示；不能把默认改为固定浅色或深色。
- 主要表面：页面 `--page`；卡片 `--surface`；浅底/提示 `--surface-soft` / `--surface-muted`；暖色强调 `--warm`、`--warm-line`、`--warm-glow`。
- 文字层级：主文字 `--ink`，次级 `--ink-soft`，辅助 `--ink-faint`；边框 `--line` / `--line-strong`；强调 `--accent` / `--accent-strong` / `--accent-soft` / `--accent-line`。
- 首屏使用 `--hero-a`、`--hero-b`（及主题第三色）渐变、`--hero-ink` / `--hero-soft` 文字和 `--gold` 点缀；首屏是唯一大面积深色区域。
- 页面背景为 `--page` 加左上 `--glow-warm`、右上 `--glow-green` 的柔和径向光。颜色变化与纹样在 `appearance.css`，文案和结构不要硬编码主题色。

### 2.3 形态与交互

- 圆角层级：首屏/整页视觉块用 `--radius-page`；普通卡片用 `--radius-card`；按钮、徽标、图标块约 `0.72–0.95rem`；胶囊徽标和版本入口用 `999px`。
- 主要交互：链接/卡片 hover 轻微上移至多 `translateY(-2px)`，圆箭头向右上 `translate(2px,-2px)`；焦点统一 3px `--focus-ring` 轮廓。所有相关动效受 `prefers-reduced-motion` 降级。
- `::selection` 随主题；首屏文字渐变、装饰纹样、首屏三色渐变与 View Transitions 均在 `appearance.css`，不改变布局尺寸。
- 装饰性 SVG / 立绘设 `aria-hidden="true"`；跳过链接位于页面最前（`position:fixed`，聚焦时滑出）。

## 3. 共享组件

### 3.1 卡片与入口

- `.card`：细边框 `--line`、`--surface` 背景、`--radius-card`、`--shadow-soft`；首页内边距 `clamp(1rem,2.2vw,1.55rem)`，友链页与版本历史页 `clamp(1.25rem,3vw,2.1rem)`；友链页的 `.friends-panel` 另行收紧为 `clamp(1rem,2vw,1.4rem)`，`≤400px` 为 `0.95rem`。
- 首页 `.resource-link`、`.channel` 为整块可点击入口：图标块在左、标题/说明居中偏左、箭头置右（`margin-left:auto`）。图标块约 `2.4–2.45rem`，圆角 `0.72rem`。
- 共享 `.friend-link`（`appearance.css`）：仅友链页 `.friends-list` 使用（首页的原独立大卡片已移除）；紧凑横向 flex，padding `0.8rem 0.85rem`、gap `0.72rem`、圆角 `0.9rem`；左标记块 `.friend-link__mark` 2.8rem 方、圆角0.8rem，中间 `.friend-link__content`（名称 `clamp(1.02rem,1.45vw,1.12rem)`、描述0.86rem/行高1.55、等宽 URL 0.74rem），右圆形 `.friend-link__arrow` 1.9rem；浅色 surface 卡片。`≤480px` 再收紧为 padding `0.72rem 0.78rem`、mark 2.6rem、arrow 1.78rem，`≤350px` 为 padding `0.68rem`、mark 2.4rem、arrow 1.65rem；卡片高度随正文自然决定，同行由网格等高。
- 三段式深色 `.hero`：首页为「文字 + 头像」上排、域名行跨满第二排；友链页/版本历史页为「返回首页 + 标题 + 导语」左、角色头像右。

### 3.2 页脚

**DOM 顺序（三页共享同一套外观控件；首页多一个右侧更新信息列）：**

```text
footer.site-footer
├─ div.site-footer__info               左列：版权信息，统一左对齐
│  ├─ p.site-footer__icp                ICP备案号（加粗、链接）
│  ├─ p.site-footer__copy               Copyright © by AMEMOES. All Rights Reserved.
│  ├─ p.site-footer__credit            主题配色来源 + 三套颜色/色值
│  └─ p.site-footer__links             「友情链接：BBiMax」纯文字入口（第四行）
└─ div.site-footer__side（仅首页）       右列：更新信息 + 外观操作组，整体靠右
   ├─ div.update-note                   更新日期与寄语；在操作组正上方，与操作组等宽
   └─ div.site-footer__actions          （友链页 / 版本历史页的 footer 直接放这个操作组）
      ├─ div.appearance-dock[hidden]    仅包住开关；脚本就绪后显示
      │  └─ button.appearance-mode-switch[data-appearance-toggle]
      ├─ div.theme-picker[hidden]        主题配色下拉；脚本就绪后显示
      └─ a.site-footer__link             首页/友链页：版本历史徽标；版本历史页：「返回首页」
```

**排版规则**

- `.site-footer`：flex，允许换行，`justify-content:space-between`，行/列 gap 约 `0.5–0.65rem / 1.5rem`；左右少量内边距。**首页用 `align-items:flex-start`，让左侧版权列与右侧更新信息顶端对齐；友链页 / 版本历史页保持 `align-items:flex-end`。** 首页比另两页略紧凑。
- `.site-footer__info`：grid 单列、`justify-items:start`、gap `0.12rem`、`text-align:left`。**ICP、版权、配色来源、友情链接各占一行并左对齐**，不要合并到一行或居中。前三项是独立 `<p>`；第四行是 `.site-footer__links`，内容为 `<a href="links.html">友情链接</a>：<a href="https://www.bbimax.com/" target="_blank" rel="noopener noreferrer">BBiMax</a>`，三页一致，不要做成按钮、胶囊或图标。首页只有此处展示 BBiMax 及进入独立友链页的入口。
- `.site-footer__links a` 的共享样式在 `appearance.css`：`--accent-strong` 粗体文字、`accent-line` 下划线、下划线偏移0.22em，hover 变 `--accent`；字号继承页脚 `0.83rem`。它是文字链接，不加卡片边框、底色、箭头或按钮内边距。当前友链仅 BBiMax（与 `links.html` 的 `.friends-list` 一致）；以后新增友链时同样要在三页此行的「友情链接」后全部追加以 `、` 分隔的站名并链接。
- `.site-footer__credit`：`0.78rem`、行高 1.7；三个 `<span class="site-footer__theme-color">` 内为「色名 + <code>#HEX</code>」，各自 `white-space:nowrap`（色名与色值不可拆行），容器 `text-wrap:pretty`。当前文案：
  `主题配色源自 中国色：霜地 #E2F0CB、霞绯 #FF6B6B、梨花白 #F8F5F0。`
  `中国色` 链接仍开新窗并带 `noopener noreferrer`。
- `.site-footer__actions`：flex，**允许换行**（`flex-wrap:wrap`）、`align-items:center`、`justify-content:flex-end`、gap `0.45rem 0.75rem`、`margin-left:auto`。顺序固定为**浅深开关 → 主题配色下拉 → 历史记录/返回首页入口**；三者同组右对齐、垂直居中。
- **首页右侧列 `.site-footer__side`**：`display:flex; flex-direction:column; align-items:stretch; gap:0.4rem; max-width:100%; margin-left:auto`。上方是 `.update-note`、下方是 `.site-footer__actions`；两者同宽、右边缘对齐，**更新信息必须在主题控件正上方**。`index.html` 用 `.site-footer__side > .site-footer__actions { margin-left:0; }` 抵消共享样式里用于另两页的 `margin-left:auto`。
- **更新信息 `.update-note`**：原在 `.notes-card` 右侧，现为首页页脚右侧列顶部。为适配页脚收紧为 `font-size:0.8rem`、行高1.55、padding `0.5rem 0.72rem 0.52rem`、圆角0.78rem；保留 1.2rem × 2px 金色小横线、暖底、粗体日期与寄语。日期和寄语各占一行；宽度跟随右侧列（1440px 实测与操作组同为 372.7px，间距6.4px，信息块高约63.5px、右侧列高约99.5px、页脚高约109.1px），不要再放大回原来的宽高二栏提示卡。
- 1440px：左侧信息列与右侧更新信息列同一行并**顶部对齐**（实测同为 footer 顶 +8.8px）；右侧列内部自上而下为更新信息、外观操作组（三个控件同行）。新增友情链接后左列高约96.7px，右列约99.5px，底部仅差约2.8px，视觉近乎齐平；不要再用底部对齐把左列压下去。
- 768px：右侧整列换到左列信息下方并保持靠右；列内仍是更新信息在上、三个控件在下（同行），更新信息宽度与操作组一致。
- `≤620px`：`.site-footer` 改纵向单列、左对齐、左右内边距归零；`.site-footer > .site-footer__side` `align-self:flex-end`（友链页/版本历史页没有该层，直接对 `.site-footer__actions` 应用）。首页更新信息仍位于操作组上方、占满右侧列宽；空间不足时操作组内部再 `flex-wrap`：当前在 390px 与 320px 下，开关 + 主题配色下拉在第一行，历史记录/返回首页入口换到下一行，**各行仍右对齐**。这是预期行为。
- 旧版悬浮定位、页面底部占位均已移除；不要再恢复。

**历史记录入口样式**

- `.site-footer__link`：inline-flex，gap 约 `0.35rem`，**三页 padding 必须统一为 `0.25rem 0.72rem`**；小胶囊（`border-radius:999px`），`--surface` 背景，等宽字体 `0.76rem`。首页、友链页在 `v1.0.9` 后显示小号页脚短哈希 `.site-footer__hash`（`data-commit-hash`、`aria-hidden="true"`，本地回退值 `c7888d9`，正式部署时替换为当次提交前 7 位），版本历史页仍为返回首页箭头+文字。**`≤860px` 由 `appearance.css` 统一设 `min-inline-size:9.82rem; justify-content:center`**，让版本徽标与「返回首页」胶囊同宽（实测约157.11px），三页操作组的三个按钮同宽、同高、同换行。实测≤860px：768 / 420px 控制组386.42×29.59px 单行；390 / 320px 折成「开关+主题配色」上一行、「版本 / 返回首页」下一行且右对齐，控制组宽分别为370 / 300px、高66.22px（三个控件高度29.59 / 29.48 / 29.44px）。>860px 桌面端不受该 min-width 规则影响；1440px 首页 / 友链页操作组379px、版本徽标宽约149.69px，版本历史页操作组325.53px。
- 版本历史页是 `.site-footer__link href="index.html"`，文案「返回首页」，左侧为返回箭头图标；不要在版本历史页再加一个指向自身的版本历史徽标。

## 4. 主题与外观控件（页脚，共享 CSS/JS）

### 4.1 浅色 / 深色切换开关

- 位置：页脚 `.site-footer__actions` 内、**主题配色下拉的左侧**；外包 `.appearance-dock[data-appearance-dock]`（内联静态 `hidden`，脚本就绪才显示）。`.appearance-dock` 不再是 fixed：只是 inline flex 容器。
- `.appearance-mode-switch`：`3.45rem × 1.85rem`，padding `0.15rem`，1px `--line` 边框，999px 圆角；与主题下拉按钮**等高**（约 29.5px）并垂直居中。背景是 `--surface → --warm` 渐变叠少量 `--gold-soft` 高光，阴影轻量（`0 3px 10px var(--line)`）。
- 滑块 `.appearance-mode-switch__thumb`：`1.4rem` 圆，渐变 `--accent → --accent-strong`；太阳/月亮图标各 `.9rem`，同时存在，按 `:root[data-mode="dark"]` 交叉淡入旋转。深色时滑块平移 `calc(3.45rem - 0.3rem - 1.4rem - 2px)`（约 26px）至右侧；浅色在左。图标颜色浅色模式为 `--hero-ink`，深色模式为 `--accent-soft`。
- 无障碍：原生 `button`，`role="switch"`，`aria-label="深色模式"`；JS 写 `aria-checked`（实际是否深色）和 `title`（当前模式/点击后模式）。键盘 Tab/Enter/Space 可用，焦点轮廓 `3px var(--focus-ring)`、偏移 3px。
- 逻辑：**默认 `appearance=system`，未手动选择时始终跟随系统并监听变化**；只有用户点击后才在 `light` / `dark` 间切换并保存明确值。按钮视觉只显示当前生效的太阳或月亮，不增加「跟随系统」选项。不要改成默认固定浅色。

### 4.2 主题配色下拉

- `.theme-picker` 在 `.site-footer__actions` 中，位于开关右侧、历史记录入口左侧；`position:relative`、`z-index:20`。`.theme-picker[hidden]` 必须在脚本就绪前隐藏。
- 触发按钮 `.theme-picker__trigger`：inline-flex，居中排列，gap `0.3rem`，padding `0.36rem 0.55rem 0.36rem 0.72rem`，1px `--line` 边框、`0.72rem` 圆角、`--surface` 背景、轻阴影 `0 3px 10px var(--line)`，字号 `0.8rem`、字重 700、行高 1.25；高度由内容决定约 29.5px，与深浅开关匹配。
- **按钮内必须显示可见文本说明**：`<span class="theme-picker__label">主题配色：</span>` + `<span data-theme-picker-value>霜地</span>` + 向下箭头 SVG。标签与当前值**同为 `0.8rem`、700、继承行高**（不要一小一大、不同字重）；标签颜色 `--ink-soft`、当前值 `--ink`。`align-items:center`，标签/当前值/箭头中心线一致。箭头 `.95rem`、`--ink-faint`，展开时旋转 180°。**`.theme-picker__value` 必须固定占 `inline-size:3.05em`**：当前配色名有 2 字（霜地 / 霞绯）与 3 字（梨花白），固定槽位略宽于最长名称，切换时按钮、操作组、首页右侧列与更新信息宽度必须完全一致，不能只用 `min-width:3em`（字形的亚像素宽度仍会差约 0.02px）或让文字自然撑宽。
- 触发按钮 `aria-expanded="false"`、`aria-controls="theme-picker-menu"`、`aria-label="主题配色：当前名"`；`aria-label` 和值文本由 JS 随状态同步。按钮文本必须随当前配色变为 霜地 / 霞绯 / 梨花白。
- 菜单 `.theme-picker__menu#theme-picker-menu`：绝对定位，`right:0; bottom:calc(100% + 0.45rem)`，**向上展开**；白色表面 `--surface`，宽 `7.2rem`，内边距 `0.35rem`，gap `0.12rem`，圆角 `0.95rem`，边框 `--line`，主题阴影；`z-index:1`（相对 `.theme-picker`），从右下角出现的 0.16s 细微进入动画。
- 菜单固定三项、纵向排列，纯文字：霜地 / 霞绯 / 梨花白。每项 `label.theme-option` 内嵌原生 `input[type=radio][name="theme-palette"]`，可见文字为名称；当前项 `:has(input:checked)` 以 `--accent-soft` 背景 + `--accent-strong` 文字加粗表示。**不要把当前项的「默认」、色值或色球放回下拉内**；颜色解释统一由页脚来源行承担。
- 交互（`appearance.js`）：点击触发器开/关；打开后焦点落到当前选项；点选项立即应用主题、收起菜单并把焦点还给触发器；点击已选同一项也收起；`Escape` 收起并还焦；点击外部或焦点移出收起；触发器上 `ArrowDown/ArrowUp` 打开并聚焦当前项；原生 radio 的上下方向键切换并触发全局 `change`；Tab 离开菜单时收起。三页共享 `localStorage`：`mengya.theme.palette`、`mengya.appearance`。
- 切换优先 `document.startViewTransition()` 做全页柔和交叉淡入；`prefers-reduced-motion` 或旧浏览器直接切。切主题/深浅后悬停/焦点/菜单状态不得丢。
- 默认选中 **霜地**；选择霞绯/梨花白后，触发器显示值、`aria-label`、`data-palette`、radio checked、主题变量一起更新。

## 5. 逐页结构

### 5.1 首页 `index.html`

```text
.page-shell
├─ header.hero                      深绿主题渐变圆角大卡
│  ├─ .hero__content                第1行第1列：欢迎语 / H1 / 说明
│  ├─ .hero__art                    第1行第2列：角色圆形立绘（纯装饰）
│  └─ nav.hero__domains             第2行跨两列：域名说明 + 4 个域名按钮
├─ main#main-content                grid 单列，gap:var(--gap)
│  ├─ section.card.resource-panel    同一外卡：上 .resource-grid（资料两栏）/ 下 .community-section（群组）
│  └─ section.notes-card             两条提示（整张单列卡片，不再放 update-note）
└─ footer.site-footer                .site-footer__info + .site-footer__side（update-note 在上、actions 在下）
```

- **首屏**：桌面 `grid-template-columns:minmax(0,1fr) clamp(13.5rem,20vw,17rem)`，列距 `clamp(1.1rem,2.6vw,2.1rem)`，内边距 `clamp(1.2rem,3.1vw,2.6rem)`，`border-radius:var(--radius-page)`；H1 `clamp(2.3rem,5.6vw,4.2rem)`。`.hero__content` 只在第1行第1列；`.hero__art` 第1行第2列圆形（最大17rem）；`.hero__domains` `grid-column:1/-1; grid-row:2`，上边框与上边距隔开。
- **域名行**：标题 `h2.hero__domains-title` 当前文案「本站已启用这些域名，均可访问本站。」；右侧 `ul.domain-list` 四个按钮（`AMEMOES.COM.CN` 为主域名高亮，后接 `.COM`、`.CN`、`.MOE`）。域名行是左右布局，所以文案不能说“以下/下方”。桌面每个按钮按内容自适应，1px 边框、圆角0.72rem、等宽字体0.76rem、带右上箭头。**`≤680px` 域名列表固定为 `display:grid; grid-template-columns:repeat(2,minmax(0,1fr)); gap:.55rem`（≤400/≤350 仍沿用更小 gap），每个 `.domain` `width:100%; justify-content:center`，保证手机端始终是 2×2 等宽整齐排列，不再因自然宽度出现 3+1 孤行；`≤350` 的字体/内边距缩小继续保留。**
- **资料入口（合并卡上半区）**：`.resource-grid` 两等栏、中间 1px 竖分隔线（`::before` 50%，不占额外列）；左右组分别是「搬运内容索引」「其他功能站点」，各一条 resource-link 整块可点。`≤760px` 改单列，隐藏竖线，第二组改顶部横线。
- **合并卡（资料 + 群组）**：`main` 第一张 `section.card.resource-panel` 现在同时包含 `.resource-grid` 与 `.community-section`，**只保留一个外卡边框、圆角与阴影**，不要再拆回两张 `.card`。外卡在 `appearance.css` 的 `.card.resource-panel` 中覆写背景为：右下 `--warm-glow` 径向光 + 从 `--surface`（上）过渡到 `--warm`（下）的斜向渐变；普通 `.card` 的浅渐变规则仍然共享给另两页。
- **群组入口（合并卡下半区）**：使用 `.community-section`（不再带 `.card` / `.community-card` 类），`display:grid` 左说明 `minmax(15rem,.85fr)` / 右 `.channel-list` `minmax(0,1.15fr)`，`gap:clamp(0.9rem,2.2vw,1.5rem)`。与上方资料区之间用 `border-top:1px solid var(--warm-line)` 分隔，并留 `margin-top/padding-top:clamp(0.9rem,2.2vw,1.35rem)`；不再有单独外框。频道列表两列，每项为图标+文字+箭头。`≤860px` 群组区改单列（`gap:0.8rem`），`≤520px` 频道列表单列。1440px 合并卡总高约259px（原两卡合计约281px）。
- **提示卡**：`.notes-card` 现为单列整宽卡片（`display:block`），内部 `.notes-card__tips` 仍是两条「图标+文本」的 grid；`aria-label="站点提示与联系方式"`。**不要再把 update-note 放回这里**，原两栏栅格及 `≤840px` 单列规则已移除。
- **更新信息**：`.update-note` 在首页页脚 `.site-footer__side` 的顶部、主题操作组正上方，与操作组等宽并靠右；本轮日期更新为 `<time datetime="2026-12-31">`，可见文案「本页内容于2026年12月31日更新，」；寄语保留「马到成功！愿伟大的祖国更加繁荣昌盛！」和 inner `span.nowrap`。更新时同步改日期与寄语；日期 `time` 保留 `white-space:nowrap`。1440px 实测：更新信息高约63.5px；当前首页操作组宽约392.2px，更新信息跟随同宽，右侧列高仍约99.5px；页脚左列高约96.7px，左右顶部对齐。
- **首页友链入口**：首页已移除独立的 `.card.friend-links` 大卡片及其全部内联样式（原左介绍/右 BBiMax 的 `.friend-link`、「查看友链页」等），不要再恢复。首页只在左侧页脚保留「友情链接：BBiMax」纯文字链接；完整友链卡片只出现在 `links.html`。
- **首页专属断点**：`≤860` 群组区单列并把域名列表靠左；`≤760` 资料两栏单列；`≤680` 首屏改四行（见下）且域名列表固定 2×2 等宽网格；`≤520` 频道单列、resource-link与提示略缩；`≤400` page-shell/卡片内边距/h2/domain字号收紧；`≤360` hero说明0.92rem；`≤350` hero padding-inline1.1rem、说明0.85rem、域名按钮更紧。
- **首页首屏≤680px顺序**：`.hero__content{display:contents}` 后成为四行：①问候语+右侧小头像（5.2rem），②主标题跨满，③说明，④域名导航（`flex-direction:column`，域名列表固定 2×2 等宽网格，`.domain` 内容居中）。不要恢复为左右双栏或按内容宽度自然换行。
- **固定文案/数据**：顶部 `欢迎访问`；H1 `萌芽の资料库` + `by AMEMOES`；维护说明以「本站专注动画、游戏等内容的转载和分享，由管理员 AMEMOES 维护并更新。」为准；更新寄语日期与正文按 `README.md` 的日期约定同步（本轮版本更新基线为 2026-12-31，纯样式改动不改日期）。

### 5.2 友链页 `links.html`

```text
.page-shell
├─ header.hero                       左：返回首页 / H1 友情链接 / 导语；右：角色头像
├─ main#main-content
│  ├─ section.card.friends-panel     标题行 + 说明 + ul.friends-list
│  └─ section.card.friends-apply     左图标 + 右交换友链说明
└─ footer.site-footer
```

- `--shell:60rem`，`--gap:clamp(0.85rem,2vw,1.15rem)`，`main` 为单列 grid。
- **页首横幅**：`grid-template-columns:minmax(0,1fr) clamp(6.5rem,15vw,9.75rem)`，列距 `clamp(1.25rem,4vw,2.5rem)`，padding `clamp(1.5rem,4.6vw,3.25rem)`；左侧依次是带左箭头的胶囊 `.back-link`、H1「友情链接」（`clamp(2.5rem,6.8vw,4.25rem)`）、导语（最大宽度 34rem、`clamp(1rem,1.6vw,1.06rem)`）；右侧圆形头像最大9.75rem。
- `≤560px`：`.hero__content{display:contents}`，第一行 `back-link` + 小头像（4.75rem），第二行大标题，第三行导语。
- **已收录站点**：`.friends-panel` 纵向 flex，gap `0.72rem`、padding `clamp(1rem,2vw,1.4rem)`；头部 `.friends-panel__head` 仅保留 h2「已收录站点」（`clamp(1.2rem,2.2vw,1.45rem)`）与右侧小号数量胶囊，两端对齐并垂直居中；不要再加入 `FRIEND LINKS` 英文眉题或多余包裹层。导语 0.86rem/行高1.65。`ul.friends-list` 使用 **`repeat(auto-fill,minmax(min(100%,15rem),1fr))`**、gap `0.78rem`，每项是可整块点击的 `.friend-link`。`auto-fill` 会保留空网格轨道，因此只有一条友链时卡片也保持列宽，不被拉成整行大卡。实测 1440 / 1280 / 1024 为三列（1440px 单卡约296.1×94.3px；900px 仍三列），768 / 620 为两列，≤540px 为单列（390px 卡片约337.6×88.2px、320px约267.6×86.1px）。当前仅 BBiMax 一条（数量徽标「1 个站点」）。
- **交换友链卡片**：`.friends-apply` 横向 flex（图标 2.8rem 方在左、说明在右）；暖色边框、主题强调图标底。`≤400px` 收紧间距与图标至2.45rem、卡片内边距1.1rem。
- `≤400px`：`.page-shell` 宽度规则同全局；`hero` padding-inline1.25rem。
- **内容约定**：仅内部页脚链接为「返回首页」；所有友链外链均 `target="_blank" rel="noopener noreferrer"`；列表数量徽标与 `li` 数保持一致；交换友链邮箱使用 `mailto:` 链接。

### 5.3 版本历史页 `changelog.html`

```text
.page-shell
├─ header.hero                       左：返回首页 / H1 版本记录 / 导语；右：头像
├─ main#main-content
│  ├─ dl.summary                     三列等分：当前版本 / 最近更新 / 记录总数
│  ├─ section.history                正式版本：h2 + 当前正式版 release 卡（始终展开）
│  ├─ section.history                版本归档：h2 + 单个 details.test-archive（默认收起）
│  └─ aside.version-note             仅「版本规则」「日志归档」两段说明
└─ footer.site-footer                右侧按钮为「返回首页」
```

- `--shell:60rem`；首屏尺寸/结构与友链页相同，仅标题/导语/返回链接不同。H1「版本记录」、导语「记录萌芽の资料库的每一次改进，让每个版本都有迹可循。」
- **版本概况 `.summary`**：语义化 `<dl>`，三列 `repeat(3,minmax(0,1fr))`，列间1px `--line` 竖线；每项 padding `clamp(0.95rem,2.4vw,1.25rem) clamp(1rem,2.6vw,1.55rem)`。第一项显示版本 `v1.0.9` + 小号短哈希 `.summary__hash`（`data-commit-hash`，本地回退值 `c7888d9`，发布时替换为当次提交短哈希）+ `正式版` 徽标；`最近更新 2026-12-31`；记录总数 `3 条记录`。`.summary__version` 字体 `clamp(0.9rem,1.75vw,1.08rem)`、等宽（1440px 实测版本宽60.8px、概况高91.4px）；`dt` `white-space:nowrap`。**`≤560px` .summary 改单列三行**，每项内部 `dt` 左、`dd` 右（flex space-between），列间竖线改顶部横线；768px 概况高84px，620px 三列时徽标自然换到第二行、概况高102.8px；≤560px 高148.9px，320px 时版本号、短哈希与徽标仍同一行且无溢出。
- **正式版本区**：`section.history[aria-labelledby="stable-title"]`，标题 h2「正式版本」右侧小字「生产可用 · 始终展开」。内部唯一 `article.release.release--current.release--stable`（`id`/`aria-labelledby="release-current"`，带主题高亮轻微渐变、`--warm-line` 边框）。H3 为「全部正式版更新日志合并总览」，版本胶囊为 `v1.0.9`，日期 `2026-12-31`；全部正式版更新持续合并进同一张卡片的 `.release__changes` 列表，末端保留「验证」。顶部 `.release__versions` 用「合并范围」+「全部正式版 · 自 `v1.0.0` 起」；不再硬编码正式版总数或日志条目数，条目以当前卡片及 `CHANGELOG.md` 的同序配对为准。当前正式版卡片始终展开、只有一条。
- **版本归档区**：`section.history[aria-labelledby="archive-title"]`，标题 h2「版本归档」，副标题「测试版本 · 合并归档」。内部**仅一个** `details.test-archive`（不再带 `official-archive`），默认无 `open`。summary 为存档盒图标 + 标题行（`<code>v0.1.0-test.20</code>` + 胶囊「测试版归档」）+ 副信息「另含 v0.1.0-test.0 回溯基线 · 共 2 条测试记录」+ 右侧展开/收起箭头。**旧的 v1.0.0–v1.0.12 正式版归档卡片已删除，不要恢复。**
- 展开后的 `.test-archive__body`（`--surface-muted` 底、顶部1px 边线、内边距 `clamp(.75rem,2.2vw,1.35rem)`）内是**单个** `ol.release-list`，含三条 `<li><article>`，顺序固定：
  1. `v0.1.0-test.20`（2026-12-22，最终测试版，当日20次更新汇总）
  2. `v0.1.0-test.0`（2026-03-10，历史测试基线，回溯编号）
- **记录总数始终按 `<article>` 计：3 条** = 1 条合并全部正式版更新的当前正式版卡片 + 2 条测试归档；不要拆回独立「正式版归档」或把已合并的正式版日志逐版本拆出。
- **时间线**：`.release-list` 相对定位、gap 1rem；伪元素竖线位于卡片左侧；每项 `padding-left:2.4rem`，圆点约0.7rem、主题强调色（首项用金色强调）。`≤520px` 左侧缩至1.8rem、`≤400px` 1.55rem 并调整线和圆点；不要改回普通无时间线列表。
- **日志卡片**：`.release` padding `clamp(1.2rem,2.8vw,1.9rem)`、`--line` 边框、`--radius-card`、`--shadow-soft`；`.release__meta` flex-wrap（版本胶囊、阶段徽标、日期）；`.release__title` `clamp(1.2rem,2.4vw,1.48rem)`。`.release__changes` 单列列表且行间 `gap:0`；每条统一为 grid：`7.2rem minmax(0,1fr)`，列间距 `1rem`，上下内边距各 `0.62rem`，统一正文行高1.8；相邻条目用 `border-top:1px solid var(--line)` 分隔。`.change-tag` 在桌面撑满固定标签列（`inline-size:100%; box-sizing:border-box`），所有标签同宽且内容居中，正文统一从同一 x 位置开始。**`≤520px` 每条切为 `display:flex; flex-direction:column`、gap `0.32rem`、上下内边距各 `0.58rem`：`.change-tag` 恢复内容宽并独占一行，`margin-top:0`，正文占满卡片可用宽度；分隔线保持一致**。不要改回按标签内容宽度导致正文起始线参差的布局。`.release__changes a` 统一为主题强调色、粗体下划线链接（hover 变 `--accent`），覆盖归档里的 BBiMax / 中国色链接，不能回退为浏览器默认蓝色/紫色。`.release--baseline` 用 `--surface-soft` 降低层级；`.release--current` 只用轻微主题渐变高亮。
- **版本说明 `.version-note`**：细边框、左3px金色强调、浅底；正文两段且仅两段，面向访问者而非维护者：`版本说明`只写当前正式版与“短哈希标识本次发布”；`日志归档`只写本页汇总全部正式版日志、测试版本仅作历史记录。版本号 `code` 不换行。不要在说明框内加入版本递增细则、源码回退值、发布实现、旧占位规则或长解释；这些只留在维护文档与日志中。
- **响应式**：`≤620px` 页脚规则同前；`≤560px` 首屏与 `.summary` 改版、归档 summary 内边距降到1rem、body为.75rem；`≤520px` 时间线紧凑且日志条目改为标签在上、正文在下；`≤400px` 页面内边距、release padding1.1rem、归档内边距等再收紧。

## 6. 状态、数据与发布约定（影响布局/内容）

- 根元素状态：`data-palette=shuangdi|xiafei|lihua`；`data-appearance=system|light|dark`；`data-mode=light|dark`。脚本初始默认 `{palette:'shuangdi', appearance:'system'}`；`localStorage` 键见 4.2。首次访问跟随系统；手动拨动开关后保存显式浅/深。
- 主题变化优先用 View Transitions；菜单开合动画、主题滑块移动、箭头旋转、卡片过渡都受 `prefers-reduced-motion` 降级。不要引入依赖运动才能使用的信息。
- 当前版本为 **`v1.0.9` 正式版**（最近更新 2026-12-31）。版本号格式是 `vMAJOR.MINOR.PATCH` 语义化版本：修复和常规调整递增 PATCH，功能新增递增 MINOR，重大变更递增 MAJOR；**每次更新都递增版本号，不再附加日期码或迭代次数后缀。**页脚和版本概况显示 7 位部署短哈希（`data-commit-hash`、`.site-footer__hash`、`.summary__hash`）：源码静态回退值固定为 `c7888d9`，正式部署与 GitHub Pages 发布时替换为当次提交短哈希，不得手动改回退值或删除节点与样式。
- 全部正式版更新日志已合并到当前正式版的唯一卡片，条目与 `CHANGELOG.md` 当前正式版逐条同序成对、数量由内容决定，不硬编码；「版本归档」仅保留 2 条测试版本，不再新增或恢复独立正式版归档。页脚操作组固定位置不随版本号改变。
- 术语：只写「正式版」，不要写「正式上线版」；版本归档、历史记录、主题配色等名称与第5节现状一致。
- 发布：仓库只保留静态网页及其维护文档，不包含上传/部署脚本或 CI 配置。打包时只包含运行时文件（三 HTML、appearance.css/js、images/），新增文档不进生产包，也不要从站点页面链接到未发布的文档。版本以站点版本历史与 `CHANGELOG.md` 为准；GitHub Releases 与 Git 标签均已停用，不创建、保留或推送 Release 或标签，本地发布包、校验和与发布说明保留在仓库外。

## 7. 变更检查清单

改布局前：

- [ ] 读本文件当前基线与最新 `git log -1`。
- [ ] 先确认用到的 token/类已存在，优先改共享变量或在 `appearance.css` 现有选择器上扩展。
- [ ] 若要改页脚，保持 `.site-footer__info` 左列（四行：ICP、版权、配色来源、友情链接：BBiMax）；首页右列为 `.site-footer__side`（更新信息在上、操作组在下、同宽右对齐），另两页右列直接是操作组；三页共享控件一起改。
- [ ] 若要改主题/外观控件，保持默认跟随系统、可访问性、三页一致、菜单开合/Esc/外部点击/方向键/持久化。

改完后：

- [ ] 1440 / 768 / 390 / 320px（及 320–1440 全宽度回归）：无横向溢出；首屏/卡片/页脚不压字。
- [ ] 页脚：ICP、版权、配色来源、友情链接仍各占一行左对齐；第四行「友情链接：BBiMax」为两个纯文字链接（友链页与 BBiMax 官网）；首页更新信息在主题操作组正上方、与其等宽右对齐且间距协调；窄屏操作组换行后各行仍右对齐；历史/返回按钮紧邻主题下拉。
- [ ] 主题菜单：打开位置正确、选项高亮、字色可读、keyboard可操作；开关浅/深两态滑块、图标正确；默认 system 与持久化未破坏。
- [ ] 暗/浅 × 三主题：文字对比度保持；hover/focus/reduced motion 正常。
- [ ] 结构：`details.test-archive` 仍只有一个且默认折叠，summary无小字，记录数正确。
- [ ] 正式版日志：桌面端所有 `.change-tag` 等宽、所有正文同一左起点且相邻条目有细分隔线；≤520px 标签在上、正文占满可用宽度，无横向溢出。
- [ ] 已同步更新 **LAYOUT.md**（含日期/基线/维护记录）、README（若功能/结构改变）与 CHANGELOG/页面日志（若对外可见）。

## 8. 维护记录

| 日期 | 说明 |
| --- | --- |
| 2026-12-25 | 首次建立本基线：记录三页结构、共享组件、完整响应式规则与页脚主题控件约束；界面基线为 `e865b25`（v1.0.13）。 |
| 2026-12-25 | 将首页更新日期与寄语从 `.notes-card` 右侧移到页脚 `.site-footer__side` 顶部、主题操作组正上方；更新信息收紧并与操作组等宽右对齐，提示卡改整宽单列；同步布局基线。 |
| 2026-12-25 | 进一步收紧页脚更新信息（0.8rem、1.55 行高、小内边距/圆角/横线、右侧列 gap 6.4px），并把首页页脚改为顶部对齐，使左列与上方卡片间距和右列顶部一致；更新实测数值与检查说明。 |
| 2026-12-25 | 在三页左侧页脚信息列末尾追加第四行纯文字「友情链接：BBiMax」入口：「友情链接」链至 links.html，「BBiMax」开新窗链至其官网；共享 `.site-footer__links a` 样式，新增入口后左列约96.7px、与右侧列约99.5px 近乎齐平；同步结构、尺寸与检查说明。 |
| 2026-12-25 | 移除首页底部独立的「友情链接」大卡片（含 `.friend-links` 全部首页内联样式、`≤860` 单列规则与对应 reduced-motion 残留）；保留三页左侧页脚「友情链接：BBiMax」文字入口与独立 `links.html` 友链页，并同步 README/日志。 |
| 2026-12-25 | 将首页资料入口与群组入口合并为同一张 `.card.resource-panel`：上半 `.resource-grid`、下半 `.community-section`，移除独立 `.card.community-card` 与全部旧选择器；用暖色分隔线分区，外卡改为 surface→warm 渐变；更新结构、断点、实测高度与检查说明。 |
| 2026-12-25 | 修复切换梨花白时页脚右侧被撑宽：`.theme-picker__value` 由自然宽度改为固定 `inline-size:3.05em`（略宽于三字配色名），三页三种配色的按钮/操作组/首页右侧列与更新信息宽度在 7 档宽度下完全一致，回归 121 宽度并同步 README/日志。 |
| 2026-12-25 | 移动端样式统一：≤680px 首页域名按钮改 2×2 等宽网格并居中内容，消除 3+1 孤行；≤520px 版本日志标签改为正文上方独立一行、正文全宽；归档内未套主题色的链接统一为主题强调色；回归三页 320–1440 宽度、浅深与三主题。 |
| 2026-12-25 | 统一三页移动端页脚按钮：`.site-footer__link` 内边距三页同为0.25rem（links/changelog由0.22补正，恢复与首页、主题下拉的等高效），`appearance.css` ≤860px统一最小宽度9.82rem并居中内容，使首页、友链页、版本历史页的「开关 / 主题配色 / 版本徽标或返回首页」三个按钮同宽、同高、右对齐并按相同规则换行。 |
| 2026-12-31 | 版本号格式改为 `MAJOR.MINOR.PATCH（YYMMDD.迭代次数）`并填入实际值 `1.0.1（261231.1）`（日期码261231，迭代次数1，每轮更新必须递增）；去 `v` 前缀与短哈希；三页页脚/版本概况/版本规则改用新格式，`.site-footer__link` ≤860px min-width改为10.2rem保持三页按钮一致；全部正式版更新日志合并为当前卡片12项并删除正式版归档，汇总仅剩3条（1正式版+2测试），同步日期2026-12-31和文档。 |
| 2026-12-31 | 新增快速更新机制：版本/日期/日志/文档由仓库外的本地工具一次同步，HTML 与 Markdown 日志同序成对；发布包、校验和与说明改用完整版本标识；合并范围去掉硬编码数量。 |
| 2026-12-31 | 恢复旧版版本展示：版本号改为 vMAJOR.MINOR.PATCH，不再附带日期码或迭代次数；首页/友链页页脚与版本概况恢复 7 位部署短哈希，源码回退 c7888d9，发布时写入当次提交短哈希；三页页脚最小宽度恢复 9.82rem。 |
| 2026-12-31 | 统一正式版更新日志排版：桌面端每条改为 7.2rem 固定标签列与 minmax(0,1fr) 正文列、间距1rem、上下内边距0.62rem，标签等宽居中、正文同一起始线，相邻条目加细分隔线；≤520px 标签在上、正文满宽，保持细分隔线和统一内边距。 |
| 2026-12-31 | 精简版本页底部说明框：只保留当前正式版与短哈希标识本次发布，以及本页汇总全部正式版日志、测试版本仅作历史记录；移除版本递增细则、源码回退值、发布实现等长解释。 |
| 2026-12-31 | 精简友链页布局：已收录站点区标题改为与 FRIEND LINKS 同行，收紧面板内边距、导语、数量胶囊与卡片留白；friend-link 的标记块缩至2.8rem、箭头1.9rem，列表改用 auto-fill minmax(15rem,1fr) 并固定空轨道，1440px三列、768px两列、≤540px单列；单卡约296×94px，面板高约218px。 |
| 2026-12-31 | 移除友链页已收录站点区的英文眉题及多余包裹层：h2「已收录站点」与右侧数量胶囊直接两端对齐，删除 eyebrow 及相关样式；紧凑卡片与多列网格规则保持不变。 |
| 2026-12-31 | 停用 GitHub Releases：快速工具的 ship/publish 只创建或复用 Git 标签，不再调用 Release 创建、更新、上传或核验；online 只核验站点；README、AGENTS 与 LAYOUT 同步为无 Release 流程，Git 标签与本地交付物保留。 |
| 2026-12-31 | 停用 Git 标签：快速工具不再创建或推送标签，预检只核对 main 同步，发布报告标记标签与 Release 均已停用；GitHub 与本地现有标签已删除，README、AGENTS 与 LAYOUT 同步为无标签、无 Release 流程。 |
