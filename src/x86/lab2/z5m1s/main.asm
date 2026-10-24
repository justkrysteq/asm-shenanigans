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
	koniec_t LABEL BYTE

	magazyn BYTE MAX_ZNAKOW DUP (?)
	liczba_znakow DWORD ?

	; Windows-1250: ą ć ę ł ń ó ś ź ż
	male_polskie BYTE 185, 230, 234, 179, 241, 243, 156, 159, 191
	duze_polskie BYTE 165, 198, 202, 163, 209, 211, 140, 143, 175

	ile_slow DWORD 0
	ile_liter DWORD 0
	ile_malych_liter DWORD 0
	ile_duzych_liter DWORD 0

	w_slowie BYTE 0 ; 0 = inside, 1 = outside

.code
main PROC
	mov ecx, OFFSET koniec_t
	sub ecx, OFFSET tekst_pocz

	push ecx
	push OFFSET tekst_pocz
	push 1
	call _write
	add esp, 12

	push MAX_ZNAKOW
	push OFFSET magazyn
	push 0
	call _read
	add esp, 12
	; text in eax

	mov liczba_znakow, eax
	mov ecx, eax
	xor ebx, ebx
	test ecx, ecx
	jz tekst_gotowy

petla:
    mov dl, magazyn[ebx]

    ; Spacje i znaki końca wiersza są separatorami.
    ; Nie są zmieniane ani liczone jako litery.
    cmp dl, ' '
    je separator
    cmp dl, 10
    je separator
    cmp dl, 13
    je separator

    ; Rozpoczęcie nowego słowa
    cmp w_slowie, 0
    jne sprawdz_ascii

    inc DWORD PTR ile_slow
    mov w_slowie, 1

sprawdz_ascii:
    ; Wielkie litery ASCII: A-Z
    cmp dl, 'A'
    jb sprawdz_male_ascii
    cmp dl, 'Z'
    ja sprawdz_male_ascii

    inc DWORD PTR ile_liter
    inc DWORD PTR ile_duzych_liter
    jmp nastepny_znak

sprawdz_male_ascii:
    ; Małe litery ASCII: a-z
    cmp dl, 'a'
    jb sprawdz_polskie
    cmp dl, 'z'
    ja sprawdz_polskie

    inc DWORD PTR ile_liter
    inc DWORD PTR ile_malych_liter

    sub dl, 20h
    mov magazyn[ebx], dl
    jmp nastepny_znak

sprawdz_polskie:
    ; EAX = 1: mała polska litera, zamieniona na wielką
    ; EAX = 2: wielka polska litera
    ; EAX = 0: znak nie jest polską literą
    call czy_polskie_z_zamiana

    cmp eax, 1
    je mala_polska
    cmp eax, 2
    je duza_polska
    jmp nastepny_znak

mala_polska:
    inc DWORD PTR ile_liter
    inc DWORD PTR ile_malych_liter
    mov magazyn[ebx], dl
    jmp nastepny_znak

duza_polska:
    inc DWORD PTR ile_liter
    inc DWORD PTR ile_duzych_liter
    jmp nastepny_znak

separator:
    mov w_slowie, 0

nastepny_znak:
    inc ebx
    dec ecx
    jz tekst_gotowy
    jmp petla

tekst_gotowy:
    mov ecx, liczba_znakow   ; Pobieramy rzeczywistą liczbę wczytanych znaków
    xor ebx, ebx             ; Indeks w buforze magazyn
    xor edi, edi             ; Flaga: 0 = wielka litera, 1 = mała litera
    test ecx, ecx
    jz tekst_gotowy2

forloop2:
    mov dl, magazyn[ebx]

    ; 1. Sprawdzenie, czy znak to wielka litera ASCII ('A'-'Z')
    cmp dl, 'A'
    jb sprawdz_duze_polskie
    cmp dl, 'Z'
    ja sprawdz_duze_polskie

    ; Napotkano literę ASCII -> przełącz flagę (co druga)
    xor edi, 1
    test edi, edi
    jz nastepny_znak2        ; Jeśli edi == 0 -> zostaw wielką

    ; Zamiana na małą literę ASCII
    add dl, 20h
    mov magazyn[ebx], dl
    jmp nastepny_znak2

sprawdz_duze_polskie:
    ; 2. Sprawdzenie, czy znak znajduje się w tablicy duze_polskie
    xor esi, esi

szukaj_pl_petla:
    cmp dl, duze_polskie[esi]
    je jest_pl_litera
    inc esi
    cmp esi, ILE_POLSKICH_ZNAKOW
    jb szukaj_pl_petla

    ; Znak nie jest literą (spacja, cyfra, interpunkcja itp.) -> pomiń bez zmiany flagi
    jmp nastepny_znak2

jest_pl_litera:
    ; Napotkano polską literę -> przełącz flagę (co druga)
    xor edi, 1
    test edi, edi
    jz nastepny_znak2        ; Jeśli edi == 0 -> zostaw wielką

    ; Zamiana na małą polską literę (odpowiadający indeks w male_polskie)
    mov al, male_polskie[esi]
    mov magazyn[ebx], al

nastepny_znak2:
    inc ebx
    dec ecx
    jnz forloop2

tekst_gotowy2:    ; Wyświetlenie przekształconego tekstu
    push liczba_znakow
    push OFFSET magazyn
    push 1
    call _write
    add esp, 12

    ; Zakończenie programu
    push 0
    call ExitProcess@4
main ENDP


; Wejście: DL = kod znaku
; Wyjście:
;   EAX = 1, jeśli DL było małą polską literą; DL zostaje zamienione na wielką
;   EAX = 2, jeśli DL jest wielką polską literą
;   EAX = 0, jeśli DL nie jest polską literą
czy_polskie_z_zamiana PROC
    push esi
    xor esi, esi

sprawdz_polskie_petla:
    cmp dl, male_polskie[esi]
    je mala_litera_polska

    cmp dl, duze_polskie[esi]
    je wielka_litera_polska

    inc esi
    cmp esi, ILE_POLSKICH_ZNAKOW
    jb sprawdz_polskie_petla

    xor eax, eax
    jmp koniec_sprawdzania

mala_litera_polska:
    mov dl, duze_polskie[esi]
    mov eax, 1
    jmp koniec_sprawdzania

wielka_litera_polska:
    mov eax, 2

koniec_sprawdzania:
    pop esi
    ret
czy_polskie_z_zamiana ENDP

END

