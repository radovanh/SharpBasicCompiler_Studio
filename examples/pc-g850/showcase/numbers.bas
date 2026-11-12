' numbers.bas -- section 5: SINGLE maths, angle modes and integer limits (SPEC 3).

SUB DemoNumbers
    CLS
    ' SINGLE is IEEE single precision: about 7 digits. The math functions are accurate to
    ' about 3e-7. The float library is linked only because a program uses SINGLE.
    PRINT "SQR(2)="; SQR(2)
    ' Angles are in degrees by default, as on the Sharp.
    PRINT "SIN 30="; SIN(30); " COS 60="; COS(60)
    RADIAN                                  ' from here on angles are in radians
    PRINT "SIN(PI/6)="; SIN(PI / 6)
    DEGREE                                  ' back to degrees (GRAD gives gradians)
    PRINT "LN 10="; LN(10)
    PRINT "EXP 1="; EXP(1)
    More 1, 2

    ' INT rounds down, FIX cuts the fraction, CINT rounds to the nearest INTEGER.
    x! = -2.4
    PRINT "INT="; INT(x!); " FIX="; FIX(x!); " CINT="; CINT(x!)
    ' PRINT shows a SINGLE with up to 7 digits and no trailing zeros.
    PRINT "1/3="; 1 / 3; " 2^-3="; 2 ^ -3
    PRINT "PI*1E6="; PI * 1E6

    ' INTEGER maths wraps silently at 16 bits: 200 * 200 is 40000, which does not fit.
    a% = 200
    b% = a% * a%
    PRINT "200*200="; b%; " (INTEGER)"
    ' A SINGLE keeps going; storing it into an INTEGER rounds (and stops with
    ' MATH ERROR when it is out of range, so this demo does not try).
    c! = a% * 200!
    PRINT "200*200="; c!; " (SINGLE)"
    Finish 5
END SUB
