# workstation-setup

Ansible playbooks for provisioning a personal Ubuntu workstation for software development, AI/ML work, and general engineering use.

[Roadmap](ROADMAP.md) · [Changelog](CHANGELOG.md) · [NVIDIA role](roles/nvidia_cuda/README.md)

## Choose an installation profile

Run commands from the repository root on Ubuntu 26.04. The primary GPU target is a GeForce RTX 5070.

| Entry point | Playbook | Scope |
|---|---|---|
| `./bootstrap.sh` | [site-cuda.yml](playbooks/site-cuda.yml) | Full workstation, NVIDIA driver, CUDA Toolkit and PyTorch GPU benchmarks |
| `./bootstrap-without-cuda.sh` | [site.yml](playbooks/site.yml) | Workstation without driver or Toolkit installation. See the prerequisites below. |
| Direct Ansible command | [nvidia-rtx5070-ubuntu2604.yml](playbooks/nvidia-rtx5070-ubuntu2604.yml) | Standalone NVIDIA driver, build dependencies and CUDA environment settings. Does not install the Toolkit. |

## Before running

- Install Ansible with `ansible-playbook` and `ansible-galaxy`. Both bootstrap scripts install the collections in [requirements.yml](requirements.yml) and run the playbook through `sudo`.
- Check `dev_user`, `dev_home`, `git_user_name`, `git_user_email` and the wallpaper path in the selected playbook. The target user must already exist. Run from that user's GNOME session.
- **Standard profile:** Add the following entry under `vars` in `playbooks/site.yml` before using `./bootstrap-without-cuda.sh`. The extras role requires it. Ensure the Pictures directory exists.

  ```yaml
  wallpaper_dest: "{{ dev_home }}/Pictures/tiger_and_humming_bird.jpg"
  ```

  Both profiles currently install PyTorch from the CUDA 12.8 wheel index and probe `nvidia-smi`. The standard profile warns if the probe fails. A dedicated CPU-only profile is on the [roadmap](ROADMAP.md).

## Quick start

For the full CUDA workstation, run the following in Bash. With `pipefail`, the pipeline reports a bootstrap failure even when `tee` succeeds.

```bash
set -o pipefail
./bootstrap.sh 2>&1 | tee bootstrap-1.log
```

If setup reports a pending NVIDIA module update, reboot before repeating the command. The first run defers GPU tests in that case. Use a separate log for the second run.

```bash
./bootstrap.sh 2>&1 | tee bootstrap-2.log
grep -A1 'PLAY RECAP' bootstrap-{1,2}.log
```

Check for `failed=0` and `unreachable=0`. On an unchanged workstation, the target is also `changed=0` on the second run. Confirm the log includes `cuda available: True` and TFLOPS results. Logs are ignored by Git.

## Repository layout

- [playbooks/](playbooks/) contains the installation profiles and their variables.
- [roles/](roles/) contains Ansible tasks grouped by component.
- [cuda-performance-tests/](cuda-performance-tests/) contains GPU diagnostics and FP32 and FP16 benchmarks.

## Key variables

The site playbooks define the workstation versions. Only `site-cuda.yml` runs the NVIDIA role.

| Variable | Default | Description |
|---|---|---|
| `dev_user` | `sampo` | Target user account |
| `python_version` | `3.11.13` | pyenv-managed Python version |
| `java_version` | `21.0.11-tem` | SDKMAN Java version |
| `gradle_version` | `9.5.0` | SDKMAN Gradle version |
| `groovy_version` | `4.0.31` | SDKMAN Groovy version |
| `cursor_path` | `/opt/cursor.AppImage` | Cursor IDE install path |
| `nvidia_cuda_manage_driver` | `true` in cuda playbook | Install the NVIDIA driver |
| `nvidia_cuda_install_toolkit` | `true` in cuda playbook | Install CUDA Toolkit |
| `nvidia_cuda_validate` | `true` | Run `nvidia-smi` check |
| `nvidia_cuda_driver_package` | `nvidia-driver-595-open` | Driver package name |

## What each role does

