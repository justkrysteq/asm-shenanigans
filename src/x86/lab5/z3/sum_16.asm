.386
.xmm
.model flat, C

.code
sum_16 PROC
	push ebp
	mov ebp, esp

	mov eax, [ebp+8]
	movdqu xmm0, xmmword ptr [eax]

	mov eax, [ebp+12]
	movdqu xmm1, xmmword ptr [eax]

	paddsb xmm0, xmm1

	mov eax, [ebp+16]
	movdqu xmmword ptr [eax], xmm0

	pop ebp
	ret
sum_16 ENDP

END
