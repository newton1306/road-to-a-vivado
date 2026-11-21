# AGENTS.md — Road to A (Nexys A7-100T, VGA 640x480@60Hz)

## Canonical rules
- Spec source of truth: `docs/for-agent-brief/game_brief_implement.md` (READ-ONLY). Never edit/rename/delete anything under `docs/for-agent-brief/`.
- ALL memory lives in repo files. Update STATE.md, TASKS.md, DECISIONS.md, docs/CONTROLS.md as you go. Never rely on chat.
- NEVER ask questions or wait for confirmation. Decide, log in DECISIONS.md, continue.
- FLASH-FIRST: keep `top` synthesizable with a consistent XDC at every milestone.
- Verilog-2001 only, single 25 MHz domain, fully synchronous, no latches, no extra clocks (tick_gen enable). TICK_CYCLES=10 in sim.
- Only `game_ctrl` changes game state. Video and 7-seg only READ state.
- Hand-written sources ONLY in rtl/, tb/, constraints/, scripts/, docs/ (docs/ but never for_agent_brief/).
- Never touch Vivado-generated files (.xpr, .srcs/, .runs/, .cache/, .gen/, .sim/, .ip_user_files/).
- Every module has tb/tb_<module>.v printing `PASS <module>` / `FAIL <module>: reason`.
- Only claim success for things actually run THIS session. Otherwise write NOT VERIFIED.
- After each milestone: full suite, git tag flash-m<N>, try `vivado` build if available, send [FLASH].
- Lint/typecheck equivalent = `scripts/run_tests.sh`; run it after every change.

## OUTPUT DISCIPLINE (copy verbatim — overrides default chattiness)
- Chat messages: max ~5 lines. No recaps, no plans, no restating files, no code or file contents in chat, no long tool/test output (tests print only PASS/FAIL lines; show only failing lines).
- Do the work silently. Put details in files (STATE.md, DECISIONS.md, docs/CONTROLS.md), not in chat.
- Speak to me ONLY for these four cases, with a one-line tag:
  1. [CONTROL] any physical control/pin usage that differs from the spec or is newly added or changed (button, switch, LED, Pmod, joystick, keyboard, etc.), e.g. "SW[15] now also enables the joystick; Pmod JA pins 1-4 used". Say exactly what to flip/plug and why.
  2. [HOWTO] how-to-play changes the player must know (new input, new rule, new screen, changed meaning of a switch).
  3. [FLASH] a flash-ready milestone: tag name, what is new, what to try on the board (2-4 lines), and the exact build/program command or "run scripts/build.tcl in Vivado".
  4. [YOU] something only I can do (install/plug hardware, run Vivado in the lab, supply a missing file). Always include the exact step.
- Anything else: stay silent and keep working. Final message when everything is done: max 10 lines (status, how to flash, how to play, NOT VERIFIED list).

## Session start
Read AGENTS.md, STATE.md, TASKS.md, then only docs/INTERFACES.md entries for the next module, the relevant spec section, DECISIONS.md if needed. Run `git status` + `scripts/run_tests.sh`. Trust the repo over STATE.md; fix STATE.md silently. Continue immediately.

## Fresh-clone onboarding (new machine/agent)
1. Clone `https://github.com/newton1306/road-to-a-vivado` (private; ask the owner for collaborator access). Latest release: `v1.0.0` (alias `vv1.0.0`); milestone tags `flash-m0..flash-m6`.
2. Read AGENTS.md, STATE.md, TASKS.md, docs/INTERFACES.md, docs/CONTROLS.md, DECISIONS.md, then docs/for-agent-brief/game_brief_implement.md.
3. Toolchain (machine-specific, NOT in the repo):
   - iverilog/vvp 14.0 at `$HOME/.local/iverilog/bin` (scripts/run_tests.sh expects that path). Build from source if absent, or point run_tests.sh at your iverilog.
   - Vivado 2024.2 via `/Users/preaw/Documents/Preaw_Project-NT/vivado.sh` (Docker image `vivado-base:2024.2`, workspace mounted at `/workspace`). Locate the wrapper if the workspace moved.
   - openFPGALoader v1.2.0 at `/opt/homebrew/bin/openFPGALoader`; board name `nexys_a7_100`.
4. `bash scripts/run_tests.sh` -> 24/24 PASS. Then continue at STATE.md NEXT STEP and follow Session start/end.

## Session end (on "wrap up" or low quota)
Leave repo consistent, commit, update STATE.md with unambiguous NEXT STEP, print final commit hash + Resume prompt.

## Pointers
- iverilog/vvp built locally at `$HOME/.local/iverilog/bin` (see STATE.md). `scripts/run_tests.sh` uses it.
- Encodings/pins: docs/INTERFACES.md. Controls/how-to-play: docs/CONTROLS.md. Decisions: DECISIONS.md.
