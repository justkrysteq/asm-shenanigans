#include <stdio.h>

extern float calc_l(float r);

int main() {
	float r;
	scanf_s("%f", &r);

	printf("%f\n", calc_l(r));
	return 0;
}
