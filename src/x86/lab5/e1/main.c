#include <stdio.h>

extern float calc_area(float r);

int main() {
	float r = 3.0;

	printf("%f\n", calc_area(r));
	return 0;
}
