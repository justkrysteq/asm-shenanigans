.686
.model flat, c

.code
is_prime PROC
	push ebp
	mov ebp, esp
	push esi

	mov eax, [ebp+8]
	cmp eax, 1
	jle not_prime

	cmp eax, 2
	je prime

	mov ecx, eax
	shr ecx, 1 ; divide ecx by 2
	mov esi, 2
	forloop:
		mov eax, [ebp+8]
		xor edx, edx
		div esi

		; if eax % esi == 0: not prime, else continue checking
		test edx, edx
		jz not_prime

		inc esi
		loop forloop

	prime:
	mov eax, 1

	done:
	pop esi
	pop ebp
	ret

	not_prime:
	xor eax, eax
	jmp done
is_prime ENDP

END
