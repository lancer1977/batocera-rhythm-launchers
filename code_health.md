# Code Health

## 2026-12-18 - Look for Trouble

<!-- generated-by: llm-quality-scan -->

- repo: `lancer1977/batocera-rhythm-launchers`
- path: `lancer1977/batocera-rhythm-launchers`
- branch: `dev`
- trigger: scheduled
- reviewed_at_utc: 2026-12-18T08:49:46Z
- reviewed_from: `8a7033ed8848556dfb214fbe778cc1bc17dcd754`
- validation_commands:
  - `ruff check --select E9,F63,F7,F811,F821,F823,B,ASYNC,S110,S112,S324,S602,S605`
  - `shellcheck -f json1 -S warning`
- next_review_at: 2027-01-01T00:00:00Z

### code issues

- active:
  - LQS-ffcd12c1 | medium | subprocess.run() called without timeout | `.mfd/tools/issue_lifecycle.py:152` (`subprocess.run`) | subprocess.run(argv, capture_output=True, text=True, check=False)
  - LQS-f4dae611 | medium | Assignment is only seen by the forked process | `bundles/stepmania-flatpak-launcher/install.sh:43` (`STEPMANIA_FLATPAK_HOME`) | STEPMANIA_FLATPAK_HOME="${STEPMANIA_FLATPAK_HOME:-/userdata/saves/flatpak/data}"
  - LQS-57582ff6 | medium | This expansion will not see the mentioned assignment | `bundles/stepmania-flatpak-launcher/install.sh:44` (`KEYMAPS_PATH`) | KEYMAPS_PATH="${STEPMANIA_KEYMAPS_PATH:-/userdata/saves/flatpak/data/.var/app/com.stepmania.StepMania/.stepmania-5.1/Save/Keymaps.ini}"
  - LQS-c7757af4 | medium | subprocess.run() called without timeout | `rhythm_release_transaction.py:348` (`subprocess.run`) | subprocess.run([fd_path(stage_fd, "extracted", bundle, "install.sh")], cwd=install_dir, check=True, pass_fds=(stage_fd,))
- false_positives: none
- stale:
  - LQS-750790d6 | 2026-12-13T08:30:05Z | not observed at 8a7033ed | verify and close if resolved
- reopened:
  - none
- status: active

### next

- recommended_next_slice: Fix `LQS-ffcd12c1` (subprocess.run() called without timeout) in `.mfd/tools/issue_lifecycle.py:152`
- owner: repository-owner
- follow_up_owner: repository-owner
- next_revisit_date: 2027-01-01
- next_work_picker_offered: housekeeping
- next_work_picker_choice: pending

## 2026-12-06 - Look for Trouble

<!-- generated-by: llm-quality-scan -->
- repo: `lancer1977/batocera-rhythm-launchers`
- path: `lancer1977/batocera-rhythm-launchers`
- branch: `dev`
- trigger: scheduled
- reviewed_at_utc: 2026-12-06T08:43:46Z
- reviewed_from: `da68051b12cfacce5a27f678d99ecb10559be4ad`
- validation_commands:
  - `ruff check --select E9,F63,F7,F811,F821,F823,B,ASYNC,S110,S112,S324,S602,S605`
  - `shellcheck -f json1 -S warning`
- next_review_at: 2026-12-20T00:00:00Z

### code issues

- active:
  - LQS-ffcd12c1 | medium | subprocess.run() called without timeout | `.mfd/tools/issue_lifecycle.py:152` (`subprocess.run`) | subprocess.run(argv, capture_output=True, text=True, check=False)
  - LQS-750790d6 | medium | Assignment is only seen by the forked process | `bundles/stepmania-flatpak-launcher/install.sh:43` (`BUNDLE_ROOT`) | BUNDLE_ROOT="$BUNDLE_ROOT"
  - LQS-57582ff6 | medium | Expansion will not see the mentioned assignment | `bundles/stepmania-flatpak-launcher/install.sh:44` (`KEYMAPS_PATH`) | KEYMAPS_PATH="$STEPMANIA_KEYMAPS_PATH"
  - LQS-c7757af4 | medium | subprocess.run() called without timeout | `rhythm_release_transaction.py:348` (`subprocess.run`) | subprocess.run([...], check=True, pass_fds=(stage_fd,))
- stale:
  - none
- reopened:
  - none
- status: active

### next

- recommended_next_slice: Fix `LQS-ffcd12c1` (subprocess.run() called without timeout) in `.mfd/tools/issue_lifecycle.py:152`
- owner: repository-owner
- follow_up_owner: repository-owner
- next_revisit_date: 2026-12-20
- next_work_picker_offered: housekeeping
- next_work_picker_choice: pending
