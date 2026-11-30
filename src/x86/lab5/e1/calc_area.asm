.386
.model flat, C

.code
calc_area PROC
	fld DWORD PTR [esp + 4] ; st(0) = r
	fmul st, st
	fldpi ; st(0) = pi, st(1) = r*r
	fmulp st(1), st

	ret
calc_area ENDP

END
