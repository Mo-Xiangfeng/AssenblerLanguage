.8086
.model small
.stack 1024
.data
extrn fill_table:far, show_table:far
.code
start:
 mov ax,@data
 mov ds,ax
 call fill_table
 call show_table
 mov ax,4c00h
 int 21h
end start
