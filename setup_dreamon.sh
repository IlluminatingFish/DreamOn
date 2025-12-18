#!/bin/bash
# =============================================================================
# DreamOn 完整安装和配置脚本
# 从 git clone 到环境配置完成
# =============================================================================

set -e  # 遇到错误立即退出

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 打印带颜色的消息
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# =============================================================================
# 配置参数（可根据需要修改）
# =============================================================================

# 项目名称
PROJECT_NAME="DreamOn"
# Conda 环境名称
CONDA_ENV_NAME="dreamon"
# Python 版本
PYTHON_VERSION="3.11"
# 项目目录（相对于脚本所在目录）
PROJECT_DIR="."

# =============================================================================
# 步骤 1: 检查必要工具
# =============================================================================

print_info "检查必要工具..."

# 检查 conda
if ! command -v conda &> /dev/null; then
    print_error "conda 未安装，请先安装 conda/miniconda/anaconda"
    exit 1
fi
print_info "✓ conda 已安装"

# 检查 git
if ! command -v git &> /dev/null; then
    print_error "git 未安装，请先安装 git"
    exit 1
fi
print_info "✓ git 已安装"

# 检查 CUDA（可选，但推荐）
if command -v nvcc &> /dev/null; then
    CUDA_VERSION=$(nvcc --version | grep "release" | sed 's/.*release \([0-9]\+\.[0-9]\+\).*/\1/')
    print_info "✓ CUDA 已安装 (版本: $CUDA_VERSION)"
else
    print_warn "未检测到 CUDA，训练可能需要 GPU 支持"
fi

# =============================================================================
# 步骤 2: Git Clone（如果目录不存在）
# =============================================================================

# 检查是否在项目根目录（通过检查关键文件）
if [ ! -f "readme.md" ] && [ ! -f "run_dreamon.sh" ]; then
    print_info "当前不在项目目录，检查是否需要克隆仓库..."
    # 注意：请根据实际的 GitHub 仓库地址修改
    # 如果仓库地址不同，请修改下面的 URL
    GIT_REPO_URL="https://github.com/HKUNLP/DreamOn.git"
    
    REPO_NAME=$(basename "$GIT_REPO_URL" .git)
    if [ ! -d "$REPO_NAME" ]; then
        print_info "克隆 DreamOn 仓库..."
        git clone "$GIT_REPO_URL"
        cd "$REPO_NAME"
        print_info "✓ 仓库克隆完成"
    else
        print_warn "目录 $REPO_NAME 已存在，使用现有目录"
        cd "$REPO_NAME"
    fi
else
    print_info "已在项目目录中，跳过克隆步骤"
fi

# =============================================================================
# 步骤 3: 创建 Conda 环境
# =============================================================================

print_info "创建 Conda 环境: $CONDA_ENV_NAME (Python $PYTHON_VERSION)..."

# 检查环境是否已存在
if conda env list | grep -q "^${CONDA_ENV_NAME} "; then
    print_warn "环境 $CONDA_ENV_NAME 已存在，是否删除并重新创建？(y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        conda env remove -n "$CONDA_ENV_NAME" -y
        conda create -n "$CONDA_ENV_NAME" python="$PYTHON_VERSION" -y
    else
        print_info "使用现有环境 $CONDA_ENV_NAME"
    fi
else
    conda create -n "$CONDA_ENV_NAME" python="$PYTHON_VERSION" -y
fi

print_info "✓ Conda 环境创建完成"

# =============================================================================
# 步骤 4: 激活环境并安装基础依赖
# =============================================================================

print_info "激活环境并安装基础依赖..."

# 初始化 conda
eval "$(conda shell.bash hook)"

# 激活环境
conda activate "$CONDA_ENV_NAME"

# 升级 pip
pip install --upgrade pip

# 安装 PyTorch 和 Transformers（根据 README 要求）
print_info "安装 PyTorch 2.5.1 和 Transformers 4.46.2..."
pip install torch==2.5.1 transformers==4.46.2

print_info "✓ 基础依赖安装完成"

# =============================================================================
# 步骤 5: 安装其他必需依赖
# =============================================================================

print_info "安装其他必需依赖包..."

# 安装 hydra-core
print_info "安装 hydra-core..."
pip install hydra-core

# 安装 peft（使用兼容版本）
print_info "安装 peft (兼容版本)..."
pip install "peft<0.17"

# 安装 tensordict
print_info "安装 tensordict..."
pip install tensordict

