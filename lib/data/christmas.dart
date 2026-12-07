import '../models.dart';
import 'catalog.dart';

/// The original medal still belongs to the first five lights.
const kWorkshopLength = 5;

/// Levels before the Año Nuevo extra part; the North Star needs them all.
const kNorthStarLength = 10;

/// A side event, never a prerequisite for the campaign.
final kChristmasLevels = <Level>[
  lvl(
    id: 'xmas1',
    tEs: 'El primer regalo',
    tEn: 'The first present',
    sEs: 'Luna tiene dos cajas de adornos para el árbol.',
    sEn: 'Luna has two boxes of decorations for the tree.',
    dEs:
        'Leé cuántos adornos hay en cada caja e imprimí el total. Si hay 2 en una y 3 en otra, podés colgar 5.',
    dEn:
        'Read the number of decorations in each box and print the total. With 2 in one box and 3 in the other, you can hang 5.',
    iEs: 'Dos enteros entre 0 y 100.',
    iEn: 'Two integers from 0 to 100.',
    samples: [
      ['2 3', '5']
    ],
    tests: [
      ['0 4', '4'],
      ['7 0', '7'],
      ['6 8', '14']
    ],
    hEs: ['Dibujá las dos cajas. ¿Qué cuenta junta sus adornos?'],
    hEn: ['Draw both boxes. Which operation combines their decorations?'],
    concepts: ['cin', 'cout', '+'],
    xp: 80,
  ),
  lvl(
    id: 'xmas2',
    tEs: 'La puerta del trineo',
    tEn: 'The sleigh door',
    sEs: 'El trineo tiene espacio para un regalo que pese como máximo 4 kilos.',
    sEn: 'The sleigh has room for a present weighing at most 4 kilos.',
    dEs:
        'Leé el peso. Imprimí SI si entra, o NO si es demasiado pesado. Un regalo de justo 4 kilos sí entra.',
    dEn:
        'Read the weight. Print SI if it fits, or NO if it is too heavy. A present of exactly 4 kilos fits.',
    iEs: 'Un peso entero de 1 a 100 kilos.',
    iEn: 'An integer weight from 1 to 100 kilos.',
    oEs: 'SI o NO, en mayúsculas.',
    oEn: 'SI or NO, uppercase.',
    samples: [
      ['4', 'SI'],
      ['5', 'NO']
    ],
    tests: [
      ['1', 'SI'],
      ['3', 'SI'],
      ['99', 'NO']
    ],
    hEs: [
      'Probá con 3, 4 y 5 kilos. ¿Cuándo cambia tu respuesta?',
      'Solo hay un regalo: decidí con if si su peso es menor o igual a 4.'
    ],
    hEn: [
      'Try 3, 4 and 5 kilos. When does your answer change?',
      'There is only one present: use if to check whether its weight is at most 4.'
    ],
    concepts: ['if', '<='],
    xp: 90,
  ),
  lvl(
    id: 'xmas3',
    tEs: 'Ensayo de campanas',
    tEn: 'Bell rehearsal',
    sEs: 'Miga toca la campana una vez por cada casa que visita.',
    sEn: 'Miga rings the bell once for every house she visits.',
    dEs:
        'Leé la cantidad de casas. Imprimí una línea que diga TIN por cada casa.',
    dEn: 'Read the number of houses. Print one line saying TIN for each house.',
    iEs: 'Un entero de 1 a 20.',
    iEn: 'One integer from 1 to 20.',
    oEs: 'Una línea con TIN por casa.',
    oEn: 'One line with TIN per house.',
    samples: [
      ['2', 'TIN\nTIN']
    ],
    tests: [
      ['1', 'TIN'],
      ['3', 'TIN\nTIN\nTIN'],
      ['5', List.filled(5, 'TIN').join('\n')]
    ],
    hEs: [
      '¿Cambia lo que decís entre una casa y otra?',
      'Un for puede repetir la misma instrucción tantas veces como casas haya.'
    ],
    hEn: [
      'Does what you say change between houses?',
      'A for loop can repeat the same instruction once for every house.'
    ],
    concepts: ['for', 'cout'],
    xp: 100,
  ),
  lvl(
    id: 'xmas4',
    tEs: 'La guirnalda de luces',
    tEn: 'The string of lights',
    sEs:
        'Cada gatito trae una tira de luces. Van a unirlas para decorar el taller.',
    sEn:
        'Each kitten brings some lights. They will join them to decorate the workshop.',
    dEs:
        'Leé cuántos gatitos llegaron y cuántas luces trajo cada uno. Imprimí el total de luces.',
    dEn:
        'Read how many kittens came and how many lights each one brought. Print the total number of lights.',
    iEs: 'n (1 a 20), seguido de n cantidades entre 0 y 100.',
    iEn: 'n (1 to 20), followed by n quantities from 0 to 100.',
    samples: [
      ['3\n2 0 4', '6']
    ],
    tests: [
      ['1\n0', '0'],
      ['4\n1 3 0 1', '5'],
      ['2\n20 20', '40']
    ],
    hEs: [
      'Anotá tu total después de cada gatito: 2, 2, 6.',
      'Empezá en cero. Para cada gatito, leé su cantidad y sumala al total.'
    ],
    hEn: [
      'Write your total after each kitten: 2, 2, 6.',
      'Start at zero. For every kitten, read the quantity and add it to the total.'
    ],
    concepts: ['for', '+='],
    xp: 110,
  ),
  lvl(
    id: 'xmas5',
    boss: true,
    tEs: 'La última entrega',
    tEn: 'The last delivery',
    sEs:
        'El trineo parte esta noche. Solo puede llevar los regalos que pesen como máximo 4 kilos cada uno.',
    sEn:
        'The sleigh leaves tonight. It can only carry presents weighing at most 4 kilos each.',
    dEs:
        'Leé los pesos de los regalos. Imprimí cuántos pueden viajar, no cuánto pesan entre todos.',
    dEn:
        'Read the weights of the presents. Print how many can go, not their combined weight.',
    iEs: 'n (1 a 20), seguido de n pesos de 1 a 100 kilos.',
    iEn: 'n (1 to 20), followed by n weights from 1 to 100 kilos.',
    samples: [
      ['3\n2 6 4', '2']
    ],
    tests: [
      ['3\n5 6 7', '0'],
      ['3\n4 4 4', '3'],
      ['1\n1', '1'],
      ['4\n8 4 3 9', '2']
    ],
    hEs: [
      'Marcá a mano los que entran: 2 sí, 6 no, 4 sí. ¿Qué se repite y qué se decide?',
      'Recorré los pesos con for. Dentro, sumá uno al contador solo si el peso pasa la prueba.'
    ],
    hEn: [
      'Mark the ones that fit: 2 yes, 6 no, 4 yes. What repeats and what do you decide?',
      'Visit each weight with for. Inside, add one to your counter only if the weight passes the check.'
    ],
    concepts: ['for', 'if', 'contador'],
    xp: 160,
  ),
  lvl(
    id: 'xmas6',
    tEs: 'El puente de galleta',
    tEn: 'The gingerbread bridge',
    sEs: 'Empieza el viaje al Polo. Hay que elegir por dónde cruza el trineo.',
    sEn: 'The trip to the Pole begins. Choose where the sleigh crosses.',
    dEs:
        'El puente soporta hasta L kilos. El trineo pesa P kilos. Imprimí PUENTE si puede cruzar, o RODEO si necesita tomar otro camino. Si pesan justo lo mismo que el límite, pueden cruzar.',
    dEn:
        'The bridge holds up to L kilos. The sleigh weighs P kilos. Print PUENTE if it can cross, or RODEO if it needs a detour. A weight exactly at the limit can cross.',
    iEs: 'Dos enteros: el límite L y el peso P (1 a 100).',
    iEn: 'Two integers: the limit L and the weight P (1 to 100).',
    oEs: 'PUENTE o RODEO.',
    oEn: 'PUENTE or RODEO.',
    samples: [
      ['8 8', 'PUENTE'],
      ['7 9', 'RODEO']
    ],
    tests: [
      ['100 1', 'PUENTE'],
      ['1 100', 'RODEO'],
      ['1 1', 'PUENTE']
    ],
    hEs: [
      'Probá un trineo que pese un kilo menos, lo mismo y un kilo más que el límite. ¿Cuándo cambia la respuesta?'
    ],
    hEn: [
      'Try a sleigh one kilo under, exactly at and one kilo over the limit. When does the answer change?'
    ],
    concepts: ['if', '<='],
    xp: 100,
  ),
  lvl(
    id: 'xmas7',
    tEs: 'La bolsa de bufandas',
    tEn: 'The sack of scarves',
    sEs:
        'En un refugio, cada gato quiere una bufanda. Algunas ya están tejidas.',
    sEn: 'At a shelter, every cat wants a scarf. Some scarves are ready.',
    dEs:
        'Leé cuántos gatos esperan y cuántas bufandas ya hay. Imprimí cuántas faltan. Si sobran bufandas, no hace falta tejer ninguna.',
    dEn:
        'Read the number of waiting cats and the number of scarves available. Print how many scarves are missing. If there are extras, none are missing.',
    iEs: 'Dos enteros de 0 a 100: gatos y bufandas.',
    iEn: 'Two integers from 0 to 100: cats and scarves.',
    samples: [
      ['5 2', '3'],
      ['2 6', '0']
    ],
    tests: [
      ['4 4', '0'],
      ['0 5', '0'],
      ['8 0', '8']
    ],
    hEs: [
      'Emparejá cada bufanda con un gato. ¿Puede quedar una cantidad negativa de gatos sin bufanda?'
    ],
    hEn: [
      'Match each scarf with a cat. Can the number of cats without a scarf be negative?'
    ],
    concepts: ['if', '-'],
    xp: 105,
  ),
  lvl(
    id: 'xmas8',
    tEs: 'Faroles en la nieve',
    tEn: 'Lanterns in the snow',
    sEs: 'El viento apagó algunos faroles del camino al Polo.',
    sEn: 'The wind blew out some lanterns on the road to the Pole.',
    dEs:
        'En el parte del camino, un 1 significa «encendido» y un 0 «apagado». Imprimí cuántos faroles hay que volver a encender. En 1 0 0 hay tres faroles pero solo dos necesitan ayuda.',
    dEn:
        'In the road report, 1 means lit and 0 means unlit. Print how many lanterns need lighting again. In 1 0 0 there are three lanterns but only two need help.',
    iEs: 'N (1 a 20) y luego N números, cada uno 0 o 1.',
    iEn: 'N (1 to 20) followed by N numbers, each 0 or 1.',
    samples: [
      ['3\n1 0 0', '2']
    ],
    tests: [
      ['1\n0', '1'],
      ['3\n1 1 1', '0'],
      ['4\n0 0 0 0', '4'],
      ['5\n1 0 1 0 1', '2']
    ],
    hEs: ['Dibujá un farol por dato. ¿Cuándo hacés una marca en tu cuenta?'],
    hEn: ['Draw one lantern per number. When do you make a tally mark?'],
    concepts: ['for', 'if', 'contador'],
    xp: 115,
  ),
  lvl(
    id: 'xmas9',
    tEs: 'El tren de las bufandas',
    tEn: 'The scarf train',
    sEs:
        'El tren visita varios refugios. Las bufandas que sobran se quedan en su refugio.',
    sEn:
        'The train visits several shelters. Extra scarves stay in their own shelter.',
    dEs:
        'Por cada refugio recibís dos números: gatos y bufandas. Calculá cuántas bufandas faltan allí y sumá solo lo que falta. Si en uno faltan 3 y en otro sobran 2, todavía hay que tejer 3.',
    dEn:
        'For each shelter you get two numbers: cats and scarves. Work out how many scarves it lacks and add only those shortages. If one needs 3 and another has 2 extra, you still need to knit 3.',
    iEs: 'N (1 a 20), seguido de N pares: gatos y bufandas (0 a 100).',
    iEn: 'N (1 to 20), followed by N pairs: cats and scarves (0 to 100).',
    samples: [
      ['2\n5 2\n1 3', '3']
    ],
    tests: [
      ['1\n0 0', '0'],
      ['3\n2 0\n4 1\n1 1', '5'],
      ['2\n2 3\n9 12', '0']
    ],
    hEs: [
      'Hacé una fila por refugio con tres columnas: gatos, bufandas, faltan. ¿Qué columna sumás?'
    ],
    hEn: [
      'Make a row per shelter: cats, scarves, missing. Which column do you add up?'
    ],
    concepts: ['for', 'if', '+='],
    xp: 125,
  ),
  lvl(
    id: 'xmas10',
    boss: true,
    tEs: 'El Guardián de la Escarcha',
    tEn: 'The Frost Guardian',
    sEs:
        'El Guardián cuida la Estrella Polar. Antes de subirla al árbol, quiere que ninguna casa quede sin regalos.',
    sEn:
        'The Guardian looks after the North Star. Before placing it on the tree, he wants every house to have enough presents.',
    dEs:
        'En cada casa compará los regalos pedidos con los que llegaron. Informá dos cosas: cuántas casas ya tienen suficientes y cuántos regalos faltan en total en las demás. Los regalos no se trasladan entre casas. Si una pidió 3 y recibió 3, ya está lista.',
    dEn:
        'At each house compare the presents requested with the presents delivered. Report two things: how many houses already have enough and how many presents are missing altogether at the others. Do not move gifts between houses. A house that requested 3 and received 3 is ready.',
    iEs: 'N (1 a 20) y luego N pares: pedidos y entregados (0 a 100).',
    iEn: 'N (1 to 20) followed by N pairs: requested and delivered (0 to 100).',
    oEs: 'Casas listas y regalos faltantes, separados por un espacio.',
    oEn: 'Ready houses and missing presents, separated by a space.',
    samples: [
      ['3\n3 3\n5 2\n1 4', '2 3'],
      ['1\n4 0', '0 4']
    ],
    tests: [
      ['1\n0 0', '1 0'],
      ['3\n1 5\n7 7\n0 2', '3 0'],
      ['3\n2 1\n4 2\n8 3', '0 8'],
      ['4\n9 4\n5 5\n3 5\n4 1', '2 8']
    ],
    hEs: [
      'Dibujá dos casillas: casas listas y regalos que faltan. Hacé el primer ejemplo sin código.',
      'Mirás todas las casas. En una casa lista cambia el contador; en una que necesita ayuda, cambia el total de regalos faltantes.'
    ],
    hEn: [
      'Draw two boxes: ready houses and missing presents. Work through the first example without code.',
      'Visit every house. A ready house changes the count; a house that needs help changes the total of missing presents.'
    ],
    concepts: ['for', 'if', 'contador', '+='],
    xp: 190,
  ),
  lvl(
    id: 'xmas11',
    tEs: 'Galletas para los renos',
    tEn: 'Cookies for the reindeer',
    sEs:
        'Los duendes hornearon galletas para los renos y las guardan en bolsas iguales.',
    sEn:
        'The elves baked cookies for the reindeer and pack them into equal bags.',
    dEs:
        'Hay C galletas y en cada bolsa entran K. Mostrá cuántas bolsas se llenan completas y cuántas galletas sobran. Con 17 galletas y bolsas de 5 se llenan 3 y sobran 2.',
    dEn:
        'There are C cookies and each bag holds K. Print how many bags are filled completely and how many cookies are left over. With 17 cookies and bags of 5, 3 bags are filled and 2 are left.',
    iEs: 'Dos enteros C (0 a 1000) y K (1 a 100).',
    iEn: 'Two integers C (0 to 1000) and K (1 to 100).',
    oEs: 'Bolsas llenas y galletas sobrantes, separadas por un espacio.',
    oEn: 'Full bags and leftover cookies, separated by a space.',
    samples: [
      ['17 5', '3 2']
    ],
    tests: [
      ['0 4', '0 0'],
      ['20 5', '4 0'],
      ['3 7', '0 3'],
      ['1000 9', '111 1']
    ],
    hEs: [
      'Hacé el ejemplo con los dedos: ¿cuántas veces entra 5 en 17? ¿Qué queda afuera?',
      'Una operación da cuántas veces entra; otra da lo que sobra.'
    ],
    hEn: [
      'Work the example on your fingers: how many times does 5 fit in 17? What is left over?',
      'One operation tells how many times it fits; another tells what is left.'
    ],
    concepts: ['/', '%'],
    xp: 110,
  ),
  lvl(
    id: 'xmas12',
    tEs: 'La cuenta regresiva',
    tEn: 'The countdown',
    sEs:
        'Faltan pocos segundos para la medianoche de Navidad y todos los gatos cuentan en voz alta.',
    sEn:
        'Only a few seconds until Christmas midnight, and every cat counts out loud.',
    dEs:
        'Mostrá los números desde N hasta 1, uno por línea. Al final escribí FELIZ NAVIDAD en mayúsculas.',
    dEn:
        'Print the numbers from N down to 1, one per line. At the end print FELIZ NAVIDAD in capital letters.',
    iEs: 'Un entero N (1 a 100).',
    iEn: 'One integer N (1 to 100).',
    oEs: 'N líneas con la cuenta y una última línea con FELIZ NAVIDAD.',
    oEn: 'N lines with the countdown and a last line with FELIZ NAVIDAD.',
    samples: [
      ['3', '3\n2\n1\nFELIZ NAVIDAD']
    ],
    tests: [
      ['1', '1\nFELIZ NAVIDAD'],
      ['5', '5\n4\n3\n2\n1\nFELIZ NAVIDAD']
    ],
    hEs: [
      '¿Dónde empieza la cuenta, dónde termina y cuánto cambia el número en cada paso?',
      'El saludo se escribe una sola vez: ¿va adentro o afuera de la repetición?'
    ],
    hEn: [
      'Where does the count start, where does it end and how much does it change each step?',
      'The greeting is printed once: does it go inside or outside the loop?'
    ],
    concepts: ['for', '--'],
    xp: 115,
  ),
  lvl(
    id: 'xmas13',
    tEs: 'El candado del trineo',
    tEn: 'The sleigh padlock',
    sEs:
        'El trineo tiene un candado. La clave es la suma de los dígitos del número grabado en la tapa.',
    sEn:
        'The sleigh has a padlock. The key is the sum of the digits of the number engraved on the lid.',
    dEs:
        'Leé un número N y mostrá la suma de sus dígitos. Para 2025 la clave es 2 + 0 + 2 + 5 = 9.',
    dEn:
        'Read a number N and print the sum of its digits. For 2025 the key is 2 + 0 + 2 + 5 = 9.',
    iEs: 'Un entero N (1 a 1000000000).',
    iEn: 'One integer N (1 to 1000000000).',
    samples: [
      ['2025', '9']
    ],
    tests: [
      ['7', '7'],
      ['1000', '1'],
      ['999999999', '81'],
      ['1225', '10']
    ],
    hEs: [
      '¿Qué operación te da el último dígito de 2025? ¿Y cuál le saca ese dígito?',
      'Repetí mientras al número le queden dígitos, sumando el último cada vez.'
    ],
    hEn: [
      'Which operation gives the last digit of 2025? And which one removes it?',
      'Repeat while the number still has digits, adding the last one each time.'
    ],
    concepts: ['while', '%', '/'],
    xp: 125,
  ),
  lvl(
    id: 'xmas14',
    tEs: 'El pino más alto',
    tEn: 'The tallest pine',
    sEs:
        'En el bosque nevado hay una fila de pinos. Papá Noel quiere decorar el más alto.',
    sEn:
        'There is a row of pines in the snowy forest. Santa wants to decorate the tallest one.',
    dEs:
        'Recibís las alturas de N pinos en orden. Mostrá la altura del más alto y en qué posición está, contando desde 1. Si hay empate, elegí el primero.',
    dEn:
        'You get the heights of N pines in order. Print the tallest height and its position, counting from 1. If there is a tie, choose the first one.',
    iEs: 'N (1 a 100) y luego N alturas (1 a 1000).',
    iEn: 'N (1 to 100) followed by N heights (1 to 1000).',
    oEs: 'La altura máxima y su posición, separadas por un espacio.',
    oEn: 'The tallest height and its position, separated by a space.',
    samples: [
      ['5\n3 8 2 8 6', '8 2']
    ],
    tests: [
      ['1\n4', '4 1'],
      ['4\n1 2 3 9', '9 4'],
      ['3\n7 7 7', '7 1'],
      ['6\n5 1 10 2 10 3', '10 3']
    ],
    hEs: [
      'Recorré la fila con el dedo y anotá en una casilla el más alto que viste hasta ahora.',
      'Además de la altura guardá la posición. ¿Con > o con >= se queda el primero de un empate?'
    ],
    hEn: [
      'Walk along the row with your finger and write the tallest one seen so far in a box.',
      'Store the position as well as the height. Does > or >= keep the first one in a tie?'
    ],
    concepts: ['for', 'if', 'max'],
    xp: 135,
  ),
  lvl(
    id: 'xmas15',
    tEs: 'El árbol de estrellas',
    tEn: 'The tree of stars',
    sEs:
        'Para la fiesta de Año Nuevo, los gatos arman un árbol con estrellas de papel.',
    sEn: 'For the New Year party, the cats build a tree out of paper stars.',
    dEs:
        'Dibujá un árbol de N filas. La fila 1 tiene 1 asterisco, la fila 2 tiene 3, la fila 3 tiene 5, y así sigue: cada fila tiene 2 más que la anterior. Cada fila empieza con espacios para que el árbol quede centrado: la última fila no lleva espacios.',
    dEn:
        'Draw a tree with N rows. Row 1 has 1 asterisk, row 2 has 3, row 3 has 5, and so on: each row has 2 more than the previous one. Each row starts with spaces so the tree is centered: the last row has no spaces.',
    iEs: 'Un entero N (1 a 20).',
    iEn: 'One integer N (1 to 20).',
    oEs: 'N líneas con el árbol.',
    oEn: 'N lines with the tree.',
    samples: [
      ['3', '  *\n ***\n*****']
    ],
    tests: [
      ['1', '*'],
      ['4', '   *\n  ***\n *****\n*******']
    ],
    hEs: [
      'Hacé una tabla con tres columnas: fila, espacios, asteriscos. Completala para N = 3.',
      'Un for recorre las filas; adentro, un for escribe los espacios y otro los asteriscos.'
    ],
    hEn: [
      'Make a table with three columns: row, spaces, asterisks. Fill it in for N = 3.',
      'One for walks the rows; inside, one for prints the spaces and another the asterisks.'
    ],
    concepts: ['for', 'for anidado'],
    xp: 145,
  ),
];

bool isChristmasLevel(String id) => kChristmasLevels.any((l) => l.id == id);
