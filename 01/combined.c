#include <stdio.h>
#include <stdlib.h>

typedef struct {
	int id;
	int freq;
} Entry;

int main(void) {
	int num;
	Entry entries[1000];
	Entry *top[3];
	Entry *bottom[3];

	for (int i = 0; i < 1000; i++) {
		entries[i].id = i;
		entries[i].freq = 0;
	}

	while (scanf("%d", &num) == 1) {
		entries[num].freq++;
	}

	for (int i = 0; i < 3; i++) {
		top[i] = NULL;
		bottom[i] = NULL;
	}

	for (int i = 0; i < 1000; i++) {
		Entry *e = &entries[i];
		if (e->freq == 0) { continue; }

		Entry *next_top = e;

		for (int j = 0; j < 3; j++) {
			if (top[j] == NULL) {
				top[j] = next_top;
				break;
			} else if (next_top->freq > top[j]->freq) {
				Entry *tmp = top[j];
				top[j] = next_top;
				next_top = tmp;
			}
		}

		Entry *next_bottom = e;

		for (int j = 0; j < 3; j++) {
			if (bottom[j] == NULL) {
				bottom[j] = next_bottom;
				break;
			} else if (next_bottom->freq < bottom[j]->freq) {
				Entry *tmp = bottom[j];
				bottom[j] = next_bottom;
				next_bottom = tmp;
			}
		}
	}

	printf(
		"Most common: %d x %d x %d = %d\n",
		top[0]->id, top[1]->id, top[2]->id,
		top[0]->id * top[1]->id * top[2]->id
	);

	printf(
		"Least common: %d x %d x %d = %d\n",
		bottom[0]->id, bottom[1]->id, bottom[2]->id,
		bottom[0]->id * bottom[1]->id * bottom[2]->id
	);

	return 0;
}
