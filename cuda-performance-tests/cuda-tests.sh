#!/usr/bin/env bash

set -euo pipefail

export CUDA_HOME="${CUDA_HOME:-/usr/local/cuda}"
export PATH="$CUDA_HOME/bin:$PATH"

echo "== System =="
lsb_release -a 2>/dev/null || cat /etc/os-release
uname -a
echo

echo "== GPU / PCI binding =="
lspci -nnk | grep -A4 -Ei 'vga|3d|display|nvidia' || true
echo

echo "== Kernel modules =="
lsmod | grep -E 'nvidia|nouveau' || true
echo

echo "== Secure Boot =="
mokutil --sb-state 2>/dev/null || echo "mokutil not installed"
echo

echo "== NVIDIA driver / NVML (CUDA Version indicates driver support) =="
nvidia-smi || {
  echo "ERROR: nvidia-smi failed"
  exit 1
}
echo

echo "== NVIDIA driver details =="
modinfo nvidia 2>/dev/null | grep -E '^(filename|version|license):' || true
dkms status | grep -i nvidia || true
echo

echo "== CUDA compiler/toolkit =="
if [[ ! -x "$CUDA_HOME/bin/nvcc" ]]; then
  echo "ERROR: missing CUDA compiler at $CUDA_HOME/bin/nvcc" >&2
  exit 1
fi
"$CUDA_HOME/bin/nvcc" --version
echo

echo "== CUDA libraries =="
ldconfig -p | grep -E 'libcuda|libcudart|libcublas|libcudnn' || true
echo

echo "== CUDA env =="
echo "PATH=$PATH"
echo "LD_LIBRARY_PATH=${LD_LIBRARY_PATH:-}"
echo "CUDA_HOME=${CUDA_HOME:-}"
echo

echo "== GPU query =="
nvidia-smi --query-gpu=name,driver_version,pstate,power.draw,power.limit,memory.total,memory.used,utilization.gpu,temperature.gpu --format=csv
echo

echo "== Recent NVIDIA kernel messages =="
dmesg -T 2>/dev/null | grep -Ei 'nvidia|nvrm|nouveau|secure|firmware' | tail -120 || true

echo
echo "== PyTorch CUDA test =="
script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
python_bin="${AI_PYTHON:-$HOME/dev/ai-sandbox/.venv/bin/python}"
exec "$python_bin" "$script_dir/performance.py"
