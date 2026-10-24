.686
.model flat, stdcall
EXTERN ExitProcess@4 : PROC
EXTERN _write : PROC
EXTERN _read : PROC

MAX_ZNAKOW EQU 80
ILE_POLSKICH_ZNAKOW EQU 9

.data
	tekst_pocz BYTE 10, "Prosze napisac jakis tekst "
		BYTE "i nacisnac Enter", 10

	koniec_t BYTE ?

	magazyn BYTE 80 dup (?)
	nowa_linia BYTE 10
	liczba_znakow DWORD ?

	male_polskie BYTE 185, 230, 234, 179, 241, 243, 156, 159, 191
	duze_polskie BYTE 165, 198, 202, 163, 209, 211, 140, 143, 175

	ile_slow QWORD 1
	ile_liter QWORD 0
	ile_malych_liter QWORD 0
	ile_duzych_liter QWORD 0


.code
main PROC
	; wyświetlenie tekstu informacyjnego
	; liczba znaków tekstu
	mov ecx, (OFFSET koniec_t) - (OFFSET tekst_pocz)
	push ecx
	push OFFSET tekst_pocz ; adres tekstu
	push 1 ; nr urządzenia (tu: ekran - nr 1)
	call _write ; wyświetlenie tekstu początkowego
	add esp, 12 ; usuniecie parametrów ze stosu

	; czytanie wiersza z klawiatury
	push MAX_ZNAKOW ; maksymalna liczba znaków
	push OFFSET magazyn
	push 0 ; nr urządzenia (tu: klawiatura - nr 0)
	call _read ; czytanie znaków z klawiatury
	add esp, 12 ; usuniecie parametrów ze stosu
	; kody ASCII napisanego tekstu zostały wprowadzone
	; do obszaru 'magazyn'

	; funkcja read wpisuje do rejestru EAX liczbę
	; wprowadzonych znaków
	mov liczba_znakow, eax
	; rejestr ECX pełni rolę licznika obiegów pętli
	mov ecx, eax ; i (ecx)
	xor ebx, ebx ; indeks początkowy

	; wolne eax, edi, esi := eax = ile slow, edi = ile liter, esi = ile_malych, ? = ile_duzych
	forloop:
		mov dl, magazyn[ebx] ; pobranie kolejnego znaku

		cmp dl, ' '
		je dodaj_slowo

		cmp dl, 'a'
		jae wymaga_zmiany

		cmp dl, 'A'
		jae duza_litera

		cmp dl, 'a'
		jb check_next

		duza_litera:
			cmp dl, 'Z'
			ja check_next

			inc DWORD PTR [ile_duzych_liter]
			inc DWORD PTR [ile_liter]
			jmp check_next

		wymaga_zmiany:
			cmp dl, 'z'
			ja sprawdz_polskie

			inc DWORD PTR [ile_malych_liter]
			inc DWORD PTR [ile_liter]
			
			sub dl, 20h ; zamiana na wielkie litery
			jmp check_next

		dodaj_slowo:
			inc DWORD PTR [ile_slow]
			jmp check_next

		; odesłanie znaku do pamięci
		sprawdz_polskie:
			call czy_polskie_z_zamiana
			mov magazyn[ebx], dl

		check_next:
			inc ebx ; inkrementacja indeksu
			loop forloop ; sterowanie pętlą - jeśli ecx == 0 przerwie

	; wyświetlenie przekształconego tekstu
	push liczba_znakow
	push OFFSET magazyn
	push 1
	call _write ; wyświetlenie przekształconego tekstu
	add esp, 12 ; usuniecie parametrów ze stosu

	; zakończenie programu
	push 0
	call ExitProcess@4
main ENDP

czy_polskie_z_zamiana PROC
	push esi ; i
	xor esi, esi

	forloop2:
		cmp dl, male_polskie[esi]
		je replaceletter

		inc esi
		cmp esi, ILE_POLSKICH_ZNAKOW
		jb forloop2
		jmp endloop2

	replaceletter:
		mov dl, duze_polskie[esi]
	
	endloop2:

	pop esi

	ret 1
czy_polskie_z_zamiana ENDP

END
