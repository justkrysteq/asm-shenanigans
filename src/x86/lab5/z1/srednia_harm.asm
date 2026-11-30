.686
.model flat, c

public srednia_harm

.data
zmienna real4 ?

.code
srednia_harm PROC
	push ebp
	mov ebp, esp

	mov eax, [ebp+8] ; n
	mov ecx, [ebp+12] ; tablica

	mov [zmienna], ecx
	fild DWORD PTR [zmienna]

	fldz

	forloop:
		fld1 ; st(0)
		fld DWORD PTR [eax + ecx*4-4]
		fdivp

		faddp

		loop forloop

	fdivp

	pop ebp

	ret
srednia_harm ENDP

END
