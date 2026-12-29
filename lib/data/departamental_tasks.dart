import 'obi_models.dart';

// OBI Departamental 2026, Nivel 2: original C++ attachments and sample I/O.
// Statements are abridged; scored cases below are CodeCats practice cases.
const kDepartamentalTasks = [
  ObiTask(
    id: r'''dep26_teleferico''',
    file: r'''teleferico''',
    stage: r'''Departamental · Nivel 2''',
    emoji: r'''🚡''',
    title: r'''La espera del teleférico''',
    meme: r'''Leer un horario y seguir un viaje''',
    statement:
        r'''Alice quiere llegar de la estación a a la b. En todas las estaciones salen cabinas en los segundos 0, K, 2K, … Si ya hay una cuando llega, sube sin esperar. El tramo de i a i+1 dura T[i] segundos. No hay espera en el destino; si a = b, la respuesta es s.

Primero el grader llama a inicializar una vez. Después hace Q preguntas independientes: para cada (a, b, s), devolvé el segundo de llegada, no la duración del viaje. Las estaciones se numeran desde 0. N y Q llegan a 200 000; K y los tiempos de tramo a 10⁹; 0 ≤ s ≤ 10⁹.''',
    sig: r'''void inicializar(int N, long long K, std::vector<long long> T);
long long llegada(int a, int b, long long s);''',
    header: r'''#ifndef TELEFERICO_H
#define TELEFERICO_H

#include <vector>

// Se llama una sola vez, antes de cualquier llamada a llegada.
// N: cantidad de estaciones. K: cada cuántos segundos sale una cabina.
// T: las N - 1 duraciones de los tramos (T[i] va de la estación i a la i + 1).
void inicializar(int N, long long K, std::vector<long long> T);

// Devuelve el segundo en que Alice llega a la estación b si está en la estación a
// en el segundo s.
long long llegada(int a, int b, long long s);

#endif''',
    starter: r'''#include "teleferico.h"

void inicializar(int N, long long K, std::vector<long long> T) {
    // Escribe tu solución aquí.
}

long long llegada(int a, int b, long long s) {
    return 0;
}''',
    grader: r'''#include <cstdio>
#include <vector>

#include "teleferico.h"

// Grader de ejemplo: lee N, K y Q, luego las N - 1 duraciones T y llama a inicializar.
// Después lee Q preguntas (a, b, s); por cada una llama a llegada(a, b, s) y escribe el
// resultado en una línea.
int main() {
    int N, Q;
    long long K;
    if (scanf("%d %lld %d", &N, &K, &Q) != 3) return 1;
    std::vector<long long> T(N - 1);
    for (int i = 0; i + 1 < N; i++)
        if (scanf("%lld", &T[i]) != 1) return 1;
    std::vector<int> A(Q), B(Q);
    std::vector<long long> S(Q);
    for (int i = 0; i < Q; i++)
        if (scanf("%d %d %lld", &A[i], &B[i], &S[i]) != 3) return 1;
    inicializar(N, K, T);
    std::vector<long long> R(Q);
    for (int i = 0; i < Q; i++) R[i] = llegada(A[i], B[i], S[i]);
    for (int i = 0; i < Q; i++) printf("%lld\n", R[i]);
    return 0;
}''',
    official: true,
    examples: [
      [
        r'''4 5 4
7 10 3
0 3 0
1 3 12
2 2 8
0 1 5''',
        r'''23
28
8
12'''
      ]
    ],
    subtasks: [
      ObiSubtask(
          pts: 11,
          label: r'''N = 2''',
          idea:
              r'''Hay un solo tramo. Compará viajar con quedarse en la misma estación.''',
          tests: [
            [
              r'''2 5 3
7
0 1 12
0 1 10
1 1 13''',
              r'''22
17
13'''
            ],
            [
              r'''2 3 2
8
0 1 0
0 0 4''',
              r'''8
4'''
            ]
          ]),
      ObiSubtask(
          pts: 15,
          label: r'''Todos los tiempos de tramo son múltiplos de K''',
          idea:
              r'''Después de la primera partida, ¿en qué tipo de segundo terminan los tramos?''',
          tests: [
            [
              r'''4 4 3
8 12 4
0 3 3
1 2 6
2 2 1''',
              r'''28
20
1'''
            ],
            [
              r'''3 10 2
10 20
0 2 0
1 2 7''',
              r'''30
30'''
            ]
          ]),
      ObiSubtask(
          pts: 19,
          label: r'''N ≤ 1000 y Q ≤ 1000''',
          idea:
              r'''Armá dos columnas: llegada y próxima partida. Llená una fila por estación.''',
          tests: [
            [
              r'''5 7 3
3 14 8 9
0 4 1
1 3 8
2 2 12''',
              r'''51
36
12'''
            ],
            [
              r'''3 3 2
5 7
0 2 10
0 1 2''',
              r'''25
8'''
            ]
          ]),
      ObiSubtask(
          pts: 20,
          label: r'''Todos los tiempos de tramo son ≤ K''',
          idea:
              r'''Si un tramo tarda a lo sumo K, ¿cuánto pasa entre dos partidas consecutivas del viaje?''',
          tests: [
            [
              r'''5 9 3
4 9 1 6
0 4 10
1 3 0
2 2 2''',
              r'''51
10
2'''
            ],
            [
              r'''4 3 2
1 1 3
1 3 3
0 1 4''',
              r'''9
7'''
            ]
          ]),
      ObiSubtask(
          pts: 35,
          label: r'''Sin restricciones adicionales''',
          idea:
              r'''Separá la espera inicial, los tramos intermedios con espera y el último tramo sin espera.''',
          tests: [
            [
              r'''5 1000000000 3
1000000000 1 1000000000 99
0 4 1
1 4 1000000000
1 1 1''',
              r'''4000000099
3000000099
1'''
            ],
            [
              r'''6 3 2
4 2 8 3 1
1 4 6
0 5 7''',
              r'''21
31'''
            ]
          ]),
    ],
  ),
  ObiTask(
    id: r'''dep26_cadenas''',
    file: r'''cadenas''',
    stage: r'''Departamental · Nivel 2''',
    emoji: r'''🔗''',
    title: r'''Fabricando cadenas en Ungeradeland''',
    meme: r'''Dibujar impares y elegir la cadena más larga''',
    statement:
        r'''Te dan un entero N, entre 1 y 10¹⁰. Buscá dos o más impares positivos consecutivos (por ejemplo 5, 7, 9) que sumen N. Puede haber varias cadenas: devolvé la mayor cantidad de eslabones, no su suma ni el primer impar. Si no hay ninguna, devolvé IMPOSIBLE, que vale −1. El grader de ejemplo dibuja la cadena a partir de tu respuesta.''',
    sig: r'''long long eslabones(long long N);''',
    header: r'''#ifndef CADENAS_H
#define CADENAS_H

// Valor que devuelve eslabones si N no se puede fabricar como cadena.
const long long IMPOSIBLE = -1;

// Devuelve la cantidad máxima de eslabones K (K >= 2) con la que se puede
// fabricar una cadena para N, o IMPOSIBLE si no existe ninguna.
long long eslabones(long long N);

#endif''',
    starter: r'''#include "cadenas.h"

long long eslabones(long long N) {
    // Escribe tu solución aquí.
    return IMPOSIBLE;
}''',
    grader: r'''#include <cstdio>

#include "cadenas.h"

// Grader de ejemplo: lee N, llama a eslabones(N) una vez y escribe la cadena
// en el formato del problema original.
int main() {
    long long N;
    if (scanf("%lld", &N) != 1) return 1;
    long long K = eslabones(N);
    if (K == IMPOSIBLE) {
        printf("-1\n");
        return 0;
    }
    if (K < 2 || N % K != 0) {
        printf("INVALIDO\n");
        return 0;
    }
    long long a = N / K - (K - 1);
    if (a <= 0 || a % 2 == 0) {
        printf("INVALIDO\n");
        return 0;
    }
    printf("%lld [", K);
    if (K < 6) {
        for (long long i = 0; i < K; i++) printf(i ? ",%lld" : "%lld", a + 2 * i);
    } else {
        printf("%lld,%lld,...,%lld", a, a + 2, a + 2 * (K - 1));
    }
    printf("]\n");
    return 0;
}''',
    official: true,
    examples: [
      [r'''2''', r'''-1'''],
      [r'''4''', r'''2 [1,3]'''],
      [r'''45''', r'''5 [5,7,9,11,13]'''],
      [r'''36''', r'''6 [1,3,...,11]''']
    ],
    subtasks: [
      ObiSubtask(
          pts: 9,
          label: r'''N ≤ 1000''',
          idea:
              r'''Probá varios impares iniciales en papel. Seguí sumando de dos en dos hasta llegar o pasarte.''',
          tests: [
            [r'''3''', r'''-1'''],
            [r'''12''', r'''2 [5,7]'''],
            [r'''27''', r'''3 [7,9,11]'''],
            [r'''1000''', r'''20 [31,33,...,69]''']
          ]),
      ObiSubtask(
          pts: 21,
          label: r'''N es cuadrado perfecto y N ≥ 4''',
          idea:
              r'''Escribí 1, 1+3, 1+3+5… ¿Qué números aparecen? ¿Puede otra cadena de esa longitud sumar menos?''',
          tests: [
            [r'''9''', r'''3 [1,3,5]'''],
            [r'''144''', r'''12 [1,3,...,23]'''],
            [r'''10000000000''', r'''100000 [1,3,...,199999]''']
          ]),
      ObiSubtask(
          pts: 18,
          label: r'''N ≤ 10⁶''',
          idea:
              r'''Probá longitudes posibles. Usá que el promedio de la cadena es N dividido por su longitud.''',
          tests: [
            [r'''7623''', r'''77 [23,25,...,175]'''],
            [r'''999983''', r'''-1'''],
            [r'''998002''', r'''-1''']
          ]),
      ObiSubtask(
          pts: 22,
          label: r'''N es impar''',
          idea:
              r'''Si N es impar, ¿qué podés decir de la cantidad de sumandos impares?''',
          tests: [
            [r'''945''', r'''27 [9,11,...,61]'''],
            [r'''1000000001''', r'''19019 [33561,33563,...,71597]'''],
            [r'''9999999999''', r'''99999 [3,5,...,199999]''']
          ]),
      ObiSubtask(
          pts: 30,
          label: r'''Sin restricciones adicionales''',
          idea:
              r'''Para cada longitud candidata, comprobá si el inicio es entero, impar y positivo.''',
          tests: [
            [r'''10000000000''', r'''100000 [1,3,...,199999]'''],
            [r'''9999999998''', r'''-1'''],
            [r'''9999999996''', r'''99998 [5,7,...,199999]''']
          ]),
    ],
  ),
  ObiTask(
    id: r'''dep26_pixel''',
    file: r'''pixel''',
    stage: r'''Departamental · Nivel 2''',
    emoji: r'''🕹️''',
    title: r'''Pixel Arcade''',
    meme: r'''Dibujar una pila y volver al movimiento anterior''',
    statement:
        r'''Caen bloques de color R, G o B en una sola columna. Cuando cae uno, mirá los tres de arriba: si son del mismo color, desaparecen y sumás un punto. Revisá solo una vez por caída. UNDO deshace la última caída que no se haya deshecho: restaura tanto la columna como el puntaje. Si no hay nada para deshacer, no cambia nada. SCORE pregunta por el puntaje actual sin modificar el juego. Empezás con la columna vacía y cero puntos. Hay de 1 a 1000 acciones.''',
    sig: r'''void caer(char c);
void deshacer();
int puntaje();''',
    header: r'''#ifndef PIXEL_H
#define PIXEL_H

// Cae un bloque de color c ('R', 'G' o 'B').
void caer(char c);

// Deshace el último caer que no se haya deshecho. Si no queda ninguno, no hace nada.
void deshacer();

// Devuelve el puntaje actual.
int puntaje();

#endif''',
    starter: r'''#include "pixel.h"

void caer(char c) {
    // Escribe tu solución aquí.
}

void deshacer() {
}

int puntaje() {
    return 0;
}''',
    grader: r'''#include <cstdio>
#include <iostream>
#include <string>

#include "pixel.h"

// Grader de ejemplo: lee N y luego N acciones (PUSH C, UNDO o SCORE).
// PUSH C llama a caer(C), UNDO llama a deshacer() y SCORE llama a puntaje()
// y escribe el resultado en una línea.
int main() {
    std::ios_base::sync_with_stdio(false);
    std::cin.tie(nullptr);
    int n;
    if (!(std::cin >> n)) return 1;
    for (int i = 0; i < n; i++) {
        std::string accion;
        std::cin >> accion;
        if (accion == "PUSH") {
            char c;
            std::cin >> c;
            caer(c);
        } else if (accion == "UNDO") {
            deshacer();
        } else {
            std::cout << puntaje() << "\n";
        }
    }
    return 0;
}''',
    official: true,
    examples: [
      [
        r'''10
PUSH R
PUSH R
PUSH R
SCORE
PUSH B
SCORE
UNDO
UNDO
SCORE
SCORE''',
        r'''1
1
0
0'''
      ],
      [
        r'''8
UNDO
PUSH R
PUSH G
UNDO
PUSH R
PUSH G
PUSH R
SCORE''',
        r'''0'''
      ],
      [
        r'''14
PUSH R
PUSH R
UNDO
PUSH R
PUSH G
PUSH G
PUSH G
SCORE
PUSH R
SCORE
UNDO
SCORE
UNDO
SCORE''',
        r'''1
2
1
0'''
      ]
    ],
    subtasks: [
      ObiSubtask(
          pts: 29,
          label: r'''Nunca se llama a deshacer''',
          idea:
              r'''Dibujá la columna de abajo hacia arriba y mirá solo sus tres últimos bloques.''',
          tests: [
            [
              r'''11
SCORE
PUSH R
PUSH R
PUSH R
PUSH G
PUSH G
PUSH G
PUSH B
PUSH B
PUSH B
SCORE''',
              r'''0
3'''
            ],
            [
              r'''10
PUSH R
PUSH G
PUSH R
PUSH G
PUSH R
SCORE
PUSH B
PUSH B
PUSH B
SCORE''',
              r'''0
1'''
            ]
          ]),
      ObiSubtask(
          pts: 31,
          label: r'''Entre dos llamadas a deshacer hay al menos una caída''',
          idea:
              r'''Antes de cada caída, anotá el puntaje y qué bloques cambian.''',
          tests: [
            [
              r'''11
PUSH R
PUSH R
PUSH R
SCORE
UNDO
SCORE
PUSH R
SCORE
PUSH G
UNDO
SCORE''',
              r'''1
0
1
1'''
            ],
            [
              r'''8
UNDO
PUSH G
PUSH G
PUSH G
SCORE
PUSH B
UNDO
SCORE''',
              r'''1
1'''
            ]
          ]),
      ObiSubtask(
          pts: 40,
          label: r'''Sin restricciones adicionales''',
          idea:
              r'''Guardá el orden de los cambios: deshacer dos veces debe regresar dos caídas, aunque entre ellas se haya consultado el puntaje.''',
          tests: [
            [
              r'''16
UNDO
UNDO
UNDO
SCORE
PUSH R
PUSH R
PUSH R
PUSH G
PUSH G
PUSH G
SCORE
UNDO
UNDO
SCORE
UNDO
SCORE''',
              r'''0
2
1
1'''
            ],
            [
              r'''19
PUSH B
PUSH B
PUSH G
PUSH G
PUSH R
PUSH R
PUSH R
SCORE
UNDO
UNDO
SCORE
PUSH G
PUSH G
SCORE
UNDO
UNDO
UNDO
UNDO
SCORE''',
              r'''1
0
0
0'''
            ]
          ]),
    ],
  ),
  ObiTask(
    id: r'''dep26_cemasmas''',
    file: r'''cmasmas''',
    stage: r'''Departamental · Nivel 2''',
    emoji: r'''🔢''',
    title: r'''Ç++''',
    meme: r'''Comparar una fila de nueves con el mayor entero''',
    statement:
        r'''En Ç++N un entero sin signo tiene N bits: guarda valores de 0 a 2ᴺ − 1. Briegal quiere agrupar cifras decimales. Un grupo de k cifras puede necesitar hasta 10ᵏ − 1 (k nueves). Devolvé el mayor k que entra; si ni 9 entra, devolvé 0. No tenés que construir ni concatenar el vector. En cada caso el grader llama a elegir para T valores de N en cualquier orden: 1 ≤ T ≤ 100 000 y 1 ≤ N ≤ 10¹⁸.''',
    sig: r'''long long elegir(long long N);''',
    header: r'''#ifndef CMASMAS_H
#define CMASMAS_H

// Devuelve el valor de k que elige Briegal si la versión más reciente es Ç++N.
long long elegir(long long N);

#endif''',
    starter: r'''long long elegir(long long N) {
    // Escribe tu solución aquí.
    return 0;
}''',
    grader: r'''#include <cstdio>

// La función que implementa el participante.
long long elegir(long long N);

// Grader de ejemplo: lee T y luego T valores de N; por cada uno llama a elegir(N)
// y escribe el resultado en una línea.
int main() {
    int T;
    if (scanf("%d", &T) != 1) return 1;
    for (int t = 0; t < T; t++) {
        long long N;
        if (scanf("%lld", &N) != 1) return 1;
        printf("%lld\n", elegir(N));
    }
    return 0;
}''',
    official: true,
    examples: [
      [
        r'''4
3
4
8
64''',
        r'''0
1
2
19'''
      ]
    ],
    subtasks: [
      ObiSubtask(
          pts: 4,
          label: r'''N ≤ 30''',
          idea:
              r'''Hacé una tabla: máximo en N bits; después comparalo con 9, 99, 999…''',
          tests: [
            [
              r'''6
1
3
4
7
10
30''',
              r'''0
0
1
2
3
9'''
            ],
            [
              r'''3
24
2
29''',
              r'''7
0
8'''
            ]
          ]),
      ObiSubtask(
          pts: 6,
          label: r'''N ≤ 60''',
          idea:
              r'''Los valores ya no entran todos en un int de 32 bits. Revisá el tipo de cada cuenta.''',
          tests: [
            [
              r'''4
31
59
60
37''',
              r'''9
17
18
11'''
            ],
            [
              r'''3
54
53
52''',
              r'''16
15
15'''
            ]
          ]),
      ObiSubtask(
          pts: 26,
          label: r'''N ≤ 4000''',
          idea:
              r'''Ya no podés guardar 2ᴺ en un entero común. Pensá cómo comparar cantidades grandes sin perder cifras.''',
          tests: [
            [
              r'''4
4000
3999
64
1000''',
              r'''1204
1203
19
301'''
            ]
          ]),
      ObiSubtask(
          pts: 36,
          label: r'''N ≤ 10⁸''',
          idea:
              r'''Buscá una comparación equivalente entre potencias: 10ᵏ ≤ 2ᴺ. ¿Qué pasa si tomás logaritmos?''',
          tests: [
            [
              r'''4
100000000
827
10000000
6432163''',
              r'''30102999
248
3010299
1936274'''
            ]
          ]),
      ObiSubtask(
          pts: 28,
          label: r'''Sin restricciones adicionales''',
          idea:
              r'''Con N enorme, redondear un logaritmo puede cambiar la parte entera. Verificá precisión y casos de frontera.''',
          tests: [
            [
              r'''4
1000000000000000000
999999999999999999
999999999999999937
4''',
              r'''301029995663981195
301029995663981194
301029995663981176
1'''
            ],
            [
              r'''3
444454663526
217889152231
123456789012345678''',
              r'''133794185434
65591170551
37164196661075460'''
            ]
          ]),
    ],
  ),
];
