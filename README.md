<div align="center">
  <img src="images/favicon-192x192.png" width="112" height="112" alt="萌芽の资料库 · 霜地主题图标">
</div>

<h1 align="center">萌芽の资料库</h1>

<p align="center">专注动画、游戏等内容的转载与分享<br>纯静态 HTML / CSS / JavaScript 站点，无需构建，随主题而变。</p>

<p align="center">
  <a href="https://amemoes.com.cn/">在线访问</a> ·
  <a href="links.html">友情链接</a> ·
  <a href="changelog.html">版本记录</a> ·
  <a href="CHANGELOG.md">更新日志</a>
</p>

<p align="center">
  <a href="https://github.com/AMEMOES/AMEMOES/actions/workflows/pages.yml"><img src="https://github.com/AMEMOES/AMEMOES/actions/workflows/pages.yml/badge.svg?branch=main" alt="Deploy static site to GitHub Pages"></a>
</p>

> **改页面前先读**：[`LAYOUT.md`](LAYOUT.md) 是三个页面的布局与视觉基线。任何布局、间距、字号、断点、页脚或主题控件的改动，都必须在同一提交更新该文档；协作约定见 [`AGENTS.md`](AGENTS.md)。

> 当前版本：**v1.0.13 正式版**（2026-12-24）。当前正式版日志只记录本版更新，v1.0.0–v1.0.12 的过往正式版日志已与测试版本一起合并到「版本归档」中显示；已通过响应式、可访问性与主题一致性检查，可用于生产环境。

## 项目简介

这里是 **萌芽の资料库（AMEMOES）** 的站点源代码。它是一个轻量、纯静态的个人导航页：把站长喜欢的动画、游戏等内容整理成若干张入口卡片，同时展示搬运内容索引、相关站点和群组入口。

整个站点不依赖框架、打包工具、第三方字体或 CDN，克隆后即可直接预览，也可以放进任意静态空间托管。

## 在线访问

