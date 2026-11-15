#include <stdio.h>

void przestaw(int tabl[], int n);

int main() {
	int tablica[] = {3, 1, 2, 31, 2, 3, 1, 23, 2};
	int count = 9;

	printf("Before sorting: ");
	for (int i; i < count; i++) {
		printf("%d ", tablica[i]);
	}
	printf("\n");

	for (int i; i < count; i++) {
		przestaw(tablica, count);
	}

	printf("After sorting: ");
	for (int i; i < count; i++) {
		printf("%d ", tablica[i]);
	}
	printf("\n");

	return 0;
}
