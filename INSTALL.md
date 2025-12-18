# DreamOn 安装指南

本文档提供了 DreamOn 项目的完整安装和配置步骤。

## 快速开始

### 方式一：使用快速安装脚本（推荐）

如果你已经在项目目录中，直接运行：

```bash
bash quick_setup.sh
```

这个脚本会自动完成所有安装步骤，无需交互。

### 方式二：使用完整安装脚本（交互式）

如果你需要更多控制选项：

```bash
bash setup_dreamon.sh
```

这个脚本会：
- 检查必要工具（conda, git, CUDA）
- 自动克隆仓库（如果不在项目目录）
- 创建 conda 环境
- 安装所有依赖
- 验证安装
- 可选的数据准备和评估依赖安装

## 手动安装步骤

如果你更喜欢手动安装，可以按照以下步骤：

### 1. 克隆仓库

```bash
git clone https://github.com/HKUNLP/DreamOn.git
cd DreamOn
```

### 2. 创建 Conda 环境

```bash
conda create -n dreamon python=3.11 -y
conda activate dreamon
```

### 3. 安装基础依赖

```bash
pip install --upgrade pip
pip install torch==2.5.1 transformers==4.46.2
```

### 4. 安装其他依赖

```bash
# 安装配置管理
pip install hydra-core

# 安装训练框架依赖
pip install "peft<0.17"  # 兼容 transformers 4.46.2
pip install tensordict

# 安装 flash-attn（可能需要特殊处理）
pip install flash-attn --no-build-isolation
# 如果失败，尝试预编译版本：
# pip install https://github.com/Dao-AILab/flash-attention/releases/download/v2.8.3/flash_attn-2.8.3+cu12torch2.5cxx11abiFALSE-cp311-cp311-linux_x86_64.whl

# 安装 verl（训练框架）
pip install git+https://github.com/volcengine/verl.git

# 安装其他依赖
pip install numpy pandas tqdm omegaconf
```

### 5. 验证安装

```bash
python -c "
import hydra, torch, transformers, verl, peft, tensordict, flash_attn
print('✓ 所有依赖安装成功')
print(f'  - torch: {torch.__version__}')
print(f'  - transformers: {transformers.__version__}')
print(f'  - peft: {peft.__version__}')
"
```

### 6. 准备数据（可选）

```bash
python data/prepare_data.py
```

### 7. 安装评估依赖（可选）

```bash
pip install -e human-eval-infilling
```

## 开始使用

### 训练

```bash
# 激活环境
conda activate dreamon

# 准备数据（如果还没准备）
python data/prepare_data.py

# 开始训练
bash run_dreamon.sh
```

### 评估

```bash
conda activate dreamon
bash eval/eval_humaneval_infilling.sh
bash eval/eval_santa_fim.sh
```

## 常见问题

### 1. flash-attn 安装失败

flash-attn 需要编译，如果安装失败：
- 确保已安装 CUDA 和相应的编译工具
- 尝试使用预编译的 wheel 文件
- 或者跳过 flash-attn（某些功能可能不可用）

### 2. verl 安装失败

verl 需要从 GitHub 安装，确保：
- 网络连接正常
- 已安装 git
- 有足够的权限

### 3. peft 版本冲突

如果遇到 peft 与 transformers 版本冲突：
- 使用 `peft<0.17` 以兼容 transformers 4.46.2
- 或者根据你的 transformers 版本调整 peft 版本

### 4. Conda 环境激活失败

如果使用脚本后无法激活环境，尝试：
```bash
conda init bash  # 或 conda init zsh
source ~/.bashrc  # 或 source ~/.zshrc
```

## 系统要求

- Python 3.11
- CUDA（推荐，用于 GPU 训练）
- Conda 或 Miniconda
- Git
- 足够的磁盘空间（用于模型和数据）

## 依赖版本

- torch: 2.5.1
- transformers: 4.46.2
- peft: <0.17
- hydra-core: 最新版本
- verl: 从 GitHub 安装
- flash-attn: 2.8.3（或兼容版本）

## 注意事项

1. 所有脚本使用相对路径，可以在任何目录运行
2. 脚本会自动检测是否在项目目录中
3. 如果环境已存在，脚本会询问是否重新创建
4. 数据准备是可选的，可以在安装后单独运行

## 支持

如果遇到问题，请检查：
1. 所有依赖是否正确安装
2. CUDA 版本是否兼容
3. Python 版本是否为 3.11
4. 网络连接是否正常（用于下载模型和依赖）

