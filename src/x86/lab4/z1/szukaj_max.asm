.686
.model flat, c

public szukaj4_max

.code
szukaj4_max PROC ; w = ebp+8, x = ebp+12, y = ebp+16, z = ebp+20
	push ebp
	mov ebp, esp

	mov eax, 80000000h ; -inf, edx -> current_max

	mov edx, 8 ; index for w, x, y, z in ebp
	forloop:
		cmp eax, [ebp+edx]
		jge not_greater
		mov eax, [ebp+edx] ; set new max if larger

		not_greater:
		add edx, 4
		
		cmp edx, 24
		jne forloop

	pop ebp
	ret
szukaj4_max ENDP

END
