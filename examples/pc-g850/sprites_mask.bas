' sprites_mask.bas -- SBC example: PUTSPRITE ..., MASK against PUTSPRITE (XOR), and
' SAVEBG / RESTBG to move a MASK sprite without redrawing the background by hand.
' In a SPRITE block '#' is a set pixel, 'o' a clear pixel and '.' a transparent one.
' MASK draws the '#' and 'o' pixels as they are and leaves the '.' pixels alone, so the
' face keeps its white outline on the striped background. XOR inverts the '#' pixels
' only (drawing again erases), so on stripes the face is harder to read.
' A MASK sprite is not erased by drawing it again. SAVEBG keeps the screen under the
' place the sprite is about to cover, RESTBG puts it back: the loop below is
'     RESTBG (old place)  /  SAVEBG (new place)  /  PUTSPRITE ... MASK
' With several moving sprites, restore them in the reverse order of saving.
' Any key ends the program.
OPTION BGSLOTS 1                        ' one background slot is enough for one moving sprite
CLS
FOR X = 0 TO 143 STEP 4
    LINE (X, 0)-(X, 47)
NEXT
PUTSPRITE Face, 8, 4, XOR
PUTSPRITE Face, 8, 26, MASK
X = 40 : DX = 1
SAVEBG 0, X, 16, Face
PUTSPRITE Face, X, 16, MASK
DO
    RESTBG 0                            ' the stripes come back under the old place
    X = X + DX
    IF X <= 30 OR X >= 126 THEN DX = -DX
    SAVEBG 0, X, 16, Face               ' keep what is under the new place
    PUTSPRITE Face, X, 16, MASK
    GFLUSH
    DELAY 20
LOOP WHILE INKEY$ = ""
END

SPRITE Face, 16, 16
    ROW "...oooooooooo..."
    ROW "..oo########oo.."
    ROW ".oo##oooooo##oo."
    ROW "oo#oooooooooo#oo"
    ROW "o#ooo##oo##ooo#o"
    ROW "o#ooo##oo##ooo#o"
    ROW "o#oooooooooooo#o"
    ROW "o#oooooo#ooooo#o"
    ROW "o#oooooo#ooooo#o"
    ROW "o#oo#oooooo#oo#o"
    ROW "o#ooo######ooo#o"
    ROW "oo#oooooooooo#oo"
    ROW ".oo##oooooo##oo."
    ROW "..oo########oo.."
    ROW "...oooooooooo..."
    ROW "................"
END SPRITE
