# Changelog

This log begins with the workstation fixes after `7a77534`.
See the [roadmap](ROADMAP.md) for planned work and outstanding verification.

## Unreleased

### Changed

- `1a2ba10` The media role checks the OBS PPA signing key fingerprint and
  installs a binary keyring. It updates the APT source before removing the
  old ASCII key. Reordering the ASCII headers no longer triggers a rewrite.
- `54f90cf` Git now allows `TODO.md` to be tracked.

### Fixed

- `ae71f1f` GNOME wallpaper tasks now update only the light or dark setting
  whose URI differs from the requested value.
- `12c7108` When a managed NVIDIA driver reports an NVML version mismatch
  and the loaded and installed kernel modules differ, setup defers GPU
  tests and requests a reboot. Rerun `./bootstrap.sh` after reboot.
- `a9f8197` AI setup checks that PyTorch imports before trusting the install
  marker. CUDA benchmarks use the development user's virtual environment,
  resolve the script path independently of the working directory and
  propagate test failures to Ansible.
- `7d339f4` CUDA setup defines `CUDA_HOME`. Diagnostics find `nvcc` in
  non-interactive sessions and use supported GPU query fields.
- `deee519` Ansible uses `ansible_facts` for architecture and user lookups
  and selects `/usr/bin/python3` for system tasks.

### Verification

Two workstation runs before the OBS migration passed CUDA validation on a
GeForce RTX 5070 with driver 595.112.07, Toolkit 13.1.115 and PyTorch
2.11.0+cu128. Both runs reported zero failed tasks. The second run changed
only the OBS signing key.

After the OBS fix, five isolated repeat runs reported zero changes.
Tests also rejected unexpected and additional keys. Full workstation
verification of the migration remains open.
