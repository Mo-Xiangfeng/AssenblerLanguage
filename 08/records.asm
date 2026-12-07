.8086
.model small
.data
years db '1975','1976','1977','1978','1979','1980','1981','1982','1983'
      db '1984','1985','1986','1987','1988','1989','1990','1991','1992'
      db '1993','1994','1995'
income dd 16,22,382,1356,2390,8000,16000,24486,50065,97479,140417
       dd 197514,345980,590827,803530,1183000,1843000,2759000,3753000
       dd 4649000,5937000
staff dw 3,7,9,13,28,38,130,220,476,778,1001,1442,2258,2793,4037
      dw 5635,8226,11542,14430,15257,17800
table segment para public 'TABLE'
public records
records db 21 dup ('year summ ne ?? ')
table ends
.code
public fill_table
fill_table proc far
 mov ax,table
 mov es,ax
 xor si,si
 xor bx,bx
 xor di,di
 mov cx,21
build_row:
 mov ax,word ptr years[si]
 mov es:[di],ax
 mov ax,word ptr years[si+2]
 mov es:[di+2],ax
 mov ax,word ptr income[si]
 mov dx,word ptr income[si+2]
 mov es:[di+5],ax
 mov es:[di+7],dx
 mov bp,staff[bx]
 mov es:[di+10],bp
 ; These records have quotients <= 333, so DX < BP before DIV.
 div bp
 mov es:[di+13],ax
 add si,4
 add bx,2
 add di,16
 loop build_row
 ret
fill_table endp
end
