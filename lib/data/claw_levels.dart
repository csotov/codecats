// Legendary problems opened by the claw machine's recipes.
import '../models.dart';
import 'catalog.dart';

final List<Level> kClawLevels = [
  lvl(
    id: 'claw1',
    tEs: 'Los picos de la cordillera',
    tEn: 'The peaks of the range',
    sEs:
        'Los gatos montañistas quieren saber cuántas cumbres tiene la cordillera.',
    sEn: 'The climbing cats want to know how many summits the range has.',
    dEs:
        'Te dan N alturas en fila. Un pico es una altura estrictamente mayor que la de su izquierda y la de su derecha. La primera y la última nunca son picos. Mostrá cuántos picos hay.',
    dEn:
        'You get N heights in a row. A peak is a height strictly greater than both its left and right neighbours. The first and last are never peaks. Print how many peaks there are.',
    iEs: 'Un entero N (1 a 1000) y luego N alturas (1 a 10000).',
    iEn: 'An integer N (1 to 1000) and then N heights (1 to 10000).',
    oEs: 'La cantidad de picos.',
    oEn: 'The number of peaks.',
    samples: [
      ['5\n1 3 2 5 4', '2']
    ],
    tests: [
      ['1\n7', '0'],
      ['2\n1 9', '0'],
      ['3\n1 2 3', '0'],
      ['6\n5 5 5 5 5 5', '0'],
      ['7\n1 9 1 9 1 9 1', '3'],
      ['8\n3 4 4 3 6 2 8 8', '1']
    ],
    hEs: [
      'Necesitás recordar las dos alturas anteriores mientras leés la siguiente.',
      'Cuando leés la altura nueva, la del medio es pico si es mayor que la anterior y que la nueva.'
    ],
    hEn: [
      'Remember the two previous heights while you read the next one.',
      'When you read a new height, the middle one is a peak if it is greater than the previous and the new one.'
    ],
    concepts: ['for', 'if'],
    xp: 300,
  ),
  lvl(
    id: 'claw2',
    tEs: 'Los primos gemelos',
    tEn: 'The twin primes',
    sEs:
        'Dos gatitos gemelos solo aceptan números primos que estén a dos pasos de distancia.',
    sEn: 'Two twin kittens only accept primes that are two steps apart.',
    dEs:
        'Dos primos son gemelos si su diferencia es 2, como 3 y 5 o 11 y 13. Dado N, mostrá cuántas parejas de primos gemelos hay con los dos números menores o iguales a N.',
    dEn:
        'Two primes are twins if they differ by 2, like 3 and 5 or 11 and 13. Given N, print how many twin prime pairs have both numbers less than or equal to N.',
    iEs: 'Un entero N (1 a 3000).',
    iEn: 'An integer N (1 to 3000).',
    oEs: 'La cantidad de parejas.',
    oEn: 'The number of pairs.',
    samples: [
      ['13', '3']
    ],
    tests: [
      ['1', '0'],
      ['4', '0'],
      ['5', '1'],
      ['7', '2'],
      ['100', '8'],
      ['1000', '35'],
      ['3000', '81']
    ],
    hEs: [
      'Primero resolvé: ¿cómo sé si un número es primo? Probá divisores con un while mientras d*d <= x.',
      'Recorré p desde 2 hasta N-2 y contá cuando p y p+2 son primos.'
    ],
    hEn: [
      'First solve: how do I know if a number is prime? Try divisors with a while loop while d*d <= x.',
      'Loop p from 2 to N-2 and count when both p and p+2 are prime.'
    ],
    concepts: ['for', 'while', 'if'],
    xp: 300,
  ),
  lvl(
    id: 'claw3',
    tEs: 'La racha más larga',
    tEn: 'The longest streak',
    sEs:
        'Miaurício anota los puntos de cada día y quiere su mejor racha de mejora.',
    sEn:
        'Miaurício writes down each day\'s points and wants his best improving streak.',
    dEs:
        'Te dan N números. Mostrá el largo del tramo seguido más largo en el que cada número es estrictamente mayor que el anterior. Un solo número ya es un tramo de largo 1.',
    dEn:
        'You get N numbers. Print the length of the longest consecutive stretch where each number is strictly greater than the one before. A single number is a stretch of length 1.',
    iEs: 'Un entero N (1 a 1000) y luego N enteros (0 a 100000).',
    iEn: 'An integer N (1 to 1000) and then N integers (0 to 100000).',
    oEs: 'El largo de la mejor racha.',
    oEn: 'The length of the best streak.',
    samples: [
      ['7\n2 3 5 4 6 7 9', '4']
    ],
    tests: [
      ['1\n5', '1'],
      ['4\n4 3 2 1', '1'],
      ['5\n1 2 3 4 5', '5'],
      ['6\n7 7 7 7 7 7', '1'],
      ['8\n1 2 1 2 3 1 2 2', '3'],
      ['9\n5 6 7 1 2 3 4 0 9', '4']
    ],
    hEs: [
      'Llevá dos contadores: la racha actual y la mejor racha.',
      'Si a[i] > a[i-1] la racha crece; si no, vuelve a 1.'
    ],
    hEn: [
      'Keep two counters: the current streak and the best streak.',
      'If a[i] > a[i-1] the streak grows; otherwise it goes back to 1.'
    ],
    concepts: ['arreglos', 'for', 'if'],
    xp: 300,
  ),
  lvl(
    id: 'claw4',
    tEs: 'Los números con suerte',
    tEn: 'The lucky numbers',
    sEs:
        'En el casino gatuno, un número tiene suerte si la suma de sus cifras es un número primo.',
    sEn:
        'At the cat arcade a number is lucky if the sum of its digits is a prime.',
    dEs:
        'Te dan N números. Mostrá cuántos tienen suerte: la suma de sus cifras es un número primo. Por ejemplo 23 tiene suerte (2+3=5) y 13 no (1+3=4). Escribí una función para sumar cifras y otra para saber si es primo.',
    dEn:
        'You get N numbers. Print how many are lucky: the sum of their digits is a prime. For example 23 is lucky (2+3=5) and 13 is not (1+3=4). Write one function to add digits and another to test for primes.',
    iEs: 'Un entero N (1 a 1000) y luego N enteros (0 a 1000000).',
    iEn: 'An integer N (1 to 1000) and then N integers (0 to 1000000).',
    oEs: 'La cantidad de números con suerte.',
    oEn: 'How many numbers are lucky.',
    samples: [
      ['4\n23 13 7 100', '2']
    ],
    tests: [
      ['1\n0', '0'],
      ['1\n2', '1'],
      ['3\n10 11 12', '2'],
      ['5\n999999 1000000 29 38 47', '3'],
      ['6\n1 2 3 4 5 6', '3']
    ],
    hEs: [
      'Hacé int sumaCifras(int x) con x % 10 y x / 10.',
      'Hacé bool esPrimo(int x) y combinala: esPrimo(sumaCifras(a[i])).'
    ],
    hEn: [
      'Write int digitSum(int x) with x % 10 and x / 10.',
      'Write bool isPrime(int x) and combine them: isPrime(digitSum(a[i])).'
    ],
    concepts: ['funciones', 'arreglos', 'for'],
    xp: 300,
  ),
  lvl(
    id: 'claw5',
    tEs: 'Los vecinos más cercanos',
    tEn: 'The closest neighbours',
    sEs:
        'Los gatos se sientan en una vereda larga y quieren saber quiénes están más juntos.',
    sEn:
        'The cats sit along a long path and want to know who sits closest together.',
    dEs:
        'Te dan las posiciones de N gatos. Mostrá la menor distancia entre dos gatos y cuántas parejas de gatos vecinos (después de ordenar) están a esa distancia.',
    dEn:
        'You get the positions of N cats. Print the smallest distance between two cats and how many pairs of neighbouring cats (after sorting) are at that distance.',
    iEs: 'Un entero N (2 a 1000) y luego N posiciones (0 a 1000000).',
    iEn: 'An integer N (2 to 1000) and then N positions (0 to 1000000).',
    oEs:
        'La menor distancia y la cantidad de parejas, separadas por un espacio.',
    oEn: 'The smallest distance and the number of pairs, separated by a space.',
    samples: [
      ['5\n10 3 8 1 6', '2 3']
    ],
    tests: [
      ['2\n5 5', '0 1'],
      ['2\n0 1000000', '1000000 1'],
      ['4\n1 2 3 4', '1 3'],
      ['6\n100 1 50 51 2 75', '1 2'],
      ['5\n9 9 9 1 1', '0 3']
    ],
    hEs: [
      'Si ordenás las posiciones, los más cercanos siempre quedan uno al lado del otro.',
      'Recorré una vez para hallar la menor diferencia y otra para contar cuántas veces aparece.'
    ],
    hEn: [
      'If you sort the positions, the closest ones always end up next to each other.',
      'Loop once to find the smallest difference and once more to count how often it appears.'
    ],
    concepts: ['sort', 'arreglos', 'if'],
    xp: 300,
  ),
  lvl(
    id: 'claw6',
    tEs: 'Las cajas bien cerradas',
    tEn: 'The properly closed boxes',
    sEs: 'Cada caja que un gato abre debe cerrarse en el orden correcto.',
    sEn: 'Every box a cat opens must be closed in the right order.',
    dEs:
        'Te dan un texto formado solo por ( ) [ ]. Está balanceado si cada símbolo que abre se cierra con el de su mismo tipo y en el orden correcto. Mostrá SI y la mayor profundidad alcanzada, o NO si no está balanceado.',
    dEn:
        'You get a text made only of ( ) [ ]. It is balanced if every opening symbol is closed by one of the same kind, in the right order. Print SI and the greatest depth reached, or NO if it is not balanced.',
    iEs: 'Una línea con 1 a 1000 símbolos.',
    iEn: 'One line with 1 to 1000 symbols.',
    oEs: 'SI y la profundidad máxima separadas por un espacio, o NO.',
    oEn: 'SI and the maximum depth separated by a space, or NO.',
    samples: [
      ['([])()', 'SI 2']
    ],
    tests: [
      ['(', 'NO'],
      [')', 'NO'],
      ['(]', 'NO'],
      ['([)]', 'NO'],
      ['()[]()', 'SI 1'],
      ['(([[()]]))', 'SI 5'],
      ['(()', 'NO'],
      ['[[[]]]]', 'NO']
    ],
    hEs: [
      'Cada símbolo que abre va a la pila; cada uno que cierra debe coincidir con el tope.',
      'La profundidad es el tamaño de la pila. Al final la pila debe quedar vacía.'
    ],
    hEn: [
      'Each opening symbol is pushed; each closing one must match the top.',
      'Depth is the size of the stack. At the end the stack must be empty.'
    ],
    concepts: ['pila', 'for', 'if'],
    xp: 300,
  ),
  lvl(
    id: 'claw7',
    tEs: 'La mejor semana de pesca',
    tEn: 'The best fishing week',
    sEs:
        'El gato pescador anotó cuántos peces sacó cada día y busca sus mejores K días seguidos.',
    sEn:
        'The fishing cat wrote down each day\'s catch and wants his best K days in a row.',
    dEs:
        'Te dan N cantidades y un número K. Mostrá la mayor suma de K cantidades seguidas. N llega a 200000, así que sumar cada tramo desde cero es muy lento: usá sumas de prefijos.',
    dEn:
        'You get N amounts and a number K. Print the largest sum of K consecutive amounts. N goes up to 200000, so adding each stretch from scratch is too slow: use prefix sums.',
    iEs:
        'Dos enteros N y K (1 ≤ K ≤ N ≤ 200000) y luego N enteros (0 a 1000000000).',
    iEn:
        'Two integers N and K (1 ≤ K ≤ N ≤ 200000) and then N integers (0 to 1000000000).',
    oEs: 'La mayor suma.',
    oEn: 'The largest sum.',
    samples: [
      ['6 3\n4 1 7 2 9 3', '18']
    ],
    tests: [
      ['1 1\n5', '5'],
      ['5 5\n1 2 3 4 5', '15'],
      ['5 1\n3 9 2 9 1', '9'],
      ['4 2\n1000000000 1000000000 1000000000 1', '2000000000'],
      ['7 3\n0 0 0 0 0 0 0', '0'],
      ['8 4\n5 1 1 1 1 6 6 1', '14']
    ],
    hEs: [
      'pre[i] guarda la suma de los primeros i números. Usá long long.',
      'La suma del tramo que termina en i es pre[i] - pre[i-K].'
    ],
    hEn: [
      'pre[i] stores the sum of the first i numbers. Use long long.',
      'The sum of the stretch ending at i is pre[i] - pre[i-K].'
    ],
    concepts: ['prefijos', 'arreglos', 'for'],
    xp: 300,
  ),
  lvl(
    id: 'claw8',
    tEs: 'El cine de los gatos',
    tEn: 'The cat cinema',
    sEs:
        'El cine tiene una sola sala y quiere pasar la mayor cantidad de películas.',
    sEn:
        'The cinema has a single screen and wants to show as many films as possible.',
    dEs:
        'Te dan N películas con su hora de inicio y de fin. Dos películas no pueden pasarse a la vez, pero una puede empezar justo cuando otra termina. Mostrá la mayor cantidad de películas que se pueden pasar.',
    dEn:
        'You get N films with their start and end times. Two films cannot overlap, but one may start exactly when another ends. Print the largest number of films that can be shown.',
    iEs:
        'Un entero N (1 a 100000) y luego N líneas con inicio y fin (0 ≤ inicio < fin ≤ 1000000000).',
    iEn:
        'An integer N (1 to 100000) and then N lines with start and end (0 ≤ start < end ≤ 1000000000).',
    oEs: 'La mayor cantidad de películas.',
    oEn: 'The largest number of films.',
    samples: [
      ['4\n1 4\n2 3\n3 5\n5 6', '3']
    ],
    tests: [
      ['1\n0 1', '1'],
      ['3\n1 10\n2 3\n4 5', '2'],
      ['3\n1 2\n1 2\n1 2', '1'],
      ['5\n1 3\n3 5\n5 7\n2 6\n6 8', '3'],
      ['4\n0 1000000000\n1 2\n2 3\n3 4', '3'],
      ['6\n5 9\n1 2\n3 4\n0 6\n8 9\n5 7', '4']
    ],
    hEs: [
      'Idea voraz: elegí siempre la película que termina antes.',
      'Ordená por hora de fin y tomá cada película cuyo inicio sea mayor o igual al fin de la última elegida.'
    ],
    hEn: [
      'Greedy idea: always take the film that ends first.',
      'Sort by end time and take each film whose start is at least the end of the last one taken.'
    ],
    concepts: ['greedy', 'sort'],
    xp: 300,
  ),
  lvl(
    id: 'claw9',
    tEs: 'Las croquetas sin vecinas',
    tEn: 'The treats with no neighbours',
    sEs:
        'Hay platos de croquetas en fila, pero el gato guardián se enoja si comés de dos platos pegados.',
    sEn:
        'Plates of treats stand in a row, but the guard cat gets angry if you eat from two adjacent plates.',
    dEs:
        'Te dan N platos con croquetas. Podés comer de los platos que quieras, pero nunca de dos que estén uno al lado del otro. Mostrá la mayor cantidad de croquetas que podés comer.',
    dEn:
        'You get N plates of treats. You may eat from any plates, but never from two that are next to each other. Print the largest number of treats you can eat.',
    iEs: 'Un entero N (1 a 100000) y luego N enteros (0 a 10000).',
    iEn: 'An integer N (1 to 100000) and then N integers (0 to 10000).',
    oEs: 'La mayor cantidad de croquetas.',
    oEn: 'The largest number of treats.',
    samples: [
      ['5\n3 2 7 10 1', '13']
    ],
    tests: [
      ['1\n9', '9'],
      ['2\n4 4', '4'],
      ['3\n1 100 1', '100'],
      ['6\n5 5 10 100 10 5', '110'],
      ['4\n0 0 0 0', '0'],
      ['7\n10 1 1 10 1 1 10', '30']
    ],
    hEs: [
      'dp[i] es lo mejor que se puede comer usando solo los primeros i platos.',
      'En cada plato elegís: no comerlo (dp[i-1]) o comerlo (dp[i-2] + a[i]).'
    ],
    hEn: [
      'dp[i] is the best you can eat using only the first i plates.',
      'At each plate you choose: skip it (dp[i-1]) or eat it (dp[i-2] + a[i]).'
    ],
    concepts: ['dp', 'arreglos', 'for'],
    xp: 300,
  ),
  lvl(
    id: 'claw10',
    tEs: 'El ratón al final del laberinto',
    tEn: 'The mouse at the end of the maze',
    sEs:
        'El ratón de juguete está en la última esquina y el gato quiere llegar en la menor cantidad de pasos.',
    sEn:
        'The toy mouse is in the far corner and the cat wants to reach it in as few steps as possible.',
    dEs:
        'Te dan un mapa de F filas y C columnas. Un punto es piso libre y un # es pared. El gato empieza arriba a la izquierda y el ratón está abajo a la derecha. Se mueve arriba, abajo, izquierda o derecha. Mostrá la menor cantidad de pasos, o -1 si no puede llegar.',
    dEn:
        'You get a map with F rows and C columns. A dot is free floor and a # is a wall. The cat starts at the top left and the mouse is at the bottom right. It moves up, down, left or right. Print the fewest steps, or -1 if it cannot get there.',
    iEs:
        'Dos enteros F y C (1 a 100) y luego F líneas de C caracteres. Las dos esquinas siempre son piso libre.',
    iEn:
        'Two integers F and C (1 to 100) and then F lines of C characters. Both corners are always free floor.',
    oEs: 'La menor cantidad de pasos o -1.',
    oEn: 'The fewest steps or -1.',
    samples: [
      ['3 4\n..#.\n.#..\n....', '5']
    ],
    tests: [
      ['1 1\n.', '0'],
      ['1 5\n.....', '4'],
      ['2 2\n.#\n#.', '-1'],
      ['3 3\n...\n.#.\n...', '4'],
      ['4 5\n.#...\n.#.#.\n.#.#.\n...#.', '13'],
      ['3 5\n.#...\n.#.#.\n...#.', '10'],
      ['3 3\n.#.\n###\n...', '-1']
    ],
    hEs: [
      'BFS: una cola con casillas y un arreglo dist que empieza en -1.',
      'Al sacar una casilla de la cola, probá sus 4 vecinas: si es piso y dist es -1, dist = dist actual + 1 y entra a la cola.'
    ],
    hEn: [
      'BFS: a queue of cells and a dist array that starts at -1.',
      'When you pop a cell, try its 4 neighbours: if it is floor and dist is -1, dist = current dist + 1 and push it.'
    ],
    concepts: ['bfs', 'arreglos'],
    xp: 300,
  ),
  lvl(
    id: 'claw11',
    tEs: 'Las camas bien separadas',
    tEn: 'The well spaced beds',
    sEs:
        'Los gatos gruñones quieren dormir lo más lejos posible unos de otros.',
    sEn: 'The grumpy cats want to sleep as far from each other as possible.',
    dEs:
        'Hay N camas en distintas posiciones de un pasillo y K gatos. Cada gato usa una cama distinta. Mostrá la mayor distancia D tal que se puede ubicar a los K gatos con al menos D de separación entre cualquier par.',
    dEn:
        'There are N beds at different positions along a hallway and K cats. Each cat uses a different bed. Print the largest distance D such that the K cats can be placed with at least D between any two of them.',
    iEs:
        'Dos enteros N y K (2 ≤ K ≤ N ≤ 100000) y luego N posiciones distintas (0 a 1000000000).',
    iEn:
        'Two integers N and K (2 ≤ K ≤ N ≤ 100000) and then N distinct positions (0 to 1000000000).',
    oEs: 'La mayor distancia D.',
    oEn: 'The largest distance D.',
    samples: [
      ['5 3\n1 2 8 4 9', '3']
    ],
    tests: [
      ['2 2\n0 1000000000', '1000000000'],
      ['3 2\n5 6 7', '2'],
      ['5 5\n10 20 30 40 50', '10'],
      ['6 3\n1 2 3 100 101 102', '2'],
      ['4 2\n7 3 9 1', '8'],
      ['7 4\n0 3 4 7 10 12 20', '5']
    ],
    hEs: [
      'Preguntá al revés: con una distancia D fija, ¿entran K gatos? Se responde ordenando y ubicando de izquierda a derecha.',
      'Si entran con D, también entran con menos: buscá la mayor D con búsqueda binaria.'
    ],
    hEn: [
      'Ask it backwards: for a fixed distance D, do K cats fit? Answer by sorting and placing left to right.',
      'If they fit with D they also fit with less: find the largest D with binary search.'
    ],
    concepts: ['búsqueda binaria', 'sort'],
    xp: 300,
  ),
];
