// The claw machine: code pieces, quick questions, recipes and 8-bit cats.

/// A code piece that shows up on the reels once its world is reached.
class ClawTopic {
  const ClawTopic(this.id, this.label, this.world, this.color);
  final String id, label;

  /// 1-based position in `kWorlds` of the world that teaches it (the
  /// Toolbox sits sixth and teaches `sort` and binary search).
  final int world;
  final int color;
}

const kClawTopics = <ClawTopic>[
  ClawTopic('cout', 'cout', 1, 0xFF4DC8FF),
  ClawTopic('if', 'if', 2, 0xFFFFD86B),
  ClawTopic('for', 'for', 3, 0xFFB6FF3D),
  ClawTopic('while', 'while', 3, 0xFF6DE4B5),
  ClawTopic('arr', 'a[i]', 4, 0xFFFF8FB1),
  ClawTopic('fn', 'f(x)', 5, 0xFFC9A0FF),
  ClawTopic('sort', 'sort', 6, 0xFFFF9F4D),
  ClawTopic('pila', 'pila', 8, 0xFF8FD3FF),
  ClawTopic('pre', 'pre[i]', 9, 0xFFFFE08A),
  ClawTopic('greedy', 'greedy', 9, 0xFF9BE37B),
  ClawTopic('dp', 'dp', 9, 0xFFFF6B9A),
  ClawTopic('bfs', 'BFS', 10, 0xFF7AF0E0),
  ClawTopic('bin', 'bin', 6, 0xFFD9B3FF),
];

ClawTopic clawTopic(String id) => kClawTopics.firstWhere((t) => t.id == id);

/// A quick question asked to keep a golden piece. [right] indexes the
/// correct option; [why] is shown either way.
class ClawQuestion {
  const ClawQuestion(
      this.qEs, this.qEn, this.options, this.right, this.whyEs, this.whyEn);
  final String qEs, qEn;
  final List<String> options;
  final int right;
  final String whyEs, whyEn;
}

