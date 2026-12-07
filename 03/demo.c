#include <stdio.h>
#include <stdlib.h>

unsigned sum(unsigned n)
{
    unsigned result = 0;
    while (n > 0)
        result += n--;
    return result;
}

int main(int argc, char **argv)
{
    char *end;
    unsigned long n = 100;
    if (argc == 2) {
        n = strtoul(argv[1], &end, 10);
        if (*end || n < 1 || n > 100)
            return 1;
    } else if (argc != 1) {
        return 1;
    }
    printf("%u\n", sum((unsigned)n));
    return 0;
}
