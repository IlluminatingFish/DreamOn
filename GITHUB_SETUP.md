# 将 DreamOn 上传到 GitHub 的完整指南

## 📋 前置准备

1. **GitHub 账号**：确保你已登录 GitHub
2. **Git 配置**：确保已配置 git 用户信息
   ```bash
   git config --global user.name "Your Name"
   git config --global user.email "your.email@example.com"
   ```

## 🚀 方法一：使用自动化脚本（推荐）

### 步骤 1: 运行推送脚本

```bash
bash push_to_github.sh
```

脚本会：
- 检查 git 状态
- 提示你提交更改
- 帮助你配置新的 remote
- 推送到 GitHub

## 📝 方法二：手动操作

### 步骤 1: 在 GitHub 上创建新仓库

1. 登录 GitHub
2. 点击右上角的 **+** 号，选择 **New repository**
3. 填写仓库信息：
   - **Repository name**: `DreamOn` (或你喜欢的名字)
   - **Description**: (可选) 描述你的项目
   - **Visibility**: 选择 Public 或 Private
   - **不要** 初始化 README、.gitignore 或 license（因为本地已有）
4. 点击 **Create repository**

### 步骤 2: 提交本地更改

```bash
# 进入项目目录
cd DreamOn

# 查看当前状态
git status

# 添加新文件（安装脚本和文档）
git add INSTALL.md SETUP_SUMMARY.md quick_setup.sh setup_dreamon.sh push_to_github.sh

# 或者添加所有更改
git add .

# 提交更改
git commit -m "Add installation scripts and documentation"
```

### 步骤 3: 添加新的 GitHub remote

#### 选项 A: 添加新的 remote（保留原有的 origin）

```bash
# 添加你的 GitHub 仓库作为新的 remote
git remote add mygithub https://github.com/YOUR_USERNAME/DreamOn.git

# 推送到你的仓库
git push -u mygithub main
```

#### 选项 B: 替换现有的 origin

```bash
# 查看当前的 remote
git remote -v

# 替换 origin 为你的 GitHub 仓库
git remote set-url origin https://github.com/YOUR_USERNAME/DreamOn.git

# 推送到你的仓库
git push -u origin main
```

#### 选项 C: 使用 SSH（推荐，如果已配置 SSH key）

```bash
# 添加 SSH remote
git remote add mygithub git@github.com:YOUR_USERNAME/DreamOn.git

# 或替换 origin
git remote set-url origin git@github.com:YOUR_USERNAME/DreamOn.git

# 推送
git push -u mygithub main
# 或
git push -u origin main
```

### 步骤 4: 验证推送

```bash
# 查看所有 remote
git remote -v

# 查看远程分支
git branch -r
```

## 🔧 详细步骤说明

### 1. 检查当前状态

```bash
cd DreamOn
git status
git remote -v
```

### 2. 处理未提交的更改

如果你有未提交的更改，需要先提交：

```bash
# 查看更改
git status

# 添加特定文件
git add INSTALL.md SETUP_SUMMARY.md quick_setup.sh setup_dreamon.sh

# 或添加所有更改
git add .

# 提交
git commit -m "Add installation scripts and documentation"
```

### 3. 创建 GitHub 仓库

**通过网页界面：**
1. 访问 https://github.com/new
2. 填写仓库名称和描述
3. 选择 Public 或 Private
4. **不要**勾选任何初始化选项
5. 点击 Create repository

**通过 GitHub CLI（如果已安装）：**
```bash
gh repo create DreamOn --public --source=. --remote=mygithub --push
```

### 4. 配置 Remote

```bash
# 方法 1: 添加新的 remote（推荐，保留原仓库链接）
git remote add mygithub https://github.com/YOUR_USERNAME/DreamOn.git

# 方法 2: 替换 origin
git remote set-url origin https://github.com/YOUR_USERNAME/DreamOn.git
```

### 5. 推送代码

```bash
# 如果使用新的 remote 名称
git push -u mygithub main

# 如果替换了 origin
git push -u origin main
```

## 🔐 认证方式

### HTTPS（需要 Personal Access Token）

1. 创建 Personal Access Token：
   - 访问 https://github.com/settings/tokens
   - 点击 "Generate new token (classic)"
   - 选择权限：至少需要 `repo` 权限
   - 复制 token

2. 推送时使用 token 作为密码：
   ```bash
   git push -u mygithub main
   # Username: 你的 GitHub 用户名
   # Password: 你的 Personal Access Token
   ```

### SSH（推荐）

1. 检查是否已有 SSH key：
   ```bash
   ls -al ~/.ssh
   ```

2. 如果没有，生成新的 SSH key：
   ```bash
   ssh-keygen -t ed25519 -C "your.email@example.com"
   ```

3. 添加 SSH key 到 GitHub：
   ```bash
   cat ~/.ssh/id_ed25519.pub
   # 复制输出，然后添加到 https://github.com/settings/keys
   ```

4. 使用 SSH URL：
   ```bash
   git remote add mygithub git@github.com:YOUR_USERNAME/DreamOn.git
   ```

## 📦 需要推送到 GitHub 的文件

建议推送到 GitHub 的文件：
- ✅ 所有源代码文件 (`src/`)
- ✅ 配置文件 (`run_dreamon.sh`, `setup_dreamon.sh`, `quick_setup.sh`)
- ✅ 文档 (`readme.md`, `INSTALL.md`, `SETUP_SUMMARY.md`)
- ✅ 评估脚本 (`eval/`)
- ✅ 数据准备脚本 (`data/prepare_data.py`)

**不建议推送的文件**（已在 .gitignore 中）：
- ❌ `checkpoints/` - 模型检查点
- ❌ `outputs/` - 训练输出
- ❌ `data/opencoder-stage2-edu/` - 训练数据
- ❌ `human-eval-infilling/` - 如果是从其他仓库克隆的

## 🛠️ 故障排除

### 问题 1: 推送被拒绝

```bash
# 如果远程仓库有内容，需要先拉取
git pull mygithub main --allow-unrelated-histories

# 解决冲突后再次推送
git push -u mygithub main
```

### 问题 2: 认证失败

- **HTTPS**: 确保使用 Personal Access Token 而不是密码
- **SSH**: 检查 SSH key 是否正确添加到 GitHub

### 问题 3: 远程仓库已存在内容

```bash
# 拉取并合并
git pull mygithub main --allow-unrelated-histories

# 或强制推送（谨慎使用）
git push -u mygithub main --force
```

### 问题 4: 查看远程仓库信息

```bash
# 查看所有 remote
git remote -v

# 查看远程分支
git branch -r

# 查看远程仓库详细信息
git remote show mygithub
```

## 📋 快速命令参考

```bash
# 1. 检查状态
git status
git remote -v

# 2. 提交更改
git add .
git commit -m "Your commit message"

# 3. 添加新的 remote
git remote add mygithub https://github.com/YOUR_USERNAME/DreamOn.git

# 4. 推送
git push -u mygithub main

# 5. 验证
git remote -v
git branch -r
```

## ✅ 完成后的验证

推送成功后，你应该能够：
1. 在 GitHub 上看到你的仓库
2. 看到所有提交的文件
3. 使用 `git pull` 和 `git push` 同步代码

## 🔄 后续更新

推送代码后，后续更新流程：

```bash
# 1. 修改代码
# 2. 提交更改
git add .
git commit -m "Update description"

# 3. 推送到 GitHub
git push mygithub main
```

## 💡 提示

- 使用 SSH 可以避免每次输入密码
- 定期推送可以备份代码
- 使用有意义的提交信息
- 检查 .gitignore 确保敏感信息不会被推送

