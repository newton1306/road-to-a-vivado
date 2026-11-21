#!/usr/bin/env python3
"""Generate pixel-art sprite ROM, UI static text ROM, and crisp bold font_rom.v.

Outputs:
  - rtl/ui_text_rom.mem  (5 screens x 30 rows x 80 cols = 12000 hex bytes)
  - rtl/sprite_rom.mem   (4-bit indexed pixel art sprites)
  - rtl/font_rom.v       (crisp 6x11 bold pixel font in 8x16 cells)
  - sim/assets_preview.png (preview sheet when PIL is available)
"""

import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RTL = os.path.join(ROOT, "rtl")
SIM = os.path.join(ROOT, "sim")
os.makedirs(SIM, exist_ok=True)

# ---------------------------------------------------------------------------
# 1. Crisp 6x11 pixel font (placed at cols 1..6, rows 2..12 inside 8x16 cell)
#    Each glyph is 11 strings of 6 chars ('#' = 1, '.' = 0).
# ---------------------------------------------------------------------------
GLYPHS_6X11 = {
    ' ': ["......"] * 11,
    '!': [
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "......",
        "..##..",
        "..##..",
        "......",
    ],
    '#': [
        "......",
        ".#..#.",
        ".#..#.",
        "######",
        ".#..#.",
        ".#..#.",
        "######",
        ".#..#.",
        ".#..#.",
        "......",
        "......",
    ],
    '%': [
        ".##..#",
        ".##.#.",
        "....#.",
        "...#..",
        "..#...",
        ".#....",
        "#.....",
        "#..##.",
        ".#.##.",
        "......",
        "......",
    ],
    '(': [
        "...##.",
        "..##..",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        "..##..",
        "...##.",
        "......",
        "......",
    ],
    ')': [
        ".##...",
        "..##..",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        "..##..",
        ".##...",
        "......",
        "......",
    ],
    '*': [
        "......",
        "..##..",
        "######",
        ".####.",
        ".#..#.",
        "......",
        "......",
        "......",
        "......",
        "......",
        "......",
    ],
    '+': [
        "......",
        "......",
        "..##..",
        "..##..",
        "######",
        "..##..",
        "..##..",
        "......",
        "......",
        "......",
        "......",
    ],
    ',': [
        "......",
        "......",
        "......",
        "......",
        "......",
        "......",
        "......",
        "..##..",
        "..##..",
        ".##...",
        "......",
    ],
    '-': [
        "......",
        "......",
        "......",
        "......",
        "######",
        "######",
        "......",
        "......",
        "......",
        "......",
        "......",
    ],
    '.': [
        "......",
        "......",
        "......",
        "......",
        "......",
        "......",
        "......",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    '/': [
        ".....#",
        "....##",
        "...##.",
        "...#..",
        "..##..",
        ".##...",
        ".#....",
        "##....",
        "#.....",
        "......",
        "......",
    ],
    '0': [
        ".####.",
        "##..##",
        "##..##",
        "##.###",
        "######",
        "###.##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    '1': [
        "..##..",
        ".###..",
        "####..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "######",
        "......",
        "......",
    ],
    '2': [
        ".####.",
        "##..##",
        "....##",
        "...##.",
        "..##..",
        ".##...",
        "##....",
        "##..##",
        "######",
        "......",
        "......",
    ],
    '3': [
        ".####.",
        "##..##",
        "....##",
        "..###.",
        "....##",
        "....##",
        "....##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    '4': [
        "...###",
        "..####",
        ".##.##",
        "##..##",
        "##..##",
        "######",
        "....##",
        "....##",
        "....##",
        "......",
        "......",
    ],
    '5': [
        "######",
        "##....",
        "##....",
        "#####.",
        "....##",
        "....##",
        "....##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    '6': [
        ".####.",
        "##..##",
        "##....",
        "#####.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    '7': [
        "######",
        "##..##",
        "....##",
        "...##.",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    '8': [
        ".####.",
        "##..##",
        "##..##",
        ".####.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    '9': [
        ".####.",
        "##..##",
        "##..##",
        "##..##",
        ".#####",
        "....##",
        "....##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    ':': [
        "......",
        "......",
        "..##..",
        "..##..",
        "......",
        "......",
        "..##..",
        "..##..",
        "......",
        "......",
        "......",
    ],
    '<': [
        "....##",
        "...##.",
        "..##..",
        ".##...",
        "##....",
        ".##...",
        "..##..",
        "...##.",
        "....##",
        "......",
        "......",
    ],
    '=': [
        "......",
        "......",
        "######",
        "######",
        "......",
        "######",
        "######",
        "......",
        "......",
        "......",
        "......",
    ],
    '>': [
        "##....",
        ".##...",
        "..##..",
        "...##.",
        "....##",
        "...##.",
        "..##..",
        ".##...",
        "##....",
        "......",
        "......",
    ],
    '?': [
        ".####.",
        "##..##",
        "....##",
        "...##.",
        "..##..",
        "..##..",
        "......",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    '[': [
        ".####.",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        ".##...",
        ".####.",
        "......",
        "......",
    ],
    ']': [
        ".####.",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        "...##.",
        ".####.",
        "......",
        "......",
    ],
    '|': [
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    'A': [
        "..##..",
        ".####.",
        "##..##",
        "##..##",
        "######",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'B': [
        "#####.",
        "##..##",
        "##..##",
        "#####.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "#####.",
        "......",
        "......",
    ],
    'C': [
        ".####.",
        "##..##",
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'D': [
        "####..",
        "##.##.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##.##.",
        "####..",
        "......",
        "......",
    ],
    'E': [
        "######",
        "##....",
        "##....",
        "#####.",
        "##....",
        "##....",
        "##....",
        "##....",
        "######",
        "......",
        "......",
    ],
    'F': [
        "######",
        "##....",
        "##....",
        "#####.",
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "......",
        "......",
    ],
    'G': [
        ".####.",
        "##..##",
        "##....",
        "##....",
        "##.###",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'H': [
        "##..##",
        "##..##",
        "##..##",
        "######",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'I': [
        "######",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "######",
        "......",
        "......",
    ],
    'J': [
        "..####",
        "....##",
        "....##",
        "....##",
        "....##",
        "....##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'K': [
        "##..##",
        "##.##.",
        "####..",
        "###...",
        "####..",
        "##.##.",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'L': [
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "##....",
        "######",
        "......",
        "......",
    ],
    'M': [
        "##..##",
        "######",
        "#.##.#",
        "#.##.#",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'N': [
        "##...#",
        "###..#",
        "####.#",
        "##.###",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'O': [
        ".####.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'P': [
        "#####.",
        "##..##",
        "##..##",
        "##..##",
        "#####.",
        "##....",
        "##....",
        "##....",
        "##....",
        "......",
        "......",
    ],
    'Q': [
        ".####.",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##.###",
        ".####.",
        "....##",
        "......",
        "......",
    ],
    'R': [
        "#####.",
        "##..##",
        "##..##",
        "##..##",
        "#####.",
        "####..",
        "##.##.",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'S': [
        ".####.",
        "##..##",
        "##....",
        ".###..",
        "...##.",
        "....##",
        "....##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'T': [
        "######",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    'U': [
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "......",
        "......",
    ],
    'V': [
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    'W': [
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "##..##",
        "#.##.#",
        "#.##.#",
        "######",
        "##..##",
        "......",
        "......",
    ],
    'X': [
        "##..##",
        "##..##",
        ".####.",
        "..##..",
        "..##..",
        ".####.",
        "##..##",
        "##..##",
        "##..##",
        "......",
        "......",
    ],
    'Y': [
        "##..##",
        "##..##",
        "##..##",
        ".####.",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "..##..",
        "......",
        "......",
    ],
    'Z': [
        "######",
        "....##",
        "...##.",
        "..##..",
        "..##..",
        ".##...",
        "##....",
        "##....",
        "######",
        "......",
        "......",
    ],
}


def gen_font_rom():
    lines = [
        "// AUTO-GENERATED by scripts/gen_assets.py -- crisp 6x11 bold pixel font in 8x16 cells.",
        "module font_rom (",
        "    input  wire [7:0] ch,",
        "    input  wire [3:0] row,",
        "    output reg  [7:0] bits",
        ");",
        "    reg [65:0] glyph;",
        "    always @(*) begin",
        "        case (ch)",
    ]
    for ch_str, rows in sorted(GLYPHS_6X11.items(), key=lambda kv: ord(kv[0])):
        val = 0
        for r in rows:
            for c in r:
                val = (val << 1) | (1 if c == '#' else 0)
        lines.append("            8'h%02X: glyph = 66'h%017X;" % (ord(ch_str), val))
    lines += [
        "            default: glyph = 66'd0;",
        "        endcase",
        "        case (row)",
        "            4'd0, 4'd1, 4'd2, 4'd14, 4'd15: bits = 8'h00;",
    ]
    for i in range(11):
        hi = 65 - i * 6
        lo = hi - 5
        lines.append("            4'd%d: bits = {1'b0, glyph[%d:%d], 1'b0};" % (i + 3, hi, lo))
    lines += [
        "            default: bits = 8'h00;",
        "        endcase",
        "    end",
        "endmodule",
    ]
    out = os.path.join(RTL, "font_rom.v")
    with open(out, "w") as f:
        f.write("\n".join(lines) + "\n")
    print("wrote", out)


# ---------------------------------------------------------------------------
# 2. UI Static Text ROM (5 screens x 30 rows x 80 cols)
#    Screen groups: 0=PLAY, 1=START, 2=QUIZ, 3=OVER, 4=WIN
# ---------------------------------------------------------------------------
def gen_ui_text_rom():
    grids = [[[' ' for _ in range(80)] for _ in range(30)] for _ in range(5)]

    def put(scr, row, col, s):
        for i, ch in enumerate(s):
            if 0 <= row < 30 and 0 <= col + i < 80:
                grids[scr][row][col + i] = ch

    def center(scr, row, s):
        put(scr, row, (80 - len(s)) // 2, s)

    # ---- Screen 0: PLAY ----
    # Top journey bar: boxes at cc=43(F), 48(D), 53(C), 58(B), 63(A)
    put(0, 1, 43, "F")
    put(0, 1, 48, "D")
    put(0, 1, 53, "C")
    put(0, 1, 58, "B")
    put(0, 1, 63, "A")
    put(0, 1, 73, "PROF")

    # Left status panel (x=14..176 -> cc=2..21)
    put(0, 4, 3, "STATUS")
    put(0, 5, 3, "GRADE:")
    put(0, 7, 3, "NEXT:")
    put(0, 9, 3, "MOVE:")
    put(0, 11, 3, "BOMB:")
    put(0, 13, 3, "ICE:")
    put(0, 15, 3, "ROT:")

    # Right legend & controls panel (x=464..626 -> icons x=470..494, text cc=63..77)
    put(0, 4, 60, "LEGEND")
    put(0, 5, 63, "ICE CELL")
    put(0, 6, 63, "BLOCKS CLEAR")
    put(0, 8, 63, "BOMB CELL")
    put(0, 9, 63, "0 = EXPLODE")
    put(0, 11, 63, "GREEN GHOST")
    put(0, 12, 63, "BLOCK FITS")
    put(0, 14, 63, "RED GHOST")
    put(0, 15, 63, "CANNOT FIT")
    put(0, 17, 60, "MOUSE: DRAG BLOCK")
    put(0, 18, 60, "KEYBD: WASD/SPC/1")
    put(0, 19, 60, "SW15-11: DEMO F-A")
    put(0, 22, 2,  "J5:")

    # Tray labels (centered under slots at cc=26, 40, 54)
    put(0, 28, 23, "SLOT 0")
    put(0, 28, 37, "SLOT 1")
    put(0, 28, 51, "SLOT 2")

    # ---- Screen 1: START ----
    center(1, 8,  "A GRADE-CLIMBING BLOCK PUZZLE")
    center(1, 10, "START GRADE:   (SW15-11)")
    center(1, 12, "F  >  D  >  C  >  B  >  A  >  PROF")
    put(1, 14, 21, "MOUSE DRAG : DRAG BLOCK TO BOARD")
    put(1, 15, 21, "USB KEYBD  : WASD/ARROWS SPACE 1-3")
    put(1, 16, 21, "BTN/SW1-0  : BACKUP MOVE AND TRAY")
    put(1, 17, 21, "SW[15:11]  : DEMO CHEAT F TO A")
    put(1, 18, 21, "SW[10]     : MUTE AUDIO SFX")
    put(1, 19, 21, "CPU RESET  : RESTART GAME")
    center(1, 21, "CLICK / SPACE / BTNC TO PLAY!")
    center(1, 24, "USB J5: WAIT...  ")

    # ---- Screen 2: QUIZ ----
    put(2, 1, 66, "GRADE")
    center(2, 16, "YOUR ANSWER (SW3-SW0 / Z-V):     ")
    center(2, 18, "TIME LEFT:   S")
    center(2, 21, "CLICK / SPACE / BTNC TO SUBMIT")
    center(2, 23, "CORRECT: +30 | WRONG/TIME: DROP   TO  ")

    # ---- Screen 3: GAME OVER ----
    center(3, 13, "FINAL GRADE:  ")
    center(3, 15, "FINAL SCORE:     ")
    center(3, 19, "PRESS BTNC TO CONTINUE")

    # ---- Screen 4: WIN ----
    center(4, 12, "CONGRATULATIONS!")
    center(4, 14, "YOU REACHED THE PROFESSOR")
    center(4, 16, "FINAL SCORE:     ")
    center(4, 20, "PRESS BTNC TO CONTINUE")

    # Emit rtl/ui_text_rom.mem (padded to 16384 for clean BRAM inference)
    out = os.path.join(RTL, "ui_text_rom.mem")
    with open(out, "w") as f:
        total = 0
        for s in range(5):
            for r in range(30):
                for c in range(80):
                    f.write("%02X\n" % ord(grids[s][r][c]))
                    total += 1
        while total < 16384:
            f.write("20\n")
            total += 1
    print("wrote", out, "entries=", total)


# ---------------------------------------------------------------------------
# 3. Pixel-art Sprite ROM (4-bit palette index, 0=transparent)
#    Palette indices (1..15):
#      1: #0D1226 Dark Outline / Charcoal
#      2: #1E2845 Deep Navy Suit / Dark Metal
#      3: #4A5A88 Slate Gray / Metal Highlight
#      4: #F5C89A Skin Peach
#      5: #E09F72 Skin Shade
#      6: #FFFFFF Pure White
#      7: #B8C8E0 Cool Silver / Glasses / Paper Shade
#      8: #FFCC22 Bright Gold / Tassel / Trophy / Spark
#      9: #CC8800 Deep Gold / Trophy Shade
#     10: #EE3344 Crimson Red / Tie / Bomb Danger / A+
#     11: #991122 Dark Red
#     12: #FF7722 Flame Orange
#     13: #77EEFF Ice Light Cyan
#     14: #33AAEE Ice Mid Blue
#     15: #33EE88 Emerald Accent
# ---------------------------------------------------------------------------
PALETTE_12BIT = {
    0:  (0, 0, 0),       # transparent
    1:  (1, 1, 2),       # dark outline
    2:  (2, 3, 5),       # dark suit / bomb body
    3:  (5, 6, 9),       # slate / bomb highlight
    4:  (15, 12, 9),     # skin light
    5:  (13, 9, 6),      # skin shade
    6:  (15, 15, 15),    # white
    7:  (11, 12, 14),    # silver
    8:  (15, 13, 2),     # gold bright
    9:  (12, 8, 0),      # gold shade
    10: (15, 3, 4),      # crimson red
    11: (9, 1, 2),       # dark red
    12: (15, 7, 2),      # orange flame
    13: (7, 14, 15),     # ice cyan
    14: (3, 10, 15),     # ice blue
    15: (3, 14, 8),      # emerald
}

CHAR_TO_IDX = {
    '.': 0,
    'K': 1,
    'N': 2,
    'S': 3,
    'P': 4,
    'p': 5,
    'W': 6,
    'L': 7,
    'G': 8,
    'g': 9,
    'R': 10,
    'r': 11,
    'O': 12,
    'C': 13,
    'B': 14,
    'E': 15,
}


def make_grid(w, h, art):
    assert len(art) == h, f"height {len(art)} != {h}"
    out = []
    for y, row in enumerate(art):
        assert len(row) == w, f"row {y} len {len(row)} != {w}"
        out.append([CHAR_TO_IDX[ch] for ch in row])
    return out


# Sprite 0: Professor 32x32 (for WIN screen, drawn 2x = 64x64 or 1x)
PROF_32 = [
    "................................",
    "...........KKKKKKKKKK...........",
    "........KKKNNNNNNNNNNKKK........",
    ".....KKKNNNNSSSSSSSSNNNNKKK.....",
    "...KKNNNNSSSSGGGGGGSSSSNNNNKK...",
    "..KNNNNNSSSSGGGGGGGGSSSSNNNNNK..",
    "...KKNNNNNNNNNNNNNNNNNNNNNNKK...",
    ".....KKKKKNNNNNNNNNNNNKKKKKG....",
    ".........KNNNNNNNNNNNNK....G....",
    ".........KPPPPPPPPPPPPK....G....",
    "........KPWWWWPPPPWWWWPK..GG....",
    "........KPWKKWPPPPWKKWPK..G.....",
    "........KPWWWWPPPPWWWWPK........",
    "........KPPPPPPPPPPPPPPK........",
    "........KPPWWWWWWWWWWPPK........",
    ".........KWWKKKKKKKKWWK.........",
    ".........KWWWWWWWWWWWWK.........",
    "..........KKWWWWWWWWKK..........",
    ".........KKKPRRRRRRPKKK.........",
    ".......KKNNNWWKKKKWWNNNKK.......",
    "......KNNNNNWWKRRKWWNNNNNK......",
    ".....KNNNNNNWWKRRKWWNNNNNNK.....",
    ".....KNNNNNNNNKRRKNNNNNNNNK.....",
    ".....KNNKPPKNNKRRKNNKNNNNNK.....",
    ".....KNNKPPKNNKRRKNNKWWWWWK.....",
    "......KK.KKKNNKRRKNNKWRRRWK.....",
    "..........KNNNNNNNNNKWRWRWK.....",
    "..........KNNNNNNNNNKWRRRWK.....",
    "..........KNNNNNNNNNKWRWRWK.....",
    "..........KNNNNNNNNNKWWWWWK.....",
    "..........KKKKKKKKKKKKKKKKK.....",
    "................................",
]

# Sprite 1: Mini Professor 24x24 (for Top Journey Bar)
PROF_24 = [
    "........................",
    ".......KKKKKKKKKK.......",
    "....KKKNNNNNNNNNNKKK....",
    "..KKNNNSSSSGGSSSSNNNKK..",
    ".KNNNNNNNNNNNNNNNNNNNNK.",
    "...KKKKKNNNNNNNNKKKKG...",
    ".......KNNNNNNNNK...G...",
    "......KPPPPPPPPPPK..G...",
    "......KPWWKPPKWWPK..G...",
    "......KPWWKPPKWWPK......",
    "......KPPPPPPPPPPK......",
    "......KPPWWWWWWPPK......",
    ".......KKWWWWWWKK.......",
    ".......KPRRRRRRPK.......",
    ".....KKNNWKKKKWNNKK.....",
    "....KNNNNWKRRKWNNNNK....",
    "....KNNNNNKRRKNNNNNK....",
    "....KNNNNNKRRKNNNNNK....",
    ".....KKNNNKRRKNNNKK.....",
    "......KNNNNNNNNNNK......",
    "......KNNNNNNNNNNK......",
    "......KNNNNNNNNNNK......",
    "......KKKKKKKKKKKK......",
    "........................",
]

# Sprite 2: Bomb 24x24 (glossy round bomb + golden fuse spark; center dark for digit overlay!)
BOMB_24 = [
    "........................",
    ".................G.W....",
    "...............G.O.G....",
    "..............O.W.G.....",
    ".............KKO........",
    "............KSSK........",
    ".........KKKKKKK........",
    ".......KKSSSSSSSKK......",
    "......KSSWWNNNNNNNK.....",
    ".....KSWWNNNNNNNNNNK....",
    "....KSWNNNNNNNNNNNNNK...",
    "....KNNNNNNNNNNNNNNNK...",
    "...KNNNNNNNNNNNNNNNNNK..",
    "...KNNNNNNNNNNNNNNNNNK..",
    "...KNNNNNNNNNNNNNNNNNK..",
    "...KNNNNNNNNNNNNNNNNNK..",
    "....KNNNNNNNNNNNNNNNK...",
    "....KNNNNNNNNNNNNNNNK...",
    ".....KNNNNNNNNNNNNNK....",
    "......KNNNNNNNNNNNK.....",
    ".......KKNNNNNNNKK......",
    ".........KKKKKKK........",
    "........................",
    "........................",
]

# Sprite 3: Trophy 24x24 (for Score header & WIN)
TROPHY_24 = [
    "........................",
    ".....KKKKKKKKKKKKKK.....",
    "....KGGGGGGGGGGGGGGK....",
    "..KKKGGWWGGGGGGGGGGKKK..",
    ".KGGKGGWGGGGGGGGGGGKGGK.",
    ".KGK.KGGGGGGGGGGGGK.KGK.",
    ".KGK.KGGWGGGGGGGGgK.KGK.",
    "..KK.KGGGGGGGGGGGgK.KK..",
    "...KKKGGGGGGGGGGggKKK...",
    ".....KKGGGGGGGGggKK.....",
    "......KKGGGGGGggKK......",
    ".......KKGGGGggKK.......",
    "........KKGGggKK........",
    ".........KKggKK.........",
    "..........KggK..........",
    "..........KggK..........",
    ".........KGGGGK.........",
    "........KGGGGGGK........",
    "......KKGGGGGGGGKK......",
    ".....KNNNNNNNNNNNNK.....",
    ".....KNNGGGGGGGGNNK.....",
    ".....KKKKKKKKKKKKKK.....",
    "........................",
    "........................",
]

# Sprite 4: Ice Crystal 16x16
ICE_16 = [
    "................",
    ".......WW.......",
    "..W....CC....W..",
    "..CW..WCCW..WC..",
    "...CW.BCCB.WC...",
    "....CWCCCCWC....",
    ".WW..CCCCCC..WW.",
    "WCCCCCCCCCCCCCCW",
    "WCCCCCCCCCCCCCCW",
    ".WW..CCCCCC..WW.",
    "....CWCCCCWC....",
    "...CW.BCCB.WC...",
    "..CW..WCCW..WC..",
    "..W....CC....W..",
    ".......WW.......",
    "................",
]

# Sprite 5: Exploded Bomb / Blast 24x24 (for Quiz modal header)
BLAST_24 = [
    "........................",
    "....G......R......G.....",
    ".....O....RWR....O......",
    "..G...O...ROR...O...G...",
    "...OO..O.ROOOR.O..OO....",
    "....ROOOROOOOOROOOR.....",
    "..RRROOOOWWWWOOOOORRR...",
    "...ROOOOWWWWWWWOOOOR....",
    "....ROOWWWWWWWWWWOOR....",
    ".RRROOOWWWWWWWWWWOORRR..",
    "....ROOWWWWWWWWWWOOR....",
    "...ROOOOWWWWWWWOOOOR....",
    "..RRROOOOWWWWOOOOORRR...",
    "....ROOOROOOOOROOOR.....",
    "...OO..O.ROOOR.O..OO....",
    "..G...O...ROR...O...G...",
    ".....O....RWR....O......",
    "....G......R......G.....",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
    "........................",
]


def gen_sprite_rom():
    sprites = [
        ("prof32", 32, 32, make_grid(32, 32, PROF_32)),   # base 0x0000 (1024)
        ("prof24", 24, 24, make_grid(24, 24, PROF_24)),   # base 0x0400 (576)
        ("bomb24", 24, 24, make_grid(24, 24, BOMB_24)),   # base 0x0640 (576)
        ("trophy24", 24, 24, make_grid(24, 24, TROPHY_24)), # base 0x0880 (576)
        ("ice16", 16, 16, make_grid(16, 16, ICE_16)),     # base 0x0AC0 (256)
        ("blast24", 24, 24, make_grid(24, 24, BLAST_24)), # base 0x0BC0 (576)
    ]
    data = []
    offsets = {}
    for name, w, h, grid in sprites:
        offsets[name] = (len(data), w, h)
        for row in grid:
            data.extend(row)
    print("sprite offsets:", {k: (hex(v[0]), v[1], v[2]) for k, v in offsets.items()})
    while len(data) < 4096:
        data.append(0)
    out = os.path.join(RTL, "sprite_rom.mem")
    with open(out, "w") as f:
        for v in data:
            f.write("%X\n" % v)
    print("wrote", out, "entries=", len(data))
    return sprites


def gen_preview(sprites):
    try:
        from PIL import Image, ImageDraw
    except ImportError:
        return
    # Draw sprites zoomed 4x + palette swatches
    img = Image.new("RGB", (720, 260), (24, 36, 77))
    x_off = 16
    for name, w, h, grid in sprites:
        for y in range(h):
            for x in range(w):
                idx = grid[y][x]
                if idx != 0:
                    r, g, b = PALETTE_12BIT[idx]
                    col = (r * 17, g * 17, b * 17)
                    for dy in range(4):
                        for dx in range(4):
                            img.putpixel((x_off + x * 4 + dx, 16 + y * 4 + dy), col)
        x_off += w * 4 + 16
    # Also draw font sheet 2x
    y_off = 160
    x_off = 16
    for ch in "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ+-=?:()[]|>":
        rows = GLYPHS_6X11[ch]
        for y, row in enumerate(rows):
            for x, c in enumerate(row):
                if c == '#':
                    for dy in range(2):
                        for dx in range(2):
                            if x_off + x * 2 + dx < 640:
                                img.putpixel((x_off + x * 2 + dx, y_off + y * 2 + dy), (255, 255, 255))
        x_off += 14
        if x_off > 610:
            x_off = 16
            y_off += 28
    out = os.path.join(SIM, "assets_preview.png")
    img.save(out)
    print("wrote", out)


if __name__ == "__main__":
    gen_font_rom()
    gen_ui_text_rom()
    sprites = gen_sprite_rom()
    gen_preview(sprites)
