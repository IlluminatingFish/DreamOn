# DreamOn 安装脚本使用说明

## 📦 已创建的安装脚本

本项目包含两个安装脚本，用于在不同场景下快速配置环境：

### 1. `quick_setup.sh` - 快速安装（推荐）

**特点：**
- 完全自动化，无需交互
- 适合快速部署和 CI/CD
- 使用默认配置

**使用方法：**
```bash
# 在项目目录中运行
bash quick_setup.sh
```

### 2. `setup_dreamon.sh` - 完整安装（交互式）

**特点：**
- 交互式安装，可自定义选项
- 详细的安装步骤和提示
- 包含验证和可选步骤

**使用方法：**
```bash
# 在项目目录中运行
bash setup_dreamon.sh
```

## 🚀 快速开始（在新服务器上）

### 方式一：如果已有项目代码

```bash
# 1. 进入项目目录
cd DreamOn

# 2. 运行快速安装
bash quick_setup.sh

# 3. 激活环境
conda activate dreamon

# 4. 准备数据（如果需要）
python data/prepare_data.py

# 5. 开始训练
bash run_dreamon.sh
```

### 方式二：从零开始

```bash
# 1. 克隆仓库
git clone https://github.com/HKUNLP/DreamOn.git
cd DreamOn

# 2. 运行安装脚本
bash quick_setup.sh

# 3. 后续步骤同上
```

## 📋 脚本功能清单

两个脚本都会自动完成：

- ✅ 检查必要工具（conda, git, CUDA）
- ✅ 创建/激活 Conda 环境（Python 3.11）
- ✅ 安装 PyTorch 2.5.1
- ✅ 安装 Transformers 4.46.2
- ✅ 安装 hydra-core（配置管理）
- ✅ 安装 peft <0.17（兼容版本）
- ✅ 安装 tensordict
- ✅ 安装 flash-attn（尝试多种方式）
- ✅ 安装 verl（从 GitHub）
- ✅ 安装其他依赖（numpy, pandas, tqdm, omegaconf）
- ✅ 验证所有依赖安装

## 🔧 脚本配置

所有脚本使用**相对路径**，可以在任何位置运行。主要配置参数：

- **环境名称**: `dreamon`
- **Python 版本**: `3.11`
- **项目目录**: 自动检测（通过 `readme.md` 和 `run_dreamon.sh`）

如需修改，编辑脚本中的配置部分：

```bash
CONDA_ENV_NAME="dreamon"
PYTHON_VERSION="3.11"
```

## ⚠️ 注意事项

1. **相对路径**: 所有脚本使用相对路径，确保在正确的目录运行
2. **网络连接**: 需要网络连接以下载依赖和模型
3. **CUDA**: 推荐安装 CUDA 以支持 GPU 训练
4. **磁盘空间**: 确保有足够空间存储模型和数据
5. **权限**: 确保有 conda 和 pip 的安装权限

## 🐛 故障排除

### 问题 1: Conda 环境激活失败

```bash
# 初始化 conda
conda init bash
source ~/.bashrc

# 然后重新运行脚本
```

### 问题 2: flash-attn 安装失败

脚本会自动尝试预编译版本，如果仍然失败：
- 检查 CUDA 版本兼容性
- 手动编译安装
- 或暂时跳过（某些功能可能不可用）

### 问题 3: verl 安装失败

```bash
# 确保网络连接正常
# 手动安装
pip install git+https://github.com/volcengine/verl.git
```

### 问题 4: 依赖版本冲突

```bash
# 检查已安装版本
pip list | grep -E "(torch|transformers|peft)"

# 根据错误信息调整版本
```

## 📝 验证安装

安装完成后，运行以下命令验证：

```bash
conda activate dreamon
python -c "
import hydra, torch, transformers, verl, peft, tensordict
print('✓ 所有依赖安装成功')
print(f'  - torch: {torch.__version__}')
print(f'  - transformers: {transformers.__version__}')
print(f'  - peft: {peft.__version__}')
"
```

## 📚 更多信息

详细安装说明请参考 `INSTALL.md`

## 🔄 更新脚本

如果需要更新依赖版本，修改脚本中的以下部分：

```bash
# 在脚本中查找并修改
pip install torch==2.5.1 transformers==4.46.2
pip install "peft<0.17"
```

## 💡 提示

- 使用 `quick_setup.sh` 进行快速部署
- 使用 `setup_dreamon.sh` 进行自定义安装
- 所有路径都是相对的，可以在任何服务器上使用
- 脚本会自动检测项目目录，无需手动指定路径

