; оров€нский ≈.¬., группа ћ3ќ-335Ѕ-22

format PE Console
entry start

include 'INCLUDE\win32a.inc'

section '.data' data readable writeable
        stroka db 'testedStroka', 0                  ;строка дл€ проверки
        output_msg db 'the length of stroke %d', 0   ;вывод
        warning_stroke db 'the size is too big'      ;сообщение, которое выводитс€, если строка слишком длинна€.
        len dd 0                                     ;переменна€ дл€ хранени€ вычисленной длины строки. »значально равна нулю.

section '.code' code readable executable

start:
        mov esi, stroka                              ;загружает адрес строки stroka в регистр esi, который используетс€ как указатель.
		push esi                                     ;сохран€ет текущий указатель на стек перед вызовом функции.
		call find_len                                ;вызывает функцию find_len дл€ определени€ длины строки.
		pop esi                                      ;восстанавливает указатель после выполнени€ функции.
		invoke ExitProcess, 0                        ;завершает программу.
        
proc find_len
        pop ebp                                      ;восстанавливает значение регистра ebp (восстанавливает предыдущую базу стека).
        pop esi                                      ;восстанавливает указатель на строку.
    
to_end:
        cmp byte [esi], 0                            ;провер€ет, достиг ли указатель конца строки (нулевой байт).
    je count_len                                     ;если конец строки найден, переходит к подсчету длины (count_len).
        inc esi                                      ;увеличивает указатель, переход€ к следующему символу.
    jmp to_end                                       ;возвращает управление к началу цикла.
		pop esi 

count_len:
        invoke SubTwoNums, stroka                    ; ¬ызываем функцию через invoke
        mov [len], ebp                               ; —охран€ем длину строки из ebp
        
        mov eax, ebp                                 ;копирует значение регистра ebp в eax. «десь ebp должен содержать длину строки.
        cmp eax, 10                                  ;сравнивает длину строки с числом 10.
    
    jl result_lower                                  ;если длина меньше 10, переходит к выводу результата.
    jg result_good                                   ; если длина больше 10, переходит к предупреждению.
    
result_lower:
        invoke вывод_в_консоль, output_msg, [len]    ;выводит длину строки.
    
result_good:
        invoke вывод_в_консоль, warning_stroke       ;выводит сообщение, если строка слишком длинна€.   
	
    ret                                              ;завершает процедуру.
endp


section '.idata' import data readable
    library kernel32, 'kernel32.dll',\
            msvcrt, 'msvcrt.dll',\
            myLib, 'myLib.dll'

    import kernel32,\
           ExitProcess, 'ExitProcess'

    import msvcrt,\
           вывод_в_консоль, 'printf',\
           getch, '_getch'
           
    import myLib, SubTwoNums, 'SubTwoNums'