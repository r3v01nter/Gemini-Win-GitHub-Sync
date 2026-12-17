# 胎教级分步操作手册：Windows + GitHub 双方案（人机分工版）

[返回中文总览](./README.md) | [English Version](./STEP_BY_STEP_GUIDE.en.md) | [🤖 AI Agent 导读](./AGENT_GUIDE.md) | [实战避坑与 FAQ](./SETUP_LESSONS_AND_FAQ.md)

这份手册专为**“不想折腾命令行的小白用户”**和**“需要一步步带用户操作的 AI Agent”**同时编写。

> **为什么需要看这份手册？**  
> 登录账号、创建 GitHub 仓库、生成 OAuth 密钥、在桌面软件里点按钮授权——这些步骤**AI Agent 不能也不该替你做**，必须由你在对应软件里亲手点几下。本手册把**“你在哪个软件操作”“点哪个按钮”“哪里交给 Agent”**写得一清二楚。

---

## 第 0 步：先选你想怎么用（选完再往下看）

| 你平时的使用习惯 | 推荐方案 | 以后日常怎么用 | AI 额度消耗 |
| :--- | :--- | :--- | :--- |
| 文件很多（如几百篇章节），或有 **PDF / Word / 图片 / 压缩包** | **方案一：本机 Git 一键脚本** | 打开本地文件夹，**双击 `sync.bat`** → 回车 | **0 AI 额度** |
| 主要是 **≤ 100 KB 的纯文本 / Markdown**，想在聊天里边整理边提交、建分支、提 PR、管 Issue | **方案二：Gemini 桌面端 Task + GitHub MCP** | 打开 **Windows 版 Gemini 桌面端** 新对话，直接发中文指令 | 消耗 **Gemini App 额度**（不耗 Antigravity） |
| 两种需求都有 | **两套共存**（推荐） | 大批量/二进制用 `sync.bat`，日常小文本和看库用 Gemini MCP | 按场景各取所需 |

---

## 方案一：本机 Git + 一键脚本（胎教级 5 步）