- 主域名：[AMEMOES.COM.CN](https://amemoes.com.cn/)
- 其他域名：[AMEMOES.COM](https://amemoes.com/)、[AMEMOES.CN](https://amemoes.cn/)、[AMEMOES.MOE](https://amemoes.moe/)
- GitHub Pages（自动部署）：<https://amemoes.github.io/AMEMOES/>
- 搬运内容索引：[萌芽（AMEMOES）项目总表](https://kdocs.cn/l/cgSZOsLx9Jxd)
- 配套站点：[萌芽（AMEMOES）相关站点](https://kdocs.cn/l/cadl0Uh2cCl1)
- 群组：[QQ群组](https://qm.qq.com/q/ggdiwYFR5u) / [TG公告栏](https://t.me/AME_MOE_MOES)
- 联系邮箱：[amemoes@outlook.com](mailto:amemoes@outlook.com)

## 页面与功能

- **导航首页 `index.html`**：渐变首屏合并欢迎语、站点标题、署名、维护说明与四个域名入口，右侧为角色头像；其下以紧凑卡片依次呈现「搬运内容索引」与「其他功能站点」合并入口、群组入口、站点说明、友情链接与页脚信息。
- **友情链接 `links.html`**：独立友链页，列出已收录站点及其外链、简介与域名，并提供交换友链的邮箱联系方式；首页底部同步展示当前友链与友链页入口。
- **版本历史 `changelog.html`**：版本概况、当前正式版日志、版本归档与版本号说明。版本归档统一收纳过往正式版与测试版本，默认折叠并支持键盘展开。
- **主题与外观**：页脚版权与配色来源说明各占一行、统一左对齐；页脚右侧操作组依次为浅色 / 深色切换开关、主题配色下拉、历史记录入口（版本历史页为返回首页），三者同组靠右、垂直居中，开关与下拉按钮等高，空间不足时自动换行。下拉按钮内有可见的「主题配色：」标签、当前配色名称与箭头，标签与当前值同字号、同字重，文字与箭头垂直居中；菜单纵向列出「霜地 / 霞绯 / 梨花白」，当前项高亮、默认选中霜地，菜单向上展开，选择后收起，并支持方向键、Esc 与点击外部关闭。开关用太阳 / 月亮图标表示当前明暗模式。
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
├── sync-github.cmd         Windows 同步入口（双击即可运行）
├── scripts/
│   ├── sync-to-github.ps1  暂存、提交、变基并推送的同步脚本
│   ├── check-github-privacy.ps1  上传 GitHub 前的隐私与敏感信息检查
│   └── deploy-production.sh 备份四套生产站点并上传当前提交的运行文件
├── .github/workflows/
│   ├── pages.yml           推送到 main 后自动部署 GitHub Pages
│   └── deploy-production.yml  Pages 成功后自动更新 1Panel / OpenResty 生产站点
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

然后打开 <http://localhost:8000/>。直接双击 `index.html` 也可以浏览；使用本地服务器时 `localStorage` 的行为更接近正式部署环境。

如果使用 HTTP 服务器，至少需要能正常返回静态文件的 HTML、CSS、JavaScript、PNG、WebP 和 ICO。

## 部署

这是一个纯静态站点，**没有构建步骤，也没有环境变量或后端服务**。公开部署时只发布运行时文件：`index.html`、`links.html`、`changelog.html`、`appearance.css`、`appearance.js` 与 `images/`，并保持它们在同一级目录。不要把 `.git/`、`.github/`、`scripts/`、`.gitignore`、README、版本底稿或本地同步脚本放进可公开访问的网站根目录。

- 其他平台：Cloudflare Pages、Vercel、Netlify 或自建静态服务器均可；若平台需要指定目录，请仅发布上述运行时文件。
- 站点内路径全部是相对路径；迁移时请保留 `images/` 目录及其中文件名。
- 更新图标后，可调整各页 `<link rel="icon">` 的 `?v=` 参数以刷新浏览器缓存。

### GitHub Pages 自动部署

仓库已配置 [`.github/workflows/pages.yml`](.github/workflows/pages.yml)：每次推送或合并到 `main` 后，GitHub Actions 会自动发布站点；也可以在仓库 Actions 页面手动运行 `workflow_dispatch`。

部署流程仅复制运行站点所需的 `index.html`、`links.html`、`changelog.html`、`appearance.css`、`appearance.js` 与 `images/` 到临时目录 `_site`，再把 Pages artifact 交由官方 `actions/deploy-pages` 发布。准备阶段会把三页中 `data-commit-hash` 的静态回退短哈希替换为当次 `GITHUB_SHA` 的前 7 位，因此部署后的版本徽标对应实际发布提交。构建上传与部署拆分为 `build`、`deploy` 两个作业，产物名称带上 `run_attempt` 并等待索引后再部署，避免刚上传时查询不到产物或重跑时产物重名。工作流使用最小权限（`contents: read`、`pages: write`、`id-token: write`），同一时刻只允许一个 Pages 部署并且不会取消正在进行的发布。

### 独立生产站点自动部署

仓库已配置 [`.github/workflows/deploy-production.yml`](.github/workflows/deploy-production.yml)。当 `Deploy static site to GitHub Pages` 工作流在一次 `main` 推送后成功完成，它会在 Ubuntu runner 上检出**同一个提交**，生成带本次短哈希的运行时文件归档，通过 SSH 更新四套已授权生产站点的根目录；也可以在 Actions 页面手动运行 `workflow_dispatch`。

**生产站点的连接坐标、登录凭据、各站点根目录和备份目录只保存在 GitHub Actions Secrets 与本机私有文件中，不写入仓库、Release 说明、文档或命令输出。** 自动部署使用以下 Secrets（只列名称与用途，不列值）：

| 名称 | 用途 |
| --- | --- |
| `PROD_SSH_HOST` / `PROD_SSH_PORT` / `PROD_SSH_USER` | SSH 连接坐标与登录用户 |
| `PROD_SSH_PRIVATE_KEY` / `PROD_SSH_KNOWN_HOSTS` | 专用 Ed25519 部署私钥与固定 Host Key |
| `PROD_SITE_ROOTS` | 每行一个已授权站点 `index` 根目录 |
| `PROD_DEPLOY_BASE` | 服务器私有 staging 与备份基目录 |

工作流使用专门的 `production` environment 与 `contents: read` 权限，`concurrency: production-sites` 且不取消进行中的部署；SSH 使用 `StrictHostKeyChecking yes`。发布脚本会先检查 git 工作区干净并确认检出的提交一致，再用 `tar`/`ssh`/`scp` 上传归档并校验 SHA-256；服务端先逐站点打包旧目录并验证可读，然后把新文件解到临时目录、确认 14 个文件与短哈希，最后才清空四套站点根目录并替换，最后逐目录 `diff`。发布成功后删除临时目录，失败时保留以排查；常规日志只显示站点序号，不输出服务器路径。

每次发布的旧站备份位于 `PROD_DEPLOY_BASE/backups/<UTC时间>-<GitHub Run ID>/`，包含每站一个 `.tar.gz`、`MANIFEST.sha256` 与 `DEPLOYED.txt`。需要回滚时，把下列占位符替换为 Secrets 中的真实值，然后对对应站点执行：

```bash
backup="$PROD_DEPLOY_BASE/backups/<时间戳>-<Run ID>"
root="<对应站点的 index 根目录>"
find "$root" -mindepth 1 -maxdepth 1 -exec rm -rf -- {} +
tar -xzf "$backup/<站点备份名>.tar.gz" -C "$(dirname "$root")"
```

本机手动部署（Git Bash；工作区已提交，`~/.ssh/config` 的 `amemoes-prod` 可登录）会从仓库外的 `~/.ssh/amemoes-production.env` 读取 `PROD_SITE_ROOTS` 与 `PROD_DEPLOY_BASE`：

```powershell
& 'C:\Program Files\Git\bin\bash.exe' scripts/deploy-production.sh
```

也可以在 Actions 页面或命令行手动触发生产工作流：

```powershell
gh workflow run deploy-production.yml --repo AMEMOES/AMEMOES --ref main
```

生产包只包含与 GitHub Pages 相同的运行时文件；`README.md`、`LAYOUT.md`、`AGENTS.md`、`CHANGELOG.md`、`scripts/` 与 `.github/` 不会上传到可公开访问的站点目录。

## 上传 GitHub 前的隐私检查

公开仓库、Release 说明、Actions 日志、Issue 和 PR 都可能被任何人看到。每次 commit、push 或更新 Release 前先运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\check-github-privacy.ps1
```

该脚本扫描即将提交的文本文件，拦截私钥、常见访问令牌、IPv4 地址、常见服务器绝对路径、本机用户目录和 SSH Host 配置值；还会读取仓库外 `~/.ssh/amemoes-privacy-denylist.txt` 中的私有黑名单（每行一条需要防止外泄的字面值，不要提交这个文件）。`sync-github.cmd` / `scripts/sync-to-github.ps1` 已自动先执行此检查，未通过不会执行 `git add`、`git commit` 或 `git push`。

**禁止上传的内容**：真实服务器地址与端口、登录用户名、站点根目录、服务器私有路径、本机用户名目录、私钥、token、密码以及其他凭据。部署所需的这些值只保存在 GitHub Actions **Secrets**、仓库外的本机私有配置或服务器本身；Secrets 的名称可以出现在文档里，值不可以，日志也不要打印它们。若发现信息已误上传，仅追加删除提交还不够：应同时检查并清除仍可访问的历史、日志、Release 正文/附件，并视情况轮换凭据。

## 后续更新并同步到 GitHub

当前工作目录已关联 `origin = https://github.com/AMEMOES/AMEMOES.git`，本地 `main` 跟踪 `origin/main`，并已通过 GitHub CLI 配置 Git 凭据。修改源码后，在项目根目录运行：

```powershell
.\sync-github.cmd -Message "更新首页文案"
```

也可以直接双击 `sync-github.cmd`，或使用 `-DryRun` 预览：

```powershell
.\sync-github.cmd -DryRun
```

`sync-github.cmd` 会自动选择已安装的 PowerShell（优先 `pwsh`，否则使用 Windows 自带的 `powershell`），并调用 `scripts/sync-to-github.ps1`。如果不想经过批处理入口，也可以直接运行：

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\sync-to-github.ps1 -Message "更新首页文案"
```

脚本流程：

1. 检查当前目录是否为 Git 仓库、当前分支是否为 `main`，并检查 GitHub CLI 登录状态；
2. 执行上传前隐私检查，未通过会立即中止；
3. 若工作区有改动，执行 `git add -A` 与 `git commit -m "<提交说明>"`；
4. 执行 `git pull --rebase --autostash origin main` 合并远端新提交；
5. 执行 `git push -u origin main`，并校验本地 HEAD 与远端 `main` 的提交哈希一致；
6. 推送成功后由 GitHub Actions 自动部署 GitHub Pages，并在成功后自动更新生产站点，可在 [Actions](https://github.com/AMEMOES/AMEMOES/actions) 查看部署进度。

- `-Message` 省略时会生成「更新网站源代码 + 日期时间」的默认提交说明。
- `-DryRun` 仅显示待提交变更和拟用说明，不暂存、不提交、不推送。
- 提交时请让说明保持简短明确，例如 `更新首页文案`、`调整主题配色`、`更新图标`。
- GitHub CLI 登录保存在 Windows 凭据存储中，不写入仓库；`gh auth status` 可确认状态。若登录失效，重新执行 `gh auth login --hostname github.com --git-protocol https --web`，必要时再执行 `gh auth setup-git`。
- 在新电脑上从零开始：先安装 Git for Windows 与 GitHub CLI，`git clone` 后执行一次 `gh auth login --hostname github.com --git-protocol https --web` 与 `gh auth setup-git`，即可使用同一脚本。
- 如果推送或 rebase 因冲突中止，请先按 Git 提示解决冲突并完成提交，再重新运行脚本；脚本不会强制推送或覆盖远端历史。

## 主题与主题变量

- 页面的基础主题变量位于 `index.html` 与 `changelog.html` 的 `<style>` 区块中；三套主题的完整浅深配色与衍生色规则位于 `appearance.css`。
- 主题用 `data-palette="shuangdi | xiafei | lihua"` 区分，外观偏好用 `data-appearance="system | light | dark"` 区分（初始可跟随系统，使用开关后保存明确的 `light` 或 `dark`），实际生效的明暗则由 `data-mode="light | dark"` 标记；`appearance.js` 会在页面渲染前同步状态，避免首屏闪烁。
- 偏好的存储键为 `mengya.theme.palette` 与 `mengya.appearance`。旧版默认主题编号 `mengya` 会自动解析为当前默认主题「霜地」。
- 主题变量同时控制文字、卡片、按钮、边框、阴影、头像光环与首屏渐变；新增主题时建议沿用这一变量结构并检查浅深两套对比度。

## 技术与可访问性

- **技术栈**：语义化 HTML5、原生 CSS（自定义属性、`color-mix()`、多层渐变、`@keyframes`）与原生 JavaScript；无第三方运行时依赖。
- **响应式**：适配从 320px 小屏到 1440px 以上桌面宽度的布局，包含窄屏排版，页脚主题控件在空间不足时自动换行并整体靠右。
- **可访问性**：跳过导航链接、可见键盘焦点、带标签的表单控件、`aria-*` 状态与关系、装饰图形 `aria-hidden`、系统 `prefers-reduced-motion` 与 `forced-colors` 回退。
- **浏览器**：面向支持 CSS 自定义属性、`color-mix()`、`:has()` 的现代浏览器；不支持 View Transitions 时自动降级为普通切换。

## 版本记录

当前版本：**`v1.0.13`**（2026-12-24，正式版）。

- 版本规则：正式版采用 `vMAJOR.MINOR.PATCH` 语义化版本；修复递增 PATCH，向后兼容的新功能递增 MINOR，重大变更递增 MAJOR。
- 日志归档：当前「正式版本」区只显示本版日志；以后发布新正式版时，以前正式版的日志会与测试版本一起并入「版本归档」，不再单列。当前版本历史共 4 条记录。
- 更新日期约定：首页更新寄语统一写为“本页内容于YYYY年M月D日更新”。每当首页主要文本更新时，必须同时把可见日期和 `<time datetime>` 改为更新当天；只改样式、脚本、版本记录或注释时，不改寄语日期。
- 完整记录见 [CHANGELOG.md](CHANGELOG.md) 与可交互版本页 [changelog.html](changelog.html)。

## 版权与致谢

- Copyright © by AMEMOES. All Rights Reserved.
- 主题配色源自 [中国色 · zhongguose.com](https://zhongguose.com/)，感谢其提供的色名与配色来源。
- 角色立绘、站点图标等素材版权归原权利人所有，未经许可请勿另行商用或二次分发。
- 本仓库未声明开源许可证，除 GitHub 平台默认功能外，未经 AMEMOES 许可请勿复制、再分发或用于商业用途。

如需反馈问题或交换链接，欢迎通过上方群组入口或邮箱联系站长。