const kClawQuestions = <String, List<ClawQuestion>>{
  'cout': [
    ClawQuestion(
        '¿Qué imprime?\ncout << 7 / 2;',
        'What does it print?\ncout << 7 / 2;',
        ['3', '3.5', '4'],
        0,
        'Entre enteros, / tira la parte decimal: 7 / 2 es 3.',
        'Between integers, / drops the decimals: 7 / 2 is 3.'),
    ClawQuestion(
        '¿Qué imprime?\ncout << 17 % 5;',
        'What does it print?\ncout << 17 % 5;',
        ['2', '3', '12'],
        0,
        '% es el resto: 17 = 5·3 + 2.',
        '% is the remainder: 17 = 5·3 + 2.'),
    ClawQuestion(
        '¿Qué imprime?\ncout << "2" << 3;',
        'What does it print?\ncout << "2" << 3;',
        ['5', '23', '2 3'],
        1,
        'cout pega las cosas una tras otra, sin espacio ni suma.',
        'cout prints things one after another, with no space and no sum.'),
  ],
  'if': [
    ClawQuestion(
        '¿Qué imprime con x = 5?\nif (x > 5) cout << "A";\nelse cout << "B";',
        'What does it print with x = 5?\nif (x > 5) cout << "A";\nelse cout << "B";',
        ['A', 'B'],
        1,
        '5 no es mayor que 5, así que va por el else.',
        '5 is not greater than 5, so it takes the else.'),
    ClawQuestion(
        'Para elegir entre dos caminos una sola vez, ¿qué usás?',
        'To choose between two paths just once, what do you use?',
        ['if', 'for'],
        0,
        'if decide; for repite.',
        'if decides; for repeats.'),
    ClawQuestion(
        '¿Cuál pregunta si x es par?',
        'Which one asks whether x is even?',
        ['x % 2 == 0', 'x / 2 == 0', 'x % 2 = 0'],
        0,
        'Par significa que el resto al dividir entre 2 es 0, y se compara con ==.',
        'Even means the remainder when dividing by 2 is 0, compared with ==.'),
  ],
  'for': [
    ClawQuestion(
        '¿Cuántas veces imprime?\nfor (int i = 0; i < 5; i++) cout << i;',
        'How many times does it print?\nfor (int i = 0; i < 5; i++) cout << i;',
        ['4', '5', '6'],
        1,
        'i vale 0, 1, 2, 3 y 4: cinco vueltas.',
        'i takes 0, 1, 2, 3 and 4: five rounds.'),
    ClawQuestion(
        '¿Qué imprime?\nint s = 0;\nfor (int i = 1; i <= 4; i++) s += i;\ncout << s;',
        'What does it print?\nint s = 0;\nfor (int i = 1; i <= 4; i++) s += i;\ncout << s;',
        ['4', '10', '6'],
        1,
        '1 + 2 + 3 + 4 = 10.',
        '1 + 2 + 3 + 4 = 10.'),
    ClawQuestion(
        'Un for de n vueltas dentro de otro de n vueltas hace...',
        'A for with n rounds inside another with n rounds does...',
        ['2·n pasos', 'n·n pasos'],
        1,
        'Por cada vuelta de afuera se hacen las n de adentro: n·n.',
        'For each outer round all n inner ones run: n·n.'),
  ],
  'while': [
    ClawQuestion(
        '¿Qué imprime?\nint n = 123, c = 0;\nwhile (n > 0) { n /= 10; c++; }\ncout << c;',
        'What does it print?\nint n = 123, c = 0;\nwhile (n > 0) { n /= 10; c++; }\ncout << c;',
        ['3', '6', '2'],
        0,
        'Cada vuelta quita una cifra: 123, 12, 1, 0. Son 3 vueltas.',
        'Each round removes a digit: 123, 12, 1, 0. That is 3 rounds.'),
    ClawQuestion(
        'No sabés cuántas vueltas hacen falta. ¿Qué conviene?',
        'You do not know how many rounds are needed. What fits best?',
        ['while', 'if'],
        0,
        'while repite mientras la condición siga siendo verdadera.',
        'while repeats as long as the condition stays true.'),
    ClawQuestion(
        '¿Qué da la última cifra de n?',
        'Which gives the last digit of n?',
        ['n % 10', 'n / 10'],
        0,
        'n % 10 es la última cifra; n / 10 la quita.',
        'n % 10 is the last digit; n / 10 removes it.'),
  ],
  'arr': [
    ClawQuestion(
        'int a[5]; ¿Cuál es la última posición válida?',
        'int a[5]; Which is the last valid position?',
        ['a[5]', 'a[4]'],
        1,
        'Las posiciones van de 0 a 4.',
        'Positions go from 0 to 4.'),
    ClawQuestion(
        '¿Qué imprime?\nint a[3] = {4, 9, 2};\ncout << a[1];',
        'What does it print?\nint a[3] = {4, 9, 2};\ncout << a[1];',
        ['4', '9', '2'],
        1,
        'a[0] es 4 y a[1] es 9.',
        'a[0] is 4 and a[1] is 9.'),
    ClawQuestion(
        'Necesitás guardar 1000 números para usarlos después. ¿Qué usás?',
        'You need to keep 1000 numbers to use later. What do you use?',
        ['Un arreglo', '1000 variables'],
        0,
        'Un arreglo guarda muchos valores con un solo nombre.',
        'An array keeps many values under one name.'),
  ],
  'fn': [
    ClawQuestion(
        '¿Qué imprime?\nint doble(int x) { return 2 * x; }\ncout << doble(doble(3));',
        'What does it print?\nint twice(int x) { return 2 * x; }\ncout << twice(twice(3));',
        ['6', '12', '9'],
        1,
        'doble(3) es 6 y doble(6) es 12.',
        'twice(3) is 6 and twice(6) is 12.'),
    ClawQuestion(
        'Una función que responde sí o no devuelve...',
        'A function that answers yes or no returns...',
        ['bool', 'void'],
        0,
        'bool guarda true o false; void no devuelve nada.',
        'bool holds true or false; void returns nothing.'),
    ClawQuestion(
        '¿Para qué sirve una función?',
        'What is a function for?',
        [
          'Para no repetir el mismo código',
          'Para que el programa corra más rápido'
        ],
        0,
        'Escribís la idea una vez y la usás muchas veces.',
        'You write the idea once and use it many times.'),
  ],
  'sort': [
    ClawQuestion(
        'Después de sort(a, a + n), ¿dónde queda el menor?',
        'After sort(a, a + n), where is the smallest?',
        ['a[0]', 'a[n-1]'],
        0,
        'sort ordena de menor a mayor.',
        'sort orders from smallest to largest.'),
    ClawQuestion(
        'Ordenar n números con sort cuesta cerca de...',
        'Sorting n numbers with sort costs about...',
        ['n·log n', 'n·n'],
        0,
        'sort es O(n log n): un millón de números en un instante.',
        'sort is O(n log n): a million numbers in a blink.'),
    ClawQuestion(
        '¿Cuándo conviene ordenar primero?',
        'When does sorting first help?',
        ['Para hallar los dos más cercanos', 'Para sumar todos'],
        0,
        'Ordenados, los más cercanos quedan pegados. Sumar no lo necesita.',
        'Once sorted, the closest ones sit together. Adding does not need it.'),
  ],
  'pila': [
    ClawQuestion(
        'En una pila, ¿quién sale primero?',
        'In a stack, who leaves first?',
        ['El último que entró', 'El primero que entró'],
        0,
        'Como una pila de platos: sacás el de arriba.',
        'Like a pile of plates: you take the top one.'),
    ClawQuestion(
        'En una cola, ¿quién sale primero?',
        'In a queue, who leaves first?',
        ['El último que entró', 'El primero que entró'],
        1,
        'Como la fila del cine: se atiende al que llegó antes.',
        'Like a cinema line: first come, first served.'),
    ClawQuestion(
        'Para revisar paréntesis balanceados usás...',
        'To check balanced brackets you use...',
        ['Una pila', 'Una cola'],
        0,
        'El que cierra debe coincidir con el último que se abrió.',
        'The closing one must match the last one opened.'),
  ],
  'pre': [
    ClawQuestion(
        'a = {2, 5, 1}. Si pre[i] suma los primeros i, ¿pre[2]?',
        'a = {2, 5, 1}. If pre[i] adds the first i, what is pre[2]?',
        ['5', '7', '8'],
        1,
        'Los dos primeros: 2 + 5 = 7.',
        'The first two: 2 + 5 = 7.'),
    ClawQuestion(
        'La suma de las posiciones l a r (desde 1) es...',
        'The sum of positions l to r (from 1) is...',
        ['pre[r] - pre[l-1]', 'pre[r] - pre[l]'],
        0,
        'Se resta todo lo anterior a l, es decir pre[l-1].',
        'You subtract everything before l, that is pre[l-1].'),
    ClawQuestion(
        '¿Para qué sirven los prefijos?',
        'What are prefix sums for?',
        ['Responder muchas sumas de tramos rápido', 'Ordenar'],
        0,
        'Cada suma de tramo sale con una sola resta.',
        'Each range sum takes a single subtraction.'),
  ],
  'greedy': [
    ClawQuestion(
        'Un algoritmo voraz (greedy)...',
        'A greedy algorithm...',
        ['Elige lo mejor en cada paso', 'Prueba todas las combinaciones'],
        0,
        'Decide rápido y no vuelve atrás; hay que pensar si eso alcanza.',
        'It decides fast and never goes back; you must check that is enough.'),
    ClawQuestion(
        'Para pasar más películas en una sala, elegís primero la que...',
        'To show the most films on one screen, first pick the one that...',
        ['termina antes', 'empieza antes'],
        0,
        'La que termina antes deja más tiempo libre.',
        'The one ending first leaves the most free time.'),
    ClawQuestion(
        'Casi siempre, antes de un greedy hay que...',
        'Almost always, before a greedy you must...',
        ['ordenar', 'usar BFS'],
        0,
        'Ordenar deja lo mejor al principio.',
        'Sorting puts the best first.'),
  ],
  'dp': [
    ClawQuestion(
        'La programación dinámica (DP) guarda...',
        'Dynamic programming (DP) stores...',
        ['respuestas de problemas más chicos', 'los datos ordenados'],
        0,
        'Así no se calcula lo mismo dos veces.',
        'That way nothing is computed twice.'),
    ClawQuestion(
        'Escalera de 1 o 2 pasos: formas de llegar al escalón i.',
        'Stairs with steps of 1 or 2: ways to reach step i.',
        ['dp[i-1] + dp[i-2]', 'dp[i-1] · 2'],
        0,
        'Llegás desde el escalón anterior o desde dos antes.',
        'You come from the previous step or from two before.'),
    ClawQuestion(
        'Lo primero que se define en una DP es...',
        'The first thing to define in a DP is...',
        ['qué significa dp[i]', 'el for'],
        0,
        'Sin saber qué guarda dp[i] no se puede escribir la fórmula.',
        'Without knowing what dp[i] holds you cannot write the formula.'),
  ],
  'bfs': [
    ClawQuestion(
        'BFS encuentra...',
        'BFS finds...',
        ['el camino con menos pasos', 'cualquier camino'],
        0,
        'Avanza por capas: primero lo que está a 1 paso, luego a 2...',
        'It moves in layers: first what is 1 step away, then 2...'),
    ClawQuestion(
        'BFS usa una...',
        'BFS uses a...',
        ['cola', 'pila'],
        0,
        'La cola atiende primero las casillas más cercanas.',
        'The queue serves the closest cells first.'),
    ClawQuestion(
        '¿Por qué se marca una casilla al visitarla?',
        'Why is a cell marked when visited?',
        ['Para no volver a entrar', 'Para ordenarla'],
        0,
        'Sin marcar, el recorrido daría vueltas para siempre.',
        'Without marks the search would loop forever.'),
  ],
  'bin': [
    ClawQuestion(
        'Búsqueda binaria en 1.000.000 de datos ordenados usa cerca de...',
        'Binary search over 1,000,000 sorted items takes about...',
        ['20 pasos', '1000 pasos', '500.000 pasos'],
        0,
        'Cada paso descarta la mitad: 2 elevado a 20 ya pasa el millón.',
        'Each step drops half: 2 to the 20th already passes a million.'),
    ClawQuestion(
        'La búsqueda binaria necesita que los datos estén...',
        'Binary search needs the data to be...',
        ['ordenados', 'sin repetidos'],
        0,
        'Solo ordenados se sabe en qué mitad seguir.',
        'Only when sorted do you know which half to keep.'),
    ClawQuestion(
        'Buscás 7 y el del medio es 10. ¿Dónde seguís?',
        'You look for 7 and the middle is 10. Where do you go?',
        ['En la mitad izquierda', 'En la mitad derecha'],
        0,
        '7 es menor que 10, así que está a la izquierda.',
        '7 is less than 10, so it is on the left.'),
  ],
};

