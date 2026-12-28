# XXMT2 发布配置

工作流与 XXMT1 一样分为三个单平台入口和一个全平台入口。推送代码到默认分支后，可先在 [Actions](https://github.com/JasonLeon01/XXMT2/actions) 手动运行。所有入口均沿用 `--dev` 打包参数，项目版本后会附加构建时间。只有推送 `v*` 标签才部署和创建 Release。

## 1. 仓库 Secrets

在 [XXMT2 → Settings → Secrets and variables → Actions](https://github.com/JasonLeon01/XXMT2/settings/secrets/actions) 添加下列六项。可以使用与 XXMT1 相同的 Apple 签名身份和公证密钥，从原始文件或凭据管理器填写。

| 名称 | 内容 |
| --- | --- |
| `APPLE_TEAM_ID` | 10 位 Apple Developer 团队 ID |
| `MACOS_SIGNING_CERTIFICATE` | 一个 Developer ID Application 证书及私钥导出的 `.p12` 文件，单行 Base64 |
| `MACOS_SIGNING_CERTIFICATE_PASSWORD` | 导出 `.p12` 时设置的密码，原文 |
| `APP_STORE_CONNECT_PRIVATE_KEY` | App Store Connect 团队 API 私钥 `AuthKey_….p8`，单行 Base64 |
| `APP_STORE_CONNECT_KEY_ID` | 该 API 密钥的 Key ID |
| `APP_STORE_CONNECT_ISSUER_ID` | 同一团队的 Issuer ID |

在 Mac 上执行 `base64 -i 文件路径 | pbcopy` 可以复制证书或公证密钥的编码结果。Windows 与 WebGL 单独打包不需要 Apple 凭据。仅在读取 `JasonLeon01/Ludork` 的 Actions 构件返回权限错误时，再添加 `LUDORK_ACTIONS_TOKEN`，使用仅对该仓库有 [Actions 读取权限](https://docs.github.com/en/rest/actions/artifacts#download-an-artifact)的细粒度 PAT。若没有未过期且构建成功的工具，请在 Ludork 的 `main` 上运行 [Export BuildTools](https://github.com/JasonLeon01/Ludork/actions/workflows/export-buildtools.yml)。

## 2. 首次配置 lcloud

为 `xxmt2.ludork.com` 添加指向 `lcloud` 公网 IPv4 的 A 记录。下列配置使用同一域名连接 SSH，DNS 应直接解析到该主机。确认端口 80 和 443 可供外部访问。内部端口 7790 只监听本机。

在 Mac 的 XXMT2 仓库根目录执行。已有二代专用密钥时跳过生成步骤，保留原文件。只上传公钥和[安装脚本](setup-lcloud.sh)。

```bash
ssh-keygen -t ed25519 -N '' -C xxmt2-webgl -f ~/.ssh/xxmt2-webgl
ssh lcloud 'mkdir -p ~/xxmt2-deploy'
scp Tools/Deploy/setup-lcloud.sh ~/.ssh/xxmt2-webgl.pub lcloud:xxmt2-deploy/
ssh lcloud
```

进入服务器后，以 `ludork` 账户执行。脚本只在配置 Nginx 时调用 sudo。

```bash
cd ~/xxmt2-deploy
bash setup-lcloud.sh --check
bash setup-lcloud.sh xxmt2-webgl.pub
```

脚本复用一代安装的 Node 可执行文件和静态站点模板，创建二代独立的 `~/.local/bin/xxmt2-serve.mjs`、用户服务 `xxmt2.service`、`~/xxmt2` 发布目录及 Nginx 站点。公钥通过 [rrsync](https://download.samba.org/pub/rsync/rrsync.1) 限制在二代目录内，仅用于上传，禁止远端删除。首次发布前首页返回 404 属于正常情况。再次运行时脚本保留已有证书配置和游戏文件。

等域名解析生效后，在服务器用 [Certbot 的 Nginx 插件](https://eff-certbot.readthedocs.io/en/stable/using.html#nginx) 申请证书。

```bash
sudo certbot --nginx --redirect -d xxmt2.ludork.com
```

## 3. WebGL 部署凭据

在 [XXMT2 → Settings → Environments](https://github.com/JasonLeon01/XXMT2/settings/environments) 新建 `webgl`。若设置 Deployment branches and tags，请允许标签 `v*`。私有仓库需要支持环境的 [GitHub 方案](https://docs.github.com/en/actions/how-tos/deploy/configure-and-manage-deployments/manage-environments)。

| 环境 Secret | 内容 |
| --- | --- |
| `WEBGL_SSH_TARGET` | `ludork@xxmt2.ludork.com:./`。专用密钥已将 `./` 限制为 `/home/ludork/xxmt2` |
| `WEBGL_SSH_KEY` | Mac 上 `~/.ssh/xxmt2-webgl` 的多行私钥原文，保留首尾行。可执行 `pbcopy < ~/.ssh/xxmt2-webgl` |
| `WEBGL_KNOWN_HOSTS` | 脚本在服务器打印的 `WEBGL_KNOWN_HOSTS=` 后面的完整一行，含域名、算法和主机公钥 |

务必配套使用二代专用密钥和 `./`。手动配置普通 SSH 时应将目标目录改为 `xxmt2/`，不要使用一代受限密钥。私钥不要放入仓库或服务器的站点目录。

也可在 Mac 的 XXMT2 仓库中用 [GitHub CLI](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-secrets#creating-secrets-for-an-environment) 写入私钥，不经过剪贴板。

```bash
gh secret set WEBGL_SSH_KEY --env webgl < ~/.ssh/xxmt2-webgl
```

## 4. 发布与检查

推送选定提交的版本标签，例如 `git push origin v1.0.0`。发布成功后，检查 [Release](https://github.com/JasonLeon01/XXMT2/releases) 与 [网页](https://xxmt2.ludork.com/)。在服务器执行以下命令可分别检查用户服务、本地站点和 HTTPS 入口。

```bash
systemctl --user status xxmt2.service
curl -fsSI http://127.0.0.1:7790/index.html
curl -fsSI https://xxmt2.ludork.com/
```

如需排查，查看 `journalctl --user -u xxmt2.service -n 50`。修正配置后，在 7 天内可从原 workflow run 选择 **Re-run failed jobs**。多个发布会按 GitHub 的 [`queue: max` 并发规则](https://docs.github.com/en/actions/how-tos/write-workflows/choose-when-workflows-run/control-workflow-concurrency)排队，避免同时替换首页。
