.686
.model flat, stdcall

EXTERN _read : PROC

.data
; wczytywanie liczby dziesiętnej z klawiatury – po
; wprowadzeniu cyfr należy nacisnąć klawisz Enter

; liczba po konwersji na postać binarną zostaje wpisana do rejestru EAX
; deklaracja tablicy do przechowywania wprowadzanych cyfr
; (w obszarze danych)

	obszar BYTE 12 dup (?)
	dziesiec DWORD 10 ; mnożnik

.code

main PROC
	call wczytaj_do_EAX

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
	mov eax, 0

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

END
