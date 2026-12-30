import 'character_detail.dart';
import 'currency_kind.dart';
import 'inventory_stat_box.dart';

/// Construit les [InventoryStatBox] de la rangée en tête de l'onglet
/// "Inventaire" — voir `docs/cahier-des-charges/09-maquettes-captures.md`,
/// section "Onglet Inventaire".
///
/// Le personnage porte en réalité 5 monnaies (`currency_gp`/`pp`/`ep`/`sp`/
/// `cp`), mais la maquette n'en montre que 3 (or/argent/cuivre), dans cet
/// ordre. Décision prise pour cette itération (à valider par le chef de
/// projet si elle doit changer) :
/// - or/argent/cuivre sont **toujours** affichés, dans l'ordre de la
///   maquette, même à 0 (ce sont les monnaies les plus courantes ; les
///   masquer à 0 ferait disparaître des boxes en cours de partie, ce qui
///   serait plus déroutant qu'utile) ;
/// - platine/électrum ne sont affichés que s'ils sont non nuls, pour ne pas
///   surcharger l'écran dans le cas courant (un personnage qui n'en a
///   jamais eu) tout en ne perdant jamais l'information s'ils sont utilisés ;
/// - quand affichées, platine et électrum sont insérées respectivement
///   avant l'or et entre l'or et l'argent — ordre de valeur décroissante
///   standard D&D (pp > gp > ep > sp > cp), pas explicitement montré par la
///   maquette (qui n'affiche jamais les deux) mais le plus prévisible pour
///   un joueur habitué au jeu.
///
/// Pas de box « HARM. » (objets harmonisés) depuis le ticket Project #7 #416 :
/// la planche `V3Sac.dc.html` a deux objets harmonisés sans elle, le compte se
/// lit sur la tuile « HARMONISÉS » de l'onglet Équip.
///
/// Pas de box "poids total" : elle ferait doublon avec la jauge "CHARGE"
/// affichée juste en dessous de cette rangée
/// (`character_inventory_capacity_gauge.dart`), qui montre déjà le même
/// poids total (poids actuel / capacité de transport) — décision du
/// 29/10/2026.
///
/// La rangée peut compter jusqu'à 5 boxes : c'est au widget de rendu
/// (`character_inventory_stat_boxes_row.dart`) de les répartir sur deux
/// lignes, pas à ce resolver.
abstract final class InventoryStatBoxesResolver {
  static List<InventoryStatBox> resolve(CharacterDetail detail) {
    final boxes = <InventoryStatBox>[];

    if (detail.currencyPp != 0) {
      boxes.add(
        InventoryStatBox(
          value: '${detail.currencyPp}',
          unit: 'PP',
          currency: CurrencyKind.platinum,
        ),
      );
    }
    boxes.add(
      InventoryStatBox(
        value: '${detail.currencyGp}',
        unit: 'PO',
        currency: CurrencyKind.gold,
      ),
    );
    if (detail.currencyEp != 0) {
      boxes.add(
        InventoryStatBox(
          value: '${detail.currencyEp}',
          unit: 'PE',
          currency: CurrencyKind.electrum,
        ),
      );
    }
    boxes.add(
      InventoryStatBox(
        value: '${detail.currencySp}',
        unit: 'PA',
        currency: CurrencyKind.silver,
      ),
    );
    boxes.add(
      InventoryStatBox(
        value: '${detail.currencyCp}',
        unit: 'PC',
        currency: CurrencyKind.copper,
      ),
    );

    return boxes;
  }
}
