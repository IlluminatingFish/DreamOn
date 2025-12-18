#!/bin/bash
# =============================================================================
# DreamOn 快速安装脚本（自动化版本，无需交互）
# =============================================================================

set -e

# 配置
CONDA_ENV_NAME="dreamon"
PYTHON_VERSION="3.11"
PROJECT_DIR="."

echo "=========================================="
echo "DreamOn 快速安装脚本"
echo "=========================================="

# 检查 conda
if ! command -v conda &> /dev/null; then
    echo "错误: conda 未安装"
    exit 1
fi

# 进入项目目录
cd "$(dirname "$0")"

# 创建/激活 conda 环境
if conda env list | grep -q "^${CONDA_ENV_NAME} "; then
    echo "环境 $CONDA_ENV_NAME 已存在，使用现有环境"
else
    echo "创建 Conda 环境: $CONDA_ENV_NAME"
    conda create -n "$CONDA_ENV_NAME" python="$PYTHON_VERSION" -y
fi

# 初始化并激活环境
eval "$(conda shell.bash hook)"
conda activate "$CONDA_ENV_NAME"

# 升级 pip
pip install --upgrade pip

# 安装基础依赖
echo "安装 PyTorch 和 Transformers..."
pip install torch==2.5.1 transformers==4.46.2

# 安装其他依赖
echo "安装其他依赖..."
pip install hydra-core "peft<0.17" tensordict numpy pandas tqdm omegaconf

# 安装 flash-attn
echo "安装 flash-attn..."
if ! pip install flash-attn --no-build-isolation 2>/dev/null; then
    echo "尝试安装 flash-attn 预编译版本..."
    pip install https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl || echo "flash-attn 安装失败，可能需要手动处理"
fi

# 安装 verl
echo "安装 verl..."
pip install git+https://github.com/volcengine/verl.git

# 验证安装
echo "验证安装..."
python -c "
import hydra, torch, transformers, verl, peft, tensordict, flash_attn
print('✓ 所有依赖安装成功')
print(f'  - torch: {torch.__version__}')
print(f'  - transformers: {transformers.__version__}')
print(f'  - peft: {peft.__version__}')
"

echo ""
echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo "激活环境: conda activate $CONDA_ENV_NAME"
echo "准备数据: python data/prepare_data.py"
echo "开始训练: bash run_dreamon.sh"

