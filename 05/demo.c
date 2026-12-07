#include <stdio.h>

typedef struct { unsigned limb[6]; } Number;

Number fib(unsigned n, Number *previous)
{
    if (n == 1) {
        *previous = (Number){{0}};
        return (Number){{1}};
    }
    Number current = fib(n - 1, previous);
    Number next;
    unsigned carry = 0;
    for (int i = 0; i < 6; ++i) {
        unsigned value = current.limb[i] + previous->limb[i] + carry;
        next.limb[i] = value % 10000;
        carry = value / 10000;
    }
    *previous = current;
    return next;
}

int main(void)
{
    unsigned n;
    if (scanf("%u", &n) != 1 || n < 1 || n > 100)
        return 1;
    Number previous;
    Number result = fib(n, &previous);
    int i = 5;
    while (i && !result.limb[i])
        --i;
    printf("%u", result.limb[i]);
    while (i)
        printf("%04u", result.limb[--i]);
    putchar('\n');
    return 0;
}
