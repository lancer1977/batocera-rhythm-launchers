# Code Health

## 2026-12-27 - Look for Trouble

<!-- generated-by: llm-quality-scan -->

- repo: `lancer1977/batocera-rhythm-launchers`
- path: `lancer1977/batocera-rhythm-launchers`
- branch: `dev`
- trigger: scheduled
- reviewed_at_utc: 2026-12-27T08:35:48Z
- reviewed_from: `664c87fe1b616434ec28da5d01939b09910034a3`
- validation_commands:
  - `ruff check --select E9,F63,F7,F811,F821,F823,B,ASYNC,S110,S112,S324,S602,S605`
  - `shellcheck -f json1 -S warning`
- next_review_at: 2027-01-10T00:00:00Z

### code issues

- active:
  - LQS-ffcd12c1 | medium | subprocess.run() called without timeout | `.mfd/tools/issue_lifecycle.py:152` (`subprocess.run`) | subprocess.run(argv, capture_output=True, text=True, check=False)
  - LQS-57582ff6 | medium | Expansion will not see the mentioned assignment | `bundles/stepmania-flatpak-launcher/install.sh:44` (`KEYMAPS_PATH`) | KEYMAPS_PATH="${STEPMANIA_KEYMAPS_PATH:-/userdata/saves/flatpak/data/.var/app/com.stepmania.StepMania/.stepmania-5.1/Save/Keymaps.ini}"
  - LQS-9be67773 | medium | subprocess.run() called without timeout | `rhythm_pack_preview.py:78` (`subprocess.run`) | subprocess.run([sys.executable, "-I", "-B", "-c", code, str(package_source), str(source)], capture_output=True, text=True, check=False)
  - LQS-c7757af4 | medium | subprocess.run() called without timeout | `rhythm_release_transaction.py:348` (`subprocess.run`) | subprocess.run([fd_path(stage_fd, "extracted", bundle, "install.sh")], cwd=install_dir, check=True, pass_fds=(stage_fd,))
  - LQS-0598abff | medium | Empty except block | `rhythm_pack_preview.py:216` (`inventory = {}`) | except (OSError, ValueError, AttributeError):
  - LQS-082bca6e | medium | Empty catch block | `rhythm_pack_transaction.py:553` (`# Either removal finished, or the pack was never`) | except (FileNotFoundError, NotADirectoryError):
  - LQS-0d899638 | medium | Empty catch block | `rhythm_pack_transaction.py:221` (`fail`) | except OSError:
  - LQS-13367155 | medium | Potential exception handling failure | `rhythm_pack_preview.py:345` (`validator.update`) | validator.update(status="PASS" if live_report["ok"] else "FAIL", ...)
  - LQS-222cc33d | medium | Empty except block | `rhythm_pack_transaction.py:402` (`except OSError:`) | The except block catches OSError but does not handle it or rethrow it.
  - LQS-4a1a47ca | medium | Empty except block | `rhythm_pack_transaction.py:356` (`return False, ["unsupported-tree-entry"]`) | The except block catches OSError but does not handle it or rethrow it.
  - LQS-4a457cc5 | medium | OSError not handled gracefully | `rhythm_pack_preview.py:466` (`OSError`) | except OSError:
  - LQS-4a5af506 | medium | Potential error handling issue | `rhythm_pack_transaction.py:887` (`result.get`) | The return value for a rollback conflict is not clearly defined.
  - LQS-63818bae | medium | Empty catch block | `rhythm_pack_transaction.py:154` (`RuntimeError`) | except (OSError, ValueError) as exc:
  - LQS-844e3f4f | medium | Resource leak: 'parent' is closed but not used in the outer scope. | `rhythm_pack_transaction.py:412` (`parent`) | os.close(parent)
  - LQS-898c0a98 | medium | Empty catch block | `rhythm_pack_transaction.py:565` (`keep`) | except OSError:
  - LQS-da67e07b | medium | Potential misleading comparison | `rhythm_pack_transaction.py:302` (`ownership.get`) | The comparison checks if the stage_identity output is not equal to a dictionary constructed from ownership values.
- false_positives: none
- stale:
  - LQS-12ebc5a5 | 2026-12-24T08:30:07Z | not observed at 664c87fe | verify and close if resolved
  - LQS-6499fdbe | 2026-12-24T08:30:07Z | not observed at 664c87fe | verify and close if resolved
  - LQS-750790d6 | 2026-12-25T08:30:01Z | not observed at 664c87fe | verify and close if resolved
  - LQS-c3764454 | 2026-12-24T08:30:07Z | not observed at 664c87fe | verify and close if resolved
  - LQS-d0eb4651 | 2026-12-24T08:30:07Z | not observed at 664c87fe | verify and close if resolved
  - LQS-eadb4e21 | 2026-12-24T08:30:07Z | not observed at 664c87fe | verify and close if resolved
