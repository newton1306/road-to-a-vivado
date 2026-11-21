# STATE.md

- Updated: 2026-11-21 (START screen + hardware reset + clear-on-restart + UI overhaul)
- Phase: DONE (promised features + START/reset fixes); M6 stretch not implemented
- Last completed: START screen (state 13) with title/instructions; GAME OVER/WIN -> START -> PLAY; board clears on restart (2-cycle INIT so the registered all-ones clear_mask reaches board_reg); CPU_RESETN (C12) wired, rst_n = CPU_RESETN & ~SW[15]; level_ctrl.start_load relatches the SW[14:12] grade on every start; generated head_text big-font ROM + renderer overhaul (rounded panels/shadows, status/legend/tray, quiz timer bar, GAME OVER/WIN panels). `bash scripts/run_tests.sh` -> 24/24 PASS (verified THIS session). Offscreen PNG dumps of START/PLAY/QUIZ/OVER/WIN inspected. Vivado build 0 errors / 0 critical warnings, WNS=8.316ns; flashed SRAM (Load 100%, done 1) THIS session.
- NEXT STEP: User checks the monitor/board: START screen, BTNC -> play, CPU RESET / SW[15] -> START, GAME OVER/WIN -> BTNC -> START -> BTNC -> fresh board with grade from SW[14:12]. Then optionally start M6 stretch.
- In-progress: none
- Failing tests: none
- Blockers: none. Vivado via Docker wrapper (`vivado.sh`) works.
- Last flash-ready tag: flash-m6
- Release tag: v1.0.0 (alias vv1.0.0) on the flash-m6 UI/reset milestone
- BOARD: build/top.bit flashed via openFPGALoader -b nexys_a7_100; Load SRAM 100%, done 1. Volatile: reflash after power cycle.
- Tools: shell zsh, git, python3; iverilog/vvp at $HOME/.local/iverilog/bin; Vivado 2024.2 via /Users/preaw/Documents/Preaw_Project-NT/vivado.sh (Docker); openFPGALoader v1.2.0.
- Env notes: brief folder is docs/for-agent-brief/ (hyphens, READ-ONLY). Clock pin E3 per official Digilent XDC.

## Brief file map
- docs/for-agent-brief/game_brief_implement.md (spec, 328 lines)
- docs/for-agent-brief/image_brief_1.png (play screen), image_brief_2.png (quiz), image_brief_3.png (module diagram)
- docs/for-agent-brief/(dont_read)_vivado.pdf (reference only)

## Milestone status
- M0 bring-up: [x] flash-m0
- M1 base game: [x] flash-m1
- M2 grades/timers: [x] flash-m2
- M3 freeze: [x] flash-m3
- M4 bomb+quiz: [x] flash-m4
- M5 win/gameover/polish: [x] flash-m5
- Post-M5 START/reset/UI: [x] flash-m6
- M6 stretch: [ ] not started (rotate90, LD16, audio)
