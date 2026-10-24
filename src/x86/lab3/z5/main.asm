.686
.model flat, stdcall

EXTERN _read : PROC
EXTERN _write : PROC
EXTERN ExitProcess@4 : PROC

.data
	obszar BYTE 12 dup (?)
	dziesiec DWORD 10 ; mnożnik
	dekoder BYTE '0123456789ABCDEF'
	znaczace BYTE 0

.code
main PROC
	call wczytaj_do_EAX
	call wyswietl_EAX_hex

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

; wyświetlanie zawartości rejestru EAX w postaci liczby szesnastkowej
wyswietl_EAX_hex PROC
	pusha ; przechowanie rejestrów

	; rezerwacja 12 bajtów na stosie (poprzez zmniejszenie
	; rejestru ESP) przeznaczonych na tymczasowe przechowanie
	; cyfr szesnastkowych wyświetlanej liczby
	sub esp, 12
	mov edi, esp ; adres zarezerwowanego obszaru pamięci

	; przygotowanie konwersji
	mov ecx, 8 ; liczba obiegów pętli konwersji
	mov esi, 1 ; indeks początkowy używany przy zapisie cyfr

	; pętla konwersji
	ptl3hex:
		; przesunięcie cykliczne (obrót) rejestru EAX o 4 bity w lewo
		; w szczególności, w pierwszym obiegu pętli bity nr 31 - 28
		; rejestru EAX zostaną przesunięte na pozycje 3 - 0
		rol eax, 4

		; wyodrębnienie 4 najmłodszych bitów i odczytanie z tablicy
		; 'dekoder' odpowiadającej im cyfry w zapisie szesnastkowym
		mov ebx, eax ; kopiowanie EAX do EBX
		and ebx, 0000000FH ; zerowanie bitów 31 - 4  rej. EBX
		mov dl, dekoder[ebx] ; pobranie cyfry z tablicy

		cmp dl, '0'
		jne not_zero

		push ecx
		mov cl, znaczace
		test cl, cl
		pop ecx

		jnz write_digit
		mov dl, ' '
		jmp write_digit

		not_zero:
		mov znaczace, 1 ; zmiana flagi na znaczace

		write_digit:
		; przesłanie cyfry do obszaru roboczego
		mov [edi][esi], dl
		inc esi ; inkrementacja modyfikatora

		loop ptl3hex ; sterowanie pętlą

	; wpisanie znaku nowego wiersza przed i po cyfrach
	mov BYTE PTR [edi][0], 10
	mov BYTE PTR [edi][9], 10

	; wyświetlenie przygotowanych cyfr
	push 10 ; 8 cyfr + 2 znaki nowego wiersza
	push edi ; adres obszaru roboczego
	push 1 ; nr urządzenia (tu: ekran)
	call _write ; wyświetlenie

	; usunięcie ze stosu 24 bajtów, w tym 12 bajtów zapisanych
	; przez 3 rozkazy push przed rozkazem call
	; i 12 bajtów zarezerwowanych na początku podprogramu
	add esp, 24

	popa ; odtworzenie rejestrów
	ret ; powrót z podprogramu
wyswietl_EAX_hex ENDP

END
