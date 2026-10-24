.686
.model flat, stdcall

EXTERN _write : PROC

.data
	hex_symbols BYTE '0123456789ABCDEF'

.code
display_eax PROC
	pusha

	sub esp, 12
	mov edi, esp

	mov ecx, 8
	mov esi, 1

	ptl3hex:
		rol eax, 4

		mov ebx, eax
		and ebx, 0000000FH
		mov dl, hex_symbols[ebx]

		mov [edi][esi], dl
		inc esi

		loop ptl3hex

	mov BYTE PTR [edi][0], 10
	mov BYTE PTR [edi][9], 10

	push 10
	push edi
	push 1
	call _write

	add esp, 24

	popa
	ret
display_eax ENDP

END
