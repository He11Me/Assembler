;Коровянский Е.В., группа М3О-335Б-22

format PE Console 

entry start 

include 'INCLUDE\win32a.inc'

section '.data' data readable writeable ;секция для хранения данных, доступных для чтения и записи.

		text db 'Text', 0 ;строка с текстом Text. 0 терминатор указывает на конец строки.
		a db ? ;переменная a, которая будет использоваться для вычислений. Символ ? означает, что память выделяется, но значение пока не определено.
		amount db 'the amount of letters is %d',0 ;строка формата для функции printf. %d будет заменено на число символов в строке text.

section '.code' code readable writeable executable 

start:
       
		lea ecx, [text] ;Загружает адрес строки text в регистр ecx, ecx будет указывать на начало строки.
		lea eax, [a] ;Загружает адрес строки text в регистр ecx, ecx будет указывать на начало строки.
		
		sub eax, ecx ;Вычитает адрес строки (ecx) из адреса переменной a (eax).Полученный результат будет отрицательным (или нулём), так как a находится ниже строки text в памяти. 
        ;Этот код выглядит ошибочным, так как eax не содержит адреса конца строки.
		dec eax ;Уменьшает значение eax на 1
		
		push eax ;Помещает значение eax (длина строки) в стек.
		push amount ;Помещает адрес строки формата amount в стек.
		call [printf] ;Вызывает функцию printf из библиотеки msvcrt.dll. Она считывает параметры из стека и выводит результат, форматируя его.
        ;обращение к стеку
  
  invoke getch ;Функция _getch из библиотеки msvcrt.dll. Она ждёт, пока пользователь нажмёт клавишу, и ничего не выводит на экран.
  
  invoke ExitProcess, 0 ;Вызывает функцию ExitProcess из kernel32.dll, чтобы завершить выполнение программы. Параметр 0 указывает, что программа завершилась успешно.

section '.idata' data import readable 
        library kernel, 'kernel32.dll',\ 
                msvcrt, 'msvcrt.dll'
  
  import kernel,\
                                ExitProcess, 'ExitProcess'
          
  import msvcrt,\
                                printf, 'printf',\
          getch, '_getch'