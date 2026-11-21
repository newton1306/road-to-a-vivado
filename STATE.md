# STATE.md

- Updated: 2026-11-21 (Unified PS/2 Mouse + Keyboard HID controller `ps2_hid.v` + PIC24 TX/timeout fix + Flash)
- Phase: DONE & FLASHED (USB Mouse drag-and-drop + USB Keyboard fallback + SW[15:11] Demo Cheats + Vivado 2024.2 rebuild & JTAG flash)
- Last completed:
  - Replaced `ps2_mouse.v` with `rtl/ps2_hid.v`: Digilent-aligned host TX handshake (`22 us` RTS, rising/falling clock tracking, `500 ms` ACK/BAT timeout), automatic `0xFF`/`0xF2`/`0xF4` device detection (`DEV_MOUSE` vs `DEV_KBD`), hot-plug recovery, `WASD`/Arrow/`Space`/`Enter`/`1-3`/`Q/E/Tab`/`Z-V` keyboard controls, and `rx_activity` byte pulse.
  - Added live on-screen USB status (`USB J5: MOUSE OK!` / `KEYBD OK!` / `WAIT...` on START and `J5: ...` on PLAY) + `LD16` indicators (`LED16_G` solid=Mouse / blink=Keyboard, `LED16_B` 50 ms flash on PS/2 byte RX) and connected `u_hid` to `rst_n` (`CPU_RESETN`).
  - Saved backup branch/tag `backup-m9` (`e726e38`) prior to edits.
  - Verification THIS session: `scripts/run_xsim_tests.ps1` -> **24/24 PASS** (`tb_ps2_hid`, `tb_game_ctrl`, `tb_renderer`, `tb_top`, `tb_game_full` all PASS with full Mouse + Keyboard init & gameplay); all 5 rendered 640x480 screens (`sim/screen_*.png`) visually audited; Vivado 2024.2 2-phase build -> `0` errors, `0` critical warnings, `0` latches, `WNS = +17.475 ns`, `TNS = 0.000 ns`, `WHS = +0.053 ns`, `build/top.bit` generated & programmed onto `localhost:3121/xilinx_tcf/Digilent/210292C0AE1AA`.
- NEXT STEP: Plug USB mouse or USB keyboard into `J5 (USB Host)`, verify `LD16` / `J5:` indicator and test gameplay on VGA monitor.
- In-progress: none
- Failing tests: none
- Blockers: none
- Last flash-ready tag: flash-m10
- Hardware output check: On-monitor VGA / live USB mouse or keyboard / 7-segment / speaker audio NOT VERIFIED visually by agent.
