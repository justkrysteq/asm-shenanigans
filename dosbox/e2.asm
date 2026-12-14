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

	; Start na srodku: (320/2-16/2, 200/2-16/2) = (152, 92)
	; Offset = 92*320 + 152 = 29592 (7398h)
	pos_x     dw 152
	pos_y     dw 92
	vel_x     dw 2
	vel_y     dw 1
	offset_di dw 7398h

	old_1c    dd ?
DATA_SEG ENDS

program SEGMENT use16
ASSUME cs:program, ds:DATA_SEG

DRAW PROC
	push ax
	push bx
	push cx
	push si
	push di

	cld
	mov di, offset_di
	mov si, OFFSET sprite_data
	mov al, 16
	mov bx, 320-16

draw_loop:
	mov cx, 16
	rep movsb

	add di, bx
	dec al
	jnz draw_loop

	pop di
	pop si
	pop cx
	pop bx
	pop ax
	ret
DRAW ENDP

CLEAR PROC
	push ax
	push bx
	push cx
	push di

	cld
	mov di, offset_di
	xor al, al ; al = 0 => black
	mov ah, 16 ; row count
	mov bx, 320-16

clear_loop:
	mov cx, 16
	rep stosb

	add di, bx
	dec ah
	jnz clear_loop

	pop di
	pop cx
	pop bx
	pop ax
	ret
CLEAR ENDP

MOVE_SPRITE PROC
	push ax
	push bx
	push dx

	mov ax, pos_x
	add ax, vel_x
	cmp ax, 0
	jg check_right
	xor ax, ax
	neg vel_x
	jmp save_x
check_right:
	cmp ax, 320-16
	jl save_x
	mov ax, 320-16
	neg vel_x
save_x:
	mov pos_x, ax

	mov ax, pos_y
	add ax, vel_y
	cmp ax, 0
	jg check_bottom
	xor ax, ax
	neg vel_y
	jmp save_y
check_bottom:
	cmp ax, 200-16
	jl save_y
	mov ax, 200-16
	neg vel_y
save_y:
	mov pos_y, ax

	; offset_di = pos_y * 320 + pos_x
	mov ax, pos_y
	mov bx, 320
	mul bx
	add ax, pos_x
	mov offset_di, ax

	pop dx
	pop bx
	pop ax
	ret
MOVE_SPRITE ENDP

NEW_INT1C PROC FAR
	push ax
	push bx
	push cx
	push dx
	push si
	push di
	push ds
	push es

	mov ax, DATA_SEG
	mov ds, ax

	pushf
	call dword ptr [old_1c]

	mov ax, 0A000h
	mov es, ax

	; animation step
	call CLEAR
	call MOVE_SPRITE
	call DRAW

	pop es
	pop ds
	pop di
	pop si
	pop dx
	pop cx
	pop bx
	pop ax
	iret
NEW_INT1C ENDP

MAIN PROC
	mov ax, DATA_SEG
	mov ds, ax

	; tryb graficzny: 13h (320x200, 256 kolorów)
	mov ax, 13h
	int 10h

	; draw sprite
	mov ax, 0A000h
	mov es, ax
	call DRAW

	; save 1c
	mov ax, 351Ch
	int 21h
	mov word ptr [old_1c], bx
	mov word ptr [old_1c+2], es

	; custom 1c handler
	push ds
	mov ax, cs
	mov ds, ax
	mov dx, OFFSET NEW_INT1C
	mov ax, 251Ch
	int 21h
	pop ds

	; wait for key press
	mov ah, 00h
	int 16h

	; restore 1c
	push ds
	lds dx, [old_1c]
	mov ax, 251Ch
	int 21h
	pop ds

	; tryb tekstowy 03h
	mov ax, 03h
	int 10h

	; exit
	mov ax, 4C00h
	int 21h
MAIN ENDP

program ENDS

s SEGMENT stack
	db 256 dup (?)
s ENDS

END MAIN
