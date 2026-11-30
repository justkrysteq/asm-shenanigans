.686
.model flat, c

.data
zmienna real4 ?

.code
nowy_exp PROC
	push ebp
	mov ebp, esp

	fld DWORD PTR [ebp+8] ; x

	mov esi, 1
	fld1
	fld1

	forloop:
		fmul st, st(2)

		push esi
		fidiv DWORD PTR [esp]
		add esp, 4

		fadd st(1), st(0)

		inc esi
		cmp esi, 21
		jb forloop

	fstp st
	fstp st(1)

	pop ebp

	ret
nowy_exp ENDP

END
