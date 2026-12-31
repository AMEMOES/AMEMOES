<div align="center">
  <img src="https://raw.githubusercontent.com/AMEMOES/AMEMOES/main/images/favicon-192x192.png" width="112" height="112" alt="萌芽の资料库 · 霜地主题图标">
</div>

<h1 align="center">萌芽の资料库</h1>

<p align="center">专注动画、游戏等内容的转载与分享<br>纯静态 HTML / CSS / JavaScript 站点，无需构建，随主题而变。</p>

<p align="center">
  <a href="https://amemoes.com.cn/">在线访问</a> ·
  <a href="links.html">友情链接</a> ·
  <a href="changelog.html">版本记录</a> ·
  <a href="CHANGELOG.md">更新日志</a>
</p>

> **改页面前先读**：[`LAYOUT.md`](LAYOUT.md) 是三个页面的布局与视觉基线。任何布局、间距、字号、断点、页脚或主题控件的改动，都必须在同一提交更新该文档；协作约定见 [`AGENTS.md`](AGENTS.md)。

> 当前版本：**1.0.1（261231.1） 正式版**（最近更新 2026-12-31）。全部正式版更新日志已合并到当前版本；「版本归档」仅保留测试版本记录。已通过响应式、可访问性与主题一致性检查，可用于生产环境。

## 项目简介

这里是 **萌芽の资料库（AMEMOES）** 的站点源代码。它是一个轻量、纯静态的个人导航页：把站长喜欢的动画、游戏等内容整理成若干张入口卡片，同时展示搬运内容索引、相关站点和群组入口。

整个站点不依赖框架、打包工具、第三方字体或 CDN，克隆后即可直接预览，也可以放进任意静态空间托管。

## 在线访问