- reopened:
  - LQS-f4dae611 | medium | Assignment is only seen by the forked process | `bundles/stepmania-flatpak-launcher/install.sh:43` (`STEPMANIA_FLATPAK_HOME`) | STEPMANIA_FLATPAK_HOME="${STEPMANIA_FLATPAK_HOME:-/userdata/saves/flatpak/data}"
- status: active

### next

- recommended_next_slice: Fix `LQS-f4dae611` (Assignment is only seen by the forked process) in `bundles/stepmania-flatpak-launcher/install.sh:43`
- owner: repository-owner
- follow_up_owner: repository-owner
- next_revisit_date: 2027-01-10
- next_work_picker_offered: housekeeping
- next_work_picker_choice: pending

## 2026-12-25 - Look for Trouble

<!-- generated-by: llm-quality-scan -->

- repo: `lancer1977/batocera-rhythm-launchers`
- path: `lancer1977/batocera-rhythm-launchers`
- branch: `dev`
- trigger: scheduled
- reviewed_at_utc: 2026-12-25T08:36:27Z
- reviewed_from: `9e07f03303f6026fb46dd2a0a911440e6bc141fc`
- validation_commands:
  - `ruff check --select E9,F63,F7,F811,F821,F823,B,ASYNC,S110,S112,S324,S602,S605`
  - `shellcheck -f json1 -S warning`
- next_review_at: 2027-01-08T00:00:00Z

### code issues

- active:
  - LQS-ffcd12c1 | medium | subprocess.run() called without timeout | `.mfd/tools/issue_lifecycle.py:152` (`subprocess.run`) | subprocess.run(argv, capture_output=True, text=True, check=False)
  - LQS-750790d6 | medium | Assignment is only seen by the forked process | `bundles/stepmania-flatpak-launcher/install.sh:43` (`BUNDLE_ROOT`) | BUNDLE_ROOT="$BUNDLE_ROOT"
  - LQS-57582ff6 | medium | Expansion will not see the mentioned assignment | `bundles/stepmania-flatpak-launcher/install.sh:44` (`KEYMAPS_PATH`) | KEYMAPS_PATH="$STEPMANIA_KEYMAPS_PATH"
  - LQS-9be67773 | medium | subprocess.run() called without timeout | `rhythm_pack_preview.py:78` (`subprocess.run`) | subprocess.run([sys.executable, "-I", "-B", "-c", code, str(package_source), str(source)], capture_output=True, text=True, check=False)
  - LQS-63818bae | medium | Empty catch block | `rhythm_pack_transaction.py:154` (`RuntimeError`) | except (OSError, ValueError) as exc:
  - LQS-0d899638 | medium | Empty catch block | `rhythm_pack_transaction.py:221` (`fail`) | except OSError:
  - LQS-da67e07b | medium | Potential misleading comparison | `rhythm_pack_transaction.py:302` (`ownership.get`) | The comparison checks if the stage_identity output is not equal to a dictionary constructed from ownership values.
  - LQS-4a1a47ca | medium | Empty except block | `rhythm_pack_transaction.py:356` (`return False, ["unsupported-tree-entry"]`) | The except block catches OSError but does not handle it or rethrow it.
  - LQS-222cc33d | medium | Empty except block | `rhythm_pack_transaction.py:402` (`except OSError:`) | The except block catches OSError but does not handle it or rethrow it.
  - LQS-844e3f4f | medium | Resource leak: 'parent' is closed but not used in the outer scope. | `rhythm_pack_transaction.py:412` (`parent`) | os.close(parent)
  - LQS-082bca6e | medium | Empty catch block | `rhythm_pack_transaction.py:553` (`# Either removal finished, or the pack was never`) | except (FileNotFoundError, NotADirectoryError):
  - LQS-898c0a98 | medium | Empty catch block | `rhythm_pack_transaction.py:565` (`keep`) | except OSError:
  - LQS-4a5af506 | medium | Potential error handling issue | `rhythm_pack_transaction.py:887` (`result.get`) | The return value for a rollback conflict is not clearly defined.
  - LQS-c7757af4 | medium | subprocess.run() called without timeout | `rhythm_release_transaction.py:348` (`subprocess.run`) | subprocess.run([...], cwd=install_dir, check=True, pass_fds=(stage_fd,))
  - LQS-0598abff | medium | Empty except block | `rhythm_pack_preview.py:216` (`inventory = {}`) | except (OSError, ValueError, AttributeError):
  - LQS-13367155 | medium | Potential exception handling failure | `rhythm_pack_preview.py:345` (`validator.update`) | validator.update(status="PASS" if live_report["ok"] else "FAIL", ...)
  - LQS-4a457cc5 | medium | OSError not handled gracefully | `rhythm_pack_preview.py:466` (`OSError`) | except OSError:
