' basics.bas -- section 1: PRINT, LOCATE, CLS, the types and the operators (SPEC 3 and 4.2).

SUB DemoBasics
    ' DIM ... AS declares a type without a suffix. BYTE is 0..255, STRING * n holds n characters.
    DIM small AS BYTE, f AS SINGLE, s AS STRING * 8
    CLS                                     ' clear the screen and home the cursor

    ' PRINT: ";" glues the items together, "," jumps to the next 12-column zone. A ";" at the
    ' end keeps the cursor where it is, otherwise the next PRINT starts on a new line.
    PRINT "ABC"; "DEF"; 12; "G"
    PRINT "ONE", "TWO"
    ' LOCATE column, row puts the cursor anywhere: column 0..23, row 0..5.
    LOCATE 8, 2 : PRINT "AT 8,2";

    ' Types. A plain name (or %) is a signed 16-bit INTEGER, the default.
    n% = 32767
    n% = n% + 1                             ' overflow wraps silently: 32767 + 1 = -32768
    small = 250
    small = small + 10                      ' a BYTE wraps at 256: 260 becomes 4
    f = 2 / 3                               ' "/" always gives a SINGLE, about 7 digits
    s = "TOO LONG TEXT"                     ' a STRING * 8 keeps 8 characters, the rest is cut
    LOCATE 0, 3 : PRINT n%; " "; small;
    LOCATE 0, 4 : PRINT f; " "; s;
    More 1, 2

    ' Operators. "\" is integer division, MOD its remainder; both truncate toward zero.
    PRINT "7\2="; 7 \ 2; " -7\2="; -7 \ 2
    PRINT "7 MOD 2="; 7 MOD 2; " -7 MOD 2="; -7 MOD 2
    ' "^" and "/" give a SINGLE even for whole numbers.
    PRINT "2^10="; 2 ^ 10; " 7/2="; 7 / 2
    ' AND OR XOR NOT work on all 16 bits, and a comparison is -1 (true) or 0 (false).
    PRINT "6 AND 3="; 6 AND 3; " 6 OR 3="; 6 OR 3
    PRINT "6 XOR 3="; 6 XOR 3; " NOT 0="; NOT 0
    Finish 1
END SUB
