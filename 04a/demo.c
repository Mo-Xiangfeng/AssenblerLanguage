#include <stdio.h>

void show_cell(int row, int col)
{
    printf("%d*%d=%d%c", row, col, row * col, col == row ? '\n' : ' ');
}

int main(void)
{
    for (int row = 9; row > 0; --row)
        for (int col = 1; col <= row; ++col)
            show_cell(row, col);
    return 0;
}
