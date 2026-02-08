.section .text.init
.globl _start
_start:
    # Simple startup - just call main
    li sp, 0x1FF0          # Set stack pointer
    call main              # Call main function
1:  j 1b                   # Infinite loop after return