**base** — installs core CLI tools (`ripgrep`, `fd`, `bat`, `fzf`, `jq`, `tree`, `ncdu`, `tealdeer`, `vim`, etc.), `zram-config`, `gedit`, `gnome-tweaks`, and the ChatGPT desktop snap.

**user** — creates `~/dev`, `~/bin`, `~/tmp`, `~/.bashrc.d`, configures global git settings, sets up Starship prompt, and installs tealdeer with auto-update.

**docker** — installs Docker CE from the official Docker repo, enables the service, and adds `dev_user` to the `docker` group. Requires logout/login to take effect.

**devtools** — installs `tmux`, `httpie`, `lazygit`, VS Code (snap, classic), VS Code extensions (GitHub Copilot, Claude Dev), Sublime Text, and Cursor IDE (AppImage downloaded from the Cursor API).

**extras** — installs Spotify and sets the GNOME light and dark wallpapers only when their URIs differ.

**jvm** — installs SDKMAN for the user and uses it to install Java, Gradle, and Groovy at the pinned versions.

**nvidia_cuda** — conditionally installs the NVIDIA driver and CUDA Toolkit, writes CUDA env vars to `/etc/profile.d/cuda.sh`, and validates the install with `nvidia-smi` and `nvcc`.

**python_ai** — installs pyenv and uv for the user, installs Python 3.11, creates an AI sandbox venv at `~/dev/ai-sandbox/.venv`, and installs PyTorch (CUDA 12.8 wheel), ultralytics, scikit-learn, opencv, numpy, pandas, matplotlib, and JupyterLab.

**security** — installs Bitwarden desktop via snap.

**node_web** — installs nvm for the user, installs Node.js LTS, and installs pnpm globally.

**media** — installs multimedia applications and codecs, replaces the OBS snap with the PPA package and configures v4l2loopback. The role verifies the OBS signing key fingerprint, installs a binary keyring and switches the APT source before removing the old ASCII key.

## Version selection

The CUDA profile requests `nvidia-driver-595-open` and the unversioned `cuda-toolkit` package. Both use `state: present`. APT selects available candidates on first installation. Rerunning the playbook does not request an upgrade of installed packages.

The AI role checks the installation marker and imports PyTorch before skipping package installation. The cu128 wheel index selects the CUDA build family. The PyTorch release is unpinned. See the [tested configuration](CHANGELOG.md#verification) for the driver, Toolkit and PyTorch versions observed together.

## Running individual parts

Install the Galaxy requirements first if you have not run either bootstrap script. The standalone driver playbook targets the inventory name `workstation`. Use a local connection to provision this machine.

```bash
ansible-galaxy collection install -r requirements.yml
sudo ansible-playbook -i workstation, -c local playbooks/nvidia-rtx5070-ubuntu2604.yml
```

The standard playbook supports role tags. For example, to run just the media role on an existing workstation, use the following command.

```bash
sudo ansible-playbook -i localhost, -c local playbooks/site.yml --tags media
```

To keep an existing driver or Toolkit installation, choose the relevant override. The CUDA profile still runs the GPU benchmarks and requires a working driver and compiler.

```bash
sudo ansible-playbook -i localhost, -c local playbooks/site-cuda.yml -e '{"nvidia_cuda_manage_driver": false}'
sudo ansible-playbook -i localhost, -c local playbooks/site-cuda.yml -e '{"nvidia_cuda_install_toolkit": false}'
```

## Validation

Run the GPU checks as the target user. The benchmark script defaults to `~/dev/ai-sandbox/.venv/bin/python`. Set `AI_PYTHON` to override the interpreter.

```bash
nvidia-smi
/usr/local/cuda/bin/nvcc --version
bash cuda-performance-tests/cuda-tests.sh
```

The driver reports its CUDA support level, `nvcc` reports the installed Toolkit version and `torch.version.cuda` identifies the PyTorch build. These values can differ.

After logging out and back in for Docker group membership and shell settings, check the other tools.

```bash
docker run --rm hello-world
node --version && npm --version
java --version
```
