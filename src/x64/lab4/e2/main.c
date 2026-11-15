#include <stdio.h>

// Highest possible for 64bit int
#define COUNT 94

void fib(unsigned long long n, unsigned long long tab[]);

int main() {
	unsigned long long tab[COUNT];
	fib(COUNT, tab);

	for (int i; i < COUNT; i++) {
		printf("%llu\n", tab[i]);
	}

	return 0;
}
