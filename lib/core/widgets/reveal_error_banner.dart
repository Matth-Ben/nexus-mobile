import 'package:flutter/widgets.dart';

/// Ramène à l'écran le bandeau d'erreur qui porte [bannerKey] (ticket Project
/// #7 #418). À appeler à chaque échec, avec le `setState` qui affiche le
/// bandeau : même resté en place, il a pu sortir de l'écran depuis l'échec
/// précédent.
///
/// Utile en tête d'un long contenu, et dans un `SheetFooter`, que le bandeau
/// peut rendre trop haut pour rester fixe. Le pied ne le fait pas de lui-même :
/// son message dit aussi ce qui manque pour valider, et y aller pendant la
/// frappe cacherait le champ.
void revealErrorBanner(GlobalKey bannerKey) {
  // Le bandeau n'est construit et placé qu'à l'image suivante.
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final banner = bannerKey.currentContext;
    if (banner == null) return;
    Scrollable.ensureVisible(
      banner,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  });
}
