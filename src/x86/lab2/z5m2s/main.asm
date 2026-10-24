.686
.model flat, stdcall

EXTERN GetStdHandle@4:PROC
EXTERN WriteConsoleA@20:PROC
EXTERN ExitProcess@4 : PROC
EXTERN _write : PROC
EXTERN _read : PROC

STD_OUTPUT_HANDLE EQU -11
chr_length EQU 256
MAX_ZNAKOW EQU 80
ILE_POLSKICH_ZNAKOW EQU 9

.data
	chr BYTE chr_length DUP(0)
	charsWritten DWORD ?

	tekst_pocz BYTE 10, "Prosze napisac jakis tekst "
		BYTE "i nacisnac Enter", 10
	koniec_t LABEL BYTE

	magazyn BYTE MAX_ZNAKOW DUP (?)
	liczba_znakow DWORD ?

	; Windows-1250: ą ć ę ł ń ó ś ź ż
	male_polskie BYTE 185, 230, 234, 179, 241, 243, 156, 159, 191
	duze_polskie BYTE 165, 198, 202, 163, 209, 211, 140, 143, 175

	ile_slow DWORD 0
	ile_liter DWORD 0
	ile_malych_liter DWORD 0
	ile_duzych_liter DWORD 0

	ile_slow_tekst BYTE "Ile slow: "
	ile_liter_tekst BYTE "Ile liter: "
	ile_malych_liter_tekst BYTE "Ile malych liter: "
	ile_duzych_liter_tekst BYTE "Ile duzych liter: "

	; 0 = poza słowem, 1 = wewnątrz słowa
	w_slowie BYTE 0

.code
main PROC
	; Wyświetlenie tekstu informacyjnego
	mov ecx, OFFSET koniec_t
	sub ecx, OFFSET tekst_pocz
	push ecx
	push OFFSET tekst_pocz
	push 1
	call _write
	add esp, 12

	; Odczyt tekstu
	push MAX_ZNAKOW
	push OFFSET magazyn
	push 0
	call _read
	add esp, 12

	; EAX zawiera liczbę odczytanych znaków
	mov liczba_znakow, eax
	mov ecx, eax
	xor ebx, ebx
	test ecx, ecx
	jz tekst_gotowy

petla:
	mov dl, magazyn[ebx]

	; Spacje i znaki końca wiersza są separatorami.
	; Nie są zmieniane ani liczone jako litery.
	cmp dl, ' '
	je separator
	cmp dl, 10
	je separator
	cmp dl, 13
	je separator

	; Rozpoczęcie nowego słowa
	cmp w_slowie, 0
	jne sprawdz_ascii

	inc DWORD PTR ile_slow
	mov w_slowie, 1

sprawdz_ascii:
	; Wielkie litery ASCII: A-Z
	cmp dl, 'A'
	jb sprawdz_male_ascii
	cmp dl, 'Z'
	ja sprawdz_male_ascii

	inc DWORD PTR ile_liter
	inc DWORD PTR ile_duzych_liter
	jmp nastepny_znak

sprawdz_male_ascii:
	; Małe litery ASCII: a-z
	cmp dl, 'a'
	jb sprawdz_polskie
	cmp dl, 'z'
	ja sprawdz_polskie

	inc DWORD PTR ile_liter
	inc DWORD PTR ile_malych_liter

	sub dl, 20h
	mov magazyn[ebx], dl
	jmp nastepny_znak

sprawdz_polskie:
	; EAX = 1: mała polska litera, zamieniona na wielką
	; EAX = 2: wielka polska litera
	; EAX = 0: znak nie jest polską literą
	call czy_polskie_z_zamiana

	cmp eax, 1
	je mala_polska
	cmp eax, 2
	je duza_polska
	jmp nastepny_znak

mala_polska:
	inc DWORD PTR ile_liter
	inc DWORD PTR ile_malych_liter
	mov magazyn[ebx], dl
	jmp nastepny_znak

duza_polska:
	inc DWORD PTR ile_liter
	inc DWORD PTR ile_duzych_liter
	jmp nastepny_znak

separator:
	mov w_slowie, 0

nastepny_znak:
	inc ebx
	dec ecx
	jz tekst_gotowy
	jmp petla

tekst_gotowy:
	; Wyświetlenie przekształconego tekstu
	push liczba_znakow
	push OFFSET magazyn
	push 1
	call _write
	add esp, 12

	push 10 ; ile_znakow
	push OFFSET ile_slow_tekst
	push 1
	call _write
	add esp, 12

	push ile_slow
	call print_int

	push 11 ; ile_znakow
	push OFFSET ile_liter_tekst
	push 1
	call _write
	add esp, 12

	push ile_liter
	call print_int

	push 18 ; ile_znakow
	push OFFSET ile_malych_liter_tekst
	push 1
	call _write
	add esp, 12

	push ile_malych_liter
	call print_int

	push 18 ; ile_znakow
	push OFFSET ile_duzych_liter_tekst
	push 1
	call _write
	add esp, 12

	push ile_duzych_liter
	call print_int

	; Zakończenie programu
	push 0
	call ExitProcess@4
main ENDP


; Wejście: DL = kod znaku
; Wyjście:
;   EAX = 1, jeśli DL było małą polską literą; DL zostaje zamienione na wielką
;   EAX = 2, jeśli DL jest wielką polską literą
;   EAX = 0, jeśli DL nie jest polską literą
czy_polskie_z_zamiana PROC
	push esi
	xor esi, esi

	sprawdz_polskie_petla:
		cmp dl, male_polskie[esi]
		je mala_litera_polska

		cmp dl, duze_polskie[esi]
		je wielka_litera_polska

		inc esi
		cmp esi, ILE_POLSKICH_ZNAKOW
		jb sprawdz_polskie_petla

	xor eax, eax
	jmp koniec_sprawdzania

	mala_litera_polska:
	mov dl, duze_polskie[esi]
	mov eax, 1
	jmp koniec_sprawdzania

	wielka_litera_polska:
	mov eax, 2

	koniec_sprawdzania:
	pop esi
	ret
czy_polskie_z_zamiana ENDP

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
	push OFFSET charsWritten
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
