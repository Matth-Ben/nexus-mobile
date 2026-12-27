/// Comparaison sémantique de deux numéros de version `major.minor.patch`
/// (format des colonnes `app_versions.min_supported_version`/
/// `latest_version`, voir `data/app_version_repository.dart`, et de
/// `PackageInfo.version`).
///
/// Toujours une comparaison **numérique** segment par segment, jamais une
/// comparaison de chaînes : `"1.2.0"` doit être considérée strictement
/// inférieure à `"1.10.0"` (une comparaison lexicographique de chaînes
/// classerait `"1.10.0"` avant `"1.2.0"`, `'1' < '2'`).
abstract final class AppVersionComparator {
  /// Compare [a] à [b] : négatif si `a < b`, zéro si égales, positif si
  /// `a > b` — même contrat que `Comparable.compareTo`.
  ///
  /// Seuls les chiffres en tête de chaque segment comptent : un suffixe est
  /// ignoré (`"12-dev"` -> `12`, `"12+5"` -> `12`). C'est le cas des builds
  /// `dev`/`staging`, dont `versionNameSuffix` (`android/app/build.gradle.kts`)
  /// fait remonter `PackageInfo.version` sous la forme `"1.0.12-dev"` : lire
  /// ce segment comme `0` classerait la version sous `min_supported_version`
  /// et afficherait à tort l'écran de mise à jour obligatoire (ticket #409).
  ///
  /// Un segment manquant ou sans chiffre en tête (version malformée, ne
  /// devrait jamais arriver pour des colonnes contrôlées côté serveur, mais
  /// jamais supposé côté client) est traité comme `0`, plutôt que de lever une
  /// exception : une comparaison "raisonnable mais imprécise" est préférable
  /// ici à un crash qui bloquerait tout affichage de l'app.
  static int compare(String a, String b) {
    final segmentsA = _parse(a);
    final segmentsB = _parse(b);
    for (var i = 0; i < 3; i++) {
      final result = segmentsA[i].compareTo(segmentsB[i]);
      if (result != 0) return result;
    }
    return 0;
  }

  /// `true` si [a] est strictement inférieure à [b] — sucre au-dessus de
  /// [compare], pour les points d'appel qui n'ont besoin que de ce test
  /// (résolution de statut, voir `presentation/providers/app_version_providers.dart`).
  static bool isLowerThan(String a, String b) => compare(a, b) < 0;

  /// Chiffres en tête d'un segment (`"12-dev"` -> `"12"`, `"-dev"` -> rien).
  static final RegExp _leadingDigits = RegExp(r'^\d+');

  static List<int> _parse(String version) {
    final rawSegments = version.split('.');
    return List<int>.generate(3, (index) {
      if (index >= rawSegments.length) return 0;
      final digits = _leadingDigits.stringMatch(rawSegments[index].trim());
      if (digits == null) return 0;
      return int.tryParse(digits) ?? 0;
    });
  }
}
