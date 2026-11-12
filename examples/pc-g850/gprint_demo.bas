' GPRINT as in ROM BASIC: columns of 8 pixels (bit 0 = top), GCURSOR y = bottom pixel
' Row 0: values with ';' (trailing ';' keeps the cursor), then a new statement starts at x = 0
GCURSOR (4, 7)
GPRINT 1; 2; 4; 8; 16; 32; 64; 128;
GPRINT 255; 129; 255
GPRINT 24; 60; 126                      ' x went back to 0: overwrites the first columns
' Row 1: hex strings, upper and lower case, a variable
GCURSOR (4, 15)
GPRINT "3C4299A5A599423C";
a$ = "ff8181ff"
GPRINT a$
' Row 2: a 3-pair string, then a lone last character is ignored
GCURSOR (4, 23)
GPRINT "3C42"; "7E8"
' Row 3: a cell that straddles two text rows (y = 34 covers pixel rows 27..34)
GCURSOR (4, 34)
GPRINT 255; 129; 129; 255
' Row 4: the cursor is separate from PSET / LINE / PRINT
GCURSOR (4, 47)
PSET (100, 20)
LINE (60, 40)-(90, 40)
GPRINT 255; 129; 255
GFLUSH
WAITKEY " "
