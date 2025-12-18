# 🚀 快速上传到 GitHub 指南

## 最简单的方式（3 步）

### 1. 在 GitHub 上创建仓库

访问 https://github.com/new 创建新仓库：
- 仓库名：`DreamOn`（或你喜欢的名字）
- 选择 Public 或 Private
- **不要**勾选任何初始化选项
- 点击 Create repository

### 2. 运行推送脚本

```bash
bash push_to_github.sh
```

按照提示操作即可。

### 3. 或者手动执行以下命令

```bash
# 提交新文件
git add INSTALL.md SETUP_SUMMARY.md quick_setup.sh setup_dreamon.sh push_to_github.sh GITHUB_SETUP.md QUICK_GITHUB_GUIDE.md
git commit -m "Add installation scripts and GitHub setup guide"

# 添加你的 GitHub 仓库（替换 YOUR_USERNAME）
git remote add mygithub https://github.com/YOUR_USERNAME/DreamOn.git

# 推送到 GitHub
git push -u mygithub main
```

## 📝 完整命令示例

假设你的 GitHub 用户名是 `yourusername`：

```bash
# 1. 提交更改
git add INSTALL.md SETUP_SUMMARY.md quick_setup.sh setup_dreamon.sh push_to_github.sh *.md
git commit -m "Add installation scripts and documentation"

# 2. 添加你的 GitHub 仓库
git remote add mygithub https://github.com/yourusername/DreamOn.git

# 3. 推送代码
git push -u mygithub main
```

## 🔐 认证

### 使用 HTTPS（需要 Personal Access Token）

1. 创建 Token：https://github.com/settings/tokens
2. 推送时使用 token 作为密码

### 使用 SSH（推荐）

```bash
# 使用 SSH URL
git remote add mygithub git@github.com:yourusername/DreamOn.git
git push -u mygithub main
```

## ✅ 验证

推送成功后，访问你的 GitHub 仓库 URL 查看代码。

## 📚 更多帮助

详细说明请查看 `GITHUB_SETUP.md`

