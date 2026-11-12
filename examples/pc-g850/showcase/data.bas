' data.bas -- section 3: arrays, CONST and DATA/READ/RESTORE (SPEC 4.2, M2).

' CONST names a value at compile time. It costs no memory and is visible everywhere,
' also inside SUBs. The right side may use earlier constants.
CONST NSQ = 5, ROWS3 = 2, COLS3 = 3

SUB DemoData
    ' DIM a(n) gives the elements 0..n (so NSQ + 1 of them). Bounds must be constants.
    ' Subscripts are not checked at run time: stay inside them.
    DIM sq%(NSQ)
    ' AS BYTE: one byte per element (0..255), the right type for big tables and sprites.
    DIM tbl(7) AS BYTE
    ' Two subscripts make a two-dimensional array: (row, column).
    DIM grid%(ROWS3, COLS3)
    ' Arrays live in zeroed RAM behind the program, so they add nothing to the load size.
    ' A DIM inside a SUB is not cleared on every call, so fill what you read.
    CLS

    FOR i% = 0 TO NSQ
        sq%(i%) = i% * i%
    NEXT i%
    PRINT "SQ:";
    FOR i% = 0 TO NSQ
        PRINT " "; sq%(i%);
    NEXT i%
    PRINT

    FOR i% = 0 TO 7
        tbl(i%) = 200 + i% * 20             ' 200, 220, 240, 260, ...
    NEXT i%
    PRINT "BYTE(3)="; tbl(3); " BYTE(7)="; tbl(7) ' a BYTE store wraps at 256

    FOR r% = 0 TO ROWS3
        FOR c% = 0 TO COLS3
            grid%(r%, c%) = r% * 10 + c%
        NEXT c%
    NEXT r%
    PRINT "GRID(2,3)="; grid%(2, 3); " (1,1)="; grid%(1, 1)

    ' DATA holds constants in program order; READ takes the next ones.
    ' RESTORE label starts reading again at the DATA line that follows that label.
    RESTORE Evens
    READ a%, b%, c%
    PRINT "EVENS:"; a%; ","; b%; ","; c%
    RESTORE Odds
    READ a%, b%
    PRINT "ODDS:"; a%; ","; b%;
    Finish 3
    EXIT SUB

Evens:
    DATA 2, 4, 6, 8
Odds:
    DATA 11, 13, 15
END SUB
