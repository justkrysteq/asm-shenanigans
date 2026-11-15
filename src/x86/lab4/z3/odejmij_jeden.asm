.686
.model flat, c

.code
odejmij_jeden PROC
	push ebp
	mov ebp, esp
	push ebx
	push ecx

	mov ebx, [ebp+8]
	mov ecx, [ebx]
	mov eax, [ecx]
	dec eax
	mov [ecx], eax

	pop ecx
	pop ebx
	pop ebp

	ret
odejmij_jeden ENDP
END
