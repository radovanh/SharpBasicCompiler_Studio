' custom_font.bas -- SBC example: your own glyphs and a smaller binary (G4a).
' $FONTSET is an instruction to the compiler (a "$" first on a line): the font keeps exactly the
' glyph sets named. The big font here has only 0-9 (a counter), the small font letters and digits
' (no punctuation): the sets that are left out are not in the binary. Characters a font does not
' have are drawn as blank boxes, so use it only when you know what the program prints.
' FONT ... END FONT redefines some glyphs and leaves the others as they are: a slashed zero, and
' character 1, which has no glyph of its own in the stock font, becomes a heart (GLYPH 1 is a code;
' the text uses CHR$(1)). A glyph is bytes or a picture of ROW lines ('#' set, '.' clear).
' Any key ends the program.
$FONTSET BIG, DIGITS
$FONTSET SMALL, LETTERS, DIGITS

FONT SMALL
    GLYPH "0"
        ROW ".###."
        ROW "#..##"
        ROW "#.#.#"
        ROW "##..#"
        ROW ".###."
    GLYPH 1
        ROW ".#.#."
        ROW "#####"
        ROW "#####"
        ROW ".###."
        ROW "..#.."
END FONT

CLS
GFXPRINT SMALL, 2, 2, "LIVES "; CHR$(1); CHR$(1); CHR$(1)
GFXPRINT SMALL, 2, 10, "SCORE 1000"
GFXPRINT SMALL, 2, 42, "press any key"
N% = 0
DO
    GFXPRINT BIG, 40, 20, N%, OPAQUE
    GFLUSH
    N% = N% + 1
    DELAY 30
LOOP WHILE INKEY$ = ""
END
