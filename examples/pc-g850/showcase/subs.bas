' subs.bas -- section 7: SUB and FUNCTION (M6, SPEC 18; README "SUB and FUNCTION").
' Routines are static: no recursion, no stack frame, so a call costs very little.

DIM SHARED total%                           ' SHARED: visible inside every routine, not just here

' A FUNCTION returns a value by assigning to its own name; "$" makes it return a string.
' The text lives in one static buffer, so use it before the next call to the function.
FUNCTION Stars$(n%)
    Stars$ = STRING$(n%, "*")
END FUNCTION

' A SINGLE result comes back the same way. The parameters are BYVAL by default: the
' routine gets a copy, and a SINGLE argument is rounded for an INTEGER parameter.
FUNCTION Area!(w!, h!)
    Area! = w! * h! / 2
END FUNCTION

' BYREF passes the caller's variable itself (copied in and back out at return).
SUB Swap2(BYREF a%, BYREF b%)
    t% = a%                                 ' T% is local: a new T% on every call
    a% = b%
    b% = t%
END SUB

' STATIC keeps the locals between calls: this counts how often it was called.
FUNCTION Calls% STATIC
    n% = n% + 1
    Calls% = n%
END FUNCTION

' A SUB can name module-level variables with SHARED, and leave early with EXIT SUB.
SUB AddUp(v%)
    SHARED total%
    IF v% < 0 THEN EXIT SUB                 ' negative values are ignored
    total% = total% + v%
END SUB

' Calls nest: Twice calls Inc, and the arguments of one call may be calls themselves.
FUNCTION Inc%(v%)
    Inc% = v% + 1
END FUNCTION

FUNCTION Twice%(v%)
    Twice% = Inc(Inc(v%)) * 2
END FUNCTION

SUB DemoSubs
    CLS
    PRINT "STARS "; Stars$(5); " "; LEN(Stars$(3))
    PRINT "AREA 3x5/2 = "; Area!(3, 5)

    p% = 1 : q% = 2
    Swap2 p%, q%                            ' a call can be written like a statement
    CALL Swap2(p%, q%)                      ' or with CALL and brackets
    Swap2 p%, q%
    PRINT "SWAP "; p%; " "; q%
    More 1, 2

    c% = Calls% : c% = Calls% : c% = Calls%
    PRINT "STATIC CALLS "; c%
    total% = 0
    neg% = -5
    AddUp 10 : AddUp neg% : AddUp 7
    PRINT "SHARED TOTAL "; total%
    PRINT "NESTED "; Twice(Inc(1))          ' Inc(1) = 2, Twice(2) = Inc(Inc(2)) * 2 = 8
    Finish 7
END SUB
