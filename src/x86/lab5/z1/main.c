#include <stdio.h>

float srednia_harm(float *tablica, unsigned int n);

int main() {
	float tablica[] = {1.2, 1.4, 1.6, 1.8, 2.0, 1.0};
	unsigned int n = 6;

	printf("%f\n", srednia_harm(tablica, n));

	return 0;
}