### 第一步：在 **浏览器（GitHub 网页）** 准备私有仓库
- **谁来做**：**你手动操作**
1. 打开并登录 [`https://github.com`](https://github.com)。
2. 点击右上角 **`+`** → **`New repository`**。
3. 填写仓库名（建议用英文和短横线，例如 `my-notes`）。
4. 可见性选择 **`Private`（私有）**（个人资料切勿选 Public）。
5. 勾选 **`Add a README file`**（可选），点击绿色按钮 **`Create repository`**。
6. 复制浏览器地址栏里的仓库链接（格式：`https://github.com/<你的用户名>/<仓库名>.git`）。

### 第二步：在 **Windows 电脑** 确认安装 Git 和 GitHub CLI
- **谁来做**：**你手动安装**（已装过可跳过，或让本地代理帮你检查）
1. 安装 **Git for Windows**：前往 `https://git-scm.com/` 下载并一路点 Next 安装。
2. 安装 **GitHub CLI（`gh`）**：前往 `https://cli.github.com/` 下载并安装。

### 第三步：在 **Windows 终端（PowerShell）** 登录 GitHub 并绑定凭据
- **谁来做**：**你手动操作**（涉及账号登录，切勿发给 AI）
1. 在 Windows 开始菜单搜索并打开 **PowerShell**。
2. 逐行输入并回车：
   ```powershell
   gh auth login
   ```
   按提示选择：`GitHub.com` → `HTTPS` → `Login with a web browser`，复制屏幕上的 8 位验证码，在自动弹出的浏览器页面里粘贴并授权。
3. 登录成功后，**再输入这一行并回车**（非常关键，把 `gh` 的登录状态绑定给 `git`）：
   ```powershell
   gh auth setup-git
   ```

### 第四步：让 **本地 AI Agent（如 Antigravity）** 初始化脚本与规则
- **谁来做**：**AI Agent 帮你干活**，你只需确认清单
1. 把本仓库的 [`plan1_local_git_agent_sync_2.md`](./plan1_local_git_agent_sync_2.md) 发给你的本地代理，并告诉它：
   - 你的本地文件夹路径（例如 `D:\MyNotes`；若路径含 `[ ]` 方括号，提醒它用 `-LiteralPath`）
   - 你的 GitHub 仓库 HTTPS 地址
   - *(可选)* 如果你**只想同步仓库里的某一个子目录**（比如 `inbox/gemini/待交付`），提前告诉它使用 `git sparse-checkout init --cone` + `git sparse-checkout set "<子目录路径>"`
2. Agent 会帮你生成：
   - `.gitignore`（自动屏蔽 `.env`、密钥、临时文件）
   - `sync.ps1`（保存为 **UTF-8 with BOM**，防 PowerShell 5.1 中文乱码）
   - `sync.bat`（开头带 `chcp 65001 >nul`）
3. 在 Agent 展示待上传文件清单并经你回复“确认”后，完成首次推送。

### 第五步：以后日常怎么用？
- **谁来做**：**你双击一下就行（0 AI 额度）**
1. 打开你的本地同步文件夹。
2. 双击 **`sync.bat`**。
3. 在黑色窗口里输入一句提交说明（或者直接按回车使用默认时间戳）。
4. 看到绿字 **`同步完成！`** 后按任意键关闭窗口即可。

---

## 方案二：Windows 版 Gemini 桌面端 Task + GitHub 官方远程 MCP（胎教级 6 步）

> **重要提醒**：普通网页版 / 手机版 Gemini 不能挂载本地文件夹，且自带的 GitHub 集成仅支持只读。**必须在 Windows 版 Gemini 桌面端里操作。**

### 第一步：打开 **Windows 版 Gemini 桌面端** 找到自定义连接入口
- **谁来做**：**你手动操作**
1. 如未安装或版本过旧，前往 `https://gemini.google/desktop` 下载安装最新版（Windows 10/11）。
2. 登录你的个人 Google 账号。
3. 点击窗口 **左下角「设置」** → 点击 **「关联应用（Connected Apps）」** → 点击右上角 **`+ 自定义`**。

### 第二步：填入 GitHub 官方远程 MCP 地址并复制回调地址
- **谁来做**：**你手动操作**
1. 在弹出的 **「连接到 MCP 服务器」** 窗口中，填入服务器地址：
   ```text
   https://api.githubcopilot.com/mcp/
   ```
   *(免费开放，无需购买 GitHub Copilot 会员。)*
2. 点击下一步后，会看到提示：*“此服务器不支持自动注册，请输入你的 OAuth 客户端 ID 和客户端密钥”*。
   - **不要在这里找地方填 PAT 或 Header**（桌面端弹窗不支持直填 PAT，必须走 OAuth App）。
3. **先不要关掉这个弹窗**，点击弹窗上的 **「复制重定向 URI」**。

### 第三步：在 **浏览器（GitHub 网页）** 新建一个 OAuth App
- **谁来做**：**你手动操作**
1. 打开浏览器，访问 [`https://github.com/settings/applications/new`](https://github.com/settings/applications/new)。
2. 按下面填写表单：
   - **Application name**：随便起个好认的名字，例如 `Gemini-Desktop-MCP`
   - **Homepage URL**：填你的 GitHub 主页或仓库链接，例如 `https://github.com/<你的用户名>`
   - **Authorization callback URL**：**完整粘贴**刚才从 Gemini 弹窗里复制的「重定向 URI」
3. 点击绿色按钮 **Register application** 创建。

### 第四步：生成密钥并填回 **Gemini 桌面端** 完成授权
- **谁来做**：**你手动操作（严禁把密钥发到聊天框里！）**
1. 在刚创建的 GitHub OAuth App 页面：
   - 复制 **`Client ID`**
   - 点击 **`Generate a new client secret`**，复制新生成的 **`Client Secret`**（只显示这一次，记得当场填好）
2. 切回 **Gemini 桌面端** 的弹窗：
   - 把 `Client ID` 粘贴进 **「客户端 ID」**
   - 把 `Client Secret` 粘贴进 **「客户端密钥」**
3. 点击 **「下一步」**，在弹出的浏览器页面中点击授权（Authorize）。
4. 授权回到 Gemini 后，确认看到 **`GitHub MCP Server`** 以及 `create_or_update_file` 等 **46 项工具**列表，点击 **「关联」**。

### 第五步：**新开一个 Task 对话窗口** 并连接本地文件夹
- **谁来做**：**你手动操作**
1. **非常关键**：配置完后，**不要留在旧对话里**，请点击新建对话，切换到 **Task（任务）模式**。
2. 点击输入框下方的 **连接本地文件夹** 按钮，选中你想让 Gemini 读取的本地文件夹。
3. *(安全底线)* 不要在这个文件夹里放 `.env`、`auth.json`、`*.pem`、`*.key` 等任何密钥文件。

### 第六步：以后日常怎么用？
- **谁来做**：**你发一句话 + 最后确认清单，其他交给 Gemini**
1. 在新建的 Task 窗口直接说，例如：
   > “请检查我本地文件夹里的笔记，按清单先给我看一遍，我确认后再帮我上传到 `owner/repo` 的 `main` 分支。”
2. Gemini 会先检查文件、排查敏感内容、对比远端同名文件，列出「新增 / 更新 / 跳过」清单。
3. 你回复 **“确认”** 后，它就会直接帮你提交到 GitHub（还可以让它读库、建分支、提 PR、管 Issue）。

---

## 双方案共存防冲突：3 条必记铁律

1. **先拉后推**：只要你在 Gemini 对话窗里推送过，远端就有新提交；下次在电脑上双击 `sync.bat` 时，脚本会自动先 `git pull --rebase --autostash origin main` 拉取最新内容再推送，看到它在拉取属于正常现象。
2. **注意大小写一致**：GitHub 区分大小写而 Windows 不区分，不要同时在远端放 `AGENT_GUIDE.md` 又在本地放未跟踪的小写 `agent_guide.md`。遇到冲突报错时，按 [`SETUP_LESSONS_AND_FAQ.md`](./SETUP_LESSONS_AND_FAQ.md) 第 4 节的 3 步安全自救，**绝不强推（`git push --force`）**。
3. **密钥零泄露**：永远不要把 `Client Secret`、`PAT`、密码粘贴到聊天框或写进同步目录里的任何文件；如果手滑发了，立刻去 GitHub 页面点 **Revoke / Delete** 吊销并重新生成。

---

## 给 AI Agent 的执行提示（当你把本手册丢给用户时）

> 1. **永远不要假装你能替用户做人工步骤**（如登录 GitHub、运行 `gh auth login`、新建 OAuth App、在 Gemini 设置页点「关联」）。
> 2. **每次只带用户走 1 步**：先用白话问清用户想配方案一、方案二还是两套共存；选定后，明确告诉用户**“现在请打开哪个软件 / 网页 → 点哪个按钮 → 填什么 → 完成后回复我‘好了’”**，等用户确认后再给下一步。
> 3. **严禁索要密钥**：绝对不要让用户把 `Client Secret`、`PAT` 或密码粘贴到对话里。
> 4. **写入远端前必须先列清单确认**：无论是 `git push` 还是 MCP `push_files` / `create_or_update_file`，先列「新增 / 更新 / 跳过」清单和 Commit Message，经用户同意后再执行。
