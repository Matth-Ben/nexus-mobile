// Tests unitaires de `domain/spell_cast_block_reason.dart` : quelle raison
// afficher sous le bouton "Lancer" désactivé du panneau "Infos" d'un sort.

import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/core/rules/spell_status.dart';
import 'package:personnages/features/characters/domain/character_spell_entry.dart';
import 'package:personnages/features/characters/domain/character_spell_slot.dart';
import 'package:personnages/features/characters/domain/innate_spell_usage.dart';
import 'package:personnages/features/characters/domain/racial_innate_spell_traits.dart';
import 'package:personnages/features/characters/domain/spell_cast_block_reason.dart';
import 'package:personnages/features/characters/domain/spell_cast_eligibility.dart';
import 'package:personnages/features/characters/domain/spell_grant_source.dart';
import 'package:personnages/features/characters/domain/spell_status_formatter.dart';

CharacterSpellEntry _spell({
  required int level,
  required SpellStatus status,
  int innateUsesSpent = 0,
}) {
  return CharacterSpellEntry(
    id: 1,
    name: 'Test',
    level: level,
    school: '',
    status: status,
    innateUsesSpent: innateUsesSpent,
  );
}

void main() {
  const available = [CharacterSpellSlot(level: 3, total: 2, used: 1)];
  const exhausted = [CharacterSpellSlot(level: 3, total: 2, used: 2)];

  group('SpellCastBlockReason.of', () {
    test('sort préparé avec un emplacement disponible -> null', () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 3, status: SpellStatus.prepared),
          spellSlots: available,
        ),
        isNull,
      );
    });

    test("sort 'connu' (non préparé) avec un emplacement -> unprepared", () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 3, status: SpellStatus.known),
          spellSlots: available,
        ),
        SpellCastBlockReason.unprepared,
      );
    });

    test('sort préparé, emplacements épuisés -> noSlotAvailable', () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 3, status: SpellStatus.prepared),
          spellSlots: exhausted,
        ),
        SpellCastBlockReason.noSlotAvailable,
      );
    });

    test('non préparé ET plus d\'emplacement -> unprepared en priorité', () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 3, status: SpellStatus.known),
          spellSlots: exhausted,
        ),
        SpellCastBlockReason.unprepared,
      );
    });

    // Inversé (D08) : un sort inné de niveau >= 1 exigeait un emplacement
    // (« sort 'inné' : jamais unprepared, seul l'emplacement compte »).
    test("sort 'inné' de niveau >= 1, usage disponible : lançable sans "
        'emplacement, quels que soient les emplacements', () {
      for (final slots in [
        available,
        exhausted,
        const <CharacterSpellSlot>[],
      ]) {
        expect(
          SpellCastBlockReason.of(
            spell: _spell(level: 3, status: SpellStatus.innate),
            spellSlots: slots,
          ),
          isNull,
          reason: '$slots',
        );
      }
    });

    test("sort 'inné' de niveau >= 1, usage dépensé : innateUseSpent, même "
        'avec des emplacements disponibles (pas de relance avec un '
        'emplacement)', () {
      for (final slots in [
        available,
        exhausted,
        const <CharacterSpellSlot>[],
      ]) {
        expect(
          SpellCastBlockReason.of(
            spell: _spell(
              level: 3,
              status: SpellStatus.innate,
              innateUsesSpent: 1,
            ),
            spellSlots: slots,
          ),
          SpellCastBlockReason.innateUseSpent,
          reason: '$slots',
        );
      }
    });

    test("sort 'inné' épuisé d'une classe à préparation (origine inconnue) : "
        'innateUseSpent prioritaire, jamais unprepared ni noSlotAvailable', () {
      for (var level = 1; level <= 9; level++) {
        for (final spent in [1, 2, 99]) {
          expect(
            SpellCastBlockReason.of(
              spell: _spell(
                level: level,
                status: SpellStatus.innate,
                innateUsesSpent: spent,
              ),
              spellSlots: const [],
            ),
            SpellCastBlockReason.innateUseSpent,
            reason: 'niveau $level, $spent dépensé(s)',
          );
        }
      }
    });

    test('sort mineur inné (niveau 0) : à volonté, null même avec un '
        'compteur dépensé aberrant', () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(
            level: 0,
            status: SpellStatus.innate,
            innateUsesSpent: 1,
          ),
          spellSlots: const [],
        ),
        isNull,
      );
    });

    test("le compteur n'a aucun effet sur un sort qui n'est pas inné", () {
      expect(
        SpellCastBlockReason.of(
          spell: _spell(
            level: 3,
            status: SpellStatus.prepared,
            innateUsesSpent: 1,
          ),
          spellSlots: available,
        ),
        isNull,
      );
      expect(
        SpellCastBlockReason.of(
          spell: _spell(
            level: 3,
            status: SpellStatus.known,
            innateUsesSpent: 1,
          ),
          spellSlots: available,
        ),
        SpellCastBlockReason.unprepared,
      );
    });

    test('sort mineur (niveau 0) -> toujours null, quel que soit le statut '
        'et sans aucun emplacement', () {
      for (final status in SpellStatus.values) {
        expect(
          SpellCastBlockReason.of(
            spell: _spell(level: 0, status: status),
            spellSlots: const [],
          ),
          isNull,
          reason: status.value,
        );
      }
    });
  });

  // L'ajout de la raison ne doit pas changer quand "Lancer" est actif.
  group('SpellCastBlockReason.of — activation de "Lancer" inchangée', () {
    test('équivalence stricte avec l\'ancienne règle '
        '(hasAvailableSlot && canCast) sur toute la matrice '
        'niveau x statut x origine x emplacements', () {
      const slotConfigs = <String, List<CharacterSpellSlot>>{
        'aucun emplacement': [],
        'niv.1 disponible': [CharacterSpellSlot(level: 1, total: 2, used: 0)],
        'niv.1 épuisé': [CharacterSpellSlot(level: 1, total: 2, used: 2)],
        'niv.3 épuisé, niv.5 disponible': [
          CharacterSpellSlot(level: 3, total: 2, used: 2),
          CharacterSpellSlot(level: 5, total: 1, used: 0),
        ],
        'niv.3 disponible, niv.5 épuisé': [
          CharacterSpellSlot(level: 3, total: 2, used: 1),
          CharacterSpellSlot(level: 5, total: 1, used: 1),
        ],
        'pacte seul niv.2 disponible': [
          CharacterSpellSlot(level: 2, total: 2, used: 1, isPact: true),
        ],
        'pacte seul niv.2 épuisé': [
          CharacterSpellSlot(level: 2, total: 2, used: 2, isPact: true),
        ],
        'classique épuisé + pacte disponible': [
          CharacterSpellSlot(level: 1, total: 4, used: 4),
          CharacterSpellSlot(level: 3, total: 2, used: 0, isPact: true),
        ],
        'données incohérentes (used > total, total 0)': [
          CharacterSpellSlot(level: 2, total: 1, used: 5),
          CharacterSpellSlot(level: 9, total: 0, used: 0),
        ],
        'niv.9 disponible': [CharacterSpellSlot(level: 9, total: 1, used: 0)],
      };
      // Les valeurs inattendues ('' / 'autre', contrainte check côté base)
      // ne sont plus représentables depuis le passage de [CharacterSpellEntry
      // .status] à [SpellStatus] (dette D04) : le défaut sûr pour ces
      // valeurs est désormais garanti structurellement à la frontière
      // (voir [SpellStatus.fromValue]), plus la peine de le vérifier ici.
      const statuses = SpellStatus.values;
      const grants = <SpellGrantSource?>[null, ...SpellGrantSource.values];

      var checked = 0;
      for (var level = 0; level <= 9; level++) {
        for (final status in statuses) {
          for (final grant in grants) {
            for (final config in slotConfigs.entries) {
              final spell = CharacterSpellEntry(
                id: 1,
                name: 'Test',
                level: level,
                school: '',
                status: status,
                grantSource: grant,
              );
              final legacyCanCast =
                  SpellCastEligibility.hasAvailableSlot(
                    spellSlots: config.value,
                    spellLevel: spell.level,
                  ) &&
                  SpellStatusFormatter.canCast(spell);
              final reason = SpellCastBlockReason.of(
                spell: spell,
                spellSlots: config.value,
              );
              final context =
                  'niveau $level, statut "${status.value}", origine $grant, '
                  '${config.key}';

              // Seule exception à l'ancienne règle (D08) : un sort inné de
              // niveau >= 1 se lance sans emplacement tant que son usage est
              // disponible (compteur à 0 ici).
              if (InnateSpellUsage.isLimited(spell)) {
                expect(reason, isNull, reason: context);
                checked++;
                continue;
              }

              expect(reason == null, legacyCanCast, reason: context);
              // La raison retournée doit être la bonne, pas seulement
              // "non nulle" : "non préparé" prioritaire, sinon emplacement.
              if (!legacyCanCast) {
                expect(
                  reason,
                  SpellStatusFormatter.canCast(spell)
                      ? SpellCastBlockReason.noSlotAvailable
                      : SpellCastBlockReason.unprepared,
                  reason: context,
                );
              }
              checked++;
            }
          }
        }
      }
      // Garde-fou : la matrice a bien été parcourue.
      expect(
        checked,
        10 * statuses.length * grants.length * slotConfigs.length,
      );
    });

    test('sort accordé par une sous-classe (grantSource non nul, statut '
        "'préparé') : jamais unprepared", () {
      for (final grant in SpellGrantSource.values) {
        CharacterSpellEntry granted() => CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 3,
          school: '',
          status: SpellStatus.prepared,
          grantSource: grant,
          isPersisted: false,
          // Ligne en base 'connu' : seul [status] (toujours 'préparé' pour
          // un sort accordé) doit compter, jamais [storedStatus].
          storedStatus: SpellStatus.known,
        );
        expect(
          SpellCastBlockReason.of(spell: granted(), spellSlots: available),
          isNull,
          reason: '$grant',
        );
        expect(
          SpellCastBlockReason.of(spell: granted(), spellSlots: exhausted),
          SpellCastBlockReason.noSlotAvailable,
          reason: '$grant',
        );
      }
    });

    test('Occultiste : un emplacement de pacte (isPact) compte comme un '
        'emplacement classique', () {
      const pactAvailable = [
        CharacterSpellSlot(level: 2, total: 2, used: 1, isPact: true),
      ];
      const pactExhausted = [
        CharacterSpellSlot(level: 2, total: 2, used: 2, isPact: true),
      ];
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 1, status: SpellStatus.prepared),
          spellSlots: pactAvailable,
        ),
        isNull,
      );
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 1, status: SpellStatus.prepared),
          spellSlots: pactExhausted,
        ),
        SpellCastBlockReason.noSlotAvailable,
      );
      // Sort de niveau supérieur au niveau de l'emplacement de pacte.
      expect(
        SpellCastBlockReason.of(
          spell: _spell(level: 3, status: SpellStatus.prepared),
          spellSlots: pactAvailable,
        ),
        SpellCastBlockReason.noSlotAvailable,
      );
    });
  });

  group('SpellCastBlockReason.of — sort à double route (D43, '
      'docs/dette-technique.md : inné ET connu/préparé)', () {
    CharacterSpellEntry dualSpell({
      required SpellStatus status,
      int innateUsesSpent = 0,
      bool requiresPreparation = true,
    }) => CharacterSpellEntry(
      id: 1,
      name: 'Test',
      level: 2,
      school: '',
      status: status,
      hasInnateRoute: true,
      innateUsesSpent: innateUsesSpent,
      requiresPreparation: requiresPreparation,
    );

    test('of() raisonne UNIQUEMENT sur la route ordinaire (status != inné) '
        ': préparé + emplacement -> null, quel que soit l\'état de la route '
        'innée', () {
      for (final innateUsesSpent in [0, 1]) {
        expect(
          SpellCastBlockReason.of(
            spell: dualSpell(
              status: SpellStatus.prepared,
              innateUsesSpent: innateUsesSpent,
            ),
            spellSlots: available,
          ),
          isNull,
          reason: 'innateUsesSpent=$innateUsesSpent',
        );
      }
    });

    test(
      'of() : préparé mais plus d\'emplacement -> noSlotAvailable, même '
      'si la route innée a encore un usage disponible (jamais fusionnées)',
      () {
        expect(
          SpellCastBlockReason.of(
            spell: dualSpell(status: SpellStatus.prepared),
            spellSlots: exhausted,
          ),
          SpellCastBlockReason.noSlotAvailable,
        );
      },
    );

    test('of() : connu non préparé -> unprepared, même si la route innée '
        'est disponible', () {
      expect(
        SpellCastBlockReason.of(
          spell: dualSpell(status: SpellStatus.known),
          spellSlots: available,
        ),
        SpellCastBlockReason.unprepared,
      );
    });

    test("ofInnateRoute() raisonne UNIQUEMENT sur la route innée, ignore "
        "totalement spellSlots et le statut ordinaire", () {
      expect(
        SpellCastBlockReason.ofInnateRoute(
          dualSpell(status: SpellStatus.prepared),
        ),
        isNull,
      );
      expect(
        SpellCastBlockReason.ofInnateRoute(
          dualSpell(status: SpellStatus.known, innateUsesSpent: 1),
        ),
        SpellCastBlockReason.innateUseSpent,
      );
      // Même conclusion indépendamment de of() : les deux routes ne se
      // consomment jamais l'une l'autre.
      expect(
        SpellCastBlockReason.of(
          spell: dualSpell(status: SpellStatus.known, innateUsesSpent: 1),
          spellSlots: available,
        ),
        SpellCastBlockReason.unprepared,
      );
    });

    test('ofInnateRoute() : aucune route innée (hasInnateRoute faux) -> '
        'null', () {
      const noInnateRoute = CharacterSpellEntry(
        id: 1,
        name: 'Test',
        level: 2,
        school: '',
        status: SpellStatus.known,
      );
      expect(SpellCastBlockReason.ofInnateRoute(noInnateRoute), isNull);
    });

    test('ofInnateRoute() : cantrip à double route (niveau 0) -> null, à '
        'volonté', () {
      const dualCantrip = CharacterSpellEntry(
        id: 1,
        name: 'Test',
        level: 0,
        school: '',
        status: SpellStatus.known,
        hasInnateRoute: true,
      );
      expect(SpellCastBlockReason.ofInnateRoute(dualCantrip), isNull);
    });
  });

  group('SpellCastBlockReason.of — sort SEULEMENT inné avec un grantSource '
      '(combinaison synthétique, ne devrait jamais arriver en pratique) : '
      'le circuit ordinaire reprend la main dès que grantSource exclut la '
      'route innée', () {
    test(
      'status inné + grantSource non nul : la route innée est exclue '
      '(isLimited faux), donc of() retombe sur le raisonnement ordinaire',
      () {
        const spell = CharacterSpellEntry(
          id: 1,
          name: 'Test',
          level: 3,
          school: '',
          status: SpellStatus.innate,
          grantSource: SpellGrantSource.domain,
        );
        expect(InnateSpellUsage.isLimited(spell), isFalse);
        expect(
          SpellCastBlockReason.of(spell: spell, spellSlots: available),
          isNull,
        );
        expect(
          SpellCastBlockReason.of(spell: spell, spellSlots: exhausted),
          SpellCastBlockReason.noSlotAvailable,
        );
      },
    );
  });

  group('SpellCastBlockReason.message', () {
    test('formulations affichées au joueur', () {
      expect(
        SpellCastBlockReason.unprepared.message,
        'Sort non préparé : préparez-le pour pouvoir le lancer.',
      );
      expect(
        SpellCastBlockReason.noSlotAvailable.message,
        "Plus d'emplacement de sort disponible pour ce niveau ou un niveau "
        'supérieur.',
      );
      expect(
        SpellCastBlockReason.innateUseSpent.message,
        'Déjà utilisé : disponible après un repos long.',
      );
    });
  });

  group('sort qui ne se prépare pas (classe à sorts connus)', () {
    const knownSpell = CharacterSpellEntry(
      id: 1,
      name: 'Test',
      level: 3,
      school: '',
      status: SpellStatus.known,
      requiresPreparation: false,
    );

    test("'connu' avec un emplacement disponible -> null (lançable)", () {
      expect(
        SpellCastBlockReason.of(spell: knownSpell, spellSlots: available),
        isNull,
      );
    });

    test("'connu', emplacements épuisés -> noSlotAvailable, jamais "
        'unprepared', () {
      expect(
        SpellCastBlockReason.of(spell: knownSpell, spellSlots: exhausted),
        SpellCastBlockReason.noSlotAvailable,
      );
      expect(
        SpellCastBlockReason.of(spell: knownSpell, spellSlots: const []),
        SpellCastBlockReason.noSlotAvailable,
      );
    });
  });

  group("lancer avec emplacement d'un sort inné (Legs fiélon 2024, ticket "
      'Nexus #384)', () {
    CharacterSpellEntry slotInnate({int spent = 0, int level = 1}) =>
        CharacterSpellEntry(
          id: 7,
          name: 'Rayon empoisonné',
          level: level,
          school: '',
          status: SpellStatus.innate,
          innateUsesSpent: spent,
          racialInnate: const RacialInnateSpellTraits(castableWithSlot: true),
        );
    const slots = [CharacterSpellSlot(level: 1, total: 2, used: 0)];

    test('hasSlotRoute : vrai avec un emplacement de niveau suffisant', () {
      expect(InnateSpellUsage.hasSlotRoute(slotInnate(), slots), isTrue);
    });

    test('hasSlotRoute : faux sans emplacement, avec seulement des '
        'emplacements inférieurs, sans castable_with_slot, ou pour un sort '
        'à double route (D43) dont la route de classe est lançable', () {
      expect(InnateSpellUsage.hasSlotRoute(slotInnate(), const []), isFalse);
      expect(
        InnateSpellUsage.hasSlotRoute(slotInnate(level: 2), slots),
        isFalse,
      );
      expect(
        InnateSpellUsage.hasSlotRoute(
          const CharacterSpellEntry(
            id: 7,
            name: 'Ténèbres',
            level: 1,
            school: '',
            status: SpellStatus.innate,
            racialInnate: RacialInnateSpellTraits(),
          ),
          slots,
        ),
        isFalse,
      );
      expect(
        InnateSpellUsage.hasSlotRoute(
          const CharacterSpellEntry(
            id: 7,
            name: 'Rayon empoisonné',
            level: 1,
            school: '',
            status: SpellStatus.prepared,
            hasInnateRoute: true,
            racialInnate: RacialInnateSpellTraits(castableWithSlot: true),
          ),
          slots,
        ),
        isFalse,
      );
    });

    test('emplacements tous épuisés : la route « emplacement » reste '
        'proposée (hasSlotRoute) mais bloquée', () {
      const used = [CharacterSpellSlot(level: 1, total: 2, used: 2)];
      expect(InnateSpellUsage.hasSlotRoute(slotInnate(), used), isTrue);
      expect(
        SpellCastBlockReason.of(spell: slotInnate(), spellSlots: used),
        SpellCastBlockReason.noSlotAvailable,
      );
    });

    test("usage gratuit épuisé : la route « emplacement » n'est pas "
        "bloquée ; la route gratuite l'est", () {
      final spell = slotInnate(spent: 1);
      expect(SpellCastBlockReason.of(spell: spell, spellSlots: slots), isNull);
      expect(
        SpellCastBlockReason.ofInnateRoute(spell),
        SpellCastBlockReason.innateUseSpent,
      );
    });

    group('connu mais non préparé par la classe (ticket Nexus #403)', () {
      CharacterSpellEntry knownLegacy({
        bool castableWithSlot = true,
        int level = 1,
        int spent = 0,
      }) => CharacterSpellEntry(
        id: 7,
        name: 'Rayon empoisonné',
        level: level,
        school: '',
        status: SpellStatus.known,
        hasInnateRoute: true,
        innateUsesSpent: spent,
        sourceClassIds: const {11},
        racialInnate: RacialInnateSpellTraits(
          castableWithSlot: castableWithSlot,
        ),
      );

      test('le legs le tient préparé : lançable avec un emplacement, même '
          'usage gratuit dépensé', () {
        for (final spent in [0, 1]) {
          final spell = knownLegacy(spent: spent);
          expect(InnateSpellUsage.hasSlotRoute(spell, slots), isTrue);
          expect(
            SpellCastBlockReason.of(spell: spell, spellSlots: slots),
            isNull,
          );
        }
      });

      test('emplacements épuisés : noSlotAvailable, jamais unprepared', () {
        const used = [CharacterSpellSlot(level: 1, total: 2, used: 2)];
        expect(
          SpellCastBlockReason.of(spell: knownLegacy(), spellSlots: used),
          SpellCastBlockReason.noSlotAvailable,
        );
      });

      test('aucun emplacement, ou aucun de niveau suffisant : '
          'noSlotAvailable (préparer n\'y changerait rien), route gratuite '
          'indépendante', () {
        for (final insufficient in [
          const <CharacterSpellSlot>[],
          const [CharacterSpellSlot(level: 1, total: 0, used: 0)],
        ]) {
          for (final spent in [0, 1]) {
            final spell = knownLegacy(spent: spent);
            expect(InnateSpellUsage.hasSlotRoute(spell, insufficient), isFalse);
            expect(
              SpellCastBlockReason.of(spell: spell, spellSlots: insufficient),
              SpellCastBlockReason.noSlotAvailable,
            );
            expect(
              SpellCastBlockReason.ofInnateRoute(spell),
              spent == 0 ? isNull : SpellCastBlockReason.innateUseSpent,
            );
          }
        }
        // Sort de niveau 2, seulement des emplacements de niveau 1.
        expect(
          SpellCastBlockReason.of(
            spell: knownLegacy(level: 2),
            spellSlots: const [CharacterSpellSlot(level: 1, total: 2, used: 0)],
          ),
          SpellCastBlockReason.noSlotAvailable,
        );
      });

      test('sans castable_with_slot (ex. Drow) : reste unprepared, avec ou '
          'sans emplacement', () {
        final drow = knownLegacy(castableWithSlot: false);
        expect(InnateSpellUsage.hasSlotRoute(drow, slots), isFalse);
        expect(
          SpellCastBlockReason.of(spell: drow, spellSlots: slots),
          SpellCastBlockReason.unprepared,
        );
        expect(
          SpellCastBlockReason.of(spell: drow, spellSlots: const []),
          SpellCastBlockReason.unprepared,
        );
      });
    });

    test('sans emplacement : seule la route gratuite (comportement '
        'historique)', () {
      expect(
        SpellCastBlockReason.of(spell: slotInnate(), spellSlots: const []),
        isNull,
      );
      expect(
        SpellCastBlockReason.of(
          spell: slotInnate(spent: 1),
          spellSlots: const [],
        ),
        SpellCastBlockReason.innateUseSpent,
      );
    });
  });
}
