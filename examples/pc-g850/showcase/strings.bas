' strings.bas -- section 4: string functions (SPEC 4.2, M5; README "String functions").

SUB DemoStrings
    ' A string holds up to 31 characters unless DIM says otherwise (DIM n$*12).
    CLS
    a$ = "HELLO WORLD"

    ' LEFT$(s, n) and RIGHT$(s, n) take n characters from either end,
    ' MID$(s, start, n) from the middle; start counts from 1.
    PRINT LEFT$(a$, 5); "|"; RIGHT$(a$, 5); "|"; MID$(a$, 4, 3)

    ' MID$ on the left of "=" overwrites part of the string in place; its length stays.
    MID$(a$, 1, 1) = "J"
    PRINT a$

    ' INSTR([start,] s, t) is the 1-based position of t in s, or 0 when it is not there.
    PRINT "INSTR "; INSTR(a$, "WOR"); " "; INSTR(a$, "XYZ"); " "; INSTR(6, a$, "L")

    ' VAL% turns text into an INTEGER (VAL gives a SINGLE); STR$ goes back, without the
    ' leading space some BASICs add. "+" joins strings.
    n% = VAL%("40") + 2
    PRINT "VAL "; n%; " STR$ "; STR$(n%) + "!"

    ' CHR$ makes a character from its code, ASC gives the code of the first character.
    PRINT CHR$(72); CHR$(105); " ASC(A)="; ASC("A")
    More 1, 3

    PRINT UCASE$("mixed"); " "; LCASE$("CASE") ' change the case of every letter

    ' Comparisons use the character codes, so "ABC" < "ABD" and "b" > "B". True is -1.
    PRINT "ABC<ABD "; "ABC" < "ABD"; "  b>B "; "b" > "B"

    ' A$ = A$ + x$ appends in place; a result longer than the capacity is cut silently.
    b$ = "ab"
    FOR i% = 1 TO 4
        b$ = b$ + b$
    NEXT i%
    PRINT "LEN "; LEN(b$); " "; LEFT$(b$, 6)

    ' SPACE$(n) and STRING$(n, c) make runs of one character; LTRIM$ and RTRIM$ cut spaces.
    PRINT "[" + SPACE$(2) + STRING$(3, "*") + "]"; LEN(LTRIM$("  x "))
    PRINT "[" + RTRIM$("pad   ") + "]"; HEX$(255)
    More 2, 3

    ' INPUT shows a prompt and reads a line into a variable (BREAK ends the program).
    ' LINE INPUT takes the whole line as it is, spaces and commas included, where INPUT of
    ' a string stops at a comma. The line editor is the library's own (backspace works).
    ' Typing on the last row scrolls the screen, hence the CLS afterwards.
    LOCATE 0, 5
    INPUT "NAME? "; nm$
    CLS
    LOCATE 0, 5
    LINE INPUT "TEXT? "; tx$
    CLS
    PRINT "HELLO "; nm$; " ("; LEN(nm$); ")"
    PRINT "LINE ["; tx$; "] ("; LEN(tx$); ")"
    Finish 4
END SUB
