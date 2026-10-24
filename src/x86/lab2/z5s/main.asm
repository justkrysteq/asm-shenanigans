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
    koniec_tekstu LABEL BYTE

    magazyn BYTE MAX_ZNAKOW DUP (?)
    liczba_znakow DWORD ?

    ; CP1250: ą ć ę ł ń ó ś ź ż
    male_polskie BYTE 0B9h, 0E6h, 0EAh, 0B3h, 0F1h, 0F3h, 09Ch, 09Fh, 0BFh
    ; CP1250: Ą Ć Ę Ł Ń Ó Ś Ź Ż
    duze_polskie BYTE 0A5h, 0C6h, 0CAh, 0A3h, 0D1h, 0D3h, 08Ch, 08Fh, 0AFh

.code
main PROC
    ; Wyświetlenie tekstu początkowego
    push (OFFSET koniec_tekstu - OFFSET tekst_pocz)
    push OFFSET tekst_pocz
    push 1
    call _write
    add esp, 12

    ; Odczyt tekstu
    push MAX_ZNAKOW
    push OFFSET magazyn
    push 0
    call _read
    add esp, 12

    mov liczba_znakow, eax
    mov ecx, eax
    xor ebx, ebx

petla:
    mov al, magazyn[ebx]

    ; Zwykłe litery ASCII: a–z -> A–Z
    cmp al, 'a'
    jb sprawdz_polskie
    cmp al, 'z'
    ja sprawdz_polskie
    sub al, 20h

sprawdz_polskie:
    call czy_polskie_z_zamiana
    mov magazyn[ebx], al

    inc ebx
    loop petla

    ; Wyświetlenie przekształconego tekstu
    push liczba_znakow
    push OFFSET magazyn
    push 1
    call _write
    add esp, 12

    push 0
    call ExitProcess@4
main ENDP


; Wejście: AL = znak
; Wyjście: AL = znak po zamianie (jeśli to polska mała litera)
czy_polskie_z_zamiana PROC
    push esi
    xor esi, esi

petla_polskie:
    cmp al, male_polskie[esi]
    je zamien

    inc esi
    cmp esi, ILE_POLSKICH_ZNAKOW
    jb petla_polskie
    jmp koniec_funkcji

zamien:
    mov al, duze_polskie[esi]

koniec_funkcji:
    pop esi
    ret
czy_polskie_z_zamiana ENDP

END

