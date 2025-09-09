format PE DLL
entry DllEntryPoint

section '.text' code readable executable

proc SubTwoNums uses esi edi ebx, lpString:DWORD
            mov esi, [lpString]    ; Адрес строки в esi
            xor ecx, ecx          ; Счётчик длины
.loop:
            mov al, [esi]         ; Читаем байт из строки
            test al, al           ; Проверяем, не конец ли строки
    jz .done              ; Если конец строки, выход
            inc ecx               ; Увеличиваем длину
            inc esi               ; Сдвигаем указатель на следующий символ
    jmp .loop
.done:
            mov ebp, ecx          ; Сохраняем длину строки в ebp
    ret                   ; Возвращаем управление
endp

DllEntryPoint:
    mov eax, 1            ; TRUE для успешной загрузки
    ret

section '.edata' export data readable
    export 'myLib.dll',
           SubTwoNums, 'SubTwoNums'

section '.reloc' fixups data discardable