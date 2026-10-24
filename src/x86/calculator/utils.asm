.386
.model flat, stdcall

EXTERN GetStdHandle@4 : PROC
EXTERN ReadConsoleA@20 : PROC
EXTERN WriteConsoleA@20 : PROC

STD_INPUT_HANDLE EQU -10
STD_OUTPUT_HANDLE EQU -11
STD_ERROR_HANDLE EQU -12

; VOLATILE: ECX, EDX, EAX
; NON-VOLATILE: ESP, ESI, EDI, EBP, EBX

.data
	chars_written_amount DWORD ?

.code
print PROC buffer:DWORD, buffer_length:DWORD
	mov edx, buffer
	mov ecx, buffer_length

	; HANDLE WINAPI GetStdHandle(
	;   _In_ DWORD nStdHandle
	; );
	push STD_OUTPUT_HANDLE
	call GetStdHandle@4
	; Handle now in eax

	; BOOL WINAPI WriteConsole(
	;   _In_ HANDLE hConsoleOutput,
	;   _In_ const VOID *lpBuffer,
	;   _In_ DWORD nNumberOfCharsToWrite,
	;   _Out_opt_ LPDWORD lpNumberOfCharsWritten,
	;   _Reserved_ LPVOID lpReserved
	; );
	push 0
	push OFFSET chars_written_amount
	push ecx ; buffer_length
	push edx ; buffer
	push eax ; Handle
	call WriteConsoleA@20

	ret
print ENDP

str_to_int PROC string:DWORD, string_length:DWORD
	push esi

	mov  esi, string
	mov  ecx, string_length
	xor  eax, eax ; result = 0

	test ecx, ecx
	jz   done

	convert_loop:
		movzx edx, BYTE PTR [esi]     ; digit character
		sub   edx, '0'                ; convert ASCII digit to value

		imul  eax, eax, 10            ; result *= 10
		add   eax, edx                ; result += digit

		inc   esi                     ; next character
		dec   ecx
		jnz   convert_loop

	done:
	pop esi
	ret
str_to_int ENDP

int_to_str PROC number:DWORD

	ret
int_to_str ENDP

END
