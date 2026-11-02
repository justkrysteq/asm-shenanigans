.686
.model flat, stdcall

EXTERN _read : PROC
EXTERN _write : PROC
EXTERN ExitProcess@4 : PROC

.code
main PROC
	call wczytaj_do_EAX_hex
	call wyswietl_EAX

	push 0
	call ExitProcess@4
main ENDP

wczytaj_do_EAX_hex PROC
	; wczytywanie liczby szesnastkowej z klawiatury – liczba po
	; konwersji na postać binarną zostaje wpisana do rejestru EAX
	; po wprowadzeniu ostatniej cyfry należy nacisnąć klawisz Enter

	push ebx
	push ecx
	push edx
	push esi
	push edi
	push ebp

	; rezerwacja 12 bajtów na stosie przeznaczonych na tymczasowe
	; przechowanie cyfr szesnastkowych wyświetlanej liczby
	sub esp, 12
	; rezerwacja poprzez zmniejszenie ESP

	mov esi, esp ; adres zarezerwowanego obszaru pamięci

	push DWORD PTR 10 ; max ilość znaków wczytyw. liczby
	push esi ; adres obszaru pamięci
	push DWORD PTR 0; numer urządzenia (0 dla klawiatury)
	call _read ; odczytywanie znaków z klawiatury

	add esp, 12 ; usunięcie parametrów ze stosu

	xor eax, eax ; dotychczas uzyskany wynik: 0

	pocz_konw:
		mov dl, [esi] ; pobranie kolejnego bajtu
		
		inc esi ; inkrementacja indeksu
		cmp dl, 10 ; sprawdzenie czy naciśnięto Enter
		je gotowe ; skok do końca podprogramu

		; sprawdzenie czy wprowadzony znak jest cyfrą 0, 1, 2 , ..., 9
		cmp dl, '0'
		jb pocz_konw ; inny znak jest ignorowany

		cmp dl, '9'
		ja sprawdzaj_dalej
		sub dl, '0' ; zamiana kodu ASCII na wartość cyfry

		dopisz:
		shl eax, 4 ; przesunięcie logiczne w lewo o 4 bity
		or al, dl ; dopisanie utworzonego kodu 4-bitowego na 4 ostatnie bity rejestru EAX
		jmp pocz_konw ; skok na początek pętli konwersji

		; sprawdzenie czy wprowadzony znak jest cyfrą A, B, ..., F
		sprawdzaj_dalej:
		cmp dl, 'A'
		jb pocz_konw ; inny znak jest ignorowany

		cmp dl, 'F'
		ja sprawdzaj_dalej2

		sub dl, 'A' - 10 ; wyznaczenie kodu binarnego
		jmp dopisz

		; sprawdzenie czy wprowadzony znak jest cyfrą a, b, ..., f
		sprawdzaj_dalej2:
		cmp dl, 'a'
		jb pocz_konw ; inny znak jest ignorowany
		cmp dl, 'f'
		ja pocz_konw ; inny znak jest ignorowany
		sub dl, 'a' - 10
		jmp dopisz

	gotowe:
	; zwolnienie zarezerwowanego obszaru pamięci
	add esp, 12

	pop ebp
	pop edi
	pop esi
	pop edx
	pop ecx
	pop ebx

	ret
wczytaj_do_EAX_hex ENDP

wyswietl_EAX PROC
	pusha
	sub esp, 12 ; rezerwacja 12 bajtow na tablice znaki
	mov edi, esp ; edi to tablica znaki

	mov esi, 10 ; indeks w tablicy 'znaki'
	mov ebx, 10 ; dzielnik równy 10

	konwersja:
		xor edx, edx ; zerowanie starszej części dzielnej
		div ebx ; dzielenie przez 10, reszta w EDX,
		; iloraz w EAX
		add dl, 30H ; zamiana reszty z dzielenia na kod ASCII
		mov [edi][esi], dl; zapisanie cyfry w kodzie ASCII
		dec esi ; zmniejszenie indeksu
		test eax, eax ; sprawdzenie czy iloraz = 0
		jnz konwersja ; skok, gdy iloraz niezerowy
		; wypełnienie pozostałych bajtów spacjami i wpisanie
		; znaków nowego wiersza
	wypeln:
		test esi, esi
		jz wyswietl ; skok, gdy ESI = 0
		mov BYTE PTR [edi][esi], 20H ; kod spacji
		dec esi ; zmniejszenie indeksu
		jmp wypeln

	wyswietl:
	mov BYTE PTR [edi][0], 0AH ; kod nowego wiersza
	mov BYTE PTR [edi][11], 0AH ; kod nowego wiersza
	; wyświetlenie cyfr na ekranie
	push DWORD PTR 12 ; liczba wyświetlanych znaków
	push DWORD PTR edi ; adres wyśw. obszaru
	push DWORD PTR 1; numer urządzenia (ekran ma numer 1)
	call _write ; wyświetlenie liczby na ekranie
	add esp, 12 ; usunięcie parametrów ze stosu

	add esp, 12
	popa

	ret
wyswietl_EAX ENDP

END