/// Pieces to gather to open one legendary problem.
class ClawRecipe {
  const ClawRecipe(
      this.levelId, this.nameEs, this.nameEn, this.needs, this.cat);
  final String levelId, nameEs, nameEn;
  final Map<String, int> needs;

  /// 8-bit cat won by solving the problem.
  final String cat;
}

/// English for the options written in Spanish; code options stay as is.
const kClawOptionEn = <String, String>{
  '2·n pasos': '2·n steps',
  'n·n pasos': 'n·n steps',
  'Un arreglo': 'An array',
  'Para no repetir el mismo código': 'To avoid repeating the same code',
  'Para que el programa corra más rápido': 'To make the program run faster',
  'Para hallar los dos más cercanos': 'To find the two closest',
  'Para sumar todos': 'To add them all',
  'El último que entró': 'The last one in',
  'El primero que entró': 'The first one in',
  'Una pila': 'A stack',
  'Una cola': 'A queue',
  'Responder muchas sumas de tramos rápido': 'Answering many range sums fast',
  'Ordenar': 'Sorting',
  'Elige lo mejor en cada paso': 'Picks the best at each step',
  'Prueba todas las combinaciones': 'Tries every combination',
  'termina antes': 'ends first',
  'empieza antes': 'starts first',
  'ordenar': 'sort',
  'usar BFS': 'use BFS',
  'respuestas de problemas más chicos': 'answers to smaller problems',
  'los datos ordenados': 'the sorted data',
  'qué significa dp[i]': 'what dp[i] means',
  'el for': 'the for loop',
  'el camino con menos pasos': 'the path with the fewest steps',
  'cualquier camino': 'any path',
  'cola': 'queue',
  'pila': 'stack',
  'Para no volver a entrar': 'To avoid entering again',
  'Para ordenarla': 'To sort it',
  '20 pasos': '20 steps',
  '1000 pasos': '1000 steps',
  '500.000 pasos': '500,000 steps',
  'ordenados': 'sorted',
  'sin repetidos': 'free of repeats',
  'En la mitad izquierda': 'In the left half',
  'En la mitad derecha': 'In the right half',
};

