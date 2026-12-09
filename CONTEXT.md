# batocera-rhythm-launchers: durable context

Last updated: 2026-12-08. Keep this file current so the discussion does not
restart from zero. Each session appends to "Decisions" and "Open" rather than
rewriting history.

## What this covers

Launcher bundles for StepMania and ITGmania on Batocera, the release installer
(`install-rhythm-from-release.sh`) and its transaction helper
(`rhythm_release_transaction.py`), and the beta documents in `docs/`. The repo
is public and MIT licensed. Source notes: `README.md`,
`docs/rhythm-support-beta.md`, `.mfd/project.yaml` (integration branch `dev`).
The StepMania hub (`~/projects/stepmania`, local only) lists this repo as the
owner of "Rhythm Phase 4": install preview (#14) and staged apply with a
rollback receipt (#15).

## Repos

| Repo | Where | Role |
| --- | --- | --- |
| batocera-rhythm-launchers | `lancer1977/batocera-rhythm-launchers` | Launchers, installer, release lifecycle |
| StepManiaSongManager | `lancer1977/StepManiaSongManager` | Its issue #33 was a blocker for #14 (closed) |
| stepmania-song-validator | `lancer1977/stepmania-song-validator` | Its issue #15 was a blocker for #14 (closed) |

## Decisions

- 2026-09-14: latest prerelease `v0.1.0-rhythm-beta.7` published (release list).
- 2026-12-08: root `GOAL.md` and `CONTEXT.md` added under repo-docs v1 (workstation-kit#4051).

## Open

- Open PRs at the time of writing: #29 "Land stranded branch review/remaining-20261031" and #32 (nightly code-health scan). #29 may overlap the Phase 4 transaction work in #20; check before starting new work there.
- The README and `docs/rhythm-support-beta.md` cover only the beta installer; neither mentions Phase 4. The Phase 4 goal in `GOAL.md` comes from the milestone and issues #14 and #15.
- The milestone is not named in the `GOAL.md` front matter because the repo's stated purpose (launchers) is wider than that one milestone.
- `status` and `owner` in `GOAL.md` are an advisory first draft; the owner confirms them.
