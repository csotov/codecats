typedef ReadingStep = ({
  String title,
  String question,
  int answer,
  String hint,
  String why,
});

const kDepartamentalSteps = <String, List<ReadingStep>>{
  'dep26_teleferico': [
    (
      title: 'Leé el horario',
      question:
          'Las cabinas salen en 0, 5, 10, 15… Llegás en el segundo 12. ¿En qué segundo sale tu cabina?',
      answer: 15,
      hint:
          'Marcá el 12 en una recta. Buscá la primera salida que no quedó atrás.',
      why: 'La del 10 ya salió. Podés subir a la del 15.'
    ),
    (
      title: 'Seguí un tramo',
      question:
          'Salís en el segundo 15 y el viaje dura 7 segundos. ¿En qué segundo llegás?',
      answer: 22,
      hint:
          'La pregunta pide el momento de llegada, no cuántos segundos viajás.',
      why: '15 + 7 = 22. En el destino no esperás otra cabina.'
    ),
    (
      title: 'Probá una excepción',
      question:
          'Estás en la estación 1 en el segundo 12. Tu destino también es la estación 1. ¿En qué segundo llegás?',
      answer: 12,
      hint: 'Dibujá el inicio y el destino. ¿Necesitás subir a una cabina?',
      why:
          'Ya estás ahí. Esto también puede pasar en la subtarea de dos estaciones.'
    ),
  ],
  'dep26_cadenas': [
    (
      title: 'Leé «impares consecutivos»',
      question:
          'Un eslabón vale 3. El siguiente tiene que ser el impar que viene justo después. ¿Cuánto vale?',
      answer: 5,
      hint: 'El 4 es par. Contá de dos en dos desde 3.',
      why: '3 y 5 son vecinos en la lista de impares. No podés saltar de 3 a 7.'
    ),
    (
      title: 'Distinguí cantidad de suma',
      question:
          'Para fabricar 15 encontraste 3 + 5 + 7. ¿Cuántos eslabones tiene esa cadena?',
      answer: 3,
      hint: 'Tocá una vez cada número de la suma.',
      why:
          'Devolvés una cantidad (3), no la suma (15). Si hay varias cadenas hay que elegir la más larga.'
    ),
    (
      title: 'Reconocé un imposible',
      question:
          'Querés fabricar 2. Se necesitan al menos dos impares positivos consecutivos. Si no se puede, devolvés −1. ¿Qué devolverías?',
      answer: -1,
      hint: 'Probá la cadena más chica posible: 1 + 3.',
      why:
          'La cadena más chica ya suma 4. Para 2 sirve −1, pero para 4 la respuesta es 2.'
    ),
  ],
  'dep26_pixel': [
    (
      title: 'Dibujá la columna',
      question:
          'Caen un rojo y un verde. No hay tres iguales arriba. ¿Cuántos bloques quedan, no cuántos puntos?',
      answer: 2,
      hint: 'Dibujá una casilla por caída; solo se borran grupos de tres.',
      why:
          'Quedan los dos bloques y el puntaje sigue en 0. Son datos distintos.'
    ),
    (
      title: 'Contá una jugada',
      question:
          'Empezás de nuevo. Caen tres rojos seguidos y luego un azul. ¿Cuántos puntos llevás?',
      answer: 1,
      hint: 'Cuando caen tres iguales desaparecen juntos y dan un solo punto.',
      why: 'Los tres rojos dan 1 punto. Queda un azul y no se forma otro trío.'
    ),
    (
      title: 'Volvé una caída atrás',
      question:
          'Desde esa jugada, deshacés primero el azul y después el tercer rojo. ¿Cuántos puntos tenés ahora?',
      answer: 0,
      hint: 'Dibujá cómo se veía la columna justo antes del tercer rojo.',
      why:
          'Vuelven los dos primeros rojos y se pierde el punto. Deshacer restaura columna y puntaje.'
    ),
  ],
  'dep26_cemasmas': [
    (
      title: 'Encontrá el límite',
      question:
          'Con 3 bits caben 8 valores empezando en 0: 0, 1, 2… ¿Cuál es el último?',
      answer: 7,
      hint: 'Contá ocho casillas, sin saltear la casilla 0.',
      why: 'El máximo es 7. Como ni siquiera entra 9, elegir(3) devuelve 0.'
    ),
    (
      title: 'Probá un grupo',
      question:
          'Con 4 bits el máximo es 15. Para una cifra necesitás llegar hasta 9 y para dos hasta 99. ¿Cuántas cifras caben por grupo?',
      answer: 1,
      hint:
          'Hay que poder representar todos los números de esa cantidad de cifras.',
      why:
          '9 entra pero 99 no: podés garantizar una cifra, aunque el propio 15 tenga dos.'
    ),
    (
      title: 'Elegí el mayor grupo',
      question:
          'Con 8 bits el máximo es 255. Compará 9, 99 y 999 con ese límite. ¿Qué valor de k devolverías?',
      answer: 2,
      hint: 'k no es el número más grande: es su cantidad de nueves.',
      why: '99 entra, 999 no. Son dos nueves, así que k = 2.'
    ),
  ],
};

String stepScoreKey(String taskId, int index) => 'reading:$taskId:$index';
