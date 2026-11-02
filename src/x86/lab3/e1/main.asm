.686
.model flat, stdcall

EXTERN _read : PROC
EXTERN _write : PROC
EXTERN ExitProcess@4 : PROC

.data
	obszar BYTE 12 dup (?)
	dziesiec DWORD 10 ; mnożnik

	display BYTE 10, 11 dup (" "), 10 ; 13 chars
	display_length EQU 13

.code
main PROC
	call wczytaj_do_EAX
	call wyswietl_EAX_oct

	push 0
	call ExitProcess@4
main ENDP

wczytaj_do_EAX PROC
	push ebx
	push ecx

	push DWORD PTR 12 ; max ilość znaków wczytywanej liczby
	push DWORD PTR OFFSET obszar ; adres obszaru pamięci
	push DWORD PTR 0; numer urządzenia (0 dla klawiatury)
	call _read ; odczytywanie znaków z klawiatury
	add esp, 12 ; usunięcie parametrów ze stosu

	; bieżąca wartość przekształcanej liczby przechowywana jest
	; w rejestrze EAX; przyjmujemy 0 jako wartość początkową
	xor eax, eax

	mov ebx, OFFSET obszar ; adres obszaru ze znakami

	pobieraj_znaki:
		mov cl, [ebx] ; pobranie kolejnej cyfry w kodzie ASCII

		cmp cl, 10 ; sprawdzenie czy naciśnięto Enter
		je byl_enter ; skok, gdy naciśnięto Enter

		sub cl, '0' ; zamiana kodu ASCII na wartość cyfry

		movzx ecx, cl ; przechowanie wartości cyfry w rejestrze ECX

		mul DWORD PTR dziesiec ; mnożenie wcześniej obliczonej wartości razy 10
		add eax, ecx ; dodanie ostatnio odczytanej cyfry

		inc ebx ; zwiększenie indeksu
		jmp pobieraj_znaki ; skok na początek pętli
	
	byl_enter:
		pop ecx
		pop ebx

		ret ; wartość binarna wprowadzonej liczby znajduje się teraz w rejestrze EAX
wczytaj_do_EAX ENDP

wyswietl_EAX_oct PROC
	pusha

	mov ecx, 10 ; loop iterations - 32 for binary, 10,666 for octal, 8 for hex
	mov esi, display_length - 2 ; index, last is for \n in display

	forloop:
		mov edx, eax
		and edx, 7o ; last 3 bits in edx -> dl

		add dl, '0'
		mov display[esi], dl

		ror eax, 3 ; check 3 bits at a time (octal)
		dec esi
		loop forloop

	rol eax, 1 ; 2 most significant bits are on the 2 least significant now
	and eax, 3o
	
	add al, '0'
	mov display[esi], al

	; write result
	push display_length
	push OFFSET display
	push 1
	call _write
	add esp, 12

	popa
	ret
wyswietl_EAX_oct ENDP

END
