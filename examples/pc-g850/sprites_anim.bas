' sprites_anim.bas -- SBC example: frames, FLIP by direction, HIT and SAVEBG / RESTBG.
' A walker (one SPRITE with four frames) paces between two walls and turns round at a
' block. The frame follows the x position, so the legs move as it walks. The picture
' looks right (it has a nose); FLIP turns it left-right when it walks left, with no IF:
' FLIP takes a number whose bit 0 is "mirror left-right" and bit 1 "mirror top-bottom",
' and (DX < 0) AND 1 is 1 for a walk to the left and 0 for a walk to the right.
' HIT(x1, y1, w1, h1, x2, y2, w2, h2) is true (-1) when the two rectangles overlap;
' rectangles that only touch do not count. The walker is tested at the place it is about
' to go to, so it never enters the block. RESTBG / SAVEBG keep the background (the floor
' and the block) whole under the moving walker. Any key ends the program.
OPTION BGSLOTS 1
CONST LEFTWALL = 3, RIGHTWALL = 125, FLOOR = 44
CONST BX = 80, BY = 30, BW = 12, BH = 14           ' the block
X = 10 : Y = FLOOR - 16 : DX = 1 : HITS = 0
CLS
LINE (0, FLOOR)-(143, FLOOR)                       ' the floor
LINE (BX, BY)-(BX + BW - 1, BY + BH - 1), , BF     ' the block
LOCATE 1, 1 : PRINT "TURNS";
SAVEBG 0, X, Y, Walker
PUTSPRITE Walker, X, Y, 0, MASK
DO
    RESTBG 0
    NX = X + DX
    IF NX < LEFTWALL OR NX > RIGHTWALL THEN
        DX = -DX                                   ' a wall
    ELSEIF HIT(NX, Y, 16, 16, BX, BY, BW, BH) THEN
        DX = -DX                                   ' the block
        HITS = HITS + 1
        LOCATE 8, 1 : PRINT HITS;
    ELSE
        X = NX
    END IF
    F = (X \ 3) AND 3                              ' the walking frame
    SAVEBG 0, X, Y, Walker
    PUTSPRITE Walker, X, Y, F, MASK, FLIP (DX < 0) AND 1
    GFLUSH
    DELAY 25
LOOP WHILE INKEY$ = ""
END

SPRITE Walker, 16, 16, FRAMES 4
    ROW "......####......"
    ROW ".....######....."
    ROW ".....#######...."
    ROW "......####......"
    ROW ".......##......."
    ROW "....########...."
    ROW "...##.####.##..."
    ROW "...##.####.##..."
    ROW "......####......"
    ROW "......####......"
    ROW ".....##..##....."
    ROW "....##....##...."
    ROW "...##......##..."
    ROW "..##........##.."
    ROW "..##........##.."
    ROW ".###........###."
FRAME
    ROW "......####......"
    ROW ".....######....."
    ROW ".....#######...."
    ROW "......####......"
    ROW ".......##......."
    ROW "....########...."
    ROW "...##.####.##..."
    ROW "...##.####.##..."
    ROW "......####......"
    ROW "......####......"
    ROW "......##..##...."
    ROW "......##..##...."
    ROW ".....##....##..."
    ROW ".....##....##..."
    ROW ".....##....##..."
    ROW "....###....###.."
FRAME
    ROW "......####......"
    ROW ".....######....."
    ROW ".....#######...."
    ROW "......####......"
    ROW ".......##......."
    ROW "....########...."
    ROW "...##.####.##..."
    ROW "...##.####.##..."
    ROW "......####......"
    ROW "......####......"
    ROW ".......##......."
    ROW ".......##......."
    ROW ".......##......."
    ROW ".......##......."
    ROW ".......##......."
    ROW "......####......"
FRAME
    ROW "......####......"
    ROW ".....######....."
    ROW ".....#######...."
    ROW "......####......"
    ROW ".......##......."
    ROW "....########...."
    ROW "...##.####.##..."
    ROW "...##.####.##..."
    ROW "......####......"
    ROW "......####......"
    ROW "....##..##......"
    ROW "....##..##......"
    ROW "...##....##....."
    ROW "...##....##....."
    ROW "...##....##....."
    ROW "..###....###...."
END SPRITE
