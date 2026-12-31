# 萌芽の资料库 · 页面布局与视觉基线

> **基准确认日期**：2026-12-31

> **站点版本**：v1.0.15正式版（最近更新 2026-12-31）

> **当前界面基线**：v1.0.15 · 2026-12-31（站点仅保留单一首页；版本历史页与友链页均已取消，页脚仅保留不可点击版本标签）

本文件是站点唯一运行时页面 `index.html` 的**布局与视觉基线**。上下文压缩、换人维护或隔一段时间再改时，先读本文件，再对照 `README.md` 的功能与主题说明；不要凭记忆重写样式。

## 0. 维护约定（必须遵守）

1. **先读后改**：改页面结构、CSS、间距、字号、圆角、断点、页脚、主题/外观控件或其交互状态前，先读本文件相关章节。
2. **何处改**：基础变量在页面内联 `<style>`；两套主题的完整变量、共享装饰与页脚主题控件在 `appearance.css`；状态与交互在 `appearance.js`。不要用重复的内联样式压过共享样式。
3. **同提交更新**：每次可见的布局、样式或相关交互变化，都在同一提交修正本文件对应章节、开头基准确认日期/提交及最后的维护记录。只改文案而影响尺寸、换行或计数时，也要核对本文件所列内容基线。
4. **复用已有体系**：优先使用下面的 `--shell`、`--gap`、`--radius-*`、`--ink*`、`--surface*`、`--accent*`、`--gold*`、`--warm*`、`--hero-*` 变量和现有组件类；不要引入孤立色值、别的字体、别的圆角体系或第三方 UI 库。
5. **单页维护**：站点只保留首页 `index.html`；友链页与版本历史页均已取消，页脚版本标签不可点击。
6. **验收**：至少回归 1440、768、390、320px；确认无横向溢出、页脚无重叠、主题菜单可点击/键盘操作、深浅开关状态正确、默认仍跟随系统。改完执行 `git diff --check`。

已明确移除、**不要复活**的设计：首页底部独立「友情链接」大卡片及其首页入口、独立友链页 links.html、独立版本历史页 changelog.html、日期码/迭代次数版本后缀、旧版占位版本号、已移除的「霞绯」「梨花白」主题及旧主题标识；资料入口与群组入口保持合并卡，主题配色下拉保持霜地 / 灼华两项且不展示颜色代码或默认文字。

---

## 1. 文件与样式层

| 文件 | 负责内容 |
| --- | --- |
| `index.html` | 首页主体结构 + 首页内联基础变量/样式 |
| `appearance.css` | 两套主题完整变量、渐变与首屏纹样、动效、共享好友链接卡片、首页合并卡的上下暖色渐变、页脚主题控件 |
| `appearance.js` | 主题/外观状态读写、首屏前应用、主题下拉与深浅开关交互、同步、View Transitions |
| `README.md` | 功能、主题与本地预览说明 |
| `CHANGELOG.md` | 仓库内部版本维护底稿，不对应站点页面 |
| `LAYOUT.md` | 本文件，布局与视觉基线 |

加载顺序：每页内联 `<style>` → `appearance.css` → 页首脚本 `appearance.js`。脚本会给 `<html>` 写 `data-palette`、`data-appearance`、`data-mode`。无脚本时，控件带 `hidden` 不显示，页面仍使用内联基础主题和系统深色变量。

## 2. 全局基础

### 2.1 尺寸与字体

| Token | 首页 |
| --- | --- | --- |
| `--shell` | `62rem`（约 992px） | `60rem`（960px） |
| `--gap` | `clamp(0.7rem, 1.6vw, 0.9rem)` | `clamp(0.85rem, 2vw, 1.15rem)` |
| `--radius-page` | `clamp(1.6rem, 4vw, 2.5rem)` | 同左 |
| `--radius-card` | `clamp(1.2rem, 2.6vw, 1.65rem)` | 同左 |

