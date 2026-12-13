# Roadmap

Track planned work here and record completed changes in the [changelog](CHANGELOG.md).
Priorities reflect the risk to a fresh installation or a repeat run.

## High priority

- [ ] **Fix the missing wallpaper destination in the standard profile.**
  [site.yml](playbooks/site.yml) runs the extras role without defining
  `wallpaper_dest`. Give both profiles a shared default based on `dev_home`.
  Verify that light and dark wallpapers apply on the first run and remain
  unchanged on the second.

- [ ] **Make the standard profile work without NVIDIA hardware.**
  [python_ai](roles/python_ai/tasks/main.yml) currently selects the cu128
  package index and probes `nvidia-smi` for both profiles. Select CPU or CUDA
  packages by profile, skip GPU probes on CPU hosts and remove the unused
  NVIDIA settings from `site.yml`. Test a fresh CPU installation and a switch
  between profiles with an existing virtual environment. Check the installed
  PyTorch build as well as whether it imports.

- [ ] **Verify the OBS key migration on the workstation.**
  Isolated tests passed with both observed key header orders. Run
  `./bootstrap.sh` twice on the workstation, saving separate logs. Verify
  that APT accepts the OBS repository, its single source entry references
  `/etc/apt/keyrings/obs-studio.gpg` and the old ASCII key is gone.
  Confirm the second run reports `changed=0`, `failed=0` and `ignored=0`.

## Medium priority

- [ ] **Share workstation configuration.** Move common user settings, paths
  and software versions out of the two site playbooks. Document profile
  overrides and check the effective values for each entry point.
- [ ] **Align role tags.** Add matching tags to
  [site-cuda.yml](playbooks/site-cuda.yml). Compare both profiles with
  `--list-tags` and verify that selective runs respect GPU test dependencies.
- [ ] **Reuse the NVIDIA role in the [standalone installer](playbooks/nvidia-rtx5070-ubuntu2604.yml).**
  Preserve the Ubuntu version check and driver prerequisites. Document the
  inventory and privilege requirements. Ensure driver-only mode leaves
  Toolkit settings untouched and an explicit Toolkit option installs it.
- [ ] **Define a version policy.** Decide whether to pin the Toolkit series.
  Document how to update and test the driver series, Toolkit, Python and
  PyTorch build together. Record the known working combination from the
  [changelog](CHANGELOG.md) as a baseline.

## Future ideas

- [ ] Add a driver-plus-Toolkit installation profile if GPU-only provisioning
  is needed independently of the desktop roles.
- [ ] Run Ansible lint and syntax checks for every playbook in GitHub Actions.
- [ ] Add Molecule tests for repeat runs, OBS key rotation and invalid keys.
- [ ] Save per-run bootstrap logs automatically and preserve the exit code
  when piping output through `tee`.
- [ ] Generate a post-installation report with installed versions, skipped
  checks and any required reboot.
- [ ] Track GPU performance across comparable runs on the same hardware.
  Record dtype, matrix size and software versions alongside each result.

## Completed

- [x] Make GNOME wallpaper updates idempotent.
- [x] Handle pending NVIDIA driver updates and defer GPU tests until reboot.
- [x] Validate CUDA using the AI virtual environment and propagate failures.
- [x] Fix CUDA compiler discovery and GPU diagnostics.
- [x] Resolve Ansible fact injection and interpreter warnings.
- [x] Implement and test OBS key normalization in isolation.
