import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/theme/app_colors.dart';
import 'package:personnages/features/characters/domain/inventory_category_rules.dart';

void main() {
  group('InventoryCategoryRules.labelFor', () {
    test('résout le libellé français par catégorie', () {
      expect(InventoryCategoryRules.labelFor('arme'), 'Arme');
      expect(InventoryCategoryRules.labelFor('outil'), 'Outil');
      expect(InventoryCategoryRules.labelFor('objet_magique'), 'Objet magique');
    });

    test('category null (objet personnalisé) -> "Objet personnalisé"', () {
      expect(InventoryCategoryRules.labelFor(null), 'Objet personnalisé');
    });

    test('une catégorie inconnue retombe sur "Équipement"', () {
      expect(InventoryCategoryRules.labelFor('inconnue'), 'Équipement');
    });
  });

  group('InventoryCategoryRules.iconFor/colorFor', () {
    test('arme -> gavel / brique', () {
      expect(InventoryCategoryRules.iconFor('arme'), Icons.gavel);
      expect(InventoryCategoryRules.colorFor('arme'), AppColors.accentBrick);
    });

    test('outil -> sarcelle', () {
      expect(InventoryCategoryRules.colorFor('outil'), AppColors.accentTeal);
    });

    test('objet_magique -> or (couleur distinctive)', () {
      expect(
        InventoryCategoryRules.colorFor('objet_magique'),
        AppColors.goldEnd,
      );
    });

    test('equipement_general -> bois', () {
      expect(
        InventoryCategoryRules.colorFor('equipement_general'),
        AppColors.woodMedium,
      );
    });

    test('une catégorie inconnue retombe sur une icône/couleur neutres', () {
      expect(InventoryCategoryRules.iconFor('inconnue'), Icons.inventory_2);
      expect(InventoryCategoryRules.colorFor('inconnue'), AppColors.woodMedium);
    });

    // Ticket Project #7 "Icônes par catégorie d'objet + catégories
    // manquantes" (11/12/2026) : clés dédiées au badge d'un objet
    // personnalisé typé (`character_inventory_item_card.dart::
    // _CategoryBadge`), distinctes des catégories du catalogue — jamais
    // ajoutées à `categoryOrder` (réservé aux vraies catégories catalogue).
    test('autre -> auto_awesome / or (même rendu que objet_magique)', () {
      expect(InventoryCategoryRules.iconFor('autre'), Icons.auto_awesome);
      expect(InventoryCategoryRules.colorFor('autre'), AppColors.goldEnd);
      expect(InventoryCategoryRules.labelFor('autre'), 'Autre');
    });

    test('consommable -> science / vert d\'accent', () {
      expect(InventoryCategoryRules.iconFor('consommable'), Icons.science);
      expect(
        InventoryCategoryRules.colorFor('consommable'),
        AppColors.accentGreen,
      );
      expect(InventoryCategoryRules.labelFor('consommable'), 'Consommable');
    });

    test('tresor -> diamond / rose d\'accent', () {
      expect(InventoryCategoryRules.iconFor('tresor'), Icons.diamond);
      expect(InventoryCategoryRules.colorFor('tresor'), AppColors.accentRose);
      expect(InventoryCategoryRules.labelFor('tresor'), 'Trésor');
    });

    test('autre/consommable/tresor sont absentes de categoryOrder (réservé '
        'aux catégories du catalogue)', () {
      expect(InventoryCategoryRules.categoryOrder, isNot(contains('autre')));
      expect(
        InventoryCategoryRules.categoryOrder,
        isNot(contains('consommable')),
      );
      expect(InventoryCategoryRules.categoryOrder, isNot(contains('tresor')));
    });
  });
}
