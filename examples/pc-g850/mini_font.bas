' mini_font.bas -- GFXPRINT MINI: the 3x5 font of the HP 48 (pen step 4; M, N and W are 5 wide, step 6),
' 36 characters on a 144 pixel line. PC-G850 (144 x 48 pixels).
FONT MINI                       ' a redefined glyph: a 4 wide Q with a tail
    GLYPH "Q"
        ROW ".##."
        ROW "#..#"
        ROW "#..#"
        ROW "#.##"
        ROW ".###"
END FONT
CLS
title$ = "MINI FONT"
GFXPRINT MINI, (144 - GFXWIDTH(MINI, title$) + 1) \ 2, 0, title$     ' centred through GFXWIDTH
LINE (0, 6)-(143, 6)
GFXPRINT MINI, 0, 9, "THE QUICK BROWN FOX JUMPS OVER THE"
GFXPRINT MINI, 0, 15, "LAZY DOG 0123456789 !?#$%&()*+-=/"
GFXPRINT MINI, 0, 21, "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
GFXPRINT MINI, 0, 27, "0123456789 !" + CHR$(34) + "#$%&()*+,-./:;<=>?@"
GFXPRINT MINI, 0, 33, "MAN WIN: " ; GFXWIDTH(MINI, "MAN WIN"); " PIXELS WIDE"
FOR i% = 100 TO 160                ' OPAQUE redraws the same box, so the counter does not smear
    GFXPRINT MINI, 0, 42, "COUNT "; i%, OPAQUE
    GFLUSH
    DELAY 3
NEXT i%
WAITKEY " "
