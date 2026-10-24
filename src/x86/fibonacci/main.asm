.386
.model flat, stdcall

EXTERN GetStdHandle@4 : PROC
EXTERN WriteConsoleA@20 : PROC

STD_OUTPUT_HANDLE EQU -11
chr_length EQU 256

.data
	chr BYTE chr_length DUP(0)
	chars_written DWORD ?

; VOLATILE: ECX, EDX, EAX
; NON-VOLATILE: ESP, ESI, EDI, EBP, EBX

.code
main PROC
	mov eax, 7
	call fibonacci

	push eax
	call print_int

	xor eax, eax ; return 0 from main
	ret

main ENDP

fibonacci PROC ; EAX - which number to print
	mov ecx, 0 ; prev
	mov edx, 1 ; curr

	test eax, eax
	jnz endif1
		ret
	endif1:
	
	cmp eax, 1
	jne endif2
		ret
	endif2:

	sub eax, 1
	push ebx ; i for forloop
	mov ebx, 0
	push esi ; next
	startforloop:
		mov esi, ecx
		add esi, edx

		mov ecx, edx
		mov edx, esi

		inc ebx
		cmp eax, ebx
		jne startforloop

	pop esi
	pop ebx

	mov eax, edx
	ret
fibonacci ENDP

print_int PROC val:DWORD
	; save non-volatile registers
	push ebx
	push esi
	push edi
	push ebp

	mov eax, val
	mov esi, OFFSET chr
	
	mov ebx, 0

	; --- LENGTH DETECTOR --- 
	; ebx = number length
	mov edi, 10
	mov cl, '0'
	length_detector:
		xor edx, edx
		div edi

		add dl, cl
		push edx

		inc ebx

		test eax, eax
		jnz length_detector

	; --- STRING CONSTRUCTOR ---
	mov ecx, 0

	string_constructor:
		pop edx
		mov BYTE ptr [esi+ecx], dl
		inc ecx
		cmp ecx, ebx
		jne string_constructor

	mov BYTE ptr [esi+ecx], 10 ; \n
	inc ebx

	; --- PRINTING ---
	push STD_OUTPUT_HANDLE
	call GetStdHandle@4

	mov esi, eax

	; WriteConsoleA(
	;     handle,
	;     message,
	;     messageLength,
	;     &charsWritten,
	;     NULL
	; )
	push 0
	push OFFSET chars_written
	push ebx
	push OFFSET chr
	push esi
	call WriteConsoleA@20

	pop ebp
	pop edi
	pop esi
	pop ebx

	ret
print_int ENDP

END
