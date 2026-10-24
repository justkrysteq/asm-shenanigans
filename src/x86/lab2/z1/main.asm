.686
.model flat, stdcall

EXTERN ExitProcess@4 : PROC
EXTERN _write : PROC

.data
	tekst BYTE 10, "Nazywam si", 234, " ...", 10
		BYTE "M", 243, "j pierwszy 32-bitowy program "
		BYTE "asemblerowy dzia", 179, "a ju", 191, " poprawnie!", 10

.code
main PROC
	mov ecx, 120

	push ecx ; str_len
	push DWORD PTR OFFSET tekst
	push DWORD PTR 1
	call _write

	add esp, 12

	push DWORD PTR 0
	call ExitProcess@4
main ENDP

END
