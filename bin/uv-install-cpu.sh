#!/usr/bin/env bash
set -euo pipefail

# CPU install helper for LayoutDM using uv
# - Creates a venv if missing
# - Installs PyTorch CPU latest compatible
# - Installs PyG CPU wheels
# - Installs project runtime deps

if [ ! -d .venv ]; then
  uv venv -p 3.12
fi

source .venv/bin/activate

uv pip install -U pip wheel setuptools

# PyTorch CPU latest 2.4.x
uv pip install --index-url https://download.pytorch.org/whl/cpu \
  torch==2.4.1 torchvision==0.19.1 torchaudio==2.4.1

# PyG CPU wheels matching torch 2.4.0 CPU tags
uv pip install torch-geometric==2.6.1 pyg-lib torch-scatter torch-sparse torch-cluster torch-spline-conv \
  -f https://data.pyg.org/whl/torch-2.4.0+cpu.html

# Project deps
uv pip install -e .

python - << 'PY'
import torch
print('torch', torch.__version__, 'cuda_available', torch.cuda.is_available())
PY

echo "CPU setup complete. Activate with: source .venv/bin/activate"

