import '../models.dart';
import 'catalog.dart';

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
];

bool isChristmasLevel(String id) => kChristmasLevels.any((l) => l.id == id);