- 基础字号 16px，正文行高 1.75；`--font-sans` 使用平台中文界面字体栈，`--font-mono` 只用于域名、版本号（如 `v1.0.15`）、色值等短文本。
- `.page-shell`：`display:flex; flex-direction:column; gap:var(--gap)`，宽度 `min(calc(100% - 2rem), var(--shell))` 并水平居中；上下内边距分别为 `clamp(1rem,3vw,2rem)`、`clamp(1.5rem,3vw,2.25rem)`。`≤400px` 时宽度改为 `calc(100% - 1.25rem)`。
- 没有任何 `position:fixed` 的常驻外观控件，页脚控件在正常文档流中；不要为它们额外加底部占位。

### 2.2 色彩与表面

- 主题：**霜地 `#E2F0CB`（默认）**、**灼华 `#FF5C7F`**；每套均有浅色、深色变量。实际主题由 `data-palette` 决定。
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

- `.card`：细边框 `--line`、`--surface` 背景、`--radius-card`、`--shadow-soft`；首页内边距 `clamp(1rem,2.2vw,1.55rem)`。好友页及其专用卡片样式已移除。
- 首页 `.resource-link`、`.channel` 为整块可点击入口：图标块在左、标题/说明居中偏左、箭头置右（`margin-left:auto`）。图标块约 `2.4–2.45rem`，圆角 `0.72rem`。
- 三段式深色 `.hero`：首页为「文字 + 头像」上排、域名行跨满第二排。

### 3.2 页脚

**DOM 顺序（首页页脚右侧为更新信息与主题操作组）：**

```text
footer.site-footer
├─ div.site-footer__info               左列：版权信息，统一左对齐
│  ├─ p.site-footer__icp                ICP备案号（加粗、链接）
│  ├─ p.site-footer__copy               Copyright © by AMEMOES. All Rights Reserved.
│  ├─ p.site-footer__credit            主题配色来源 + 两套颜色/色值
│  └─ p.site-footer__links             「友情链接：BBiMax」纯文字入口（第四行）
└─ div.site-footer__side             右列：更新信息 + 外观操作组，整体靠右
   ├─ div.update-note                   更新日期与寄语；在操作组正上方，与操作组等宽
   └─ div.site-footer__actions          操作组：开关、主题配色下拉、版本标签
      ├─ div.appearance-dock[hidden]    仅包住开关；脚本就绪后显示
      │  └─ button.appearance-mode-switch[data-appearance-toggle]
      ├─ div.theme-picker[hidden]        主题配色下拉；脚本就绪后显示
      └─ span.site-footer__version       版本标签：当前版本 + 提交短哈希（不可点击）
```

**排版规则**

- `.site-footer`：flex，允许换行，`justify-content:space-between`，行/列 gap 约 `0.5–0.65rem / 1.5rem`；左右少量内边距。**首页用 `align-items:flex-start`，让左侧版权列与右侧更新信息顶端对齐；首页保持顶部对齐。
- `.site-footer__info`：grid 单列、`justify-items:start`、gap `0.12rem`、`text-align:left`。**ICP、版权、配色来源、友情链接各占一行并左对齐**，不要合并到一行或居中。前三项是独立 `<p>`；第四行是 `.site-footer__links`，内容为「友情链接：<a href="https://www.bbimax.com/" target="_blank" rel="noopener noreferrer">BBiMax</a>」，其中「友情链接」为纯文字，只有 BBiMax 是外链。页面只有首页，不再链接到已删除的友链页。
- `.site-footer__links a` 的共享样式在 `appearance.css`：`--accent-strong` 粗体文字、`accent-line` 下划线、下划线偏移0.22em，hover 变 `--accent`；字号继承页脚 `0.83rem`。它是文字链接，不加卡片边框、底色、箭头或按钮内边距。当前仅保留 BBiMax 外链。
- `.site-footer__credit`：`0.78rem`、行高 1.7；两个 `<span class="site-footer__theme-color">` 内为「色名 + <code>#HEX</code>」，各自 `white-space:nowrap`（色名与色值不可拆行），容器 `text-wrap:pretty`。当前文案：
  `主题配色源自 中国色：霜地 #E2F0CB、灼华 #FF5C7F。`
  `中国色` 链接仍开新窗并带 `noopener noreferrer`。
