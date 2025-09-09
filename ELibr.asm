;Коровянский Е.В., группа М3О-335Б-22

format PE DLL
entry DllEntryPoint 

include 'INCLUDE\win32a.inc'

section '.data' data readable writeable

;восстановить регистры
MACRO healRegists [string]
    { common
    reverse
    pop string
    }

;упрятать регистры
MACRO hideRegists [string]
    { common
    forward
    push string
    }
;healRegists и hideRegists — два макроса, которые управляют упрятыванием и восстановлением значений регистров.
;        healRegists — восстанавливает значение регистра, выполняя команду pop, то есть восстанавливает значение из стека.
;        hideRegists — сохраняет значение регистра в стек, выполняя команду push.

section '.code' code readable writeable executable
    
    proc DllEntryPoint ;точка входа в DLL. Эта процедура будет вызываться при загрузке библиотеки.
        mov eax, 1 ;загружает значение 1 в регистр eax.
        cmp eax, 1 ;сравнивает содержимое регистра eax с числом 1. Поскольку регистр уже содержит 1, результат сравнения не влияет на выполнение.
        ret ;завершает выполнение процедуры и возвращает управление.
    endp
    
    ; вычитание двух чисел 
    proc SubTwoNums
        push ebp ;сохраняет значение ebp на стеке.
        mov ebp, esp ;сохраняет текущее значение esp в ebp (создается новая структура стека).
        mov esi, [ebp + 8] ;загружает в регистр esi аргумент функции, который передается по адресу [ebp + 8] (это будет указатель на первый аргумент).

count_loop:
            cmp byte [esi], 0 ;проверяет, равен ли первый байт, на который указывает esi, нулю.
    je length_found ;если байт равен нулю, переходит к метке .length_found.
            inc esi ;увеличивает указатель esi, переходя к следующему байту.
    jmp count_loop ;переходит к циклу (который в коде не прописан).
        
length_found:
            sub esi, [ebp + 8] ;вычитает из esi значение аргумента, переданного в процедуру (то есть, сдвигает указатель обратно на первоначальное значение).
            cmp esi, 4 ;сравнивает результат с числом 4.
    jg error ;если результат больше 4, переход к метке .error.
            jmp end
        
error:
            mov esi, -1
    jmp end
        
end:
            mov esp, ebp
            pop ebp
            ret
            ;конец процедуры. Восстанавливаются значения регистров с помощью pop ebp и mov esp, ebp, затем выполняется ret (возврат из процедуры).
    endp

section '.edata' export data readable
export 'ELibr.dll',\               ;экспортирует функцию SubTwoNums с именем SubTwoNums в библиотеке myLib.dll.
SubTwoNums, 'SubTwoNums'           ;имя процедуры

;section '.reloc' fixups data readable discardable
; правильное окончание
data fixups
end data