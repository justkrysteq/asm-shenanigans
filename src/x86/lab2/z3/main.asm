.686
.model flat, stdcall

extern ExitProcess@4 : PROC
extern MessageBoxW@16 : PROC

.data
	tytul_Unicode WORD 'Z', 'n', 'a', 'k', 'i', 0
	tekst_Unicode WORD 'T', 'o', ' ', 'j', 'e', 's', 't', ' '
	WORD 'p', 'i', 'e', 's', ' ', 0D83Dh, 0DC15h
	WORD ' ', 'i', ' ', 'k', 'o', 't', ' ', 0D83Dh, 0DC08h, 0

.code
main PROC
	push 0 ; stala MB_OK
	push OFFSET tytul_Unicode ; adres obszaru zawierającego tytuł
	push OFFSET tekst_Unicode ; adres obszaru zawierającego tekst
	push 0 ; NULL
	call MessageBoxW@16

	push 0 ; kod powrotu programu
	call ExitProcess@4
main ENDP

END