- `.site-footer__actions`：flex，**允许换行**（`flex-wrap:wrap`）、`align-items:center`、`justify-content:flex-end`、gap `0.45rem 0.75rem`、`margin-left:auto`。顺序固定为**浅深开关 → 主题配色下拉 → 版本标签**；三者同组右对齐、垂直居中。
- **首页右侧列 `.site-footer__side`**：`display:flex; flex-direction:column; align-items:stretch; gap:0.4rem; max-width:100%; margin-left:auto`。上方是 `.update-note`、下方是 `.site-footer__actions`；两者同宽、右边缘对齐，**更新信息必须在主题控件正上方**。`index.html` 用 `.site-footer__side > .site-footer__actions { margin-left:0; }` 抵消共享样式里用于另两页的 `margin-left:auto`。
- **更新信息 `.update-note`**：原在 `.notes-card` 右侧，现为首页页脚右侧列顶部。为适配页脚收紧为 `font-size:0.8rem`、行高1.55、padding `0.5rem 0.72rem 0.52rem`、圆角0.78rem；保留 1.2rem × 2px 金色小横线、暖底、粗体日期与寄语。日期和寄语各占一行；宽度跟随右侧列（1440px 实测与操作组同为 372.7px，间距6.4px，信息块高约63.5px、右侧列高约99.5px、页脚高约109.1px），不要再放大回原来的宽高二栏提示卡。
- 1440px：左侧信息列与右侧更新信息列同一行并**顶部对齐**（实测同为 footer 顶 +8.8px）；右侧列内部自上而下为更新信息、外观操作组（三个控件同行）。新增友情链接后左列高约96.7px，右列约99.5px，底部仅差约2.8px，视觉近乎齐平；不要再用底部对齐把左列压下去。
- 768px：右侧整列换到左列信息下方并保持靠右；列内仍是更新信息在上、三个控件在下（同行），更新信息宽度与操作组一致。
- `≤620px`：`.site-footer` 改纵向单列、左对齐、左右内边距归零；`.site-footer > .site-footer__side` `align-self:flex-end`。首页更新信息仍位于操作组上方、占满右侧列宽；空间不足时操作组内部再 `flex-wrap`：当前在 390px 与 320px 下，开关 + 主题配色下拉在第一行，版本标签换到下一行，**各行仍右对齐**。这是预期行为。
- 旧版悬浮定位、页面底部占位均已移除；不要再恢复。

**页脚版本标签样式**

- `.site-footer__version`：首页不可点击的版本胶囊标签，inline-flex，gap 约 `0.35rem`，padding `0.25rem 0.72rem`，小胶囊（`border-radius:999px`），`--surface` 背景，等宽字体 `0.76rem`。当前显示版本 `v1.0.15` 与小号页脚短哈希 `.site-footer__hash`（`data-commit-hash`、`aria-hidden="true"`、title，本地回退值 `c7888d9`，正式部署时替换为当次提交前 7 位）。不要再加 `href`、点击语义或 hover 效果，不要改回链接或恢复版本历史页。**`≤860px` 由 `appearance.css` 统一设 `min-inline-size:9.82rem; justify-content:center`**，保持操作组与更新信息同宽右对齐。实测1440px：标签137.6×29.4px、操作组366.9×29.6px；768px：标签157.1×29.4px、操作组386.4×29.6px单行；390 / 320px：操作组宽370 / 300px、高66.2px，标签换到下一行且右对齐。

## 4. 主题与外观控件（页脚，共享 CSS/JS）

### 4.1 浅色 / 深色切换开关

