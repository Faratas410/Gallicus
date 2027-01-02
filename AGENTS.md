# Agent Rules (Repository-Local)

## Standard produttivo condiviso v1

Policy canonica nel repo Faratas410/GameForge-Tool: AGENTS.md, docs/CONTRATTO_PRODUZIONE.md, PlaytestStudio/production_guard.py, revisione approvata. Il [profilo locale](docs/production-adapter.json) contiene riferimenti del titolo, non è un incarico attivo. Prima di ogni dispatch verifica remoto autorizzato e base esatta, dichiara contratto gameforge_production_contract v1, percorsi minimi e disgiunti, ruoli e quote; nessuna azione esterna o spesa implicita. Il mandato governa l'ambito; diritti, salvataggi, autorizzazioni e regole locali più restrittive sono vincolanti. Il perimetro 2D/2.5D GameForge non si estende automaticamente a questo gioco.

Sorgente, runtime, native, visual, human distinti; mock/concept non sono runtime. Catture solo del gioco, con consenso e slot idoneo, stessa inquadratura e profilo isolato; niente registrazione, desktop o profili privati. Asset originali o licenza verificata e impronta; Poly Haven CC0 preferito, Mixamo non open-source: niente raw redistribuzione né uso per AI training/test, diritti incerti HOLD. Effetti e colonne sonore generati originali solo con Astra e Sound; registrazioni autorizzate con provenienza, niente sostituzione procedurale. Una consegna conserva salvataggi, rollback e un solo launcher; pubblicazione distinta; non dichiarare PASS per gate mancanti. Nessuna nuova esecuzione sotto 10 GiB liberi; non cancellare per anzianità.

These rules apply to all coding agents working in this repository.

## Project Operating Contract

- Official project: Gallicus 2.0.
- Stack: Godot 4.7.2, GDScript, Python CI helpers.
- Active authorized direction: Cerchio dei galli, separate fictional toy arcade project at prototipi/cerchio, GIOCA_CERCHIO.cmd. The older finite ritual campaign ending in the Absence of Register is preserved separately, not the current active direction.
- Release surface: Windows x64 in Italian, English, and Spanish; Linux is the canonical CI surface.
- Distribution target: Steam publication; follow `docs/steam_release.md` without treating local export or product signoff as publication.
- Development progress is tracked through named roadmap stages, not intermediate product versions.
- Within the legacy campaign, RunManager owns flow, GameEvents the event bus, and UI is reactive. Cerchio retains its own albo/cortile state and separate save; do not merge authorities or profiles.
- Core gameplay, phase ownership, save flow, signal contracts, and canon rules may not be changed during documentation-only work.

## Cerchio Contract And Checks

- READY ignores only axes still held from the previous screen. A new axis, the opposite direction or a fresh press works at once. The active stake stays visible as text, and the result reports a withdrawn or broken promise.
- FEINT, REAIM and LOCK keep distinct poses, readable without sound. The result card must not cover the roosters.
- `user://mulino.cfg` belongs to Cerchio only. Never read or write campaign saves from it.
- After a change in `prototipi/cerchio`, run both checks with an isolated profile:
  - `godot --headless --path prototipi/cerchio --script res://verifica.gd` expects `CERCHIO failures=0`.
  - `godot --headless --path prototipi/cerchio --script res://test_roster.gd` expects `fails: 0`.
- Changes to layout or poses also need native captures at the affected sizes.
- **PASS:** exit 0, the expected line, no script error in the log. **FAIL:** any other result; do not change thresholds or fixtures to clear it. **HOLD:** the required evidence is missing. Physical pad, listening, performance, Porto and human comprehension stay HOLD until tested.
- Campaign checks in `docs/testing.md` do not certify Cerchio, and the reverse.

## Local Delivery Workflow

- Agents must leave completed and verified changes in the local working tree by default.
- Agents normally use an isolated exact-base candidate for a task; do not edit the live local main or create/switch refs unless explicitly authorized.
- Agents must not create commits, push any ref, open pull requests, mark pull requests ready, or merge them unless the user explicitly requests that specific action.
- The user or explicitly authorized operator reviews and publishes the exact verified change. No implicit commit/push.
- Final handoff must list the changed files and the verification performed.

## Documentation Operating System

