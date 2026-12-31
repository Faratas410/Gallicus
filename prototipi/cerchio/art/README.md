# Cerchio original art — full roster key-pose pass

Original ImageGen art produced 31 December 2026: six rival stages, player, two arenas. Each RGBA character sheet is 1254x1254, nine authored key poses; the two RGB plates are 1672x941. The returning Cincia is the same purple/lilac identity, with a matching sailor cap. Each original sheet has unique measured absolute source rectangles and planted-foot pivots. Pose regions are high-alpha bounded with safe unequal cell separations and four-pixel padding where available. No generated in-between motion is represented as full animation.

Pose order: idle, run A, run B, windup, charge, dodge, recoil, sing, win. The source rig has no separate player windup and no recovery key pose; runtime selects valid gameplay states. Player and Bruno retain the previously verified direct asset paths; five remaining identities use fixed paths and strict manifest validation once at scene load. Missing or invalid data fails closed to previous rendering rather than a broken project. Both authored arena plates preserve the original authoritative chalk and ring projection; no geometry, rules, audio, save fields or settings changed. Filtering is linear; no claim of renderer multisample antialiasing. Reduced motion is session-only.

Source SHA-256:
- player: d2e319713280ee3b52c6d5c342941e789502378876930ca7298325c329ad7a9c
- Bruno: e044f71d96f3018ed7ad21daca5bf98fa86fd7cf28b45889d97dfc93f965ac4c
- Mulino: 7c911259892d0aa8bae1fe034b1a45e453d1709ebac69081bb52dc286bf9e4ff
- Cincia: ae7663ba33d72021449c2bb963e40c0e8ffc0f1a912baa6ccf42f883c40754a1
- Il Moro: d891379c91d0132136d697ed5884710ac6dd4e826685ac3ff4c6d7bf304d0fe7
- Randa: f2bace98b9e12c73de8816c587929774d20a74c775886a0c1e03ae2aa52c9bb4
- Cincia Porto: cfd534295695e3fcfb3ac5d4898d1d0c7e56cc3cc0e46b4d84889b84b5e96752
- Faro: fad03cff0ccb6da227e461edafe61aee1fb2c72a99dfc99b2235ae646389ba98
- Porto: ee36e55d9d279d5c486247a20790aafa6997b698e46ac9d1d6ea068d504aa3f4

Runtime source, semantic input routes and all actual pose rectangles are independently verified; artistic human playtest, continuous animation and performance benchmark remain distinct gates.
