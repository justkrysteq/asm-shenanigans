.386
.model flat, stdcall

EXTERN GetStdHandle@4 : PROC
EXTERN ReadConsoleA@20 : PROC
EXTERN WriteConsoleA@20 : PROC
EXTERN print@8 : PROC
EXTERN str_to_int@8 : PROC

STD_INPUT_HANDLE EQU -10
STD_OUTPUT_HANDLE EQU -11
STD_ERROR_HANDLE EQU -12

; VOLATILE: ECX, EDX, EAX
; NON-VOLATILE: ESP, ESI, EDI, EBP, EBX

text_buffer_length EQU 128

.data
	text_buffer BYTE text_buffer_length DUP(0)
	output_text_buffer BYTE "Halo", 10, 0
	output_text_buffer_length DWORD $-output_text_buffer-1
	chars_written_amount DWORD ?
	test_strint BYTE "77"
	char_buffer BYTE 0

.code
main PROC
	; print(
	;   buffer
	;   buffer_length
	; )
	push output_text_buffer_length
	push OFFSET output_text_buffer
	call print@8

	push 2
	push OFFSET test_strint
	call str_to_int@8 ; result in eax

	mov BYTE PTR [char_buffer], al ; AL is the low byte of EAX (77 = 'M')
	mov BYTE PTR [char_buffer+1], 10

	push 2
	push OFFSET char_buffer
	call print@8

	ret
main ENDP
END
