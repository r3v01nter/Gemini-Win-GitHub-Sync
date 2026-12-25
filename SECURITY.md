# 安全政策 / Security Policy

本仓库仅包含文档、PowerShell 本地同步脚本、示例桥接脚本与 GitHub Actions 模板，**不包含任何后台服务、账号代管或内置凭据**。

## 1. 报告安全问题 / Reporting a Vulnerability

- 若你在本仓库脚本、Workflow 模板或文档中发现安全漏洞、误放行绕过或文档误导，请通过 GitHub **Security Advisories** 私下报告，或在不包含任何真实密钥/私人路径的前提下提交 Issue。
- **切勿**在 Issue、PR 或聊天框中粘贴真实 PAT、`Client Secret`、Service Account JSON、密码或个人隐私文件。

## 2. 若不慎泄露密钥 / If a Credential Is Exposed

请立即在对应平台吊销并重新生成（**仅删除本地文件或 Git 最新提交无法消除已暴露风险**）：

1. **GitHub PAT / Fine-grained Token**：`Settings → Developer settings → Personal access tokens` → **Revoke / Delete**。
2. **GitHub OAuth App `Client Secret`**：`Settings → Developer settings → OAuth Apps` → 删除旧 secret 并重新生成。
3. **Google Cloud Service Account JSON**：`Google Cloud Console → IAM & Admin → Service Accounts → Keys` → 删除旧密钥并重新生成后更新 `GDRIVE_SA_JSON`。

## 3. 已知漏洞排除说明 / Advisory Status

- **`mcp-server-git` `ext::` 令牌泄露漏洞**（2026-12-18 发布的 MCP 参考服务器 `v2.9.0` 修复，影响 2026.11.4–2026.12.11 版本）：**本仓库三套方案均不使用本地 `mcp-server-git`**（分别使用 `git.exe` + `gh`、GitHub 官方远程 MCP `https://api.githubcopilot.com/mcp/`、以及 GitHub Actions + `rclone`），因此**不受该漏洞影响**。
- **私有仓库边界 / Private Repo Scope**：GitHub 私有仓库仍可被协作者与你本人授权的 OAuth/GitHub App 访问；请定期审查授权列表并仅授予最小权限。
- **自动化扫描局限**：`sync.ps1` 与 `sync-from-gdrive.yml` 的正则仅覆盖高置信度密钥特征，**无法识别身份证、账单或个人隐私照片**，上传前仍需人工确认清单。

## 4. 安全响应流程 / Response Process

- 本项目由个人维护，无商业 SLA；收到报告后按「确认可复现 → 修补模板与 CI 回归用例 → 发布说明与变更提交」流程尽快处理。
- 涉及第三方平台（Google / GitHub）漏洞或授权变更时，以对应官方安全公告与文档为准。
