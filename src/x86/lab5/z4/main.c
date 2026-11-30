#include <stdio.h>

void int2float(int *calkowite, float *zmienno_przec);

int main(void) {
	int a[2] = {-17, 24};
	float r[2];

	int2float(a, r);

	printf("%f %f\n", r[0], r[1]);

	return 0;
}
