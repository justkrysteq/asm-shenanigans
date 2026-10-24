.686
.model flat, stdcall

EXTERN _write : PROC
EXTERN ExitProcess@4 : PROC


.data
	znaki BYTE 12 dup (?)

.code
main PROC
	mov eax, 1 ; wyswietlana liczba
	mov ecx, 1 ; roznica
	mov esi, 50 ; i

	forloop:
		call wyswietl_EAX

		add eax, ecx
		inc ecx
		dec esi
		jnz forloop

	push 0
	call ExitProcess@4
main ENDP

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
