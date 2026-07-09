; Custom Assembly Program for 8-bit CPU
LDI R1, 10
LDI R2, 9
SUB R3, R1, R2
BR BZ, 6 
LDI R4, 00
JMP 7
LDI R4, 255
JMP 7

