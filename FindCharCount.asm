;Коровянский Е.В., группа М3О-335Б-22

format PE Console 

entry start 

include 'INCLUDE\win32a.inc'

section '.data' data readable writeable

		text db 'Text', 0
		a db ?
		amount db 'the amount of letters is %d', 0

section '.code' code readable writeable executable 

start:
    
    invoke PrintRfall, 'ффф'


  
invoke getch
invoke ExitProcess, 0

section '.idata' data import readable 
        library kernel, 'kernel32.dll',\ 
                msvcrt, 'msvcrt.dll',\
                printFall, 'new_1.dll'
  import kernel,\
                                ExitProcess, 'ExitProcess'
          
  import msvcrt,\
                                printf, 'printf',\
          getch, '_getch'
  import printFall, Print!Rfall, 'PrintRfall'
  