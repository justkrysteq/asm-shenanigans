#include <stdio.h>

int szukaj4_max(int a, int b, int c, int d);

int main(void) {
	int w, x, y, z, wynik;

	printf("\nProszę podać trzy liczby całkowite ze znakiem: ");
	scanf_s("%d  %d  %d  %d", &w, &x, &y, &z, 32);

	wynik = szukaj4_max(w, x, y, z);

	printf("\nSpośród podanych liczb %d, %d, %d, %d, liczba %d jest największa\n", w, x, y, z, wynik);

	return 0;
}
