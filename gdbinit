display/z $x5
display/z $x6
display/z $x7

set architecture riscv
set disassemble-next-line on
b _start
target remote :1234
c

