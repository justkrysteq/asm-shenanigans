public fib

.code
fib PROC ; count in rcx, tab[] in rdx
	push rsi

	test rcx, rcx
	je done

	xor rsi, rsi ; 0

	mov QWORD PTR [rdx + rsi*8], 0
	cmp rcx, 1
	je done

	inc rsi ; 1
	mov QWORD PTR [rdx + rsi*8], 1
	cmp rcx, 2
	je done

	inc rsi ; 2
	forloop:
		mov rax, QWORD PTR [rdx + rsi*8 - 8]
		add rax, QWORD PTR [rdx + rsi*8 - 16]
		mov QWORD PTR [rdx + rsi*8], rax

		inc rsi
		cmp rsi, rcx
		jne forloop

	done:
	pop rsi
	ret
fib ENDP

END
