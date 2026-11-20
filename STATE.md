# STATE.md

- Updated: 2026-11-21 (phase0)
- Phase: Phase 0 scaffolding → M0 bring-up
- Last completed: Phase 0 scaffolding (spec read, iverilog built, docs + scripts + XDC written)
- NEXT STEP: Implement M0 modules (clk_gen, tick_gen, input_conditioner, vga_sync, top static test) with tbs; run scripts/run_tests.sh; commit; tag flash-m0; send [FLASH].
- In-progress: none
- Failing tests: none (suite not created yet)
- Blockers: none
- Last flash-ready tag: (none yet)
- Tools: shell zsh OK; git OK; iverilog/vvp built from source at $HOME/.local/iverilog/bin (iverilog 14.0 devel); vivado NOT on PATH; python3 OK; images viewable.
- Env notes: brief folder is docs/for-agent-brief/ (hyphens). Clock pin E3, rst button C12 per official Digilent Nexys-A7-100T-Master.xdc.

## Brief file map
- docs/for-agent-brief/game_brief_implement.md (spec, 328 lines, READ-ONLY)
- docs/for-agent-brief/image_brief_1.png (play screen @ grade B)
- docs/for-agent-brief/image_brief_2.png (quiz screen)
- docs/for-agent-brief/image_brief_3.png (module diagram)
- docs/for-agent-brief/(dont_read)_vivado.pdf (reference only, not needed)

## Milestone status
- M0 bring-up: [ ]
- M1 base game: [ ]
- M2 grades/timers: [ ]
- M3 freeze: [ ]
- M4 bomb+quiz: [ ]
- M5 win/gameover/polish: [ ]
- M6 stretch: [ ]