# 安装 flash-attn（使用预编译 wheel）
print_info "安装 flash-attn (预编译版本)..."
# 根据 torch 和 CUDA 版本选择合适的 wheel
# 这里使用通用的安装方式，如果失败会尝试预编译版本
if ! pip install flash-attn --no-build-isolation 2>/dev/null; then
    print_warn "flash-attn 编译安装失败，尝试使用预编译版本..."
    # 尝试下载预编译的 wheel（需要根据实际环境调整）
    FLASH_ATTN_WHEEL="https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl"
    if pip install "$FLASH_ATTN_WHEEL" 2>/dev/null; then
        print_info "✓ flash-attn 安装成功（预编译版本）"
    else
        print_warn "flash-attn 安装失败，可能需要手动编译或使用其他版本"
    fi
else
    print_info "✓ flash-attn 安装成功"
fi

# 安装 verl（从 GitHub）
print_info "安装 verl (从 GitHub)..."
pip install git+https://github.com/volcengine/verl.git

# 安装其他常用依赖
print_info "安装其他依赖..."
pip install numpy pandas tqdm omegaconf

print_info "✓ 所有依赖包安装完成"

# =============================================================================
# 步骤 6: 验证安装
# =============================================================================

print_info "验证安装..."

python << EOF
import sys
errors = []

try:
    import hydra
    print(f"✓ hydra: {hydra.__version__}")
except ImportError as e:
    errors.append(f"✗ hydra: {e}")

try:
    import torch
    print(f"✓ torch: {torch.__version__}")
except ImportError as e:
    errors.append(f"✗ torch: {e}")

try:
    import transformers
    print(f"✓ transformers: {transformers.__version__}")
except ImportError as e:
    errors.append(f"✗ transformers: {e}")

try:
    import verl
    print("✓ verl: 已安装")
except ImportError as e:
    errors.append(f"✗ verl: {e}")

try:
    import peft
    print(f"✓ peft: {peft.__version__}")
except ImportError as e:
    errors.append(f"✗ peft: {e}")

try:
    import tensordict
    print(f"✓ tensordict: {tensordict.__version__}")
except ImportError as e:
    errors.append(f"✗ tensordict: {e}")

try:
    import flash_attn
    print("✓ flash-attn: 已安装")
except ImportError as e:
    errors.append(f"✗ flash-attn: {e}")

if errors:
    print("\n安装验证失败:")
    for error in errors:
        print(f"  {error}")
    sys.exit(1)
else:
    print("\n✓ 所有依赖包验证通过！")
EOF

if [ $? -ne 0 ]; then
    print_error "依赖验证失败，请检查安装过程"
    exit 1
fi

# =============================================================================
# 步骤 7: 准备数据（可选）
# =============================================================================

print_info "检查数据准备脚本..."

if [ -f "data/prepare_data.py" ]; then
    print_info "发现数据准备脚本: data/prepare_data.py"
    print_warn "是否需要现在运行数据准备？(y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        print_info "运行数据准备脚本..."
        python data/prepare_data.py
        print_info "✓ 数据准备完成"
    else
        print_info "跳过数据准备，可以稍后运行: python data/prepare_data.py"
    fi
else
    print_warn "未找到数据准备脚本，跳过此步骤"
fi

# =============================================================================
# 步骤 8: 安装评估依赖（可选）
# =============================================================================

print_info "检查评估依赖..."

if [ -d "human-eval-infilling" ]; then
    print_warn "是否需要安装评估依赖 (human-eval-infilling)？(y/N)"
    read -r response
    if [[ "$response" =~ ^([yY][eE][sS]|[yY])$ ]]; then
        print_info "安装 human-eval-infilling..."
        pip install -e human-eval-infilling
        print_info "✓ 评估依赖安装完成"
    fi
fi

# =============================================================================
# 完成
# =============================================================================

print_info "=========================================="
print_info "安装完成！"
print_info "=========================================="
print_info ""
print_info "下一步操作："
print_info "1. 激活环境: conda activate $CONDA_ENV_NAME"
print_info "2. 准备数据: python data/prepare_data.py"
print_info "3. 开始训练: bash run_dreamon.sh"
print_info ""
print_info "或者运行评估："
print_info "  bash eval/eval_humaneval_infilling.sh"
print_info "  bash eval/eval_santa_fim.sh"
print_info ""
print_info "当前工作目录: $(pwd)"
print_info "=========================================="

