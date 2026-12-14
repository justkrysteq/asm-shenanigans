.386
rozkazy SEGMENT use16
		ASSUME CS:rozkazy

; podprogram  'wyswietl_AL' wyświetla zawartość rejestru AL
; w postaci liczby dziesiętnej bez znaku
wyswietl_AL PROC
	; wyświetlanie zawartości rejestru AL na ekranie wg adresu
	; podanego w ES:BX
	; stosowany jest bezpośredni zapis do pamięci ekranu
	push ax
	push cx
	push dx

	mov cl, 10          ; dzielnik
	mov ah, 0           ; zerowanie starszej części dzielnej

	; dzielenie liczby w AX przez liczbę w CL, iloraz w AL,
	; reszta w AH (tu: dzielenie przez 10) 
	div cl
	add ah, 30H         ; zamiana na kod ASCII
	mov es:[bx+4], ah   ; cyfra jedności

	mov ah, 0
	div cl              ; drugie dzielenie przez 10
	add ah, 30H         ; zamiana na kod ASCII
	mov es:[bx+2], ah   ; cyfra dziesiątek
	add al, 30H         ; zamiana na kod ASCII
	mov es:[bx+0], al   ; cyfra setek

	; wpisanie kodu koloru (intensywny biały) do pamięci ekranu
	mov al, 00001111B
	mov es:[bx+1], al
	mov es:[bx+3], al
	mov es:[bx+5], al

	pop dx
	pop cx
	pop ax
	ret
wyswietl_AL ENDP

obsluga_klawiatury PROC
	push ax
	push bx
	push es

	; adres pamięci ekranu dla trybu tekstowego (B8000H -> ES = B800H)
	mov ax, 0B800h
	mov es, ax

	mov bx, cs:licznik ; pozycja na ekranie

	in al, 60H ; odczyt kodu pozycji (lub kodu + 128 przy zwolnieniu) z portu 60H

	call wyswietl_AL

	mov byte PTR es:[bx+6], ' '
	mov byte PTR es:[bx+7], 00000111B

	add bx, 8
	cmp bx, 4000
	jb wysw_dalej
	mov bx, 0

wysw_dalej:
	mov cs:licznik, bx

	pop es
	pop bx
	pop ax

	jmp dword PTR cs:wektor9

	licznik dw 320          ; wyświetlanie począwszy od 2. wiersza
	wektor9 dd ?
obsluga_klawiatury ENDP

zacznij:
	xor al, al
	mov ah, 5
	int 10H

	xor ax, ax
	mov ds, ax

	; odczytanie oryginalnego wektora nr 9 (adres fizyczny 9 * 4 = 36)
	mov eax, ds:[36]
	mov cs:wektor9, eax

	; wpisanie do wektora nr 9 adresu procedury 'obsluga_klawiatury'
	mov ax, SEG obsluga_klawiatury
	mov bx, OFFSET obsluga_klawiatury

	cli                 ; zablokowanie przerwań na czas zmiany wektora
	mov ds:[36], bx     ; OFFSET
	mov ds:[38], ax     ; część segmentowa
	sti                 ; odblokowanie przerwań

	aktywne_oczekiwanie:
		mov ah, 1
		int 16H
		jz aktywne_oczekiwanie

		mov ah, 0
		int 16H
		cmp al, 'x'
		jne aktywne_oczekiwanie

	mov eax, cs:wektor9
	cli
	mov ds:[36], eax
	sti

	; zakończenie programu
	mov al, 0
	mov ah, 4CH
	int 21H

rozkazy ENDS

nasz_stos SEGMENT stack
	db 128 dup (?)
nasz_stos ENDS

END zacznij
