.686
.XMM
.model flat, C

.data
ALIGN 16
ones REAL4 1.0, 1.0, 1.0, 1.0

.code
pm_jeden PROC
	push ebp
	mov ebp, esp

	mov eax, [ebp+8]
	movups xmm0, XMMWORD PTR [eax] ; read 4 floats
	movaps xmm1, XMMWORD PTR [ones] ; load ones
	addsubps xmm0, xmm1
	movups XMMWORD PTR [eax], xmm0 ; save

	pop  ebp
	ret
pm_jeden ENDP

END
