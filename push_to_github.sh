#!/bin/bash
# =============================================================================
# 将 DreamOn 项目推送到 GitHub 的脚本
# =============================================================================

set -e

# 颜色输出
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 获取当前目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

print_info "当前项目目录: $SCRIPT_DIR"

# 检查是否在 git 仓库中
if [ ! -d ".git" ]; then
    print_error "当前目录不是 git 仓库"
    exit 1
fi

# 显示当前状态
print_info "检查 git 状态..."
git status --short

# 检查是否有未提交的更改
if ! git diff-index --quiet HEAD --; then
    print_warn "检测到未提交的更改"
    echo ""
    echo "请选择操作："
    echo "1) 提交所有更改（包括新文件）"
    echo "2) 只提交新创建的安装脚本和文档"
    echo "3) 跳过提交，直接推送"
    echo "4) 取消"
    read -p "请选择 (1-4): " choice
    
    case $choice in
        1)
            print_info "添加所有更改..."
            git add .
            read -p "请输入提交信息 (默认: Add installation scripts and documentation): " commit_msg
            commit_msg=${commit_msg:-"Add installation scripts and documentation"}
            git commit -m "$commit_msg"
            ;;
        2)
            print_info "只添加安装脚本和文档..."
            git add INSTALL.md SETUP_SUMMARY.md quick_setup.sh setup_dreamon.sh
            read -p "请输入提交信息 (默认: Add installation scripts): " commit_msg
            commit_msg=${commit_msg:-"Add installation scripts"}
            git commit -m "$commit_msg"
            ;;
        3)
            print_warn "跳过提交，直接推送（可能会有问题）"
            ;;
        4)
            print_info "取消操作"
            exit 0
            ;;
        *)
            print_error "无效选择"
            exit 1
            ;;
    esac
fi

# 显示当前的 remote
print_info "当前的 git remote 配置:"
git remote -v

echo ""
print_warn "请选择操作："
echo "1) 添加新的 remote（保留原有的 origin）"
echo "2) 替换现有的 origin"
echo "3) 直接推送到现有 origin"
echo "4) 取消"
read -p "请选择 (1-4): " remote_choice

case $remote_choice in
    1)
        read -p "请输入新的 remote 名称 (默认: mygithub): " remote_name
        remote_name=${remote_name:-mygithub}
        read -p "请输入 GitHub 仓库 URL (例如: https://github.com/username/DreamOn.git): " repo_url
        if [ -z "$repo_url" ]; then
            print_error "仓库 URL 不能为空"
            exit 1
        fi
        git remote add "$remote_name" "$repo_url"
        print_info "已添加新的 remote: $remote_name -> $repo_url"
        read -p "是否现在推送到 $remote_name? (y/N): " push_now
        if [[ "$push_now" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            print_info "推送到 $remote_name..."
            git push -u "$remote_name" main
        fi
        ;;
    2)
        read -p "请输入新的 GitHub 仓库 URL (例如: https://github.com/username/DreamOn.git): " repo_url
        if [ -z "$repo_url" ]; then
            print_error "仓库 URL 不能为空"
            exit 1
        fi
        git remote set-url origin "$repo_url"
        print_info "已更新 origin 为: $repo_url"
        read -p "是否现在推送到 origin? (y/N): " push_now
        if [[ "$push_now" =~ ^([yY][eE][sS]|[yY])$ ]]; then
            print_info "推送到 origin..."
            git push -u origin main
        fi
        ;;
    3)
        print_info "推送到现有的 origin..."
        git push -u origin main
        ;;
    4)
        print_info "取消操作"
        exit 0
        ;;
    *)
        print_error "无效选择"
        exit 1
        ;;
esac

print_info "完成！"

