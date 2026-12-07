d_s segment
	arr db 10 dup (?)
	msg_input db 'Enter 10 numbers$'
	newline db 0Dh, 0Ah, '$'
	temp1 db (?)
	temp2 db (?)
	msg_output db 'Mutually simple numbers: $'
	msg_and db 'and$'
	msg_space db ' $'
	msg_error db 'Invalid input, tri again $'
d_s ends

c_s segment
	assume ds:d_s, cs:c_s
begin:
	mov ax, d_s
	mov ds, ax
	xor ax, ax
	lea dx, msg_input
	mov ah, 09h
	int 21h
	lea dx, newline
	mov ah, 09h
	int 21h
	call input

	lea dx, newline
	mov ah, 09h
	int 21h
	lea dx, msg_output
	mov ah, 09h
	int 21h
	lea dx, newline
	mov ah, 09h
	int 21h
	xor ax, ax
	xor dx, dx

	call NOD_and_output
	jmp exit

input proc near
	mov cx, 10
	mov si, 0
input_loop:
	mov bx, 2
	input_number:
		mov ah, 01h
		int 21h
		
		cmp bx, 2
		je check_symbol_0
		jl resume

	resume:
		cmp al, 30h
		jl check_symbol_enter
		cmp al, 39h
		jg check_symbol_enter

		cmp bx, 0
		je invalid_value
		mov dl, al
		push dx
		dec bx
	jmp input_number

check_symbol_0:
	cmp al, 30h
	jl check_symbol_enter1
	je invalid_symbol
	jg check_symbol_enter1

check_symbol_enter1:
	cmp al, 0Dh
	jl check_symbol_space1
	je input_number
	jg check_symbol_space1

check_symbol_space1:
	cmp al, 20h
	jl resume
	je input_number
	jg resume

check_symbol_enter:
	cmp al, 0Dh
	jl invalid_symbol
	je convertor_number
	jg check_symbol_space

check_symbol_space:
	cmp al, 20h		
	jl invalid_symbol	
	je convertor_number
	jg invalid_symbol

invalid_symbol:	
	lea dx, newline
	mov ah, 09h
	int 21h
	lea dx, msg_error
	mov ah, 09h
	int 21h
	lea dx, newline
	mov ah, 09h
	int 21h
	jmp input_number

invalid_value:
	pop dx
	xor dx, dx
	pop dx
	xor dx, dx
	lea dx, newline
	mov ah, 09h
	int 21h
	lea dx, msg_error
	mov ah, 09h
	int 21h
	lea dx, newline
	mov ah, 09h
	int 21h
	jmp input_loop


convertor_number:
	cmp bx, 1
	je convert_1
	jl convert_2 

	convert_1:
		pop ax
		sub al, 30h
		jmp put_in_arr

	convert_2:
		pop dx
		sub dl, 30h
		pop ax
		sub al, 30h
		mov dh, 10
		mul dh
		add al, dl
		jmp put_in_arr

cicle:
	jmp input_loop	

put_in_arr:
	mov arr[si], al
	xor ax, ax
	xor dx, dx
	inc si
loop cicle
ret
input endp

NOD_and_output proc near
	mov di, 0
	jmp m1
cicle_iterate:
	cmp di, 8
	je exit_m1
	jl prod
exit_m1: 
	jmp exit_proc

prod:
	inc di
	m1:
	mov si,	di
	cicle_find: 
		inc si
		mov al, arr[di]
		mov ah, arr[si]
		push ax
	comparison: cmp al, ah
		je calculation_0
		jl change
		jg calculation_0

	change: xchg al, ah
	calculation_0: mov dl, al
		calculation_1: 
			mov al, dl
			mov dl, ah
			cmp ah, 1
			je found
			jl not_found
			mov ah, 0
			div dl
		jmp calculation_1

not_found:
	pop ax
	xor ax, ax
	cmp si, 9
	je cicle_iterate
	jmp cicle_find

found:
	pop ax
	mov temp1, al
	mov temp2, ah
	jmp output

output:
	xor dx, dx
	xor ax, ax
		out_temp1:
		mov al, temp1
		mov dl, 10
		div dl 
		cmp al, 0
		je output_temp1_1
		jg output_temp1_2

		output_temp1_1:
			xchg al, ah
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h
			jmp out_space1
		output_temp1_2:
			mov bl, ah
			mov ah, 0
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h
			xor ax, ax
			xor dx, dx
			mov al, bl
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h

		out_space1:
			lea dx, msg_space
			mov ah, 09h
			int 21h
		
		out_and:
			lea dx, msg_and
			mov ah, 09h
			int 21h
		
		out_space2:
			lea dx, msg_space
			mov ah, 09h
			int 21h
			xor ax, ax
			xor dx, dx
		
		out_temp2:
		mov al, temp2
		mov dl, 10
		div dl 
		cmp al, 0
		je output_temp2_1
		jg output_temp2_2

		output_temp2_1:
			xchg al, ah
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h
			jmp check_si
		output_temp2_2:
			mov bl, ah
			mov ah, 0
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h
			xor ax, ax
			xor dx, dx
			mov al, bl
			mov dx, ax
			add dx, 30h
			mov ah, 02h
			int 21h

check_si:
	lea dx, newline
	mov ah, 09h
	int 21h
	xor ax, ax
	xor dx, dx
	cmp si, 9
	je iterate_di
	jl check_di

iterate_di:
	jmp cicle_iterate
	
check_di:
	cmp di, 8
	je exit_proc
	jl iterate_si

iterate_si: 
	jmp cicle_find
exit_proc:
ret
NOD_and_output endp

exit:
	mov ah, 4ch
	int 21h
c_s ends
end begin