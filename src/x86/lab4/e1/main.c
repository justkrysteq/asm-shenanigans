#include <stdio.h>
#include <stdbool.h>

bool is_prime(int number);

int main() {
	int number;
	scanf_s("%d", &number);

	if (is_prime(number)) {
		printf("Number %d is prime\n", number);
	} else {
		printf("Number %d is NOT prime\n", number);
	}

	return 0;
}