- 位置：页脚 `.site-footer__actions` 内、**主题配色下拉的左侧**；外包 `.appearance-dock[data-appearance-dock]`（内联静态 `hidden`，脚本就绪才显示）。`.appearance-dock` 不再是 fixed：只是 inline flex 容器。
- `.appearance-mode-switch`：`3.45rem × 1.85rem`，padding `0.15rem`，1px `--line` 边框，999px 圆角；与主题下拉按钮**等高**（约 29.5px）并垂直居中。背景是 `--surface → --warm` 渐变叠少量 `--gold-soft` 高光，阴影轻量（`0 3px 10px var(--line)`）。
- 滑块 `.appearance-mode-switch__thumb`：`1.4rem` 圆，渐变 `--accent → --accent-strong`；太阳/月亮图标各 `.9rem`，同时存在，按 `:root[data-mode="dark"]` 交叉淡入旋转。深色时滑块平移 `calc(3.45rem - 0.3rem - 1.4rem - 2px)`（约 26px）至右侧；浅色在左。图标颜色浅色模式为 `--hero-ink`，深色模式为 `--accent-soft`。
- 无障碍：原生 `button`，`role="switch"`，`aria-label="深色模式"`；JS 写 `aria-checked`（实际是否深色）和 `title`（当前模式/点击后模式）。键盘 Tab/Enter/Space 可用，焦点轮廓 `3px var(--focus-ring)`、偏移 3px。
- 逻辑：**默认 `appearance=system`，未手动选择时始终跟随系统并监听变化**；只有用户点击后才在 `light` / `dark` 间切换并保存明确值。按钮视觉只显示当前生效的太阳或月亮，不增加「跟随系统」选项。不要改成默认固定浅色。

### 4.2 主题配色下拉

- `.theme-picker` 在 `.site-footer__actions` 中，位于开关右侧、版本标签左侧；`position:relative`、`z-index:20`。`.theme-picker[hidden]` 必须在脚本就绪前隐藏。
- 触发按钮 `.theme-picker__trigger`：inline-flex，居中排列，gap `0.3rem`，padding `0.36rem 0.55rem 0.36rem 0.72rem`，1px `--line` 边框、`0.72rem` 圆角、`--surface` 背景、轻阴影 `0 3px 10px var(--line)`，字号 `0.8rem`、字重 700、行高 1.25；高度由内容决定约 29.5px，与深浅开关匹配。
- **按钮内必须显示可见文本说明**：`<span class="theme-picker__label">主题配色：</span>` + `<span data-theme-picker-value>霜地</span>` + 向下箭头 SVG。标签与当前值**同为 `0.8rem`、700、继承行高**（不要一小一大、不同字重）；标签颜色 `--ink-soft`、当前值 `--ink`。`align-items:center`，标签/当前值/箭头中心线一致。箭头 `.95rem`、`--ink-faint`，展开时旋转 180°。**`.theme-picker__value` 必须固定占 `inline-size:3.05em`**：当前两套配色名均为 2 字（霜地 / 灼华），仍统一保留同一固定槽位，切换时按钮、操作组、首页右侧列与更新信息宽度必须完全一致，不要改成自然宽度撑开。
- 触发按钮 `aria-expanded="false"`、`aria-controls="theme-picker-menu"`、`aria-label="主题配色：当前名"`；`aria-label` 和值文本由 JS 随状态同步。按钮文本必须随当前配色变为 霜地 / 灼华。
- 菜单 `.theme-picker__menu#theme-picker-menu`：绝对定位，`right:0; bottom:calc(100% + 0.45rem)`，**向上展开**；白色表面 `--surface`，宽 `7.2rem`，内边距 `0.35rem`，gap `0.12rem`，圆角 `0.95rem`，边框 `--line`，主题阴影；`z-index:1`（相对 `.theme-picker`），从右下角出现的 0.16s 细微进入动画。
- 菜单固定两项、纵向排列，纯文字：霜地 / 灼华。每项 `label.theme-option` 内嵌原生 `input[type=radio][name="theme-palette"]`，可见文字为名称；当前项 `:has(input:checked)` 以 `--accent-soft` 背景 + `--accent-strong` 文字加粗表示。**不要把当前项的「默认」、色值或色球放回下拉内**；颜色解释统一由页脚来源行承担。
- 交互（`appearance.js`）：点击触发器开/关；打开后焦点落到当前选项；点选项立即应用主题、收起菜单并把焦点还给触发器；点击已选同一项也收起；`Escape` 收起并还焦；点击外部或焦点移出收起；触发器上 `ArrowDown/ArrowUp` 打开并聚焦当前项；原生 radio 的上下方向键切换并触发全局 `change`；Tab 离开菜单时收起。页面使用 `localStorage`：`mengya.theme.palette`、`mengya.appearance`。
- 切换优先 `document.startViewTransition()` 做全页柔和交叉淡入；`prefers-reduced-motion` 或旧浏览器直接切。切主题/深浅后悬停/焦点/菜单状态不得丢。
- 默认选中 **霜地**；选择灼华后，触发器显示值、`aria-label`、`data-palette`、radio checked、主题变量一起更新。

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
- **友情链接**：独立友链页 `links.html` 已取消，`.friends-list`、`.friends-panel`、`.friend-link` 等页面内容不再存在；首页页脚只保留「友情链接：BBiMax」纯文字行，其中 BBiMax 为外链。
- **首页专属断点**：`≤860` 群组区单列并把域名列表靠左；`≤760` 资料两栏单列；`≤680` 首屏改四行（见下）且域名列表固定 2×2 等宽网格；`≤520` 频道单列、resource-link与提示略缩；`≤400` page-shell/卡片内边距/h2/domain字号收紧；`≤360` hero说明0.92rem；`≤350` hero padding-inline1.1rem、说明0.85rem、域名按钮更紧。
- **首页首屏≤680px顺序**：`.hero__content{display:contents}` 后成为四行：①问候语+右侧小头像（5.2rem），②主标题跨满，③说明，④域名导航（`flex-direction:column`，域名列表固定 2×2 等宽网格，`.domain` 内容居中）。不要恢复为左右双栏或按内容宽度自然换行。
- **固定文案/数据**：顶部 `欢迎访问`；H1 `萌芽の资料库` + `by AMEMOES`；维护说明以「本站专注动画、游戏等内容的转载和分享，由管理员 AMEMOES 维护并更新。」为准；更新寄语日期与正文按 `README.md` 的日期约定同步（本轮版本更新基线为 2026-12-31，纯样式改动不改日期）。

