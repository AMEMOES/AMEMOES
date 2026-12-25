# 页面修改约定

- 修改 `index.html`、`links.html`、`changelog.html`、`appearance.css` 或 `appearance.js` 前，先读 [LAYOUT.md](LAYOUT.md)，以其中的当前基线与「不要复活」清单为准。
- 任何页面结构、布局、间距、字号、圆角、断点、页脚、主题/外观控件或相关交互状态的改动，都必须在同一提交更新 [LAYOUT.md](LAYOUT.md) 的对应章节、开头基线信息与维护记录。
- 不要用临时补丁样式覆盖共享规则；三页共享的页脚与主题控件要同步修改并一起验收。

## 上传 GitHub 前的隐私检查

- **每次 commit / push / 创建或更新 Release 前**，先运行 `scripts/check-github-privacy.ps1`；通过 `sync-github.cmd` 同步时会自动执行。检查不通过时不得继续上传。
- 公开仓库、Release 说明、Actions 日志、Issue、PR 中都不得出现真实的服务器地址/端口、登录用户名、站点根目录、服务器私有路径、本机用户目录、私钥、Token、密码或其他凭据。
- 需要部署坐标时只存于 GitHub Actions **Secrets**、仓库外本机私有配置与服务器上；Secrets 的名字可以公开，值不可以。脚本和日志不要原样打印机密或服务器路径。
- 若已经误上传，不要只追加删除提交：必须评估并清除仍可访问的历史、日志、Release 说明与附件，必要时轮换凭据；随后重写检查记录。
