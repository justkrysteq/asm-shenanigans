.386
.model flat, C

.code
calc_l PROC
	fld DWORD PTR [esp + 4] ; st(0) = r
	fadd st, st
	fldpi ; st(0) = pi, st(1) = 2r
	fmulp st(1), st

	ret
calc_l ENDP

END