- 主域名：[AMEMOES.COM.CN](https://amemoes.com.cn/)
- 其他域名：[AMEMOES.COM](https://amemoes.com/)、[AMEMOES.CN](https://amemoes.cn/)、[AMEMOES.MOE](https://amemoes.moe/)
- GitHub Pages 页面：<https://amemoes.github.io/AMEMOES/>
- 搬运内容索引：[萌芽（AMEMOES）项目总表](https://kdocs.cn/l/cgSZOsLx9Jxd)
- 配套站点：[萌芽（AMEMOES）相关站点](https://kdocs.cn/l/cadl0Uh2cCl1)
- 群组：[QQ群组](https://qm.qq.com/q/ggdiwYFR5u) / [TG公告栏](https://t.me/AME_MOE_MOES)
- 联系邮箱：[amemoes@outlook.com](mailto:amemoes@outlook.com)

## 页面与功能

- **导航首页 `index.html`**：渐变首屏合并欢迎语、站点标题、署名、维护说明与四个域名入口，右侧为角色头像；手机端四个域名入口固定为 2×2 等宽网格；其下将「搬运内容索引」「其他功能站点」与群组入口合并在同一张卡片中（资料左右两栏在上、群组入口在下，以暖色细线分隔），随后为站点提示；页脚展示更新日期与寄语以及主题外观控件，左侧并附纯文字「友情链接：BBiMax」入口，分别链接友链页和 BBiMax 官网。
- **友情链接 `links.html`**：独立友链页，列出已收录站点及其外链、简介与域名，并提供交换友链的邮箱联系方式；首页不再展示独立友链大卡片，仅通过左侧页脚的「友情链接：BBiMax」文字入口进入本页或访问友链站点。
- **版本历史 `changelog.html`**：版本概况、合并后的全部正式版更新日志、测试版本归档与版本号说明。全部正式版日志只显示在正式版本区的唯一卡片中；版本归档仅保留 2 条测试版本记录，默认折叠并支持键盘展开；手机端日志标签位于正文上方，正文占满卡片宽度，归档链接沿用主题配色。
- **主题与外观**：页脚左侧 ICP、版权、配色来源与友情链接各占一行、统一左对齐；页脚右侧操作组依次为浅色 / 深色切换开关、主题配色下拉、历史记录入口（版本历史页为返回首页），三者同组靠右、垂直居中，开关与下拉按钮等高，空间不足时自动换行。下拉按钮内有可见的「主题配色：」标签、当前配色名称与箭头，标签与当前值同字号、同字重，文字与箭头垂直居中；当前配色名使用固定宽度槽位，切换到三字的「梨花白」时按钮与页脚右侧列不会变宽；窄屏下三页页脚操作组尺寸一致：版本徽标与返回首页入口统一宽度，三个操作按钮视觉等高、右对齐并按相同规则换行；菜单纵向列出「霜地 / 霞绯 / 梨花白」，当前项高亮、默认选中霜地，菜单向上展开，选择后收起，并支持方向键、Esc 与点击外部关闭。开关用太阳 / 月亮图标表示当前明暗模式。
- **持久化与同步**：主题与外观分别写入 `localStorage`，刷新或打开同源的另一页时保持一致，多个标签页之间也会同步更新。
- **细节体验**：跳过导航链接、键盘焦点样式、语义化标题层级、外部链接新窗口打开与 `noopener noreferrer`。

## 主题与外观

三套主题均配有完整的浅色、深色变量，默认主题为「霜地」。

| 主题 | 主题色 | 视觉特征 |
| --- | --- | --- |
| **霜地**（默认） | `#E2F0CB` | 霜白、浅绿与雾松绿；清透、轻盈 |
| **霞绯** | `#FF6B6B` | 绯红、暖杏与莓紫；像晚霞落在暗红上 |
| **梨花白** | `#F8F5F0` | 梨花白、淡紫灰与暖金；柔和、安静 |

首次访问时外观默认跟随系统，手动使用开关后在 **浅色 / 深色** 之间切换并保存明确选择。配色与外观切换时优先通过 `document.startViewTransition()` 做整页柔和交叉淡入淡出；不支持该 API 的浏览器直接切换，功能不受影响。

首屏使用主题变量生成三色渐变，叠加细密的霜点 / 星点纹样、斜向光束与缓慢漂移的半透明柔光。组件、边框、按钮、头像光环、阴影与各种快捷入口都跟当前主题联动；所有相关动效均遵循 `prefers-reduced-motion` 设置。

> **配色来源**：本项目主题配色源自 [中国色](https://zhongguose.com/)（[zhongguose.com](https://zhongguose.com/)）。站点页脚在来源后列出实际采用的三套颜色与色值：霜地 `#E2F0CB`、霞绯 `#FF6B6B`、梨花白 `#F8F5F0`；样式注释中也记录来源。

## 项目结构

```text
.
├── index.html              首页（内联基础样式与主题变量）
├── links.html              友情链接页（与首页共享主题与外观设置）
├── changelog.html          版本历史页（与首页共享主题与外观设置）
├── appearance.css          三套主题配色、渐变、纹样、主题下拉菜单与切换开关样式
├── appearance.js           主题配色与浅深切换状态、持久化、同步与 View Transitions
├── CHANGELOG.md            版本记录维护底稿
├── README.md               本文件
├── LAYOUT.md               页面布局与视觉基线（改布局前先读，改完同步更新）
├── AGENTS.md               页面修改约定（协作与文档同步要求）
├── .gitignore              排除本地备份、编辑器与临时文件
└── images/
    ├── apple-touch-icon.png  180 × 180 Apple Touch 图标（全幅不透明）
    ├── favicon.ico           多尺寸 ICO：16 / 32 / 48 / 64 / 128 / 256px
    ├── favicon-16x16.png     16px PNG 图标
    ├── favicon-32x32.png     32px PNG 图标
    ├── favicon-48x48.png     48px PNG 图标
    ├── favicon-192x192.png   192px PNG 图标
    ├── favicon-512x512.png   512px PNG 图标
    ├── mascot.png            首屏角色立绘（PNG 回退）
    └── mascot.webp           首屏角色立绘（WebP 优先）
```

## 本地预览

无需安装依赖或执行构建。推荐在项目根目录启动任意静态文件服务器：

```bash
git clone https://github.com/AMEMOES/AMEMOES.git
cd AMEMOES
python -m http.server 8000
```

然后打开 <http://localhost:8000/>。直接双击 `index.html` 也可以浏览；使用本地服务器时 `localStorage` 的行为更接近正式访问环境。

如果使用 HTTP 服务器，至少需要能正常返回静态文件的 HTML、CSS、JavaScript、PNG、WebP 和 ICO。

## 主题与主题变量

- 三个页面的基础主题变量分别位于 `index.html`、`links.html` 与 `changelog.html` 的 `<style>` 区块中；三套主题的完整浅深配色与衍生色规则位于 `appearance.css`。
- 主题用 `data-palette="shuangdi | xiafei | lihua"` 区分，外观偏好用 `data-appearance="system | light | dark"` 区分（初始可跟随系统，使用开关后保存明确的 `light` 或 `dark`），实际生效的明暗则由 `data-mode="light | dark"` 标记；`appearance.js` 会在页面渲染前同步状态，避免首屏闪烁。
- 偏好的存储键为 `mengya.theme.palette` 与 `mengya.appearance`。旧版默认主题编号 `mengya` 会自动解析为当前默认主题「霜地」。
- 主题变量同时控制文字、卡片、按钮、边框、阴影、头像光环与首屏渐变；新增主题时建议沿用这一变量结构并检查浅深两套对比度。

## 技术与可访问性

- **技术栈**：语义化 HTML5、原生 CSS（自定义属性、`color-mix()`、多层渐变、`@keyframes`）与原生 JavaScript；无第三方运行时依赖。
- **响应式**：适配从 320px 小屏到 1440px 以上桌面宽度的布局，包含窄屏排版，页脚主题控件在空间不足时自动换行并整体靠右。
- **可访问性**：跳过导航链接、可见键盘焦点、带标签的表单控件、`aria-*` 状态与关系、装饰图形 `aria-hidden`、系统 `prefers-reduced-motion` 与 `forced-colors` 回退。
- **浏览器**：面向支持 CSS 自定义属性、`color-mix()`、`:has()` 的现代浏览器；不支持 View Transitions 时自动降级为普通切换。

## 版本记录

当前版本：**`1.0.1（261231.1）`**（正式版，最近更新 2026-12-31）。

- 版本规则：正式版采用 `MAJOR.MINOR.PATCH（YYMMDD.迭代次数）` 格式：括号前按主版本号.次版本号.修订号递增；括号内 `YYMMDD` 为两位年、两位月、两位日，点号后为迭代次数；**每次更新都要填入实际日期码并递增迭代次数，不得保留占位或沿用旧值**。当前值为 `1.0.1（261231.1）`。正式版不再使用 `v` 前缀，也不再把部署短哈希显示为版本号。
- 日志归档：全部正式版更新日志已合并到当前「正式版本」区，不再单设正式版归档；「版本归档」仅保留测试版本。当前版本历史共 3 条记录：1 条合并后的正式版日志与 2 条测试版本归档。
- 更新日期约定：首页更新寄语统一写为“本页内容于YYYY年M月D日更新”。每当首页主要文本更新时，必须同时把可见日期和 `<time datetime>` 改为更新当天；只改样式、脚本、版本记录或注释时，不改寄语日期。
- 完整记录见 [CHANGELOG.md](CHANGELOG.md) 与可交互版本页 [changelog.html](changelog.html)。

## 版权与致谢

- Copyright © by AMEMOES. All Rights Reserved.
- 主题配色源自 [中国色 · zhongguose.com](https://zhongguose.com/)，感谢其提供的色名与配色来源。
- 角色立绘、站点图标等素材版权归原权利人所有，未经许可请勿另行商用或二次分发。
- 本仓库未声明开源许可证，除 GitHub 平台默认功能外，未经 AMEMOES 许可请勿复制、再分发或用于商业用途。

如需反馈问题或交换链接，欢迎通过上方群组入口或邮箱联系站长。
