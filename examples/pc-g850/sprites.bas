' sprites.bas -- SBC G1 example: eight sprites (six 8x8 balls, two 16x16 faces)
' bounce around the screen and partly out over every edge.
' PUTSPRITE draws with XOR, so drawing a sprite a second time at the same
' place erases it and the background comes back. Any key ends the program.
' The SPRITE blocks are declarations; they may stand after the code that uses them.

DIM X(7), Y(7), DX(7), DY(7)
CLS
LINE (0, 0)-(143, 47), , B
LINE (40, 16)-(103, 31), , BF
LOCATE 9, 2 : PRINT "SPRITES"
FOR I = 0 TO 7
    X(I) = I * 17 : Y(I) = (I * 11) MOD 40
    DX(I) = 1 + (I MOD 3) : DY(I) = 1 + (I MOD 2)
    IF I MOD 2 THEN DX(I) = -DX(I)
    GOSUB DRAW
NEXT
DO
    FOR I = 0 TO 7
        GOSUB DRAW                      ' erase at the old place
        X(I) = X(I) + DX(I) : Y(I) = Y(I) + DY(I)
        IF X(I) < -6 OR X(I) > 134 THEN DX(I) = -DX(I)
        IF Y(I) < -6 OR Y(I) > 40 THEN DY(I) = -DY(I)
        GOSUB DRAW                      ' draw at the new place
    NEXT
    GFLUSH
LOOP WHILE INKEY$ = ""
END

DRAW:
    IF I < 6 THEN PUTSPRITE Ball, X(I), Y(I) ELSE PUTSPRITE Face, X(I), Y(I)
    RETURN

SPRITE Ball, 8, 8
    ROW "..####.."
    ROW ".##..##."
    ROW "##.##.##"
    ROW "#.####.#"
    ROW "#.####.#"
    ROW "##.##.##"
    ROW ".##..##."
    ROW "..####.."
END SPRITE

SPRITE Face, 16, 16
    ROW ".....######....."
    ROW "...##......##..."
    ROW "..#..........#.."
    ROW ".#............#."
    ROW ".#...##..##...#."
    ROW "#....##..##....#"
    ROW "#..............#"
    ROW "#......##......#"
    ROW "#......##......#"
    ROW "#..#........#..#"
    ROW "#...#......#...#"
    ROW ".#...######...#."
    ROW ".#............#."
    ROW "..#..........#.."
    ROW "...##......##..."
    ROW ".....######....."
END SPRITE
