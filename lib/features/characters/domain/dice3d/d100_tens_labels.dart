/// Libellés de la face "dizaines" d'un d100 (paire de d10, pratique RAW
/// standard) : un d10 lit les unités (1..10, "10" en toutes lettres plutôt
/// que "0" — voir `PentagonalTrapezohedron.faceValues`), le second lit les
/// dizaines (00, 10, 20, ..., 90 — jamais "0" pour la face à vide, qui créerait
/// un saut de taille entre faces à 1 et 2 chiffres). Même géométrie et même
/// orientation que [PentagonalTrapezohedronOrientation] : seul l'affichage
/// du chiffre change, la distribution de probabilité RAW (1 face sur 10 par
/// dé, uniforme) n'est pas affectée par ce qui est imprimé dessus.
library;

/// Libellé "00".."90" de la face "dizaines" qui, côté unités, porte
/// [unitsValue] (1..10).
abstract final class D100TensLabels {
  static String labelFor(int unitsValue) {
    assert(
      unitsValue >= 1 && unitsValue <= 10,
      'valeur hors 1..10 : $unitsValue',
    );
    final tens = (unitsValue % 10) * 10; // 10 -> 0, 1..9 -> 10..90.
    return tens.toString().padLeft(2, '0');
  }
}
