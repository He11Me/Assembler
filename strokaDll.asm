format PE DLL

include 'C:\FASM\MZERO.inc'
entry DllEntryPoint
COMENT=0

section '.data' data readable writeable                                 ; секция данных
		num_of_letters db 'The number of letters in the inputted text: %d',0

section '.code' code readable executable writeable
                                                                        ; Точка входа
		proc DllEntryPoint hinstDLL,fdwReason,lpvReserved
						mov eax,TRUE
						ret
		endp
        
        proc count_line_length

                        push ebp                                        ; Сохраняем базовый указатель
                        mov ebp, esp                                    ; Устанавливаем стековый кадр


                        mov esi, [ebp + 8]                              ; Получаем указатель на строку
                        xor edx, edx                                    ; Сбрасываем счетчик символов
                        mov ecx, 128                                    ; Максимальная длина строки

line_length:
                        cmp byte [esi + edx], 0                         ; Проверяем конец строки
                je line_length_end
                        inc edx                                         ; Увеличиваем счетчик
                loop line_length

                        mov edx, 400                                    ; Флаг превышения длины строки
line_length_end:
                        mov eax, edx                                    ; Возвращаем результат в eax
                        pop ebp                                         ; Восстанавливаем базовый указатель
                        ret                                             ; Возвращаемся к вызывающей функции
        endp

section '.idata' data import readable                                   ; секция импорта
        library kernel, 'kernel32.dll',\
                msvcrt, 'msvcrt.dll'
        import kernel, \
                ExitProcess, 'ExitProcess'
        import msvcrt, \
			    printf, 'printf', \
			    getch, '_getch'

section '.edata' data export readable
		export 'myLibrary.dll',\
				count_line_length,'count_line_length'  

section '.reloc' fixups data readable discardable         				; Таблица настройки относительных адресов (необходима для нормальной работы DLL)
	if ~ $-$$
		dd 0,8
	end if