## 6. 状态、数据与发布约定（影响布局/内容）

- 根元素状态：`data-palette=shuangdi|zhuohua`；`data-appearance=system|light|dark`；`data-mode=light|dark`。脚本初始默认 `{palette:'shuangdi', appearance:'system'}`；`localStorage` 键见 4.2。首次访问跟随系统；手动拨动开关后保存显式浅/深。
- 主题变化优先用 View Transitions；菜单开合动画、主题滑块移动、箭头旋转、卡片过渡都受 `prefers-reduced-motion` 降级。不要引入依赖运动才能使用的信息。
- 当前版本为 **`v1.0.15` 正式版**（最近更新 2026-12-31）。版本号格式是 `vMAJOR.MINOR.PATCH` 语义化版本：修复和常规调整递增 PATCH，功能新增递增 MINOR，重大变更递增 MAJOR；**每次更新都递增版本号，不再附加日期码或迭代次数后缀。**首页页脚的版本标签显示 7 位部署短哈希（`data-commit-hash`、`.site-footer__hash`）：源码静态回退值固定为 `c7888d9`，正式部署与 GitHub Pages 发布时替换为当次提交短哈希，不得手动改回退值或删除节点与样式。
- 版本历史网页与友链页均已取消，首页页脚只保留不可点击的版本标签，位置不随版本号改变；`CHANGELOG.md` 仅作为仓库内部底稿。
- 术语：只写「正式版」，不要写「正式上线版」；版本归档、历史记录、主题配色等名称与第5节现状一致。
- 发布：仓库只保留静态网页及其维护文档，不包含上传/部署脚本或 CI 配置。打包时只包含运行时文件（仅 index.html、appearance.css/js、images/，共12个运行时文件），新增文档不进生产包，也不要从站点页面链接到未发布的文档。版本以 `CHANGELOG.md` 维护底稿为准；GitHub Releases 与 Git 标签均已停用，不创建、保留或推送 Release 或标签，本地发布包、校验和与发布说明保留在仓库外。

