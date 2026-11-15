.686

.model flat, c

public liczba_przeciwna

.code
liczba_przeciwna PROC
	push ebp
	mov ebp, esp
	push ebx

	mov ebx, [ebp+8]
	mov eax, [ebx]
	neg eax
	mov [ebx], eax

	pop ebx
	pop ebp

	ret
liczba_przeciwna ENDP

END
