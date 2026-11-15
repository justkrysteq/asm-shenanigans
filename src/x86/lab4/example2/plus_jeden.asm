.686

.model flat, c

public plus_jeden

.code
plus_jeden PROC
	push ebp ; zapisanie zawartości EBP na stosie
	mov ebp, esp ; kopiowanie zawartości ESP do EBP
	push ebx ; przechowanie zawartości rejestru EBX

	; wpisanie do rejestru EBX adresu zmiennej zdefiniowanej
	; w kodzie w języku C 
	mov ebx, [ebp+8]
	mov eax, [ebx] ; odczytanie wartości zmiennej

	inc eax
	mov [ebx], eax ; odesłanie wyniku do zmiennej

	; uwaga: trzy powyższe rozkazy można zastąpić jednym rozkazem
	; w postaci:  inc   dword PTR [ebx]

	pop ebx
	pop ebp

	ret
plus_jeden ENDP

END