## 7. 变更检查清单

改布局前：

- [ ] 读本文件当前基线与最新 `git log -1`。
- [ ] 先确认用到的 token/类已存在，优先改共享变量或在 `appearance.css` 现有选择器上扩展。
- [ ] 若要改页脚，保持 `.site-footer__info` 左列（四行：ICP、版权、配色来源、友情链接：BBiMax）；首页右列为 `.site-footer__side`（更新信息在上、操作组在下、同宽右对齐），页面只保留首页一套控件。
- [ ] 若要改主题/外观控件，保持默认跟随系统、可访问性、单页一致、菜单开合/Esc/外部点击/方向键/持久化。

改完后：

- [ ] 1440 / 768 / 390 / 320px（及 320–1440 全宽度回归）：无横向溢出；首屏/卡片/页脚不压字。
- [ ] 页脚：ICP、版权、配色来源、友情链接仍各占一行左对齐；第四行「友情链接：BBiMax」中「友情链接」为纯文字，仅 BBiMax 为外链；首页更新信息在主题操作组正上方、与其等宽右对齐且间距协调；窄屏操作组换行后各行仍右对齐；不可点击的版本标签紧邻主题下拉，不得恢复为链接或历史页。
- [ ] 主题菜单：打开位置正确、选项高亮、字色可读、keyboard可操作；开关浅/深两态滑块、图标正确；默认 system 与持久化未破坏。
- [ ] 暗/浅 × 三主题：文字对比度保持；hover/focus/reduced motion 正常。
- [ ] 已同步更新 **LAYOUT.md**（含日期/基线/维护记录）、README（若功能/结构改变）与 CHANGELOG（内部底稿）。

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
| 2026-12-31 | 取消版本更新历史网页：删除 changelog.html 及 LAYOUT 中的整节说明；页脚由 a.site-footer__link 改为不可点击的 span.site-footer__version，移除历史图标、跳转语义与 hover，仅保留版本号与短哈希。运行时由三页14个文件精简为两页13个文件，日志只维护在 CHANGELOG.md，部署与线上核验改为两页。 |
| 2026-12-31 | 内部更新记录改为更新时间统计：CHANGELOG.md 从版本章节改为「更新时间记录」，仅追加时间条目；原详细内容与早期测试记录迁入历史归档。快速工具改为顶部插入时间条目，页面与版本标签机制不变。 |
| 2026-12-31 | 删除友链页 links.html 与相关当前页面说明；首页页脚「友情链接」改纯文字、仅保留 BBiMax 外链。运行时由两页13文件精简为单页12文件，工具校验/部署/线上核验与 README、AGENTS、LAYOUT 同步为单一首页。 |
| 2026-12-31 | 新增灼华主题 #FF5C7F，替换原梨花白配色：新增浅色与深色两套完整变量及渐变/控件派生色，移除梨花白选择器、色值与主题选项；data-palette 由 shuangdi／xiafei／lihua 改为 shuangdi／xiafei／zhuohua，旧 lihua 偏好自动回退默认霜地。 |
| 2026-12-31 | 移除霞绯主题：删除 xiafei 的光环、浅色与深色变量块、菜单选项和脚本常量，页脚配色来源只列霜地 #E2F0CB 与灼华 #FF5C7F；data-palette 仅允许 shuangdi／zhuohua，旧 xiafei/lihua 偏好自动回退默认霜地。README 主题表移除失真的视觉特征列，只保留主题名和主题色。 |
| 2026-12-31 | 全量巡检与清理：删除 appearance.css 中未使用的 friend-link 系列规则及旧页面注释，更新 AGENTS/LAYOUT 中残留的旧主题与旧页面表述；图标缓存参数由固定旧值改为随站点版本同步，工具 check 强制校验该参数。 |
