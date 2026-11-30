.686
.XMM
.model flat, c
.code

int2float PROC
	push ebp
	mov ebp, esp
	push esi
	push edi

	mov esi, DWORD PTR [ebp+8] ; int
	mov edi, DWORD PTR [ebp+12] ; float

	xorps xmm0, xmm0
	cvtpi2ps xmm0, QWORD PTR [esi] ; convert 2 ints
	movlps QWORD PTR [edi], xmm0 ; write 2 floats

	pop edi
	pop esi
	pop ebp
	ret
int2float ENDP

END
