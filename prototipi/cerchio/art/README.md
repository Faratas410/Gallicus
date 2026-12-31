# Cerchio original art — first authored pass

- `player.png`: original ImageGen, 31 December 2026; 1254x1254 RGBA, nine key poses.
- `bruno.png`: original ImageGen, 31 December 2026; 1254x1254 RGBA, nine key poses.
- `mulino.png`: original ImageGen, 31 December 2026; 1672x941 RGB, empty illustrated arena floor and stands.

The runtime assigns player and Bruno art only to those two identities. Other rivals and Porto retain their distinct existing art; this is not a full six-rival art pass. All nine source rects and opaque planted-foot anchors were measured from the exact original sheets, in absolute source pixels, with safe unequal cell boundaries. Pose order: idle, run A, run B, windup, charge, dodge, recoil, sing, win. The source rig has no separate player windup and no recovery key pose; the runtime uses only valid state-driven poses. There are no generated interpolated motion frames.

No existing physics, save fields, audio, or external reference art have been changed. Filtering is linear; art is not a claim of renderer multisample antialiasing. A reduced-motion toggle is session-only. The authentic chalk/ring projection remains the original rules geometry.

Original byte SHA-256:
- player: d2e319713280ee3b52c6d5c342941e789502378876930ca7298325c329ad7a9c
- Bruno: e044f71d96f3018ed7ad21daca5bf98fa86fd7cf28b45889d97dfc93f965ac4c
- Mulino: 7c911259892d0aa8bae1fe034b1a45e453d1709ebac69081bb52dc286bf9e4ff
