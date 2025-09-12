#!/usr/bin/env bash
set -euo pipefail

# GPU install helper for LayoutDM using uv and CUDA 12.1 wheels
# - Creates a venv if missing
# - Installs CUDA-enabled PyTorch 2.4.x and matching PyG wheels
# - Installs project runtime deps from pyproject

if [ ! -d .venv ]; then
  uv venv -p 3.12
fi

source .venv/bin/activate

# Base tools
uv pip install -U pip wheel setuptools

# CUDA-enabled PyTorch 2.4.1 stack
uv pip install --index-url https://download.pytorch.org/whl/cu121 \
  torch==2.4.1 torchvision==0.19.1 torchaudio==2.4.1

# PyG CUDA wheels matching torch 2.4.0/cu121 tags
uv pip install torch-geometric==2.6.1 pyg-lib torch-scatter torch-sparse torch-cluster torch-spline-conv \
  -f https://data.pyg.org/whl/torch-2.4.0+cu121.html

# Project deps (excluding torch which is already pinned above)
uv pip install -e .

python - << 'PY'
import torch
print('torch', torch.__version__, 'cuda_available', torch.cuda.is_available(), 'cuda', getattr(torch.version, 'cuda', None))
PY

echo "GPU setup complete. Activate with: source .venv/bin/activate"

