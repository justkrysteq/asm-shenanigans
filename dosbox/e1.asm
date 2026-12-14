.386

DATA_SEG SEGMENT use16
	sprite_data DB 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 0, 4, 4, 0, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 0, 2, 2, 0, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 2, 15, 2, 14, 2, 2, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 2, 2, 2, 2, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 2, 2, 2, 2, 6, 2, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 2, 2, 14, 2, 2, 2, 2, 5, 0, 0, 0, 0
				DB 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0
				DB 0, 0, 0, 0, 0, 2, 12, 2, 2, 12, 2, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 2, 2, 2, 2, 2, 2, 2, 2, 0, 0, 0, 0
				DB 0, 0, 2, 2, 2, 2, 4, 2, 2, 2, 2, 12, 2, 2, 0, 0
				DB 0, 2, 2, 2, 4, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 0
				DB 0, 0, 0, 0, 0, 0, 0, 7, 7, 0, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 0, 7, 7, 0, 0, 0, 0, 0, 0, 0
				DB 0, 0, 0, 0, 0, 0, 0, 7, 7, 0, 0, 0, 0, 0, 0, 0
	sprite_x   dw 152
	sprite_y   dw 92
	; Start na srodku: (320,200); (320/2-16/2, 200/2-16/2)
	; Offset = 92*320 + 152 = 29592 (0x7398h)
	offset_di dw 7398h
DATA_SEG ENDS

program SEGMENT use16
ASSUME cs:program, ds:DATA_SEG

DRAW PROC
	push ax
	push bx
	push si
	push di

	mov di, offset_di
	mov si, OFFSET sprite_data
	mov al, 16
	mov bx, 320-16

draw_loop:
	push cx
	push ax

	mov cx, 16
	rep movsb

	pop ax
	pop cx

	add di, bx
	dec al
	jnz draw_loop

	pop di
	pop si
	pop bx
	pop ax
	ret
DRAW ENDP

CLEAR_SCREEN PROC
	push ax
	push cx
	push di

	xor di, di
	xor al, al
	mov cx, 320*200
	rep stosb

	pop di
	pop cx
	pop ax
	ret
CLEAR_SCREEN ENDP

MAIN PROC
	push ds
	push es
	push ax

	mov ax, DATA_SEG
	mov ds, ax

	mov ax, 13h
	int 10h

	mov ax, 0A000h
	mov es, ax

	render:
		call CLEAR_SCREEN

		; offset = y * 320 + x
		mov ax, sprite_y
		mov bx, 320
		mul bx
		add ax, sprite_x
		mov offset_di, ax

		call DRAW

		mov ah, 00h
		int 16h
		and al, 0DFh ; make letters uppercase

		cmp al, 27 ; Esc
		je exit_program

		cmp al, 'W'
		je move_up
		cmp al, 'A'
		je move_left
		cmp al, 'S'
		je move_down
		cmp al, 'D'
		je move_right

		jmp render

		move_up:
			cmp sprite_y, 0
			je render
			dec sprite_y
			jmp render

		move_down:
			cmp sprite_y, 184 ; 200 - 16
			jae render
			inc sprite_y
			jmp render

		move_left:
			cmp sprite_x, 0
			je render
			dec sprite_x
			jmp render

		move_right:
			cmp sprite_x, 304 ; 320 - 16
			jae render
			inc sprite_x
			jmp render

	exit_program:
	mov ax, 3h
	int 10h

	pop ax
	pop es
	pop ds

	mov ax, 4C00h
	int 21h
MAIN ENDP


program ENDS

s SEGMENT stack
	db 256 dup (?)
s ENDS

END MAIN
