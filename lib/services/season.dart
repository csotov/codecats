/// Christmas season (December to Epiphany): carols everywhere and meme
/// cats wear a Santa hat.
bool isChristmasSeason([DateTime? now]) {
  final d = now ?? DateTime.now();
  return d.month == 12 || (d.month == 1 && d.day <= 6);
}