const kClawRecipes = <ClawRecipe>[
  ClawRecipe('claw1', 'Detector de picos', 'Peak detector', {'for': 3, 'if': 3},
      'cumbre'),
  ClawRecipe('claw2', 'Cazador de primos', 'Prime hunter',
      {'for': 2, 'while': 3, 'if': 2}, 'gemelo'),
  ClawRecipe('claw3', 'Medidor de rachas', 'Streak meter',
      {'arr': 3, 'for': 2, 'if': 2}, 'racha'),
  ClawRecipe('claw4', 'Fábrica de la suerte', 'Luck factory',
      {'fn': 3, 'arr': 2, 'for': 2}, 'trebol'),
  ClawRecipe('claw5', 'Radar de vecinos', 'Neighbour radar',
      {'sort': 3, 'arr': 2, 'if': 2}, 'radar'),
  ClawRecipe('claw6', 'Torre de cajas', 'Box tower',
      {'pila': 3, 'for': 2, 'if': 2}, 'caja'),
  ClawRecipe('claw7', 'Red de pesca', 'Fishing net',
      {'pre': 3, 'arr': 2, 'for': 2}, 'pescador'),
  ClawRecipe('claw8', 'Proyector voraz', 'Greedy projector',
      {'greedy': 3, 'sort': 3}, 'cine'),
  ClawRecipe('claw9', 'Plato dinámico', 'Dynamic plate',
      {'dp': 3, 'arr': 2, 'for': 2}, 'croqueta'),
  ClawRecipe('claw10', 'Brújula del laberinto', 'Maze compass',
      {'bfs': 3, 'arr': 3}, 'brujula'),
  ClawRecipe('claw11', 'Regla binaria', 'Binary ruler', {'bin': 3, 'sort': 3},
      'regla'),
];

