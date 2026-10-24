.686
.model flat

extern _ExitProcess@4 : PROC
extern __write : PROC ; (dwa znaki podkreúlenia)
extern __read : PROC ; (dwa znaki podkreúlenia)
extern _MessageBoxW@16:proc

extern _SetConsoleOutputCP@4: proc
extern _SetConsoleCP@4: proc

extern _MultiByteToWideChar@24: PROC

.data
tekst_pocz db 10, 'ProszÍ napisaÊ jakiú tekst '
		   db 'i nacisnac Enter', 10,0

koniec_t db ?

tytul db 'tytul',0
tytul_wide dw 20 dup (0)     ; bufor na tytu≥ w UTF-16

magazyn db 80 dup (?)
magazyn_wide dw 80 dup (?)     ; bufor docelowy w UTF-16 dla MessageBoxW

nowa_linia db 10

liczba_znakow dd ?

.code
_set_codepage1250 PROC    
    CP_WIN1250 equ 1250
    push CP_WIN1250    
    call _SetConsoleOutputCP@4
    push CP_WIN1250
    call _SetConsoleCP@4    
    ret
_set_codepage1250 ENDP

public zad27
zad27 PROC
	call _set_codepage1250

	; wyúwietlenie tekstu informacyjnego
	; liczba znakÛw tekstu
	 mov ecx,(OFFSET koniec_t) - (OFFSET tekst_pocz)
	 push ecx
	 push OFFSET tekst_pocz ; adres tekstu
	 push 1 ; nr urzπdzenia (tu: ekran - nr 1)
	 call __write ; wyúwietlenie tekstu poczπtkowego

	 add esp, 12 ; usuniecie parametrÛw ze stosu

	; czytanie wiersza z klawiatury
	 push 80 ; maksymalna liczba znakÛw
	 push OFFSET magazyn
	 push 0 ; nr urzπdzenia (tu: klawiatura - nr 0)
	 call __read ; czytanie znakÛw z klawiatury
	 add esp, 12 ; usuniecie parametrÛw ze stosu

	; kody ASCII napisanego tekstu zosta≥y wprowadzone
	; do obszaru 'magazyn'

	; funkcja read wpisuje do rejestru EAX liczbÍ
	; wprowadzonych znakÛw
	 mov liczba_znakow, eax
	; rejestr ECX pe≥ni rolÍ licznika obiegÛw pÍtli
	 mov ecx, eax
	 mov ebx, 0 ; indeks poczπtkowy

ptl: 
	xor edx, edx
	 mov dl, magazyn[ebx] ; pobranie kolejnego znaku
	 
	 ; 1. Sprawdü, czy to standardowa ma≥a litera a-z
	 cmp dl, 'a'
	 jb sprawdz_polskie     ; skaczemy sprawdzaÊ inne znaki (np. polskie lub spacje)
	 cmp dl, 'z'
	 ja sprawdz_polskie

	 sub dl, 20H           ; zamiana na wielkπ literÍ ASCII
	 jmp zapisz

sprawdz_polskie:
	 cmp dl, 0B9H ;π
	 je a_ogonek    
	 cmp dl, 0EAH ;Í
	 je e_ogonek    
	 cmp dl, 0E6H ;Ê
	 je c_ogonek    
	 cmp dl, 0B3H ;≥
	 je l_ogonek    
	 cmp dl, 0F1H ;Ò
	 je n_ogonek    
	 cmp dl, 0F3H ;Û
	 je o_ogonek    
	 cmp dl, 09CH ;ú
	 je s_ogonek    
	 cmp dl, 09FH ;ø
	 je z_ogonek    
	 cmp dl, 0BFH ;ü
	 je z_inne_ogonek    

	 jmp zapisz

a_ogonek:
	mov dl, 0A5H ; • (Poprawiony kod dla Windows-1250)
	jmp zapisz
e_ogonek:	
	mov dl, 0CAH ;  
	jmp zapisz
c_ogonek:	
	mov dl, 0C6H ; ∆
	jmp zapisz
l_ogonek:	
	mov dl, 0A3H ; £
	jmp zapisz
n_ogonek:
	mov dl, 0D1H ; —
	jmp zapisz
o_ogonek:	
	mov dl, 0D3H ; ”
	jmp zapisz
s_ogonek:
	mov dl, 08CH ; å (Poprawiony kod dla Windows-1250)
	jmp zapisz
z_ogonek:	
	mov dl, 0AFH ; Ø (Poprawiony kod dla Windows-1250)
	jmp zapisz
z_inne_ogonek:
	mov dl, 08FH ; è (Poprawiony kod dla Windows-1250)
	jmp zapisz
	
zapisz:
	 mov magazyn[ebx], dl  ; odes≥anie zmodyfikowanego znaku do pamiÍci

dalej: 
	 inc ebx
	 dec ecx 
	 jnz ptl               ; sterowanie pÍtlπ
	 
	 ; 1. ZakoÒcz ≥aÒcuch ANSI w 'magazyn' zerem
	mov edx, liczba_znakow
	mov byte ptr magazyn[edx], 0

	;int MultiByteToWideChar(
	;  [in]            UINT                              CodePage,
	;  [in]            DWORD                             dwFlags,
	;  [in]            _In_NLS_string_(cbMultiByte)LPCCH lpMultiByteStr,
	;  [in]            int                               cbMultiByte,
	;  [out, optional] LPWSTR                            lpWideCharStr,
	;  [in]            int                               cchWideChar
	;);

	push 80                   
	push OFFSET magazyn_wide  
	push -1                   
	push OFFSET magazyn       
	push 0                    ; flagi
	push 1250                 
	call _MultiByteToWideChar@24

	push 20
	push OFFSET tytul_wide
	push -1
	push OFFSET tytul
	push 0
	push 1250
	call _MultiByteToWideChar@24

	;int MessageBoxW(
	;  [in, optional] HWND    hWnd,
	;  [in, optional] LPCWSTR lpText,
	;  [in, optional] LPCWSTR lpCaption,
	;  [in]           UINT    uType
	;);

	push 0                  
	push OFFSET tytul_wide  
	push OFFSET magazyn_wide
	push 0                  
	call _MessageBoxW@16    

	ret
zad27 ENDP
END
