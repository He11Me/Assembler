;Коровянский Е.В., группа М3О-335Б-22

format PE Console
entry start                                    		 ; где начинается программа

include 'C:\FASM\INCLUDE\win32a.inc'            	 ; подключение библиотек FASM

section '.data' data readable writeable
	num db '%d', 0 ;строка формата для функции printf. Она указывает, что будет выведено целое число.
	err db 'error', 0 ;строка, которая будет выведена, если произойдёт ошибка.
	four_bytes db '4 bytes', 0 ;строка для вывода информации о 4-байтовой переменной.
	two_bytes db '2 bytes', 0 ;строка для вывода информации о 2-байтовой переменной.
	one_bytes db '1 byte', 0 ;строка для вывода информации о 1-байтовой переменной.
	from_reg_to_mem db 'FromRegistersToMemory  ', 0 ;строка для вывода при переносе данных из регистра в память.
	memReg_msg db 'FromMemoryToRegisters  ', 0 ;строка для вывода при переносе данных из памяти в регистр.
	my_address dd 0 ;переменная для хранения адреса, размер 4 байта.
	fourBytesSize equ <eax, ebx, ecx, edx, esp, ebp, esi, edi> ;константа, определяющая список 32-битных регистров (их размеры — 4 байта).
	twoBytesSize equ <ax, bx, cx, dx, sp, bp, si, di> ;константа для 16-битных регистров.
	oneByteSize equ <al, ah, bl, bh, cl, ch, dl, dh> ;константа для 8-битных регистров.
	new_line db ' ', 0dh, 0ah
	
section '.code' code readable writeable executable    ; секция кода

macro FromRegistersToMemory adr, reg
{
	if reg in fourBytesSize
		invoke printf, four_bytes
		mov [adr], reg
	else
		if reg in twoBytesSize
			invoke printf, two_bytes
			mov word [adr], reg
		else 
			if reg in oneByteSize
				invoke printf, one_bytes
				mov byte [adr], reg
			else 
				invoke printf, err
			end if
		end if
	end if
	;Макрос FromRegistersToMemory копирует значение регистра в память. Он проверяет размер регистра:
    ;    Если регистр 4 байта, то копирует в память 4 байта.
    ;    Если 2 байта — копирует 2 байта.
    ;    Если 1 байт — копирует 1 байт.
    ;    Если регистр не из поддерживаемых — выводит сообщение об ошибке.
}

macro FromMemoryToRegisters adr, reg
{
	if reg in fourBytesSize
		invoke printf, four_bytes
		mov reg, [adr]
	else
		if reg in twoBytesSize
			invoke printf, two_bytes
			mov reg, word [adr]
		else 
			if reg in oneByteSize
				invoke printf, one_bytes
				mov reg, byte [adr]
			else 
				invoke printf, err
			end if
		end if
	end if
	;Макрос FromMemoryToRegisters копирует значение из памяти в регистр. Он также проверяет размер данных в памяти:
    ;    Если данные 4 байта — копирует в 4-байтовый регистр.
    ;    Если 2 байта — копирует в 16-битный регистр.
    ;    Если 1 байт — копирует в 8-битный регистр.
    ;    Если данные не соответствуют ни одному из поддерживаемых размеров — выводится ошибка.
}

start:
; присваивание ячейке с заданным адресом значения регистра
	invoke printf, from_reg_to_mem ;выводит строку "FromRegistersToMemory"
	invoke printf, new_line
	mov ebx, 682									; 10 | 10101010 (2) = 682 (10), 10101010 (2) = 170 (10), 10 (2) = 2 (10)
	invoke printf, num, [my_address] ;выводит текущее значение по адресу my_address (изначально 0).
	invoke printf, new_line
	FromRegistersToMemory my_address, bl ;передаёт значение из регистра BL (младший байт EBX) в память по адресу my_address
	invoke printf, new_line
	invoke printf, num, [my_address] ;выводит значение в my_address после копирования из регистра
	invoke printf, new_line
	
; присваивание регистру значения из ячейки с заданным адресом
	invoke printf, memReg_msg ;
	invoke printf, new_line ;
	mov ebx, 0 ;
	invoke printf, num, ebx ;
	invoke printf, new_line ;
	FromMemoryToRegisters my_address, bx ;
	invoke printf, new_line ;
	invoke printf, num, ebx ;
	invoke printf, new_line ;
    
    ;invoke printf, memReg_msg — выводит строку "FromMemoryToRegisters".
    ;mov ebx, 0 — очищает регистр EBX.
    ;FromMemoryToRegisters my_address, bx — передаёт значение из памяти по адресу my_address в регистр BX.
    ;invoke printf, num, ebx — выводит значение регистра EBX.
	
	invoke getch              
	invoke ExitProcess, 0	
	
section '.idata' data import readable     			  ; секция импорта
        library kernel, 'kernel32.dll',\
                msvcrt, 'msvcrt.dll'
        import kernel, \
                ExitProcess, 'ExitProcess'
        import msvcrt, \
			    printf, 'printf', \
			    getch, '_getch'
				

;Программа выполняет следующие действия:

;    Копирует значение из регистра в память, используя макрос FromRegistersToMemory.
;    Копирует значение из памяти в регистр, используя макрос FromMemoryToRegisters.
;    Выводит сообщения на экран, объясняя, что происходит.
;    Завершается по нажатию клавиши.