#include <stdio.h>

static const char *const names[] = {
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December"
};

int days_in(int year, int month)
{
    static const int days[] = {31,28,31,30,31,30,31,31,30,31,30,31};
    int leap = year % 4 == 0 && (year % 100 != 0 || year % 400 == 0);
    return days[month - 1] + (month == 2 && leap);
}

int main(void)
{
    int year, month;
    if (scanf("%d%d", &year, &month) != 2 ||
        year < 1900 || year > 2099 || month < 1 || month > 12)
        return 1;
    int weekday = 1;
    for (int y = 1900; y < year; ++y)
        weekday += 365 + (days_in(y, 2) == 29);
    for (int m = 1; m < month; ++m)
        weekday += days_in(year, m);
    weekday %= 7;
    printf("%d %s\nSu Mo Tu We Th Fr Sa\n", year, names[month - 1]);
    for (int pad = 0; pad < weekday; ++pad)
        fputs("   ", stdout);
    int length = days_in(year, month);
    for (int day = 1; day <= length; ++day)
        printf("%2d%c", day, (weekday + day) % 7 == 0 || day == length ? '\n' : ' ');
    return 0;
}
