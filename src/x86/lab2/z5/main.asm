.686
.model flat, stdcall

extern ExitProcess@4 : PROC
extern _write : PROC
extern _read : PROC

.data
	tekst_pocz BYTE 10, "Prosze napisac jakis tekst "
		BYTE "i nacisnac Enter", 10

	koniec_t BYTE ?

	magazyn BYTE 80 dup (?)
	nowa_linia BYTE 10
	liczba_znakow DWORD ?

.code
main PROC
	; wyświetlenie tekstu informacyjnego

	mov ecx, (OFFSET koniec_t) - (OFFSET tekst_pocz)

	push ecx ; liczba znaków tekstu
	push OFFSET tekst_pocz ; adres tekstu
	push 1 ; nr urządzenia (tu: ekran - nr 1)
	call _write ; wyświetlenie tekstu początkowego
	add esp, 12 ; usuniecie parametrów ze stosu

	; czytanie wiersza z klawiatury

	push 80 ; maksymalna liczba znaków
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
	mov ecx, eax
	mov ebx, 0 ; indeks początkowy

	ptl:
		mov dl, magazyn[ebx] ; pobranie kolejnego znaku
		cmp dl, 'a'
		jb dalej ; skok, gdy znak nie wymaga zamiany
		cmp dl, 'z'
		ja dalej ; skok, gdy znak nie wymaga zamiany
		sub dl, 20H ; zamiana na wielkie litery
		; odesłanie znaku do pamięci
		mov magazyn[ebx], dl
		dalej: inc ebx ; inkrementacja indeksu
		loop ptl ; sterowanie pętlą

	; wyświetlenie przekształconego tekstu
	push liczba_znakow
	push OFFSET magazyn
	push 1
	call _write ; wyświetlenie przekształconego tekstu
	add esp, 12 ; usuniecie parametrów ze stosu

	push 0
	call ExitProcess@4 ; zakończenie programu
main ENDP

END