/// An 8-bit cat: only the claw gives them.
class ClawCat {
  const ClawCat(
      this.id, this.nameEs, this.nameEn, this.fur, this.mark, this.eye,
      {this.legend = false});
  final String id, nameEs, nameEn;
  final int fur, mark, eye;

  /// Won by solving a legendary problem instead of on the reels.
  final bool legend;
}

const kClawCats = <ClawCat>[
  ClawCat('pixel', 'Pixel', 'Pixel', 0xFFFF9F4D, 0xFFB5601F, 0xFF1B1B1B),
  ClawCat('bit', 'Bit', 'Bit', 0xFF9AA4B2, 0xFF5B6472, 0xFFB6FF3D),
  ClawCat('byte', 'Byte', 'Byte', 0xFF2B2B33, 0xFF55556A, 0xFFFFD86B),
  ClawCat('bug', 'Bug', 'Bug', 0xFF7BD66B, 0xFF3E8F37, 0xFF1B1B1B),
  ClawCat('semicolon', 'Punto y Coma', 'Semicolon', 0xFFFFF1D6, 0xFFE0B878,
      0xFF4DC8FF),
  ClawCat('bucle', 'Bucle', 'Loop', 0xFF8FD3FF, 0xFF3D8AC7, 0xFF1B1B1B),
  ClawCat('compi', 'Compi', 'Compi', 0xFFFF8FB1, 0xFFC7486F, 0xFF1B1B1B),
  ClawCat('null', 'Null', 'Null', 0xFFEDEDED, 0xFFBDBDBD, 0xFFFF4DDB),
  ClawCat('cumbre', 'Cumbre', 'Summit', 0xFFBFE7FF, 0xFFFFFFFF, 0xFF1B1B1B,
      legend: true),
  ClawCat('gemelo', 'Gemelo', 'Twin', 0xFFC9A0FF, 0xFF7A4DC7, 0xFFFFD86B,
      legend: true),
  ClawCat('racha', 'Racha', 'Streak', 0xFFFF6B4D, 0xFFFFD86B, 0xFF1B1B1B,
      legend: true),
  ClawCat('trebol', 'Trébol', 'Clover', 0xFF4ADE80, 0xFF1F8F4A, 0xFFFFFFFF,
      legend: true),
  ClawCat('radar', 'Radar', 'Radar', 0xFF2F4F6F, 0xFF7AF0E0, 0xFF7AF0E0,
      legend: true),
  ClawCat('caja', 'Caja', 'Box', 0xFFC89B6A, 0xFF8A5F35, 0xFF1B1B1B,
      legend: true),
  ClawCat('pescador', 'Pescador', 'Fisher', 0xFF4D8FFF, 0xFFFFE08A, 0xFF1B1B1B,
      legend: true),
  ClawCat('cine', 'Cine', 'Cinema', 0xFF3A2A4A, 0xFFFF4D4D, 0xFFFFD86B,
      legend: true),
  ClawCat('croqueta', 'Croqueta', 'Treat', 0xFFE0A85A, 0xFF9B6A2A, 0xFF1B1B1B,
      legend: true),
  ClawCat('brujula', 'Brújula', 'Compass', 0xFF6DE4B5, 0xFFFF4D4D, 0xFF1B1B1B,
      legend: true),
  ClawCat('regla', 'Regla', 'Ruler', 0xFFFFD86B, 0xFF1B1B1B, 0xFF1B1B1B,
      legend: true),
];

ClawCat clawCat(String id) => kClawCats.firstWhere((c) => c.id == id);
