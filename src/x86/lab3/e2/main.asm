.686
.model flat, stdcall

EXTERN _read : PROC
EXTERN _write : PROC
EXTERN ExitProcess@4 : PROC

.data
	znaki BYTE 12 dup (?)
	obszar BYTE 12 dup (?)
	dziesiec DWORD 10 ; mnożnik

.code
main PROC
	call wczytaj_do_EAX_oct
	call wyswietl_EAX

	push 0
	call ExitProcess@4
main ENDP

wczytaj_do_EAX_oct PROC
	push ebx
	push ecx
	push edx
	push edi

	call wczytaj_do_EAX

	xor ebx, ebx ; result
	mov ecx, 1 ; 8^0
	forloop:
		xor edx, edx
		mov edi, 10
		div edi ; divide eax by 10, result in eax, remainder in edx

		imul edx, ecx ; set correct digit
		imul ecx, 8 ; increase digit

		add ebx, edx ; add digit to result

		test eax, eax
		jnz forloop

	mov eax, ebx ; move result to eax

	pop edi
	pop edx
	pop ecx
	pop ebx
	ret
wczytaj_do_EAX_oct ENDP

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

wyswietl_EAX PROC
	pusha
	mov esi, 10 ; indeks w tablicy 'znaki'
	mov ebx, 10 ; dzielnik równy 10

	konwersja:
		xor edx, edx ; zerowanie starszej części dzielnej
		div ebx ; dzielenie przez 10, reszta w EDX,
		; iloraz w EAX
		add dl, 30H ; zamiana reszty z dzielenia na kod ASCII
		mov znaki[esi], dl; zapisanie cyfry w kodzie ASCII
		dec esi ; zmniejszenie indeksu
		test eax, eax ; sprawdzenie czy iloraz = 0
		jnz konwersja ; skok, gdy iloraz niezerowy
		; wypełnienie pozostałych bajtów spacjami i wpisanie
		; znaków nowego wiersza
	wypeln:
		test esi, esi
		jz wyswietl ; skok, gdy ESI = 0
		mov BYTE PTR znaki[esi], 20H ; kod spacji
		dec esi ; zmniejszenie indeksu
		jmp wypeln

	wyswietl:
	mov BYTE PTR znaki[0], 0AH ; kod nowego wiersza
	mov BYTE PTR znaki[11], 0AH ; kod nowego wiersza
	; wyświetlenie cyfr na ekranie
	push DWORD PTR 12 ; liczba wyświetlanych znaków
	push DWORD PTR OFFSET znaki ; adres wyśw. obszaru
	push DWORD PTR 1; numer urządzenia (ekran ma numer 1)
	call _write ; wyświetlenie liczby na ekranie
	add esp, 12 ; usunięcie parametrów ze stosu

	popa
	ret
wyswietl_EAX ENDP

END
