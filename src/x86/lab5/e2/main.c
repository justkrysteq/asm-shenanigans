#include <stdio.h>

extern float calc_l(float r);

int main() {
	float r = 3.0;

	printf("%f\n", calc_l(r));
	return 0;
}
