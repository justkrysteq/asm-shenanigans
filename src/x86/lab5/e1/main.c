#include <stdio.h>

extern float calc_area(float r);

int main() {
	float r;
	scanf_s("%f", &r);

	printf("%f\n", calc_area(r));
	return 0;
}
