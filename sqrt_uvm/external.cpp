// Modelo de referencia (DPI-C). Algoritmo propositalmente diferente do DUT:
// estimativa em ponto flutuante corrigida com aritmetica inteira de 64 bits.
#include <math.h>
#include <stdint.h>

extern "C" void sqrt_model(int x, int rnd, int* root, int* err, int* inexact){
  if (x < 0 || rnd < 0 || rnd > 2) { *root = 0; *err = 1; *inexact = 0; return; }

  uint64_t n = (uint64_t)x << 16;
  uint64_t s = (uint64_t)sqrt((double)n);
  while (s * s > n)              s--;
  while ((s + 1) * (s + 1) <= n) s++;

  bool exact = (s * s == n);
  if (rnd == 1 && n - s * s > s) s++;
  if (rnd == 2 && !exact)        s++;

  *root = (int)s; *err = 0; *inexact = !exact;
}
