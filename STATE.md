# STATE.md

- Updated: 2026-11-21 (M0)
- Phase: M1 base game
- Last completed: M0 bring-up (clk_gen, tick_gen, input_conditioner, vga_sync, static top) — all 5 tbs PASS; tagged flash-m0.
- NEXT STEP: Implement M1 datapath (board_reg, shape_rom, placement_check, line_clear, score_unit) with tbs, then game_ctrl+renderer+seg7; rewrite top to full game; run suite; commit; tag flash-m1.
- In-progress: none
- Failing tests: none
- Blockers: none (Vivado absent → synthesis/flash NOT VERIFIED)
- Last flash-ready tag: flash-m0
- Tools: shell zsh OK; git OK; iverilog/vvp built from source at $HOME/.local/iverilog/bin (iverilog 14.0 devel); vivado NOT on PATH; python3 OK; images viewable.
- Env notes: brief folder is docs/for-agent-brief/ (hyphens). Clock pin E3, rst button C12 per official Digilent Nexys-A7-100T-Master.xdc.

## Brief file map
- docs/for-agent-brief/game_brief_implement.md (spec, 328 lines, READ-ONLY)
- docs/for-agent-brief/image_brief_1.png (play screen @ grade B)
- docs/for-agent-brief/image_brief_2.png (quiz screen)
- docs/for-agent-brief/image_brief_3.png (module diagram)
- docs/for-agent-brief/(dont_read)_vivado.pdf (reference only, not needed)

## Milestone status
- M0 bring-up: [x] (flash-m0)
- M1 base game: [ ]
- M2 grades/timers: [ ]
- M3 freeze: [ ]
- M4 bomb+quiz: [ ]
- M5 win/gameover/polish: [ ]
- M6 stretch: [ ]
