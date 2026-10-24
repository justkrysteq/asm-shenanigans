.686
.model flat, stdcall

extern ExitProcess@4 : PROC
extern MessageBoxA@16 : PROC
extern MessageBoxW@16 : PROC

.data
	tytul_Unicode WORD 'T', 'e', 'k', 's', 't', ' ', 'w', ' '
	WORD 'f', 'o', 'r', 'm', 'a', 'c', 'i', 'e', ' '
	WORD 'U', 'T', 'F', '-', '1','6', 0
	tekst_Unicode WORD 'K', 'a', 017CH, 'd', 'y', ' ', 'z', 'n', 'a', 'k', ' '
	WORD 'z', 'a', 'j', 'm', 'u', 'j', 'e', ' '
	WORD '1', '6', ' ', 'b', 'i', 't', 00F3H, 'w', 0
	tytul_Win1250 BYTE 'Tekst w standardzie Windows 1250', 0
	tekst_Win1250 BYTE 'Ka', 191, 'dy znak zajmuje 8 bit', 243, 'w', 0

.code
main PROC
	push 0 ; stała MB_OK
	push OFFSET tytul_Win1250 ; adres obszaru zawierającego tytuł
	push OFFSET tekst_Win1250 ; adres obszaru zawierającego tekst
	push 0 ; NULL
	call MessageBoxA@16

	push 0 ; stala MB_OK
	push OFFSET tytul_Unicode ; adres obszaru zawierającego tytuł
	push OFFSET tekst_Unicode ; adres obszaru zawierającego tekst
	push 0 ; NULL
	call MessageBoxW@16

	push 0 ; kod powrotu programu
	call ExitProcess@4
main ENDP

END
