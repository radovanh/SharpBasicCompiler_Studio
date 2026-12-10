$TARGET PC-G850

' INPUTN reads a number: the keys that are not part of it do nothing.
DIM t AS SINGLE
CLS
INPUTN "AGE:"; age%, 3
INPUTN "TEMP:"; t, 6, 3
PRINT "AGE "; age%
PRINT "TEMP "; t
PRINT "NEXT YEAR "; age% + 1
WAITKEY