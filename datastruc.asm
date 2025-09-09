; программа по упаковке времени: год, число, день
; КОРОВЯНСКИЙ ЕВГЕНИЙ
struc dbr data
{
    match d:m:y, data
    \{
        .y_low db (y and 255) ;y and 255 — берёт младшие 8 бит (1 байт) года. Это эквивалентно y % 256.
        ;Пример: 2024 (в двоичном виде 00000111 11111000).
        .y_high db ((y shr 8) and 255) ;y shr 8 — сдвигает двоичное представление года на 8 бит вправо, оставляя только старшие 8 бит, 
        ;and 255 — обнуляет все старшие биты, оставляя только 1 байт (хотя здесь это лишнее, так как shr уже ограничивает результат 8 битами).
        .m db (127 and (y shr 8)) or ((m and 1) shl 7) ;127 and (y shr 8): Сначала берётся старший байт года (y shr 8), 
        ;затем обнуляются 8-й (самый старший) бит с помощью and 127 (маска 01111111), оставляя только младшие 7 бит.
        ;(m and 1) shl 7: Берётся младший бит месяца (m and 1).Этот бит сдвигается в старший (7-й) бит результирующего байта (shl 7).
        ;or: Комбинирует оба значения: 7 младших битов из года и старший бит из месяца.
        .d db ((m shr 1) and 7) or (d shl 3) ;(m shr 1) and 7: Сначала месяц сдвигается вправо на 1 бит (m shr 1)б затем берутся только младшие 3 бита месяца с помощью and 7 (маска 00000111).
        ;d shl 3: День сдвигается влево на 3 бита, оставляя место для 3 битов месяца.
        ;or: Объединяет 3 бита месяца и старшие 5 битов дня.
    \}
}

;y_low и y_high хранят младший и старший байты года (16-битное значение).
;m упаковывает часть месяца и один бит из года.
;d упаковывает часть дня и часть месяца.
;Каждая строка разбивает входные данные:
;Год разбивается на младший (y_low) и старший (y_high) байты.
;В байте m 7 младших битов берутся из старшего байта года, а самый старший бит содержит младший бит месяца.
;В байте d содержатся старшие 3 бита дня и 3 бита месяца.

format PE console
entry start

include 'INCLUDE\win32a.inc'

section '.data' data readable writeable
fmtScan db 'Enter date (dd:mm:yyyy): ', 0
fmtInput db '%d:%d:%d', 0 
fmtY db 'Value of year: %d', 10, 0
fmtM db 'Value of month: %d', 10, 0
fmtD db 'Value of day: %d', 10, 0

;fmtScan — строка приглашения для ввода даты.
;fmtInput — формат, используемый для считывания данных через scanf.
;fmtY, fmtM, fmtD — шаблоны для вывода года, месяца и дня.

year dd 0
month dd 0
day dd 0

msg_y_low db 0
msg_y_high db 0
msg_m db 0
msg_d db 0

;Переменные year, month, day используются для хранения пользовательского ввода.
;msg_y_low, msg_y_high, msg_m, msg_d — для хранения упакованных значений.

section '.code' code readable executable
start:
    ; Вывод приглашения к вводу даты
    invoke printf, fmtScan
    invoke scanf, fmtInput, day, month, year  ; Используем fmtInput для форматирования
    
    ;Считывание данных в переменные day, month, year с помощью scanf

    ; Устанаваются значения в байты структуры вручную
    mov eax, [year]
    mov [msg_y_low], al                 ; Устанавается младший байт года
    shr eax, 8
    mov [msg_y_high], al                ; Устанавается старший байт года
    
    ;Разделение года на младший и старший байты, которые сохраняются в msg_y_low и msg_y_high.

    mov eax, [month]
    mov ebx, [year]
    shr ebx, 8
    and ebx, 127
    shl ebx, 7                          ; Старший байт года сдвигаем влево на 7 бит
    or al, bl
    mov [msg_m], al                     ; Устанавается байт месяца
    
    ;Комбинирование 7 младших битов старшего байта года и младшего бита месяца.

    mov eax, [day]
    mov ebx, [month]
    shr ebx, 1
    and ebx, 7                          ; 3 младших бита месяца
    shl al, 3
    or al, bl
    mov [msg_d], al                     ; Устанавается байт дня
    
    Комбинирование 3 старших битов дня и 3 младших битов месяца.

    ; Вывод значений года
    xor eax, eax
    mov al, [msg_y_low]
    mov ah, [msg_y_high]                ; Загрузка старшего и младшего байта года в регистр AX, то есть составление года из двах байтов
    invoke printf, fmtY, eax
    
    ;Объединение двух байтов для восстановления года.

    ; Вывод значений месяца
    xor eax, eax
    mov al, [msg_m]
    shr al, 7
    mov bl, [msg_d]
    and bl, 7
    shl bl, 1
    or al, bl
    invoke printf, fmtM, eax
    
    ;Извлечение месяца, хранимого частично в msg_m и msg_d.

    ; Вывод значений дня
    xor eax, eax
    mov al, [msg_d]
    shr al, 3
    invoke printf, fmtD, eax
    
    ;Извлечение старших битов дня из msg_d.

    ; Завершение программы
    invoke ExitProcess, 0

section '.idata' import data readable
library kernel32, 'kernel32.dll', \
msvcrt, 'msvcrt.dll'

import kernel32, ExitProcess, 'ExitProcess'
import msvcrt, printf, 'printf', \
               scanf, 'scanf'