- Start from `docs/README.md` before changing project docs.
- Use `docs/development_plan.md` for current roadmap and next operational step.
- Use `docs/development_workflow.md` for the Astra development cycle and evidence handoff.
- Use `docs/testing.md` for local/CI/manual acceptance gates.
- Use `docs/code_quality.md` before touching runtime code.
- Use the domain document that matches the change: design, content, data, layout, asset, art direction, release, or playtest.
- Canon files remain authoritative. Operating docs guide work but must not redefine canon.
- Player-facing gameplay features must use `docs/object_grammar.md` before layout or CTA design.
- Any feature patch must update the relevant operating doc or canon owner when it changes a rule, workflow, data shape, UI behavior, asset path, or release criterion.

## Astra Development Workflow

- Reference development model: GPT-6 Astra (`gpt-6-astra`). Respect the user's explicit model and effort selection; do not silently substitute models or alter app settings.
- Complete bounded, authorized packages through diagnosis, implementation, relevant checks, and local handoff. Use one responsible agent; delegate only when explicitly requested.
- Preserve pre-existing local changes. Tie evidence to the actual candidate: commit, dirty state, and export manifest/hash where relevant.
- Distinguish local verification, canonical Linux signoff, human playtest acceptance, and Steam publication. Model output and automated smoke cannot substitute for required human sessions.
- Prepare reviewable Steam deliverables within scope; payments, uploads, submissions, public changes, and release require authorization for that action. The roadmap itself grants none.

## Documentation-Only Patch Rule

- Documentation-only work may edit AGENTS.md, the project-local CLAUDE.md shim, docs/** and root status/checklist markdown.
- It must not edit `scripts/**`, `scenes/**`, `assets/**`, `data/**`, `.github/**`, or `project.godot`.
- It must finish with docs reference validation and mojibake scan.

## Mojibake Policy (Non-Negotiable)

- Mojibake characters/sequences are forbidden in source and docs.
- Common forbidden patterns include (not exhaustive): U+00C3, U+00C2, U+FFFD, and malformed UTF-8 quote/dash sequences.
- Do not introduce malformed encoding in any patch.

## Mandatory Correction Rule

- If an agent introduces mojibake in a patch, it must be fixed in the same patch before completion.
- If mojibake is found in touched files during work, fix it before closing the task.
- Do not leave known mojibake as follow-up.

## Verification Before Finalizing

- Select local automated checks from the changed behavior and its real
  dependencies, not the filename alone. Run the focused contract and the
  smallest relevant integration path; combine checks for mixed changes.
- Use the mapping and escalation rules in `docs/testing.md`. A routine patch
  does not require the full playbook or a complete campaign by default. Keep
  the existing checkpoint, CI, release and human-acceptance gates intact.
- Record what was run, what was not run and why; do not report focused local
  checks as full CI or release signoff. Retest after changes that invalidate
  prior evidence, and broaden on failure or unresolved cross-domain risk.
- Run a repository scan for mojibake markers on text files before final response.
- Suggested command:
  - `rg -n -P "\\x{00C3}|\\x{00C2}|\\x{FFFD}" .`
- If matches are real encoding errors, correct them and re-run the scan until clean.

<!-- gameforge-session-v1 -->
## Task completion and temporary files

- Open work never expires. A pause, crash, restart, inactivity, disk pressure, agent change, end of chat or passing test does not authorize cleanup. When uncertain, retain everything. Include the session ID and resume point in the handoff.
- Isolate temporary attempts per task. When available, run the local GameForge launcher (`..\GameForge Tool\gameforge.cmd`) from the repository root with "apri-sessione". Place each attempt under "temporanei/NAME" in the returned directory. Use "elenca-sessioni" for discovery and "pausa" or "riprendi" with "-Sessione ID" to pause or resume. There is no time or attempt limit. If unavailable or a different location is needed, continue working and track artifacts separately.
- Only after verified task completion, with no pending review or running job, record findings and preserve useful evidence. Register only your own superseded, reproducible attempts with "registra -Sessione ID -Tentativo NAME". Review "finalizza -Sessione ID", then add "-Applica -Risultato OUTCOME" to close. Verify final outputs and report recovered space and leftovers. If cleanup fails, retain data and report it without blocking delivery.
- Preserve sources, original assets, saves, required evidence, archives, tools, checkpoints, deliverables, tracked files, .keep, existing or shared data and parallel work. Follow stricter project rules. Never delete in bulk or based on age.
<!-- /gameforge-session-v1 -->
