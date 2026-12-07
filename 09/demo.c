/* Turbo C / Borland C, 16-bit DOS, small memory model. */
#include <dos.h>
#include <stdio.h>

static volatile unsigned char overflowed;

static void interrupt far overflow_isr(void)
{
    overflowed = 1;
}

static int checked_add(int left, int right)
{
    int result;
    overflowed = 0;
    asm mov ax, left;
    asm add ax, right;
    asm into;
    asm mov result, ax;
    return result;
}

int main(void)
{
    void interrupt far (*old_handler)(void);
    int normal, first_flag, second_flag;

    old_handler = getvect(4);
    setvect(4, overflow_isr);
    normal = checked_add(100, 23);
    first_flag = overflowed;
    checked_add(32767, 1);
    second_flag = overflowed;
    setvect(4, old_handler);

    if (first_flag || !second_flag || normal != 123)
        return 1;
    printf("100 + 23 = %d\n", normal);
    puts("32767 + 1: signed overflow");
    return 0;
}
