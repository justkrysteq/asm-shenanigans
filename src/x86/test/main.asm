.686
.model flat, stdcall

EXTERN display_eax@0 : PROC
EXTERN ExitProcess@4 : PROC

.code
main PROC C
	mov eax, 1
	call display_eax@0

	push 0
	call ExitProcess@4
main ENDP

END main