- false_positives: none
- stale:
  - LQS-12ebc5a5 | 2026-12-24T08:30:07Z | not observed at 9e07f033 | verify and close if resolved
  - LQS-6499fdbe | 2026-12-24T08:30:07Z | not observed at 9e07f033 | verify and close if resolved
  - LQS-c3764454 | 2026-12-24T08:30:07Z | not observed at 9e07f033 | verify and close if resolved
  - LQS-d0eb4651 | 2026-12-24T08:30:07Z | not observed at 9e07f033 | verify and close if resolved
  - LQS-eadb4e21 | 2026-12-24T08:30:07Z | not observed at 9e07f033 | verify and close if resolved
  - LQS-f4dae611 | 2026-12-18T08:30:09Z | not observed at 9e07f033 | verify and close if resolved
- reopened:
  - none
- status: active

### next

- recommended_next_slice: Fix `LQS-ffcd12c1` (subprocess.run() called without timeout) in `.mfd/tools/issue_lifecycle.py:152`
- owner: repository-owner
- follow_up_owner: repository-owner
- next_revisit_date: 2027-01-08
- next_work_picker_offered: housekeeping
- next_work_picker_choice: pending

## 2026-12-24 - Look for Trouble

<!-- generated-by: llm-quality-scan -->

- repo: `lancer1977/batocera-rhythm-launchers`
- path: `lancer1977/batocera-rhythm-launchers`
- branch: `dev`
- trigger: scheduled
- reviewed_at_utc: 2026-12-24T08:43:05Z
- reviewed_from: `2e0857850e92beb0cc957013fbe5902e7ed4fc79`
- validation_commands:
  - `ruff check --select E9,F63,F7,F811,F821,F823,B,ASYNC,S110,S112,S324,S602,S605`
  - `shellcheck -f json1 -S warning`
- next_review_at: 2027-01-07T00:00:00Z

### code issues

- active:
  - LQS-ffcd12c1 | medium | subprocess.run() called without timeout | `.mfd/tools/issue_lifecycle.py:152` (`subprocess.run`) | subprocess.run(argv, capture_output=True, text=True, check=False)
  - LQS-57582ff6 | medium | Expansion will not see the mentioned assignment | `bundles/stepmania-flatpak-launcher/install.sh:44` (`KEYMAPS_PATH`) | KEYMAPS_PATH="$STEPMANIA_KEYMAPS_PATH"
  - LQS-9be67773 | medium | subprocess.run() called without timeout | `rhythm_pack_preview.py:78` (`subprocess.run`) | subprocess.run([sys.executable, "-I", "-B", "-c", code, str(package_source), str(source)], capture_output=True, text=True, check=False)
  - LQS-0598abff | medium | Empty except block | `rhythm_pack_preview.py:216` (`inventory = {}`) | except (OSError, ValueError, AttributeError):
  - LQS-13367155 | medium | Potential exception handling failure | `rhythm_pack_preview.py:345` (`validator.update`) | validator.update(status="PASS" if live_report["ok"] else "FAIL", ...)
  - LQS-4a457cc5 | medium | OSError not handled gracefully | `rhythm_pack_preview.py:466` (`OSError`) | except OSError:
  - LQS-eadb4e21 | medium | Error handling is too broad | `rhythm_pack_transaction.py:154` (`RuntimeError`) | raise RuntimeError("receipt unavailable or invalid") from exc
  - LQS-d0eb4651 | medium | Error handling is too broad | `rhythm_pack_transaction.py:177` (`fail`) | fail("receipt unavailable or invalid")
  - LQS-6499fdbe | medium | Inefficient comparison | `rhythm_pack_transaction.py:300` (`isinstance`) | The comparison is inefficient as it creates new dictionaries on each iteration.
  - LQS-c3764454 | medium | Resource leak | `rhythm_pack_transaction.py:355` (`return False, ["unsupported-tree-entry"]`) | The function does not handle the OSError properly, which could lead to a resource leak.
  - LQS-12ebc5a5 | medium | Resource leak | `rhythm_pack_transaction.py:402` (`return ["unsupported-tree-entry"]`) | The function does not handle the OSError properly, which could lead to a resource leak.
  - LQS-c7757af4 | medium | subprocess.run() called without timeout | `rhythm_release_transaction.py:348` (`subprocess.run`) | subprocess.run([fd_path(stage_fd, "extracted", bundle, "install.sh")], cwd=install_dir, check=True, pass_fds=(stage_fd,))
- false_positives: none
- stale:
  - LQS-f4dae611 | 2026-12-18T08:30:09Z | not observed at 2e085785 | verify and close if resolved
- reopened:
  - LQS-750790d6 | medium | Assignment is only seen by the forked process | `bundles/stepmania-flatpak-launcher/install.sh:43` (`BUNDLE_ROOT`) | BUNDLE_ROOT="$BUNDLE_ROOT"
- status: active

### next

- recommended_next_slice: Fix `LQS-750790d6` (Assignment is only seen by the forked process) in `bundles/stepmania-flatpak-launcher/install.sh:43`
- owner: repository-owner
- follow_up_owner: repository-owner
- next_revisit_date: 2027-01-07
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
