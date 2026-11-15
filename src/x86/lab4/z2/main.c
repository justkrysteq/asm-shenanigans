#include <stdio.h>

void liczba_przeciwna(int *a);

int main() {
	int m = -5;

	liczba_przeciwna(&m);

	printf("\n m = %d\n", m);
	return 0;
}
