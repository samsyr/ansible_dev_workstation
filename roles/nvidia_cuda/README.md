# nvidia_cuda role

Manages the NVIDIA GPU driver and CUDA Toolkit. All installation is opt-in via variables.

## What it does

- Installs the NVIDIA driver package (when `nvidia_cuda_manage_driver: true`)
- Installs `cuda-toolkit` via apt (when `nvidia_cuda_install_toolkit: true`)
- Writes CUDA environment variables to `/etc/profile.d/cuda.sh` (when `nvidia_cuda_install_toolkit: true`):
  - `CUDA_HOME` — sets `/usr/local/cuda`
  - `PATH` — adds `/usr/local/cuda/bin`
  - `LD_LIBRARY_PATH` — adds `/usr/local/cuda/lib64`
- Runs `nvidia-smi` to validate the driver; with `nvidia_cuda_validate: true`, failures stop the play unless a managed driver reports an NVML version mismatch and the installed kernel module differs from the loaded one. In that case, reboot and rerun `./bootstrap.sh` to complete validation and CUDA tests.
- Runs `nvcc --version` to validate the toolkit; fails if `nvidia_cuda_install_toolkit: true` and it returns non-zero

## Variables

| Variable | Default | Description |
|---|---|---|
| `nvidia_cuda_manage_driver` | `false` | Install the NVIDIA driver package |
| `nvidia_cuda_install_toolkit` | `false` | Install CUDA Toolkit and write env vars |
| `nvidia_cuda_validate` | `true` | Fail the play if `nvidia-smi` is not working |
| `nvidia_cuda_driver_package` | `nvidia-driver-595-open` | apt package name for the driver |

## Idempotency

Driver and toolkit installs use `state: present`. Validation tasks use `changed_when: false`. Safe to re-run on a machine where the driver is already installed.

## Notes

This role is host-specific. Run `playbooks/nvidia-rtx5070-ubuntu2604.yml` for a standalone driver-only install targeting an RTX 5070 on Ubuntu 26.04.
