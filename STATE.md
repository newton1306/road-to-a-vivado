# STATE.md

- Updated: 2026-11-21 (all promised milestones M0-M5 implemented & simulated)
- Phase: DONE (promised features); M6 stretch not implemented
- Last completed: Full game RTL + 23 self-checking testbenches; `bash scripts/run_tests.sh` → 23/23 PASS (verified THIS session). Tags flash-m0..flash-m5.
- NEXT STEP: In a lab with Vivado: run `scripts/build.tcl`, check WNS>=0, run `scripts/program.tcl`, verify on board. If `clk_gen` /4 stand-in is rejected, swap in the LAB10 MMCM version.
- In-progress: none
- Failing tests: none
- Blockers: Vivado not on PATH → synthesis/WNS/board behaviour NOT VERIFIED here.
- Last flash-ready tag: flash-m5
- Tools: shell zsh, git, python3; iverilog/vvp built from source at $HOME/.local/iverilog/bin (verified); vivado NOT found.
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
- M6 stretch: [ ] not started (rotate90, LD16, audio)
