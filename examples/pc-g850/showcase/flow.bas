' flow.bas -- section 2: control flow (SPEC 4.2, M1 and M2).

SUB DemoFlow
    CLS
    ' Block IF: the first true branch runs; ELSEIF and ELSE are optional.
    PRINT "IF:";
    FOR t% = 5 TO 25 STEP 10                ' STEP 10: the values 5, 15, 25
        IF t% < 10 THEN
            PRINT " LOW";
        ELSEIF t% < 20 THEN
            PRINT " MID";
        ELSE
            PRINT " HIGH";
        END IF
    NEXT t%
    PRINT

    ' FOR counts down with a negative STEP; EXIT FOR leaves the loop early.
    PRINT "FOR:";
    FOR i% = 10 TO 1 STEP -3
        PRINT " "; i%;
        IF i% < 5 THEN EXIT FOR             ' stops at 4 although the range goes on to 1
    NEXT i%
    PRINT

    ' WHILE tests before every round, so it can run zero times.
    PRINT "WHILE:";
    n% = 1
    WHILE n% < 50
        PRINT " "; n%;
        n% = n% * 2
    WEND
    PRINT

    ' DO ... LOOP WHILE tests at the bottom: the body runs at least once.
    PRINT "DO:";
    k% = 3
    DO
        PRINT " "; k%;
        k% = k% - 1
    LOOP WHILE k% > 0
    PRINT

    ' REPEAT ... UNTIL is the Sharp form of "loop until the condition is true".
    PRINT "REPEAT:";
    r% = 0
    REPEAT
        r% = r% + 3
        PRINT " "; r%;
    UNTIL r% >= 9
    More 1, 3

    ' SELECT CASE takes a list, a range ("a TO b") or a comparison ("IS > n").
    PRINT "SELECT:"
    FOR k% = 1 TO 4
        v% = k% * k% * 7 - 5                ' 2, 23, 58, 107
        SELECT CASE v%
            CASE 1, 2, 3
                tag$ = "LIST"
            CASE 4 TO 30
                tag$ = "RANGE"
            CASE IS >= 100
                tag$ = "BIG"
            CASE ELSE
                tag$ = "ELSE"
        END SELECT
        PRINT v%; "="; tag$; " ";
    NEXT k%
    PRINT

    ' ON n GOSUB picks the n-th label of the list; 0 or too large falls through.
    ' GOSUB runs a piece of the SUB and RETURN comes back to the next statement.
    PRINT "ON:";
    FOR n% = 0 TO 3
        ON n% GOSUB FlowOne, FlowTwo
        PRINT ".";
    NEXT n%
    PRINT
    PRINT "GOSUB:";
    GOSUB FlowTwo
    More 2, 3

    ' SWITCH / CASE / DEFAULT / ENDSWITCH is Sharp's spelling of SELECT CASE.
    PRINT "SWITCH:";
    FOR k% = 1 TO 3
        SWITCH k%
            CASE 1 : PRINT " ONE";
            CASE 2 : PRINT " TWO";
            DEFAULT : PRINT " MANY";
        ENDSWITCH
    NEXT k%
    PRINT

    ' RND(n) is a random number from 1 to n. RANDOMIZE with a seed restarts the generator
    ' at a fixed point, so the same seed gives the same numbers (a bare RANDOMIZE would
    ' seed it from the clock, different every run).
    RANDOMIZE 5
    a% = RND(6)
    RANDOMIZE 5
    b% = RND(6)
    PRINT "ROLL "; a%; " AGAIN "; b%
    PRINT "SAME SEED: "; a% = b%
    Finish 2
    EXIT SUB                                ' the pieces below must not be run by falling in

FlowOne:
    PRINT "A";
    RETURN
FlowTwo:
    PRINT "B";
    RETURN
END SUB
