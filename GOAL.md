---
goal: "Checksum-verified Batocera launchers for stock StepMania and ITGmania, with a safe song-pack install lifecycle"
status: active
owner: lancer1977
updated: "2026-12-08"
scope: repo
---

# Goal

batocera-rhythm-launchers publishes MIT-licensed, checksum-verified launcher
bundles for running stock StepMania and stock ITGmania on Batocera, plus setup
guidance. It does not contain game engines, songs, media, controller firmware or
a custom Batocera image. The current beta is installed from a GitHub prerelease
by a checksum-verified installer and transaction helper. The song-pack install
lifecycle is the repo's open Phase 4 work.

## Now

- Phase 4 song-pack install, milestone "Phase 4 Song-pack Install":
  [#14](https://github.com/lancer1977/batocera-rhythm-launchers/issues/14)
  preview validated installation plans and
  [#15](https://github.com/lancer1977/batocera-rhythm-launchers/issues/15) apply
  one staged transaction with a rollback receipt.
- Review findings on the transaction work:
  [#20](https://github.com/lancer1977/batocera-rhythm-launchers/issues/20) and
  [#23](https://github.com/lancer1977/batocera-rhythm-launchers/issues/23).

## Done when

- The acceptance criteria in
  [#14](https://github.com/lancer1977/batocera-rhythm-launchers/issues/14) and
  [#15](https://github.com/lancer1977/batocera-rhythm-launchers/issues/15) are met.

## Not now

- Shipping engines, songs, media or a custom Batocera image.
- A remote-scoring service or an engine fork (`docs/rhythm-support-beta.md`).

## References

- [README.md](README.md),
  [docs/rhythm-support-beta.md](docs/rhythm-support-beta.md) and
  [docs/rhythm-song-library-guide.md](docs/rhythm-song-library-guide.md)
- Releases: the `v0.1.0-rhythm-beta.*` prereleases on this repo
