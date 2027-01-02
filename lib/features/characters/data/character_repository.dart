import 'dart:async';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/cache/pending_character_write_queue.dart';
import '../../../core/cache/reference_data_cache.dart';
import '../../../core/cache/sync_state_store.dart';
import '../../../core/crash_reporting/crash_reporter.dart';
import '../../../core/rules/character_class.dart';
import '../../../core/rules/spell_status.dart';
import '../../../core/utils/french_text_normalizer.dart';
import '../../../core/utils/uuid_v4.dart';
import '../../../core/network/connectivity_checker.dart';
import '../../../core/network/transport_failure.dart';
import '../../character_creation/domain/ability_score_rules.dart';
import '../../character_creation/domain/spell_selection_resolver.dart';
import '../../character_creation/domain/spellcasting_rules.dart';
import '../domain/armor_slot_rules.dart';
import '../domain/attunement_prerequisites.dart';
import '../domain/attunement_rules.dart';
import '../domain/character_detail.dart';
import '../domain/character_failure.dart';
import '../domain/character_inventory_item.dart';
import '../domain/character_journal_entry.dart';
import '../domain/character_list_sorter.dart';
import '../domain/character_spell_entry.dart';
import '../domain/character_spell_slot.dart';
import '../domain/condition_type.dart';
import '../domain/character_summary.dart';
import '../domain/class_feature_use_rules.dart';
import '../domain/hit_point_bonus_rules.dart';
import '../domain/currency_kind.dart';
import '../domain/custom_item_edit_rules.dart';
import '../domain/custom_item_enrichment.dart';
import '../domain/edition_content_resolver.dart';
import '../domain/gallery_photo_storage_path_resolver.dart';
import '../domain/inventory_catalog_item.dart';
import '../domain/level_up_apply_result.dart';
import '../domain/level_up_arcane_shot_option.dart';
import '../domain/level_up_choice_kind.dart';
import '../domain/level_up_choice_selection.dart';
import '../domain/level_up_draconic_ancestry_option.dart';
import '../domain/level_up_elemental_discipline_option.dart';
import '../domain/level_up_feat_option.dart';
import '../domain/level_up_infusion_option.dart';
import '../domain/level_up_infusion_swap.dart';
import '../domain/level_up_invocation_option.dart';
import '../domain/level_up_level_data.dart';
import '../domain/level_up_maneuver_option.dart';
import '../domain/level_up_metamagic_option.dart';
import '../domain/level_up_metamagic_swap.dart';
import '../domain/level_up_rune_option.dart';
import '../domain/level_up_subclass_option.dart';
import '../domain/multiclass_prerequisites.dart';
import '../domain/offline_inventory_writes.dart';
import '../domain/offline_journal_writes.dart';
import '../domain/offline_magical_tinkering_writes.dart';
import '../domain/offline_state_writes.dart';
import '../domain/portrait_storage_path_resolver.dart';
import '../domain/prepared_caster_spell_list.dart';
import '../domain/prepared_spells_limit.dart';
import '../domain/proficiency_bonus.dart';
import '../domain/racial_innate_spell_annotator.dart';
import '../domain/racial_spellcasting_ability.dart';
import '../domain/rest_type.dart';
import '../domain/reward_item_draft.dart';
import '../domain/spell_slot_progression.dart';
import '../domain/subclass_spell_grant_resolver.dart';
import '../domain/warlock_pact.dart';
import '../domain/weapon_slot.dart';
import '../domain/write_outcome.dart';
import 'character_detail_cache.dart';
import 'character_detail_row_mapper.dart';
import 'character_error_mapper.dart';
import 'character_inventory_row_mapper.dart';
import 'character_list_cache.dart';
import 'character_row_mapper.dart';
import 'character_skill_row_mapper.dart';
import 'character_spell_row_mapper.dart';
import 'class_feature_row_mapper.dart';
import 'inventory_catalog_cache.dart';
import 'inventory_catalog_row_mapper.dart';
import 'level_up_arcane_shot_row_mapper.dart';
import 'level_up_choice_row_mapper.dart';
import 'level_up_draconic_ancestry_row_mapper.dart';
import 'level_up_elemental_discipline_row_mapper.dart';
import 'level_up_feat_row_mapper.dart';
import 'level_up_infusion_row_mapper.dart';
import 'level_up_invocation_row_mapper.dart';
import 'level_up_maneuver_row_mapper.dart';
import 'level_up_metamagic_row_mapper.dart';
import 'level_up_rune_row_mapper.dart';
import 'magical_tinkering_row_mapper.dart';
import 'pact_weapon_row_mapper.dart';
import 'pending_character_write_syncer.dart';
import 'racial_innate_spell_repository.dart';
import 'racial_innate_spell_row_mapper.dart';

/// Langue d'affichage des noms de race/classe, en dur pour l'instant : l'app
/// démarre en français uniquement (`docs/cahier-des-charges/07-source-donnees-i18n.md`),
/// aucune gestion de locale n'existe encore côté client. À remplacer par une
/// vraie préférence de langue le jour où l'anglais est introduit.
const String _locale = 'fr';

/// Passerelle vers les personnages du joueur connecté.
///
/// Abstraction (plutôt qu'une classe concrète directement injectée) pour
/// permettre aux tests de fournir un double sans jamais toucher à
/// `Supabase.instance.client` — même principe que `AuthRepository`
/// (`features/auth/data/auth_repository.dart`).
abstract class CharacterRepository {
  /// Récupère tous les personnages du joueur connecté, dans leur ordre de
  /// création.
  Future<List<CharacterSummary>> fetchCharacters();

  /// Récupère le détail complet d'un personnage (onglet "Personnage" de la
  /// fiche, `presentation/character_detail_screen.dart`). Lève une
  /// [CharacterFailure] si [characterId] n'existe pas ou n'appartient pas au
  /// joueur connecté (RLS) — les deux cas sont indistinguables côté client
  /// par construction (la policy RLS filtre la ligne avant qu'elle
  /// n'atteigne PostgREST), ce qui est le comportement voulu : ne jamais
  /// laisser deviner qu'un personnage existe chez un autre joueur.
  ///
  /// La fiche renvoyée tient compte des écritures [updateHp] encore
  /// en attente de synchronisation (mode hors-ligne) : `currentHp`/
  /// `temporaryHp` valent alors la valeur mise en file, pas la valeur
  /// serveur ou cache qu'elle remplacera — l'appelant peut donc toujours
  /// calculer un nouvel ajustement à partir de la fiche reçue.
  Future<CharacterDetail> fetchCharacterDetail(String characterId);

  /// Écrit directement `characters.current_hp`/`temporary_hp` — pas de
  /// brouillon local, contrairement à l'assistant de création : ce
  /// personnage existe déjà. Le calcul des nouvelles valeurs (absorption des
  /// PV temporaires, plafond à `max_hp`...) est fait en amont par
  /// `domain/hp_adjustment.dart`, cette méthode ne fait qu'écrire le
  /// résultat déjà calculé.
  ///
  /// **Mode hors-ligne (voir `docs/cahier-des-charges/01-architecture-technique.md`,
  /// section "Mode hors-ligne")** : vérifie la connectivité *avant* de
  /// tenter la requête réseau (jamais deviné depuis le type d'exception
  /// levée par un échec réseau — plus robuste, voir
  /// `core/network/connectivity_checker.dart`).
  /// - Connectivité absente : ne tente même pas le réseau, met directement
  ///   l'écriture en file d'attente locale (`PendingCharacterWriteQueue`,
  ///   upsert — une nouvelle écriture en attente pour ce personnage
  ///   remplace la précédente, jamais un ajout à une liste) et retourne
  ///   [WriteOutcome.queued], sans jamais lever d'exception pour ce cas : le
  ///   joueur ne doit jamais voir une erreur pour une simple absence de
  ///   réseau.
  /// - Connectivité présente : tente l'écriture réseau normalement. Un échec
  ///   à ce stade (vrai problème serveur, pas un souci de connectivité)
  ///   relance une [CharacterFailure] normalement, **n'est jamais mis en
  ///   file** — mettre en file un échec qui n'est pas dû à l'absence de
  ///   réseau masquerait un vrai bug en le faisant échouer silencieusement
  ///   en boucle à chaque tentative de synchro future. Un succès retourne
  ///   [WriteOutcome.synced] et retire de la file l'éventuelle écriture du
  ///   même type restée en attente pour ce personnage : désormais périmée
  ///   (valeurs absolues), elle écraserait sinon cette écriture plus
  ///   récente à la synchronisation suivante.
  ///   Exception à cette dernière règle (dette D12) : une requête réseau qui
  ///   expire (`TimeoutException`, levée par le délai global de
  ///   `core/network/timeout_http_client.dart` — voir sa documentation) est,
  ///   elle, mise en file exactement comme une connectivité absente — une
  ///   interface réseau déclarée "active" par [ConnectivityChecker] ne
  ///   garantit jamais un accès effectif de bout en bout (Wi-Fi sans débit,
  ///   signal faible...), ce cas est donc traité comme tel plutôt que comme
  ///   un vrai problème serveur.
  Future<WriteOutcome> updateHp({
    required String characterId,
    required int currentHp,
    required int temporaryHp,
  });

  /// Écrit directement `characters.is_dead` — lien "Marquer comme
  /// mort"/"Ressusciter" de l'onglet "Personnage" (`CharacterVitalsCard`,
  /// chantier "Système de groupe",
  /// `docs/cahier-des-charges/12-partage-et-groupes.md` section 2.2) :
  /// bascule manuelle, réversible, sans confirmation à double étape (spec de
  /// la tâche). Aucun calcul métier ici, même principe que [updateHp].
  ///
  /// Mode hors ligne : mêmes règles que [useInventoryItem] (jamais mise en
  /// file — écriture jugée suffisamment secondaire pour ne pas mériter sa
  /// propre entrée dans `PendingCharacterWriteQueue`, même choix que le
  /// reste des écritures de l'onglet "Inventaire").
  ///
  /// Marquer comme mort ([isDead] vrai) rompt d'abord **toutes** les
  /// harmonisations du personnage (ticket Nexus #379, décision 3) — côté
  /// serveur, puis dans la file d'attente et le cache (objets harmonisés hors
  /// ligne encore en attente compris) — quel que soit l'écran appelant (fiche
  /// ou carte de la liste). Jamais restaurées par la résurrection. Ordre
  /// volontaire : un échec entre les deux écritures laisse un personnage
  /// vivant sans harmonisation (l'intention du joueur, à compléter d'un
  /// nouvel essai) plutôt qu'un personnage mort encore harmonisé, qu'un nouvel
  /// essai ferait revivre (bascule).
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  });

  /// Écrit directement `characters.is_archived` — lien "Archiver ce
  /// personnage"/"Désarchiver" de l'onglet "Personnage"
  /// (`CharacterVitalsCard`) — même contrat que [setDead] (mode hors-ligne
  /// inclus, voir sa documentation), simple flag sans effet sur le reste de
  /// la fiche.
  Future<WriteOutcome> setArchived({
    required String characterId,
    required bool isArchived,
  });

  /// Écrit directement `characters.inspiration` — pastille "Inspiration" de
  /// l'onglet "Personnage" (`CharacterStatPillsRow`) — même contrat que
  /// [setDead]/[setArchived], simple flag sans effet sur le reste de la
  /// fiche.
  ///
  /// Mode hors ligne (T5a, P15) : contrairement à [setDead]/[setArchived], mis
  /// en file ([PendingCharacterWriteKind.characterFlags], dernière valeur
  /// gagnante) hors ligne ou sur erreur de transport — [WriteOutcome.queued] ;
  /// un refus Postgrest ou zéro ligne affectée est un échec, jamais mis en
  /// file.
  Future<WriteOutcome> setInspiration({
    required String characterId,
    required bool inspiration,
  });

  /// Écrit directement `characters.armor_class_bonus` — sheet "Ajustement de
  /// CA" ouverte par un tap sur la tuile "CA" de l'onglet "Personnage"
  /// (`CharacterStatPillsRow`/`armor_class_bonus_sheet.dart`), voir la doc
  /// de classe de `CharacterDetail.armorClassBonus`. [bonus] est déjà la
  /// nouvelle valeur absolue signée (peut être négatif, un malus RAW), même
  /// contrat que [setInspiration], y compris le mode hors ligne (T5a, P15) :
  /// mis en file ([PendingCharacterWriteKind.characterFlags], dernière valeur
  /// gagnante), [WriteOutcome.queued].
  Future<WriteOutcome> setArmorClassBonus({
    required String characterId,
    required int bonus,
  });

  /// Écrit directement `characters.active_weapon_slot` — lien "Prendre en
  /// main" de la carte "ARMES ÉQUIPÉES" de l'onglet "Personnage"
  /// (`CharacterEquippedWeaponsCard`), callback partagé avec le futur bouton
  /// "Échanger" de l'onglet "Équip." (ticket Project #7 #369). [slot] est le
  /// NOUVEAU set actif — un pur changement d'affichage/calcul, voir la doc
  /// de classe de `CharacterDetail.activeWeaponSlot` : ne touche JAMAIS
  /// `character_inventory.weapon_slot` (aucun déséquipement automatique de
  /// l'autre set). Même contrat que [setInspiration]/[setArmorClassBonus], y
  /// compris le mode hors ligne (T5a, P15) : mis en file
  /// ([PendingCharacterWriteKind.characterFlags], dernière valeur gagnante),
  /// [WriteOutcome.queued].
  Future<WriteOutcome> setActiveWeaponSlot({
    required String characterId,
    required WeaponSlot slot,
  });

  /// Supprime définitivement [characterId] — action "Supprimer le
  /// personnage" du menu "…" de l'onglet "Personnage", déjà confirmée par
  /// l'appelant (dialogue de confirmation, voir
  /// `character_detail_screen.dart::_deleteCharacter`) avant d'atteindre
  /// cette méthode. `DELETE FROM characters` cascade côté base vers les ~15
  /// tables "Personnages" liées (`on delete cascade`, voir les migrations du
  /// dépôt web) et la policy RLS "Owner can delete their characters" — aucun
  /// nettoyage manuel nécessaire ici. Ne supprime PAS les fichiers déjà
  /// envoyés dans le bucket Storage (portrait, galerie) : orphelins acceptés,
  /// même compromis que le reste de ce dépôt pour les suppressions en
  /// cascade (pas de nettoyage Storage best-effort ici, contrairement à
  /// [removeAvatar] côté profil qui connaît un unique fichier).
  ///
  /// Mode hors ligne : mêmes règles que [setDead]/[setArchived] (jamais mise
  /// en file, voir la documentation de [setDead]).
  Future<WriteOutcome> deleteCharacter({required String characterId});

  /// Envoie [bytes] (déjà recadrées en carré, voir
  /// `presentation/widgets/portrait_crop_screen.dart`) dans le bucket
  /// `character-portraits` (RLS écriture restreinte à `{user_id}/...`,
  /// lecture publique), puis met à jour `characters.portrait_url` avec
  /// l'URL publique résultante. Retourne cette URL.
  Future<String> uploadPortrait({
    required String characterId,
    required Uint8List bytes,
  });

  /// Supprime le fichier de portrait actuel du bucket (best-effort si
  /// [portraitUrl] ne pointe pas vers ce bucket, ex. une URL externe saisie
  /// via le flux "Utiliser une URL" — voir
  /// `domain/portrait_storage_path_resolver.dart`) puis met
  /// `characters.portrait_url` à `null`.
  Future<void> removePortrait({
    required String characterId,
    required String portraitUrl,
  });

  /// Envoie [bytes] dans le bucket `character-gallery-photos` (RLS écriture
  /// restreinte à `{user_id}/...`, lecture publique — voir
  /// `domain/gallery_photo_storage_path_resolver.dart`), puis insère une
  /// ligne `character_photos` avec l'URL publique résultante. Contrairement
  /// à [uploadPortrait] : un nouvel `INSERT` (jamais un remplacement),
  /// [bytes] ne sont jamais recadrées en amont (pas de crop imposé, la
  /// galerie accepte des photos de toute proportion — voir la spec de la
  /// tâche "Galerie de photos", `docs/cahier-des-charges/`
  /// 11-fonctionnalites-a-ajouter.md section "Onglet Histoire").
  ///
  /// Mode hors-ligne : aucune gestion dédiée, même principe que
  /// [uploadPortrait] (upload binaire, ne se prête pas à
  /// [PendingCharacterWriteQueue]) — l'appel réseau échoue simplement,
  /// remonté comme n'importe quelle autre [CharacterFailure].
  Future<void> addGalleryPhoto({
    required String characterId,
    required Uint8List bytes,
  });

  /// Supprime le fichier [url] du bucket (best-effort, même principe que
  /// [removePortrait] pour une URL externe non reconnue) puis la ligne
  /// `character_photos` [photoId].
  Future<void> removeGalleryPhoto({
    required String characterId,
    required String photoId,
    required String url,
  });

  /// Insère une nouvelle entrée `character_journal_entries` — voir
  /// `presentation/widgets/character_journal_entry_edit_sheet.dart`.
  ///
  /// Mode hors ligne (T4, P15) : l'identifiant de l'entrée est généré côté
  /// client (UUID) et l'ajout est mis en file ([WriteOutcome.queued],
  /// `PendingCharacterWriteKind.journalEntry`), rejoué au retour du réseau ;
  /// l'entrée apparaît tout de suite dans la fiche. Un texte vide est refusé
  /// ([CharacterFailure]).
  Future<WriteOutcome> addJournalEntry({
    required String characterId,
    required String body,
  });

  /// Remplace le texte de l'entrée [entryId] par [body] — même sheet que
  /// [addJournalEntry] (mode édition plutôt qu'ajout).
  ///
  /// Mode hors ligne : mise en file (fusionnée avec l'ajout en attente de la
  /// même entrée, qui reste un ajout), [WriteOutcome.queued].
  Future<WriteOutcome> updateJournalEntry({
    required String characterId,
    required String entryId,
    required String body,
  });

  /// Supprime l'entrée [entryId] (avec confirmation côté sheet d'actions,
  /// même principe que [removeInventoryItem]).
  ///
  /// Mode hors ligne : mise en file d'une suppression ; supprimer une entrée
  /// ajoutée hors ligne et jamais synchronisée retire simplement sa ligne de
  /// file. [WriteOutcome.queued] dans les deux cas.
  Future<WriteOutcome> removeJournalEntry({
    required String characterId,
    required String entryId,
  });

  /// Écrit directement `character_spell_slots.slots_used` pour
  /// [characterId]/[slotLevel] avec [slotsUsed] (déjà calculé par l'appelant
  /// — valeur actuelle + 1, voir
  /// `presentation/character_detail_screen.dart::_castSpell`) : même
  /// principe que [updateHp], aucun calcul métier fait ici. Action
  /// "Lancer" d'un sort niveau ≥ 1 (sheet d'actions de sort,
  /// `presentation/widgets/spell_action_sheet.dart`) — un sort niveau 0 ne
  /// passe jamais par cette méthode (rien à persister, voir la spec de la
  /// tâche qui l'a introduite).
  ///
  /// Mode hors-ligne (D11 du registre de dette technique, décision chef de
  /// projet du 09/10/2026 — **étend** un comportement antérieur plus strict,
  /// voir ci-dessous) : mêmes règles exactement que [updateHp]
  /// (connectivité absente -> mise en file réelle dans
  /// [PendingCharacterWriteQueue], kind [PendingCharacterWriteKind.spellSlot],
  /// `targetId` discriminant par niveau d'emplacement/pacte — voir la doc de
  /// classe de [PendingCharacterWriteKind] — et [WriteOutcome.queued] ;
  /// connectivité présente -> écriture réseau normale, [WriteOutcome.synced],
  /// y compris l'exception D12 pour une requête qui expire). **Avant cette
  /// extension**, cette écriture n'était jamais mise en file : absence de
  /// connectivité retournait directement [WriteOutcome.queued] sans jamais
  /// rien persister, perdant silencieusement l'intention du joueur malgré un
  /// message laissant croire à une synchronisation future (voir D11 dans
  /// `docs/dette-technique.md`).
  ///
  /// [isPactSlot] : `true` si [slotLevel]/[slotsUsed] concernent la magie de
  /// pacte de l'Occultiste (`character_pact_slots`) plutôt qu'un emplacement
  /// classique (`character_spell_slots`, comportement par défaut) — voir
  /// `domain/spell_slot_progression.dart` pour le rationale de la séparation
  /// des deux tables. Même principe d'écriture dans les deux cas (valeur
  /// absolue déjà calculée par l'appelant), seule la table cible change.
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  });

  /// Écrit directement `character_spells.status` ('connu' ↔ 'préparé') —
  /// bascule "Préparer ce sort"/"Ne plus préparer" du panneau "Infos"
  /// (`presentation/widgets/spell_info_panel.dart`) et de la sheet "Préparer
  /// mes sorts" (`presentation/widgets/prepare_spells_sheet.dart`), voir
  /// `domain/spell_status_formatter.dart` pour les règles (jamais appelée
  /// pour un sort mineur ou inné).
  ///
  /// **Limite de sorts préparés RAW 5e désormais bloquante** (décision de
  /// Matthias du 09/10/2026, précisée le 10/10 après analyse RAW de l'agent
  /// `regles-dnd`, voir `docs/dette-technique.md`, D40 et « Décisions en
  /// attente » point 4) : [prepared] à `true` pour un sort PAS déjà préparé
  /// vérifie d'abord que la classe d'origine de [spellId] n'a pas déjà
  /// atteint sa propre limite ([PreparedSpellsLimit.limitFor]) — lève une
  /// [CharacterFailure] explicite (nom de la classe, décompte/limite) si
  /// c'est le cas, AVANT toute écriture. Dé-préparer ([prepared] à `false`)
  /// ne vérifie jamais rien : toujours permis, aucune limite ne s'applique à
  /// la baisse. RAW, chaque classe qui prépare calcule sa propre limite
  /// séparément (PHB, « Multiclassing — Spells Known and Prepared »), jamais
  /// un total fusionné : un personnage multiclassé avec deux classes qui
  /// préparent ou plus (ex. Clerc/Paladin) est donc couvert, pas seulement
  /// le cas mono-classe. Voir `_resolvePreparingClassAndEnforceLimit` pour
  /// le détail des requêtes dédiées (volontairement PAS
  /// `fetchCharacterDetail`, bien plus lourd et qui aurait aussi forcé à
  /// réécrire tous les tests déjà en place sur cette méthode) — y compris
  /// l'exclusion des sorts par ailleurs accordés par une sous-classe du
  /// décompte (D77, corrigé le 13/10/2026). La classe ainsi résolue est
  /// aussi écrite comme `source_class_id` sur l'éventuelle NOUVELLE ligne
  /// créée plus bas (D40 : cette colonne n'était encore jamais écrite à
  /// l'insertion).
  ///
  /// Garde côté écriture : une ligne au statut 'inné' n'est jamais modifiée,
  /// et un sort qui n'a que des lignes 'inné' ne reçoit aucune nouvelle
  /// ligne (rien n'est écrit, [WriteOutcome.synced] quand même : la base est
  /// déjà dans l'état voulu pour un sort inné).
  ///
  /// Mode hors ligne (T5a, P15) : mis en file (`spellState`, `targetId` =
  /// [spellId]) ; la limite de préparation est alors vérifiée sur l'état
  /// **effectif** (cache + file), pour que plusieurs préparations cumulées
  /// hors ligne ne la dépassent pas. Le rejeu ne la revérifie pas.
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  });

  /// Écrit `character_spells.innate_uses_spent` (usages DÉPENSÉS depuis le
  /// dernier repos long) pour le sort inné [spellId] de [characterId], avec
  /// [usesSpent] déjà calculé par l'appelant — valeur absolue, même principe
  /// que [castSpell]/[useClassFeature] (voir
  /// `presentation/character_detail_screen.dart::_castInnateSpell`). Action
  /// "Lancer" d'un sort inné de niveau >= 1, qui se lance sans emplacement
  /// (`domain/innate_spell_usage.dart`) : aucun emplacement n'est touché.
  ///
  /// Seules les lignes au statut 'inné' du sort sont mises à jour (toutes,
  /// s'il y en a plusieurs : aucune contrainte d'unicité en base) — jamais
  /// une ligne ordinaire du même sort. La remise à zéro est faite par
  /// [applyRest] au repos long.
  ///
  /// Mode hors-ligne : mêmes règles exactement que [castSpell] (voir sa
  /// documentation, y compris D11) — mise en file réelle, kind
  /// [PendingCharacterWriteKind.innateSpell], `targetId` = [spellId].
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  });

  /// Écrit (upsert) `character_feature_uses.uses_remaining` pour
  /// [characterId]/[classFeatureId] avec [usesRemaining] (déjà calculé par
  /// l'appelant — valeur actuelle - 1, voir
  /// `presentation/character_detail_screen.dart::_useClassFeature`) : même
  /// principe que [castSpell]. Action "Utiliser" d'une aptitude de classe à
  /// usage limité (sheet d'actions d'aptitude,
  /// `presentation/widgets/class_feature_action_sheet.dart`).
  ///
  /// Upsert (jamais un simple `UPDATE`) : même rationale que
  /// `SupabaseCharacterRepository._resetFeatureUses` — une aptitude jamais
  /// encore utilisée n'a pas de ligne `character_feature_uses` existante.
  ///
  /// Mode hors-ligne : mêmes règles exactement que [castSpell] (voir sa
  /// documentation, y compris D11) — mise en file réelle, kind
  /// [PendingCharacterWriteKind.classFeature], `targetId` = [classFeatureId].
  Future<WriteOutcome> useClassFeature({
    required String characterId,
    required int classFeatureId,
    required int usesRemaining,
  });

  /// Écrit (upsert) `character_feat_uses.uses_remaining` pour
  /// [characterId]/[featId] avec [usesRemaining] (déjà calculé par
  /// l'appelant — valeur actuelle - 1, voir
  /// `presentation/character_detail_screen.dart::_useFeat`) : même principe
  /// EXACT que [useClassFeature], pour un don (`feats.uses_per_rest`,
  /// `character_feat_uses` miroir de `character_feature_uses`, ticket
  /// Project #7 #372) plutôt qu'une aptitude de classe.
  ///
  /// Upsert (jamais un simple `UPDATE`) : même rationale que
  /// [useClassFeature] — un don jamais encore utilisé n'a pas de ligne
  /// `character_feat_uses` existante.
  ///
  /// Mode hors-ligne : mêmes règles exactement que [useClassFeature] (voir
  /// sa documentation, y compris D11) — mise en file réelle, kind
  /// [PendingCharacterWriteKind.feat], `targetId` = [featId].
  Future<WriteOutcome> useFeat({
    required String characterId,
    required int featId,
    required int usesRemaining,
  });

  /// Écrit (upsert) `character_race_trait_uses.uses_remaining` pour
  /// [characterId]/[raceTraitLimitedUseId] avec [usesRemaining] (déjà
  /// calculé par l'appelant — valeur actuelle - 1, voir
  /// `presentation/character_detail_screen.dart::_useRacialTrait`) : même
  /// principe EXACT que [useFeat], pour un trait racial
  /// (`race_trait_limited_uses`, `character_race_trait_uses` miroir de
  /// `character_feat_uses`, ticket Project #7 #373) plutôt qu'un don.
  /// [raceTraitLimitedUseId] = `CharacterRacialTrait.id`
  /// (`race_trait_limited_uses.id`, PAS un id de race/trait jsonb).
  ///
  /// Upsert (jamais un simple `UPDATE`) : même rationale que [useFeat] — un
  /// trait jamais encore utilisé n'a pas de ligne `character_race_trait_uses`
  /// existante.
  ///
  /// Mode hors-ligne : mêmes règles exactement que [useFeat] (voir sa
  /// documentation, y compris D11) — mise en file réelle, kind
  /// [PendingCharacterWriteKind.raceTrait], `targetId` =
  /// [raceTraitLimitedUseId].
  Future<WriteOutcome> useRacialTrait({
    required String characterId,
    required int raceTraitLimitedUseId,
    required int usesRemaining,
  });

  /// Action "Utiliser" de "Bricolage magique" (Artificier, carte "APTITUDES
  /// DE CLASSE", ticket Project #7 #374) : investit la propriété dans
  /// [inventoryItemId] — upsert `character_magical_tinkering_properties`
  /// (`on conflict (character_id, inventory_item_id) do update set
  /// created_at = [createdAt]` : un réinvestissement dans un objet déjà
  /// actif met simplement à jour sa date, jamais un doublon). Si
  /// [removedInventoryItemId] est fourni (plafond déjà atteint, voir
  /// `MagicalTinkeringState.oldestInventoryItemId`, calculé par
  /// l'appelant), sa ligne est supprimée dans la MÊME action — l'effet le
  /// plus ancien s'éteint automatiquement.
  ///
  /// [createdAt] est choisi par l'appelant (même convention que
  /// `addJournalEntry`) plutôt que `now()` côté serveur : la même valeur
  /// sert à la fois à l'écriture réelle et à la surcouche optimiste locale
  /// (voir `domain/offline_magical_tinkering_writes.dart`), pour qu'elles
  /// restent exactement cohérentes.
  ///
  /// **Jamais touché par [applyRest]** (ni court ni long) : plafond de
  /// concurrence pur, pas une recharge par repos — RAW confirmée par
  /// `regles-dnd` (ticket #374), voir le test négatif explicite de
  /// `test/features/characters/data/character_repository_rest_test.dart`.
  ///
  /// Mode hors ligne (même discipline que [useClassFeature], D11) : mis en
  /// file (`magicalTinkering`, `targetId` = [inventoryItemId]),
  /// [WriteOutcome.queued].
  Future<WriteOutcome> investMagicalTinkeringProperty({
    required String characterId,
    required String inventoryItemId,
    required DateTime createdAt,
    String? removedInventoryItemId,
  });

  /// Sheet "Gérer mes infusions" (Artificier, carte "APTITUDES DE CLASSE",
  /// ticket Project #7 #375 — lève D93) : assigne [characterClassOptionId]
  /// (`character_class_options.id`, LE CHOIX précis de ce personnage — PAS
  /// `class_options.id` du catalogue) à l'objet [inventoryId], ou retire son
  /// assignation si [inventoryId] est `null`. RPC `set_character_infused_item`
  /// (SECURITY DEFINER, migration DeepCore
  /// `20261222220000_character_infused_items.sql`) : vérifie le propriétaire,
  /// applique le plafond RAW d'objets infusés simultanément par niveau
  /// d'Artificier (voir `domain/infused_items_cap.dart`), lève une
  /// [CharacterFailure] de code [CharacterErrorCode.itemAlreadyInfused] si
  /// [inventoryId] porte déjà une autre infusion, ou
  /// [CharacterErrorCode.infusedItemsLimitReached] si le plafond est atteint.
  ///
  /// **Aucun mode hors ligne** (même principe que `combat_repository.dart` :
  /// validation serveur complexe — plafond, exclusivité — qui ne peut pas
  /// être rejouée à l'aveugle sur une donnée potentiellement périmée) :
  /// refusé immédiatement (sans appel réseau) hors ligne, erreur
  /// [CharacterErrorCode.network].
  ///
  /// La fenêtre "réassignable seulement en fin de repos long" (RAW) n'est
  /// PAS vérifiée ici — décision de Matthias (22/12/2026), vérifiée côté
  /// client uniquement comme simple rappel textuel (voir
  /// `presentation/widgets/infusion_management_sheet.dart`), jamais un
  /// filtre bloquant.
  ///
  /// [replicaRequiresAttunement] (« Réplique d'objet magique » seulement,
  /// ticket Nexus #379) : l'objet répliqué requiert l'harmonisation —
  /// paramètre `p_replica_requires_attunement` de la RPC (migration DeepCore
  /// `20261224090000`). `null` : paramètre non envoyé (appel à 3 paramètres,
  /// compatible avec une base antérieure à la migration ; côté serveur,
  /// « garder la valeur posée »). Réaffecter une réplique au même objet met à
  /// jour cette valeur. Refus `infusion_attunement_not_configurable` pour
  /// toute autre infusion ([CharacterErrorCode.infusionAttunementNotConfigurable]).
  Future<void> setCharacterInfusedItem({
    required String characterId,
    required String characterClassOptionId,
    String? inventoryId,
    bool? replicaRequiresAttunement,
  });

  /// Action "Utiliser" un objet consommable de l'onglet "Inventaire" (sheet
  /// d'actions d'objet, `presentation/widgets/item_action_sheet.dart`) :
  /// écrit `character_inventory.quantity = newQuantity` si
  /// `newQuantity > 0`, ou supprime la ligne si `newQuantity <= 0` —
  /// décision UX tranchée par le chef de projet : une quantité tombée à 0
  /// n'est jamais conservée telle quelle, la ligne disparaît de
  /// l'inventaire. [newQuantity] est déjà calculé par l'appelant (quantité
  /// actuelle - 1), même principe que [castSpell]/[useClassFeature].
  ///
  /// Mode hors ligne (T5b-3, P15) : mis en file (`inventoryItem`, op
  /// `quantity` absolue + `base` = quantité serveur connue au premier
  /// enfilage, conservée aux suivants) hors ligne ou sur erreur de transport,
  /// et [WriteOutcome.queued]. Une quantité tombée à 0 met en file un
  /// tombstone. Fusion avec la file de la ligne : ajout en file -> sa
  /// `quantity` est modifiée (un seul `INSERT`, y compris réseau revenu) ;
  /// retrait en file -> [CharacterFailure] (la ligne est déjà retirée) ;
  /// usage en file -> quantité enchaînée. En ligne : `UPDATE`/`DELETE` filtré
  /// (zéro ligne = échec, rien en file). Conflit entre appareils : dernière
  /// écriture gagne, détecté et signalé au rejeu (sans interface : T8).
  Future<WriteOutcome> useInventoryItem({
    required String characterId,
    required String inventoryId,
    required int newQuantity,
  });

  /// Action "Équiper"/"Déséquiper" — écrit `character_inventory.equipped`
  /// tel quel, aucun calcul ici (même principe que [updateHp]). Ne touche
  /// jamais un champ de classe d'armure (n'existe nulle part dans
  /// [CharacterDetail] à cette itération, voir la spec de la tâche).
  ///
  /// Quand [equipped] est `false`, écrit aussi `weapon_slot = null` — pour
  /// qu'une arme déséquipée n'apparaisse plus assignée à aucun set (voir
  /// [WeaponSlot]). Quand [equipped] est `true`, ne touche jamais
  /// `weapon_slot` : ce chemin ne sert plus à équiper une arme (voir
  /// [equipWeaponToSlot]), seulement une armure/un bouclier, catégories
  /// pour lesquelles `weapon_slot` n'a de toute façon aucun sens.
  ///
  /// Mode hors ligne (T5a, P15) : mis en file (`inventoryState`, `targetId` =
  /// [inventoryId], dernière valeur gagnante) hors ligne ou sur erreur de
  /// transport — [WriteOutcome.queued] ; un refus ou zéro ligne affectée est
  /// un échec, jamais mis en file.
  ///
  /// Décision n° 37 : équiper une seconde armure ou un second bouclier lève
  /// une [CharacterFailure] (`armorAlreadyEquipped`/`shieldAlreadyEquipped`)
  /// sans rien écrire ni mettre en file, en ligne comme hors ligne, vérifié
  /// sur l'état effectif de la fiche (cache + file, voir
  /// `domain/armor_slot_rules.dart`). L'écran le vérifie aussi avant l'appel.
  Future<WriteOutcome> setInventoryItemEquipped({
    required String characterId,
    required String inventoryId,
    required bool equipped,
  });

  /// Action "Équiper" une arme dans un set (`weapon_slot`) — écrit
  /// `equipped = true, weapon_slot = slot.value`. L'appelant a déjà décidé
  /// quelles autres armes du même set déséquiper au préalable (voir
  /// `WeaponSlotRules.itemsToAutoUnequip`, appelé côté
  /// `character_detail_screen.dart` avant cet appel, via
  /// [setInventoryItemEquipped] pour chacune) — cette méthode ne fait que la
  /// dernière écriture (équiper la nouvelle arme dans le set choisi).
  ///
  /// Mode hors ligne (T5a, P15) : mis en file (`inventoryState`, un état
  /// absolu par objet, [WriteOutcome.queued]) ; l'auto-déséquipement des armes
  /// du même set reste fait par l'appelant, une écriture par objet.
  Future<WriteOutcome> equipWeaponToSlot({
    required String characterId,
    required String inventoryId,
    required WeaponSlot slot,
  });

  /// Écrit `character_inventory.is_attuned` tel quel, aucun calcul ici (même
  /// principe que [setInventoryItemEquipped]) — harmonisation pendant un
  /// repos, « Rompre l'harmonisation » et son annulation, « S'harmoniser
  /// maintenant » d'une infusion, rupture d'une infusion déplacée (ticket
  /// Nexus #379). Les règles (plafond réel `CharacterDetail.attunementCap`,
  /// doublon, prérequis : `domain/attunement_rules.dart`) sont vérifiées
  /// côté UI avant l'appel, jamais ici.
  ///
  /// Mode hors ligne (T5a, P15) : mis en file (`inventoryState`, `targetId` =
  /// [inventoryId]) ; hors ligne, le plafond réel est revérifié sur l'état
  /// **effectif** (cache + file) et une [CharacterFailure] est levée si une
  /// harmonisation cumulée le dépasserait.
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  });

  /// Action « Fixer un prix »/« Modifier »/« Retirer la surcharge » d'un objet
  /// du catalogue (spec du prix d'un objet modifiable, §2b/§2d) — écrit
  /// `character_inventory.price_override_amount`/`price_override_currency`
  /// tels quels, aucun calcul ici (même principe que
  /// [setInventoryItemAttuned]). [amount]/[currency] `null` ensemble retire
  /// la surcharge ; sinon les deux sont renseignés (validé côté UI avant
  /// l'appel, [isValidPriceOverrideAmount]).
  ///
  /// Un objet personnalisé fixe son prix via le formulaire dédié
  /// (`custom_item_form_sheet.dart`, `CustomItemEnrichment
  /// .priceOverrideAmount`) plutôt que cette méthode — réservée à la
  /// surcharge d'un objet du catalogue, mais fonctionne de la même façon sur
  /// les deux (la colonne n'est pas réservée à un objet personnalisé).
  ///
  /// Mode hors ligne (P15) : mis en file (`inventoryState`, `targetId` =
  /// [inventoryId]) ; hors ligne, le plafond de
  /// `CharacterDetail.attunementCap` n'est pas concerné ici.
  Future<WriteOutcome> setInventoryItemPriceOverride({
    required String characterId,
    required String inventoryId,
    required num? amount,
    required CurrencyKind? currency,
  });

  /// Action "Retirer" (avec confirmation côté sheet) — supprime la ligne
  /// `character_inventory` [inventoryId].
  ///
  /// Mode hors ligne (T5b-1, P15) : mis en file (`inventoryItem`, tombstone ;
  /// l'éventuel réglage d'état en file de la ligne est purgé) hors ligne ou
  /// sur erreur de transport — [WriteOutcome.queued] ; un refus est un échec,
  /// jamais mis en file. Retirer une ligne déjà retirée en file est un
  /// succès sans effet.
  Future<WriteOutcome> removeInventoryItem({
    required String characterId,
    required String inventoryId,
  });

  /// Ajustement de monnaie (sheet déclenchée par une stat box de tête
  /// d'onglet, `presentation/widgets/currency_adjustment_sheet.dart`) :
  /// écrit la nouvelle valeur *absolue* [newAmount] déjà calculée par
  /// l'appelant pour la colonne `characters.currency_*` de [currency] — même
  /// principe que [updateHp].
  ///
  /// Mode hors ligne : mêmes règles que [useInventoryItem].
  Future<WriteOutcome> adjustCurrency({
    required String characterId,
    required CurrencyKind currency,
    required int newAmount,
  });

  /// Ajout d'un objet du catalogue (sheet "Depuis le catalogue",
  /// `presentation/widgets/add_item_flow.dart`) — insère une nouvelle ligne
  /// `character_inventory` pour [itemId]/[quantity]. Insère toujours une
  /// nouvelle ligne plutôt que de fusionner avec une ligne existante du même
  /// [itemId] (pas demandé par la spec de la tâche, et deux lots distincts
  /// du même objet — ex. équipé vs non équipé — doivent pouvoir coexister).
  ///
  /// Mode hors ligne (T5b-2, P15) : mis en file (`inventoryItem`, UUID de la
  /// ligne généré côté client, `INSERT` idempotent) hors ligne ou sur erreur
  /// de transport — [WriteOutcome.queued] ; la ligne est visible dans la fiche
  /// (données complètes issues du cache du catalogue) et accepte
  /// équipé/harmonisé/set d'arme avant sa synchronisation. Un refus est un
  /// échec, jamais mis en file. `itemId` invalide ou quantité < 1 :
  /// [CharacterFailure].
  Future<WriteOutcome> addInventoryItem({
    required String characterId,
    required int itemId,
    required int quantity,
  });

  /// Ajout d'un objet personnalisé (sheet "Objet personnalisé") — insère une
  /// nouvelle ligne `character_inventory` avec `custom_name`, `item_id`
  /// nul.
  ///
  /// [description]/[damageDice]/[damageType]/[properties] : colonnes
  /// `custom_description`/`custom_damage_dice`/`custom_damage_type`/
  /// `custom_properties` (voir `CustomItemPickResult`/
  /// `PickedInventoryAddition.custom`) — toutes optionnelles, omises de
  /// l'insertion plutôt qu'envoyées `null` explicitement quand non
  /// renseignées (même convention que le reste de ce dépôt, ex.
  /// [addReward]).
  ///
  /// Mode hors ligne (T5b-1, P15) : mis en file (`inventoryItem`, UUID de la
  /// ligne généré côté client) hors ligne ou sur erreur de transport —
  /// [WriteOutcome.queued] ; la ligne est visible dans la fiche et accepte
  /// équipé/harmonisé/set d'arme avant sa synchronisation. Un refus est un
  /// échec, jamais mis en file. Nom vide/trop long ou quantité < 1 :
  /// [CharacterFailure].
  ///
  /// [enrichment] (P7) : type d'objet, bonus magique, poids, harmonisation,
  /// catégorie/portée d'arme — colonnes `custom_*`, omises quand non
  /// renseignées. Validé comme au rejeu de la file ([CharacterFailure] si
  /// hors bornes/ensembles). `attuneNow` crée la ligne déjà harmonisée.
  Future<WriteOutcome> addCustomInventoryItem({
    required String characterId,
    required String customName,
    required int quantity,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
    CustomItemEnrichment? enrichment,
  });

  /// Modification / enrichissement d'un objet personnalisé **existant** (P7
  /// PR 4, actions « Modifier » / « Enrichir » de la sheet d'actions d'objet) :
  /// met à jour, en **un seul `UPDATE`**, toutes les colonnes `custom_*` de la
  /// ligne [inventoryId] (nom, description, dé/type de dégâts, propriétés,
  /// [enrichment]) avec des `NULL` **explicites** pour les champs devenus sans
  /// objet (ex. armure devenue arme : `custom_ac_base` et
  /// `custom_armor_category` à `NULL`, sinon les `CHECK` de la table
  /// refuseraient la ligne). Le dé, le type de dégâts et les propriétés ne sont
  /// conservés que pour une arme. La quantité n'est pas touchée.
  ///
  /// Un objet qui ne requiert plus l'harmonisation est aussi remis à non
  /// harmonisé (`is_attuned = false`, même requête) ; l'inverse n'harmonise
  /// jamais l'objet. Validé comme au rejeu de la file ([CharacterFailure] si le
  /// nom est vide/trop long ou l'enrichissement incohérent). Le contrôle « type
  /// d'un objet équipé » (P7, `domain/custom_item_edit_rules.dart`) est fait
  /// par l'interface ET ici, sur l'état effectif de la fiche (cache + file) :
  /// un objet équipé qui changerait de type lève une [CharacterFailure]
  /// `customItemKindChangeBlocked`, et une modification qui ferait d'un objet
  /// équipé une seconde armure ou un second bouclier lève
  /// `armorAlreadyEquipped`/`shieldAlreadyEquipped` (décision n° 37), sans
  /// rien écrire ni mettre en file.
  ///
  /// Mode hors ligne : mis en file (`inventoryItem`, op `updateCustom`,
  /// instantané complet, dernière écriture gagnante — une seconde modification
  /// remplace la première) et [WriteOutcome.queued] ; fusion avec l'ajout
  /// encore en file de la ligne (un seul `INSERT`) ou avec un usage en file.
  /// Pas de détection de conflit entre appareils (dernière écriture gagnante,
  /// décision de Matthias) ; ligne supprimée entre-temps : refus 42501 au
  /// rejeu, abandon avec alerte de synchro comme l'usage d'un objet.
  Future<WriteOutcome> updateCustomInventoryItem({
    required String characterId,
    required String inventoryId,
    required String customName,
    required CustomItemEnrichment enrichment,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
  });

  /// Ajoute une récompense (bouton "cadeau" du bandeau de l'onglet
  /// "Inventaire", `presentation/widgets/add_reward_sheet.dart`) : au plus
  /// un `UPDATE` (monnaie, si [newCurrencyTotals] est non vide — valeurs
  /// déjà calculées par l'appelant, mêmes principe que [adjustCurrency]) et
  /// un `INSERT` batché (tous les [items] en un seul appel, jamais un par
  /// ligne — spec de la tâche : "un seul appel réseau à la validation").
  ///
  /// Mode hors ligne : monnaie seule (T3) ou butin avec objets (T5b-2, P15) —
  /// mis en file ([WriteOutcome.queued]) ; avec des objets, la monnaie et les
  /// N lignes d'inventaire (UUID clients distincts) le sont en **une seule
  /// transaction** (tout ou rien).
  Future<WriteOutcome> addReward({
    required String characterId,
    required Map<CurrencyKind, int> newCurrencyTotals,
    required List<RewardItemDraft> items,
  });

  /// Catalogue complet des objets `items` (nom résolu, catégorie, coût,
  /// poids) — sheets "Depuis le catalogue" (onglet "Inventaire" et sheet
  /// "Ajouter une récompense", même flux réutilisé en mode collecte locale,
  /// voir `presentation/widgets/add_item_flow.dart`). Aucun filtre par
  /// catégorie côté requête : le regroupement/tri par catégorie est fait
  /// côté écran, même principe que `equipment_step_screen.dart::_shopSection`.
  ///
  /// Mis en cache (`ReferenceDataCache`, clé `inventory_catalog`, T5b-2/F20) :
  /// cache frais (48 h) d'abord, réseau ensuite, repli sur le cache périmé
  /// hors ligne. Chargé au premier usage de la sheet d'ajout, jamais au
  /// démarrage. Jamais chargé et hors ligne : [CharacterFailure] de code
  /// `network`.
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog();

  /// Aptitudes/choix `class_features` de la classe [classId] au niveau
  /// [targetLevel] — écran "Montée de niveau"
  /// (`presentation/level_up_screen.dart`), étapes "Aptitudes de classe
  /// automatiques", "Choix à faire" (increment 2) et vérification de
  /// blocage (voir `domain/level_up_block_reason.dart`).
  Future<LevelUpLevelData> fetchLevelUpLevelData({
    required Object classId,
    required int targetLevel,
  });

  /// Dons `feats` NON déjà possédés par [characterId] (`character_feats`),
  /// triés alphabétiquement (cohérent avec le catalogue de sorts) — étape
  /// "Choix à faire" de la montée de niveau, sous-mode "don" (niveaux ASI
  /// 4/8/12/16/19, voir `domain/level_up_choice_kind.dart`). Nom/description
  /// résolus via `translations` (`entity_type = 'feat'`), prérequis textuel
  /// extrait de `feats.prerequisites->>'text'` (`null` si absent) — voir
  /// `domain/level_up_feat_option.dart`.
  Future<List<LevelUpFeatOption>> fetchAvailableFeats({
    required String characterId,
  });

  /// Invocations occultistes `invocations` NON déjà connues de
  /// [characterId] (`character_invocations`), triées alphabétiquement — étape
  /// "Invocations" de la montée de niveau (Occultiste, voir
  /// `domain/invocations_known_progression.dart`). Même résolution que
  /// [fetchAvailableFeats] (`entity_type = 'invocation'`,
  /// `invocations.prerequisites->>'text'`) — voir
  /// `domain/level_up_invocation_option.dart`.
  Future<List<LevelUpInvocationOption>> fetchAvailableInvocations({
    required String characterId,
  });

  /// Disciplines élémentaires `class_options` (`option_type =
  /// 'discipline_elementaire'`) de la sous-classe [subclassId] dont
  /// `min_level <= targetLevel`, NON déjà connues de [characterId] — étape
  /// "Disciplines élémentaires" de la montée de niveau (Moine, Voie des
  /// quatre éléments, voir
  /// `domain/elemental_disciplines_known_progression.dart`). "Déjà connue"
  /// se lit sur `character_class_options.chosen_value` pour la ligne
  /// `class_features` dont `choice_type = 'discipline_elementaire'` —
  /// repérée par ce `choice_type` SEUL (valeur globalement unique dans toute
  /// la base à ce jour, confirmée par `regles-dnd` : aucune autre
  /// sous-classe du jeu n'a de disciplines élémentaires), jamais via
  /// `.eq('class_id', classId)` : `class_features.class_id` est NULL sur
  /// cette ligne (ligne de sous-classe, seul `subclass_id` est rempli) — un
  /// filtre `.eq('class_id', classId)` ne la retrouve structurellement
  /// jamais en PostgREST/SQL (`col = valeur` ne matche jamais NULL), ce qui
  /// a causé une régression (voir D85 du registre de dette technique,
  /// `docs/dette-technique.md`) : `applyLevelUp` levait systématiquement une
  /// [CharacterFailure] dès qu'une discipline élémentaire était choisie, et
  /// cette méthode considérait TOUJOURS qu'aucune discipline n'était déjà
  /// connue. [classId] est néanmoins conservé dans la signature pour la
  /// symétrie avec [fetchAvailableManeuvers] (même forme d'appel côté
  /// `presentation/providers/level_up_provider.dart`), bien qu'il ne soit
  /// pas utilisé par cette résolution. Même résolution par nom que
  /// l'écriture, voir `applyLevelUp.elementalDisciplineNames`. Noms/
  /// descriptions résolus via `translations` (`entity_type = 'class_option'`)
  /// — voir `domain/level_up_elemental_discipline_option.dart`.
  Future<List<LevelUpElementalDisciplineOption>>
  fetchAvailableElementalDisciplines({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  });

  /// Manœuvres `class_options` (`option_type = 'manoeuvre'`) de la
  /// sous-classe [subclassId] dont `min_level <= targetLevel`, NON déjà
  /// connues de [characterId] — étape "Manœuvres" de la montée de niveau
  /// (Guerrier, Maître de guerre, voir
  /// `domain/maneuvers_known_progression.dart`). "Déjà connue" se lit sur
  /// `character_class_options.chosen_value` pour la ligne `class_features`
  /// dont `choice_type = 'manoeuvre'` — repérée par ce `choice_type` SEUL
  /// (valeur globalement unique dans toute la base à ce jour, confirmée par
  /// `regles-dnd` : aucune autre sous-classe du jeu n'a de manœuvres),
  /// jamais par [classId] ni [subclassId] : contrairement à
  /// [fetchAvailableElementalDisciplines] (qui résout sa propre ligne
  /// `class_features` via `.eq('class_id', classId)`, alors que
  /// `class_features.class_id` est NULL sur une ligne de sous-classe comme
  /// celle-ci — voir D85 du registre de dette technique,
  /// `docs/dette-technique.md`, soupçon non confirmé faute d'accès direct à
  /// la base pour cet agent), cette méthode ne dépend d'aucun filtre
  /// `class_id`/`subclass_id` pour cette résolution précise. [classId] est
  /// néanmoins conservé dans la signature pour la symétrie avec
  /// [fetchAvailableElementalDisciplines] (même forme d'appel côté
  /// `presentation/providers/level_up_provider.dart`), bien qu'il ne soit
  /// pas utilisé par cette implémentation. Noms/descriptions résolus via
  /// `translations` (`entity_type = 'class_option'`) — voir
  /// `domain/level_up_maneuver_option.dart`.
  Future<List<LevelUpManeuverOption>> fetchAvailableManeuvers({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  });

  /// Tirs arcaniques `class_options` (`option_type = 'tir_arcanique'`) de la
  /// sous-classe [subclassId] dont `min_level <= targetLevel`, NON déjà
  /// connus de [characterId] — étape "Tirs arcaniques" de la montée de
  /// niveau (Guerrier, Archer arcanique, voir
  /// `domain/arcane_shots_known_progression.dart`). Même résolution que
  /// [fetchAvailableManeuvers] (`choice_type = 'tir_arcanique'` SEUL,
  /// jamais `.eq('class_id', classId)` — `class_features.class_id` est NULL
  /// sur cette ligne de sous-classe, voir D85/D86 du registre de dette
  /// technique, `docs/dette-technique.md`). [classId] conservé dans la
  /// signature pour la symétrie avec [fetchAvailableElementalDisciplines]/
  /// [fetchAvailableManeuvers], bien qu'il ne soit pas utilisé par cette
  /// implémentation. Noms/descriptions résolus via `translations`
  /// (`entity_type = 'class_option'`) — voir
  /// `domain/level_up_arcane_shot_option.dart`.
  Future<List<LevelUpArcaneShotOption>> fetchAvailableArcaneShots({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  });

  /// Runes `class_options` (`option_type = 'rune'`) de la sous-classe
  /// [subclassId] dont `min_level <= targetLevel`, NON déjà connues de
  /// [characterId] — étape "Runes" de la montée de niveau (Guerrier,
  /// Chevalier runique, voir `domain/runes_known_progression.dart`). Même
  /// résolution que [fetchAvailableManeuvers] (`choice_type = 'rune'` SEUL,
  /// jamais `.eq('class_id', classId)`). [classId] conservé dans la
  /// signature pour la même symétrie que [fetchAvailableArcaneShots]. Noms/
  /// descriptions résolus via `translations` (`entity_type =
  /// 'class_option'`) — voir `domain/level_up_rune_option.dart`.
  ///
  /// Le filtre `min_level <= targetLevel` matérialise à lui seul la règle
  /// "2 des 6 runes n'ont `min_level = 7` qu'en PRÉREQUIS, pas en palier de
  /// gain" (voir la doc de classe de `RunesKnownProgression`) : au niveau 3
  /// seules les 4 runes `min_level = 3` sont candidates, à partir du niveau
  /// 10 (premier palier de gain après 7) les 6 le sont.
  Future<List<LevelUpRuneOption>> fetchAvailableRunes({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  });

  /// Infusions `class_options` (`option_type = 'infusion'`, `class_id` de
  /// l'Artificier, `subclass_id` NULL — aptitude de CLASSE) dont
  /// `min_level <= targetLevel`, NON déjà connues de [characterId] — étape
  /// "Infusions" de la montée de niveau (Artificier, voir
  /// `domain/infusions_known_progression.dart`). **Contrairement à**
  /// [fetchAvailableArcaneShots]/[fetchAvailableRunes]/
  /// [fetchAvailableManeuvers] (qui filtrent par `subclass_id`), cette
  /// aptitude est de classe : filtrée par [classId] (`.eq('class_id',
  /// classId)` ici valide, `class_features.class_id` est bien rempli sur
  /// une ligne de CLASSE — jamais NULL comme sur une ligne de sous-classe,
  /// voir D85/D86). "Déjà connue" se lit sur
  /// `character_class_options.chosen_value` pour la ligne `class_features`
  /// dont `choice_type = 'infusion'` (id=1296, "Infusion d'objets"),
  /// repérée par ce `choice_type` SEUL (même prudence que
  /// [fetchAvailableManeuvers], au cas où `class_id` ne serait pas fiable
  /// non plus sur cette ligne précise). Noms/descriptions/prérequis
  /// textuels (type de support d'objet) résolus via `translations`
  /// (`entity_type = 'class_option'`) et `class_options.prerequisites->>
  /// 'text'` — voir `domain/level_up_infusion_option.dart`. Ne filtre
  /// jamais sur le second compteur RAW "objets infusés simultanément" (non
  /// modélisé, voir D93 du registre de dette technique,
  /// `docs/dette-technique.md`).
  Future<List<LevelUpInfusionOption>> fetchAvailableInfusions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  });

  /// Infusions DÉJÀ connues de [characterId] (`character_class_options.
  /// chosen_value` pour la ligne `class_features.choice_type = 'infusion'`)
  /// — alimente [LevelUpStepData.knownInfusionNames]/
  /// [LevelUpStepData.canSwapInfusion] (étape "Infusions", voir la
  /// documentation de [applyLevelUp]`.infusionSwap` pour la divergence de
  /// modèle assumée, D93 du registre de dette technique,
  /// `docs/dette-technique.md`). Liste vide (jamais d'erreur) si la ligne
  /// `class_features` correspondante est introuvable — même défense que
  /// [fetchAvailableInfusions].
  Future<List<String>> fetchKnownInfusionNames({required String characterId});

  /// Options de Métamagie `class_options` (`option_type = 'metamagie'`,
  /// `class_id` de l'Ensorceleur, `subclass_id` NULL — aptitude de CLASSE)
  /// dont `min_level <= targetLevel`, NON déjà connues de [characterId] —
  /// étape "Métamagie" de la montée de niveau (voir
  /// `domain/metamagic_known_progression.dart`). Résolution de la ligne
  /// `class_features` : contrairement aux aptitudes de SOUS-classe
  /// (manœuvres/tirs arcaniques/runes), filtrée par [classId]
  /// (`.eq('class_id', classId)`, valide ici — `class_id` est bien rempli
  /// sur une ligne de classe) ET `choice_type = 'metamagie'` : 3 lignes
  /// existent en base (une par palier 3/10/17, pas une seule comme
  /// `'infusion'`), la plus basse (niveau 3) est prise comme ancre unique,
  /// réutilisée pour TOUTE écriture (nouvelles options ET échange) afin que
  /// la lecture "déjà connues" (toujours agrégée sur les 3 ids, jamais
  /// seulement l'ancre) retrouve systématiquement tout ce qui a été écrit —
  /// voir `applyLevelUp.metamagicNames`/`metamagicSwap`. Noms/descriptions/
  /// coût (purement informatif) résolus via `translations` (`entity_type =
  /// 'class_option'`) et `class_options.prerequisites->>'cost'` — voir
  /// `domain/level_up_metamagic_option.dart`.
  Future<List<LevelUpMetamagicOption>> fetchAvailableMetamagicOptions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  });

  /// Options de Métamagie DÉJÀ connues de [characterId] — alimente
  /// [LevelUpStepData.knownMetamagicNames]/[LevelUpStepData.canSwapMetamagic]
  /// (étape "Métamagie", échange RAW-exact proposé à CHAQUE niveau
  /// d'Ensorceleur, même divergence de modèle assumée que l'Artificier, D93
  /// du registre de dette technique, `docs/dette-technique.md`). Liste vide
  /// (jamais d'erreur) si aucune ligne `class_features` de ce `choice_type`
  /// n'existe pour [classId] — même défense que [fetchAvailableMetamagicOptions].
  Future<List<String>> fetchKnownMetamagicNames({
    required String characterId,
    required Object classId,
  });

  /// Options d'Ascendance draconique `class_options` (`option_type =
  /// 'ancetre_draconique'`, `class_id` NULL, `subclass_id` du Lignage
  /// draconique — aptitude de SOUS-CLASSE) — aptitude "Ancêtre draconique"
  /// (Ensorceleur, Lignage draconique, niveau 1 UNIQUEMENT, voir
  /// `domain/level_up_draconic_ancestry_option.dart`). Aucune notion de
  /// "déjà connue" (choix unique, figé à vie, jamais réoffert : ce niveau ne
  /// se représente plus une fois franchi) — contrairement aux autres
  /// catalogues de ce fichier. Contenu (`class_options`, 10 lignes
  /// attendues) pas encore peuplé au moment de l'écriture de cette méthode
  /// (script séparé de Matthias) : renvoie une liste vide tant qu'il ne
  /// l'est pas, jamais d'erreur. Noms/descriptions résolus via
  /// `translations` (`entity_type = 'class_option'`), type de dégâts extrait
  /// de `class_options.prerequisites->>'damage_type'`.
  Future<List<LevelUpDraconicAncestryOption>>
  fetchAvailableDraconicAncestryOptions({required Object subclassId});

  /// Applique une montée de niveau déjà validée par le joueur (écran
  /// "Montée de niveau", récapitulatif). Deux branches, selon
  /// [isMulticlassing] :
  /// - `false` (continuer, comportement historique) : incrémente
  ///   `character_classes.level` de la ligne dont `class_id` vaut [classId]
  ///   (identifiée explicitement, plutôt que de supposer une seule ligne —
  ///   voir le changement de comportement ci-dessous).
  /// - `true` (multiclasser) : insère une NOUVELLE ligne `character_classes`
  ///   (`character_id`, `class_id: classId`, `level: 1`, `is_primary: false`,
  ///   `hit_dice_spent: 0`) — [className] doit être le nom de CETTE nouvelle
  ///   classe. Revérifie [MulticlassPrerequisites.meetsRequirement] pour la
  ///   nouvelle classe ET pour toutes les classes déjà possédées (défense en
  ///   profondeur : l'UI filtre déjà ces options en amont, mais cette
  ///   méthode ne fait jamais confiance uniquement à l'UI pour une écriture,
  ///   même discipline que le plafond ASI à 20 ci-dessous) — lève une
  ///   [CharacterFailure] explicite si un prérequis n'est pas rempli, ou si
  ///   le personnage possède déjà cette classe.
  ///
  /// **Changement de comportement (multiclassage)** : accepte désormais un
  /// personnage avec plusieurs lignes `character_classes` — l'ancien filet de
  /// sécurité ("exactement une ligne, sinon `CharacterFailure`") a été levé.
  ///
  /// Dans les deux branches : ajoute [hpGain] à `characters.max_hp`/
  /// `current_hp`, insère une ligne `character_level_hp` (`level` = niveau
  /// TOTAL du personnage après écriture, jamais le niveau interne à une
  /// classe précise — voir `domain/level_up_apply_result.dart::LevelUpApplyResult.newLevel`,
  /// même convention), et écrit [choice] s'il est fourni (étape "Choix à
  /// faire") :
  /// - [LevelUpChoiceKind.abilityScoreImprovement] : deux variantes
  ///   mutuellement exclusives, selon [LevelUpChoiceSelection.featId] :
  ///   - `null` (répartition de caractéristiques, comportement historique) :
  ///     upsert `character_ability_scores.score` (score final = score actuel
  ///     + allocation) **et** insert `character_ability_increases` (une
  ///     ligne par caractéristique augmentée, `source: 'asi'`, `level` =
  ///     niveau interne à la classe qui progresse — jamais le niveau total)
  ///     — les deux tables doivent être écrites, voir la documentation de
  ///     [LevelUpChoiceSelection.abilityAllocations].
  ///   - non nul (don choisi en alternative à l'ASI, spec visuelle
  ///     direction-artistique section 1) : insert `character_feats`
  ///     (`character_id`, `feat_id`, `level_taken` = niveau interne à la
  ///     classe qui progresse) — ni `character_ability_scores` ni
  ///     `character_ability_increases` ne sont touchées dans ce cas.
  /// - [LevelUpChoiceKind.subclass] : `character_classes.subclass_id`,
  ///   combiné dans le même `UPDATE`/`INSERT` que `level` (sur la ligne
  ///   fraîchement créée en cas de multiclassage, pas sur la classe
  ///   primaire).
  /// - [LevelUpChoiceKind.fightingStyle]/[LevelUpChoiceKind.favoredEnemy]/
  ///   [LevelUpChoiceKind.pact] : insert `character_class_options`
  ///   (`chosen_value` = `'chaine'`/`'lame'`/`'grimoire'` pour le pacte).
  ///
  /// Recalcule aussi `character_spell_slots`, depuis zéro (upsert complet
  /// pour le nouveau niveau, jamais un delta — voir
  /// `domain/spell_slot_progression.dart::SpellSlotProgression.resolveChangesForLevelUp`
  /// et la documentation de [_upsertSpellSlots]) : calcul combiné multiclasse
  /// dès que le personnage compte 2 classes lanceuses "non-pacte" après ce
  /// niveau, sinon comportement mono-classe historique inchangé.
  ///
  /// [initialSpellIds] : sorts/cantrips nouvellement appris à écrire dans
  /// `character_spells` (`status` dérivé de [className] via
  /// `SpellcastingRules.statusFor`, `source_class_id: classId`, puis
  /// plafonné au vrai plafond RAW de sorts préparés — D79 du registre de
  /// dette technique, `docs/dette-technique.md` — voir le commentaire sur le
  /// bloc d'écriture lui-même) — déjà résolus en identifiants par l'appelant
  /// (le catalogue de sorts est déjà chargé côté écran, voir
  /// `presentation/providers/level_up_provider.dart`).
  /// **Nom conservé tel quel malgré la généralisation** (chantier "sorts
  /// connus par niveau", voir `domain/spells_known_progression.dart`) : ce
  /// paramètre couvrait à l'origine uniquement les sorts de départ d'une
  /// nouvelle classe "à sorts connus" démarrée au niveau 1
  /// (`LevelUpStepData.requiresSpellSelection`, multiclassage), il couvre
  /// désormais aussi les nouveaux sorts/cantrips appris à N'IMPORTE QUEL
  /// niveau > 1 d'une classe "à sorts connus" continuée — la mécanique
  /// d'écriture est rigoureusement identique dans les deux cas (même table,
  /// mêmes colonnes), seul l'appelant change la provenance des identifiants.
  /// Renommer aurait forcé une mise à jour mécanique des ~18 doubles de test
  /// qui implémentent cette interface pour un gain de clarté marginal — non
  /// fait, décision à valider par le chef de projet si le nom prête à
  /// confusion. Toujours vide hors de ces deux cas.
  ///
  /// Revérifiés contre les lignes ORDINAIRES ('connu'/'préparé') DÉJÀ
  /// EXISTANTES juste avant l'écriture (voir [_fetchAlreadyOrdinarySpellIds])
  /// — jamais contre une ligne 'inné' existante : décision de Matthias du
  /// 12/10/2026, symétrique de celle du 10/10/2026 sur [racialInnateSpellIds]
  /// (D43 du registre de dette technique, `docs/dette-technique.md`) — un
  /// sort déjà connu UNIQUEMENT via sa route innée (trait racial) garde
  /// malgré tout le droit à sa ligne ORDINAIRE séparée, les deux routes RAW
  /// étant indépendantes. Avant cette décision, filtrer ici contre TOUT sort
  /// déjà connu (`_fetchKnownSpellIds`, toute route confondue, retirée)
  /// produisait le même résultat que le bug D43 par un chemin différent (la
  /// ligne ordinaire n'était simplement jamais écrite).
  ///
  /// [invocationIds] : invocations occultistes nouvellement choisies à
  /// écrire dans `character_invocations` (`character_id`, `invocation_id`)
  /// — étape "Invocations" (Occultiste, voir
  /// `domain/invocations_known_progression.dart`), déjà résolues en
  /// identifiants par l'appelant. Toujours vide hors de ce cas.
  ///
  /// [elementalDisciplineNames] : disciplines élémentaires nouvellement
  /// choisies (Moine, Voie des quatre éléments, voir
  /// `domain/elemental_disciplines_known_progression.dart`), par NOM déjà
  /// résolu par l'appelant (`LevelUpElementalDisciplineOption.name`) —
  /// écrites dans `character_class_options` (`chosen_value` = ce nom, même
  /// convention texte libre que les styles de combat/ennemis jurés, jamais
  /// un identifiant à résoudre : `character_class_options` n'a pas de
  /// colonne dédiée à un FK vers `class_options`). `class_feature_id`
  /// résolu via la ligne `class_features` dont `choice_type =
  /// 'discipline_elementaire'` — repérée par ce `choice_type` SEUL (valeur
  /// globalement unique dans toute la base, confirmée par `regles-dnd`),
  /// **jamais via `.eq('class_id', classId)`** : `class_features.class_id`
  /// est NULL sur cette ligne de sous-classe, un tel filtre ne la retrouve
  /// structurellement jamais (`col = valeur` ne matche jamais NULL en
  /// PostgREST/SQL) — voir D85 du registre de dette technique,
  /// `docs/dette-technique.md`, et la documentation de
  /// [fetchAvailableElementalDisciplines]. Une seule ligne existe en base à
  /// ce jour — réutilisée pour CHAQUE palier 3/6/11/17, jamais une par
  /// palier, voir `domain/level_up_block_reason.dart`) ; `level` = niveau
  /// interne à la classe qui progresse (même convention que
  /// [LevelUpChoiceKind.fightingStyle]/[LevelUpChoiceKind.favoredEnemy]).
  /// Lève une [CharacterFailure] si aucune ligne `class_features` de ce
  /// `choice_type` n'existe en base alors que cette liste est non vide (ne
  /// devrait jamais arriver : l'appelant ne déclenche cette étape que si le
  /// personnage progresse effectivement en Moine Voie des quatre éléments).
  /// Toujours vide hors de ce cas.
  ///
  /// [maneuverNames] : manœuvres nouvellement choisies (Guerrier, Maître de
  /// guerre, voir `domain/maneuvers_known_progression.dart`), par NOM déjà
  /// résolu par l'appelant (`LevelUpManeuverOption.name`) — même convention
  /// texte libre que [elementalDisciplineNames] ci-dessus, écrites dans
  /// `character_class_options`. **Résolution du `class_feature_id` plus
  /// prudente que [elementalDisciplineNames]** : la ligne `class_features`
  /// dont `choice_type = 'manoeuvre'` est repérée SEULE (ce `choice_type`
  /// est globalement unique dans toute la base, confirmé par `regles-dnd`),
  /// jamais via `.eq('class_id', classId)` — `class_features.class_id` est
  /// NULL sur cette ligne de sous-classe (voir D85 du registre de dette
  /// technique, `docs/dette-technique.md`, même situation que
  /// `discipline_elementaire`/`sort_domaine`/`sort_mineur_bonus` : un
  /// filtre `.eq('class_id', classId)` ne la retrouverait jamais). `level` =
  /// niveau interne à la classe qui progresse (même convention que
  /// [elementalDisciplineNames]). Lève une [CharacterFailure] si aucune
  /// ligne `class_features` de ce `choice_type` n'existe en base alors que
  /// cette liste est non vide (ne devrait jamais arriver). Toujours vide
  /// hors de ce cas.
  ///
  /// [arcaneShotNames] : tirs arcaniques nouvellement choisis (Guerrier,
  /// Archer arcanique, voir `domain/arcane_shots_known_progression.dart`) et
  /// [runeNames] : runes nouvellement choisies (Guerrier, Chevalier
  /// runique, voir `domain/runes_known_progression.dart`) — même convention
  /// texte libre, même résolution du `class_feature_id` (`choice_type =
  /// 'tir_arcanique'`/`'rune'` SEUL, jamais `.eq('class_id', classId)`) et
  /// même garde défensive (`CharacterFailure` si la ligne `class_features`
  /// correspondante est introuvable alors que la liste est non vide) que
  /// [maneuverNames] ci-dessus. Toujours vides hors de ces cas.
  ///
  /// [infusionNames] : infusions nouvellement choisies (Artificier, voir
  /// `domain/infusions_known_progression.dart`), même convention texte libre
  /// — mais `class_feature_id` résolu via `choice_type = 'infusion'` SEUL
  /// (id=1296, "Infusion d'objets", aptitude de CLASSE — contrairement à
  /// [arcaneShotNames]/[runeNames]/[maneuverNames], qui sont des aptitudes
  /// de SOUS-CLASSE). Toujours vide hors de ce cas.
  ///
  /// [infusionSwap] : échange RAW-exact d'UNE infusion déjà connue contre
  /// une autre, proposé à CHAQUE niveau d'Artificier (pas seulement ceux où
  /// [infusionNames] est non vide) — **divergence de modèle assumée**, voir
  /// D93 du registre de dette technique, `docs/dette-technique.md` : seule
  /// mécanique de ce chantier ("tirs arcaniques"/"runes"/"manœuvres"/
  /// "infusions") à autoriser un échange, décision explicite de Matthias.
  /// `null` si le joueur n'échange aucune infusion ce niveau (cas normal
  /// pour la plupart des niveaux, le remplacement restant optionnel à
  /// chaque palier). Quand non nul : supprime la ligne
  /// `character_class_options` existante dont `chosen_value ==
  /// removedName` (même `class_feature_id` que [infusionNames]) puis insère
  /// une nouvelle ligne `chosen_value: addedName` au niveau interne courant
  /// — jamais un simple `UPDATE` du `chosen_value` (une ligne porte aussi
  /// `level`, celui où l'infusion a été APPRISE à l'origine : un `UPDATE`
  /// réécrirait silencieusement ce niveau d'origine sur l'infusion de
  /// remplacement). Lève une [CharacterFailure] si [removedName] n'est pas
  /// trouvé parmi les infusions déjà connues de [characterId] (ne devrait
  /// jamais arriver : l'écran ne propose que des infusions déjà connues en
  /// retrait), ou si aucune ligne `class_features` de `choice_type =
  /// 'infusion'` n'existe en base.
  ///
  /// [racialInnateSpellIds] : sorts innés raciaux (`racial_innate_spells`,
  /// lignes sans choix de lignée) devenus accessibles à ce nouveau niveau
  /// TOTAL, déjà résolus par
  /// `presentation/providers/level_up_provider.dart`
  /// (`LevelUpStepData.newRacialInnateSpells`, qui les filtre déjà contre les
  /// sorts DÉJÀ INNÉS de [characterId] — jamais contre tout sort connu,
  /// toute route confondue, depuis la décision de Matthias du 10/10/2026,
  /// cohérente avec D43 du registre de dette technique,
  /// `docs/dette-technique.md` : un sort à la fois inné et connu/préparé
  /// garde ses deux routes, voir plus bas) — contrairement à
  /// [initialSpellIds]/[invocationIds], jamais un choix du joueur : écrits
  /// avec `status: 'inné'` et `source_class_id: null` (jamais celui de
  /// [classId], qui n'a aucun rapport avec une race). Revérifiés contre
  /// `character_spells` juste avant l'écriture (même discipline défensive
  /// que [_applyAbilityScoreImprovement] pour le plafond ASI à 20), mais
  /// UNIQUEMENT contre les lignes déjà 'inné' (jamais contre une ligne
  /// ordinaire du même sort, voir [_fetchAlreadyInnateSpellIds]) : ne
  /// jamais réécrire une ligne 'inné' déjà existante (ça violerait l'index
  /// unique partiel dédié, D10), même si l'appelant s'est basé sur une
  /// lecture périmée — mais toujours écrire la ligne 'inné' même si une
  /// ligne ORDINAIRE du même sort existe déjà (D43 : les deux routes
  /// coexistent, chacune sous son propre index unique partiel, jamais en
  /// conflit l'une avec l'autre). Toujours vide hors de ce cas.
  ///
  /// [metamagicNames] : options de Métamagie nouvellement choisies
  /// (Ensorceleur, voir `domain/metamagic_known_progression.dart`), par NOM
  /// déjà résolu par l'appelant — même convention texte libre que
  /// [infusionNames]. [metamagicSwap] : échange RAW-exact d'une option déjà
  /// connue contre une autre, proposé à CHAQUE niveau d'Ensorceleur (même
  /// divergence de modèle assumée que [infusionSwap], D93 du registre de
  /// dette technique) — `class_feature_id` résolu via `.eq('class_id',
  /// classId).eq('choice_type', 'metamagie')` (aptitude de CLASSE, 3 lignes
  /// en base, la plus basse prise comme ancre unique pour toute écriture —
  /// voir [fetchAvailableMetamagicOptions]). Toujours vides/nul hors de ce
  /// cas.
  ///
  /// [expertiseSkillIds] : `skills.id` des compétences passées en Expertise
  /// (Barde/Roublard, voir `domain/expertise_known_progression.dart`) —
  /// contrairement aux autres listes de ce paramètre, n'écrit PAS
  /// `character_class_options` mais `UPDATE
  /// character_skill_proficiencies.proficiency = 'expertise'` directement
  /// (l'Expertise n'a pas de catalogue `class_options` propre, voir la
  /// documentation de classe de `domain/level_up_expertise_option.dart`) —
  /// revérifié juste avant l'écriture que chaque compétence est bien
  /// actuellement 'competente' (même discipline défensive que
  /// [_applyAbilityScoreImprovement]), lève une [CharacterFailure] sinon.
  /// [expertiseThievesToolsSubstitution] (Roublard, édition 2014
  /// UNIQUEMENT — voir `domain/expertise_known_progression.dart
  /// ::ExpertiseKnownProgression.allowsThievesToolsSubstitution` et
  /// `presentation/providers/level_up_provider.dart
  /// ::LevelUpStepData.allowsThievesToolsSubstitution` pour le gating par
  /// édition fait par l'appelant — cette méthode ne revérifie pas elle-même
  /// l'édition du personnage, elle fait confiance à l'appelant comme pour
  /// tout autre paramètre de choix) : RAW, une des 2 places d'Expertise
  /// substituée par la maîtrise des outils de voleur. L'app ne modélise
  /// aucun niveau de maîtrise pour les outils (`character_tool_proficiencies`
  /// est une simple table de présence, sans colonne `proficiency` —
  /// contrairement aux compétences) ; ce choix est donc enregistré comme un
  /// simple marqueur texte libre dans `character_class_options`
  /// (`chosen_value: 'Outils de voleur'`, `class_feature_id` résolu via
  /// `.eq('class_id', classId).eq('choice_type', 'expertise').eq('level',
  /// newClassLevel)`), sans effet sur un quelconque bonus calculé (aucun
  /// n'existe pour les outils dans l'app aujourd'hui) — décision documentée
  /// plutôt que silencieuse. `false` hors de ce cas. Réintroduit par le
  /// chantier "choix d'édition 2014/2024 par personnage" après avoir été
  /// retiré en D104 de `docs/dette-technique.md` sur la base d'une citation
  /// RAW erronée (le texte 2014 PHB autorise bien cette substitution, voir
  /// la doc de classe d'`ExpertiseKnownProgression`).
  ///
  /// [draconicAncestryDamageType] : type de dégâts choisi pour l'aptitude
  /// "Ancêtre draconique" (Ensorceleur, Lignage draconique, niveau 1 de
  /// sous-classe UNIQUEMENT, voir
  /// `domain/level_up_draconic_ancestry_option.dart`) — texte libre
  /// ('acide'/'foudre'/'froid'/'feu'/'poison'), écrit directement dans
  /// `character_class_options.chosen_value` (`class_feature_id` résolu via
  /// `.eq('choice_type', 'ancetre_draconique')` SEUL, aptitude de
  /// SOUS-CLASSE comme les manœuvres/runes — `class_id` NULL sur cette
  /// ligne) : pilote ensuite `CharacterDetail.draconicAncestryDamageType`
  /// (lu depuis `classChoices`, même mécanisme générique que
  /// `fightingStyles`). Choix figé à vie : aucune revérification "déjà
  /// choisi" ici, ce niveau ne se représente jamais une seconde fois. `null`
  /// hors de ce cas.
  ///
  /// [hpRolled] et [hpGain] sont déjà calculés par l'appelant (voir
  /// `domain/level_up_hit_points_calculator.dart`), cette méthode ne fait
  /// qu'écrire le résultat déjà calculé — même principe que [updateHp].
  ///
  /// Ne touche jamais `characters.xp` (colonne conservée en base pour la
  /// compatibilité avec DeepCore/Grimoire, voir le ticket #341, mais plus
  /// jamais lue ni écrite côté app mobile depuis le retrait du suivi XP) : la
  /// montée de niveau est désormais purement manuelle.
  ///
  /// D35 du registre de dette technique : en tout premier, avant toute
  /// lecture/écriture, synchronise la file hors ligne PV
  /// (`SupabaseCharacterRepository._blockIfPendingHpWrites`) et lève une
  /// [CharacterFailure] si un ajustement reste en attente pour
  /// [characterId] une fois cette synchronisation tentée — cette méthode
  /// relit `current_hp`/`max_hp` depuis le serveur pour y ajouter [hpGain],
  /// et ne doit jamais partir d'une valeur que la synchronisation différée
  /// réécrirait ensuite par-dessus.
  Future<LevelUpApplyResult> applyLevelUp({
    required String characterId,
    required Object classId,
    required String className,
    required bool isMulticlassing,
    required int hpRolled,
    required String hpMethod,
    required int hpGain,
    LevelUpChoiceSelection? choice,
    List<int> initialSpellIds = const [],
    List<int> invocationIds = const [],
    List<String> elementalDisciplineNames = const [],
    List<String> maneuverNames = const [],
    List<String> arcaneShotNames = const [],
    List<String> runeNames = const [],
    List<String> infusionNames = const [],
    LevelUpInfusionSwap? infusionSwap,
    List<String> metamagicNames = const [],
    LevelUpMetamagicSwap? metamagicSwap,
    List<int> expertiseSkillIds = const [],
    bool expertiseThievesToolsSubstitution = false,
    String? draconicAncestryDamageType,
    List<int> racialInnateSpellIds = const [],
  });

  /// Applique un repos (lien "Prendre un repos", onglet "Personnage" —
  /// `presentation/widgets/rest_sheet.dart`), voir [RestType] pour l'effet
  /// exact de chaque valeur :
  /// - [RestType.long] : `characters.current_hp = max_hp`,
  ///   `characters.temporary_hp = 0`, `characters.last_long_rest_at = now()`
  ///   (chantier "Notifications" —
  ///   `docs/cahier-des-charges/15-profil-parametres.md` section 3, alimente
  ///   le rappel de repos long côté backend) ; recalcule (upsert) tous les
  ///   `character_spell_slots` à partir de **toutes** les classes du
  ///   personnage (niveau de lanceur combiné multiclasse,
  ///   `SpellSlotProgression.totalsForClasses`, même règle que
  ///   [applyLevelUp]), `slots_used` toujours remis à 0 — y compris sur une
  ///   ligne existante d'un niveau de sort hors calcul, dont le total est
  ///   laissé tel quel ; réinitialise (upsert)
  ///   `character_feature_uses.uses_remaining` pour toutes les
  ///   `class_features` de **toutes** les classes du personnage
  ///   (multiclassage inclus) ET de leurs éventuelles sous-classes déjà
  ///   choisies, atteintes par leur niveau respectif, quel que soit leur
  ///   `rest_type` ; et récupère (RAW 5e) des dés de vie : la
  ///   moitié du niveau TOTAL (`max(1, totalLevel ~/ 2)`), répartie par
  ///   classe selon [hitDiceRecoveredByClassId] déjà calculé par l'appelant
  ///   (`character_classes.hit_dice_spent` décrémenté, plancher 0). Le
  ///   retour utilisateur (nombre de dés récupérés) est affiché par l'écran
  ///   appelant, pas par cette méthode. Remet aussi
  ///   à 0 `character_spells.innate_uses_spent` (sorts innés lancés sans
  ///   emplacement, voir [setInnateSpellUsesSpent]) — juste après les
  ///   emplacements de sorts et AVANT la récupération des dés de vie, seule
  ///   écriture relative du repos long : un échec de cette remise à zéro ne
  ///   laisse derrière lui que des écritures rejouables. Récupère aussi
  ///   (RAW 5e) des dés de vie, voir [hitDiceRecoveredByClassId].
  /// - [RestType.short] : réinitialise uniquement (upsert) les
  ///   `character_feature_uses` (toutes classes et sous-classes,
  ///   multiclassage inclus) dont le `rest_type` correspondant vaut
  ///   `'repos_court'`. Ne touche à
  ///   `characters.current_hp`/`character_classes.hit_dice_spent` que si
  ///   [hitDiceSpentByClassId] n'est pas vide (règle RAW 5e "dépenser un ou
  ///   plusieurs dés de vie", déjà entièrement calculée côté appelant — voir
  ///   [hitDiceSpentByClassId]/[appliedGain] ci-dessous) ; ne touche jamais
  ///   `character_spell_slots` ni `character_spells.innate_uses_spent`.
  ///
  /// [hitDiceSpentByClassId] : nombre de dés de vie dépensés à ce repos
  /// court, par `character_classes.class_id` (en chaîne, voir
  /// `domain/hit_dice_pool.dart::HitDicePool.classId`) — toujours vide pour
  /// un repos long (voir `RestSheetResult`). Chaque entrée incrémente
  /// `character_classes.hit_dice_spent` de LA ligne correspondante
  /// (plafonné à `level`, cohérent avec la contrainte SQL
  /// `hit_dice_spent <= level`), **même si [appliedGain] vaut 0** (RAW : un
  /// dé de vie dépensé reste dépensé même si le jet ne restaure aucun PV,
  /// ex. PV déjà au maximum). Déjà entièrement calculé côté appelant (le
  /// joueur choisit lui-même, pool par pool, combien de dés de CHAQUE classe
  /// il dépense — décision chef de projet du 10/10/2026, voir
  /// `presentation/widgets/rest_sheet.dart`) : cette méthode ne fait
  /// qu'écrire le résultat déjà calculé, jamais une validation RAW
  /// supplémentaire (même principe que [appliedGain] ci-dessous).
  ///
  /// [hitDiceRecoveredByClassId] : nombre de dés de vie récupérés à ce repos
  /// long, par `class_id` — toujours vide pour un repos court. Chaque
  /// entrée décrémente `character_classes.hit_dice_spent` de LA ligne
  /// correspondante (plancher 0). Déjà entièrement calculé côté appelant
  /// (`domain/hit_dice_recovery_calculator.dart` : la moitié du niveau
  /// TOTAL du personnage, au moins 1, répartie automatiquement si un seul
  /// pool a des dés dépensés ou si la récupération suffit à tout restaurer,
  /// au choix du joueur sinon) — même principe que
  /// [hitDiceSpentByClassId] : cette méthode écrit, ne recalcule jamais.
  ///
  /// [appliedGain] : delta de PV déjà calculé par l'appelant
  /// (`HitDiceSpendCalculator.appliedGain`, déjà plafonné à `max_hp` à
  /// partir de la valeur locale connue) — cette méthode ne fait qu'ajouter
  /// ce delta à la valeur *serveur* de `characters.current_hp` (jamais un
  /// `UPDATE` en valeur absolue), puis reclampe à `max_hp` par sécurité :
  /// même principe que [applyLevelUp] (`hpGain` ajouté à une lecture fraîche
  /// de `current_hp`), pour ne jamais écraser silencieusement un ajustement
  /// PV plus à jour qu'une simple réaffirmation de la valeur locale
  /// n'aurait pas vu passer. Compromis assumé identique à [applyLevelUp]
  /// (pas de RPC Postgres atomique, écritures séquentielles côté client) :
  /// la lecture de `current_hp`/`max_hp` qui alimente ce calcul est donc
  /// placée en dernier, juste avant l'`UPDATE` qui la consomme — les autres
  /// étapes internes (lecture de `character_classes`, écriture de
  /// `hit_dice_spent`) sont faites avant elle plutôt qu'après, pour réduire
  /// la fenêtre de course à un seul aller-retour réseau au lieu de
  /// plusieurs. Même discipline appliquée à la relecture de `max_hp` du
  /// repos long, bien que son écriture (`current_hp = max_hp`) soit
  /// idempotente et donc moins exposée.
  ///
  /// [className] : même rôle et même rationale que sur [applyLevelUp] (voir
  /// sa documentation) — nom de la classe **primaire**, résolu par
  /// l'appelant (`character_detail_screen.dart`), utilisé pour le recalcul
  /// de `character_spell_slots` au repos long. Les autres classes d'un
  /// personnage multiclassé sont nommées par cette méthode elle-même
  /// (`translations`), jamais par l'appelant. Ignoré pour un repos court
  /// (aucun recalcul de sorts).
  ///
  /// `character_spell_slots`/`character_feature_uses` ne sont jamais
  /// initialisées à la création de personnage (gaps pré-existants
  /// documentés) : un personnage sans aucune classe ou sans aucune ligne
  /// préexistante n'a simplement rien à réinitialiser sur ces tables,
  /// jamais une erreur. Même chose pour `hit_dice_spent`/dés de vie : une
  /// entrée de [hitDiceSpentByClassId]/[hitDiceRecoveredByClassId] dont le
  /// `class_id` ne correspond à aucune ligne `character_classes` du
  /// personnage est simplement ignorée (défensif — ne devrait jamais
  /// survenir, l'appelant construisant ces maps depuis les mêmes classes).
  ///
  /// `character_pact_slots` (magie de pacte de l'Occultiste, voir
  /// [_resetPactSlot]) : recalculée pour les DEUX types de repos
  /// (contrairement à `character_spell_slots`, repos long uniquement), et
  /// résolue depuis **toutes** les classes du personnage (l'Occultiste peut
  /// être une classe secondaire), pas seulement la primaire.
  ///
  /// Isolation cross-utilisateur : même garantie que le reste de ce
  /// fichier (vérification explicite de `characters.owner_id`, RLS en
  /// filet de sécurité).
  ///
  /// D35 du registre de dette technique : même garde-fou qu'[applyLevelUp]
  /// (voir sa documentation), appelé en tout premier avant même la
  /// vérification d'appartenance ci-dessus — **mais seulement quand cette
  /// méthode va effectivement relire/réécrire `current_hp` plus bas** : un
  /// repos long (toujours), ou un repos court avec [diceSpent] strictement
  /// positif. Un repos court avec `diceSpent == 0` ne touche jamais
  /// `current_hp`/`max_hp` (voir la branche `RestType.short` ci-dessus) et
  /// n'a donc aucune raison d'être bloqué par un ajustement PV hors ligne
  /// encore en attente pour ce personnage — bloquer ce cas dégraderait
  /// l'UX sans jamais lire de valeur périmée.
  ///
  /// Mode hors-ligne (D11 du registre de dette technique, décision chef de
  /// projet du 09/10/2026) : contrairement à [applyLevelUp] (hors périmètre
  /// de cette décision, voir D05), cette méthode rejoint [updateHp]/
  /// [castSpell]/[setInnateSpellUsesSpent]/[useClassFeature] dans une vraie
  /// mise en file. Connectivité absente -> mise en file
  /// ([PendingCharacterWriteQueue], kind [PendingCharacterWriteKind.rest],
  /// `targetId` vide — au plus un repos en attente par personnage, voir sa
  /// documentation de classe) des paramètres [type]/[className]/[diceSpent]/
  /// [appliedGain] tels quels, [WriteOutcome.queued] **sans tenter aucune
  /// lecture/écriture serveur** (donc sans déclencher le D35 ci-dessus, qui
  /// ferait un aller-retour réseau best-effort pour rien) ; connectivité
  /// présente -> exécution normale (D35 inclus) et [WriteOutcome.synced].
  /// Au retour du réseau, `PendingCharacterWriteSyncer` rejoue l'entrée en
  /// appelant exactement la même logique que le chemin en ligne
  /// (`SupabaseCharacterRepository.applyRestOnline`, voir sa documentation)
  /// — y compris le garde-fou D35, puisqu'à ce moment-là d'éventuelles
  /// écritures PV peuvent encore traîner pour le même personnage.
  ///
  /// **Limite assumée** : contrairement à [updateHp]/[castSpell]/...,
  /// un repos mis en file n'est **jamais** superposé par
  /// `fetchCharacterDetail` tant qu'il n'est pas synchronisé (voir
  /// `SupabaseCharacterRepository._withPendingWrites`) — un repos recalcule
  /// de nombreuses valeurs dérivées (emplacements de sorts, dés de vie...)
  /// qu'il faudrait sinon réimplémenter côté client pour un seul affichage
  /// hors ligne. Sans effet pratique tant que l'écran reste ouvert (son état
  /// optimiste local, `character_detail_screen.dart`, continue d'afficher le
  /// résultat attendu) ; seule une fiche fermée puis rouverte hors ligne
  /// après un repos mis en file réaffiche l'état *avant* ce repos jusqu'à sa
  /// synchronisation.
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  });

  /// Écrit les 9 colonnes texte libre de l'onglet "Histoire"
  /// (`characters.appearance_text`/`traits_text`/`ideals_text`/`bonds_text`/
  /// `flaws_text`/`backstory_text`/`allies_text`/`features_text`/
  /// `treasure_text`) en un seul `UPDATE` — sheet d'édition
  /// `presentation/widgets/character_story_edit_sheet.dart`. Contrairement à
  /// [addReward] (`UPDATE` monnaie + `INSERT` objets distincts, risque
  /// d'échec partiel documenté sur sa propre doc), les 9 colonnes ici
  /// appartiennent toutes à la même ligne `characters` : un seul appel
  /// réseau couvre tout, aucun risque d'échec partiel possible.
  ///
  /// Chaque paramètre est déjà `trim`é par l'appelant (la sheet d'édition),
  /// `null` signifiant "champ vidé par le joueur" — même convention que
  /// `AppearanceAndBackstoryStepScreen._submit` (étape 8/9 de l'assistant de
  /// création). **Écart assumé avec cette convention côté écriture réseau** :
  /// `characters.*_text` sont `not null default ''` en base (vérifié par
  /// `CharacterCreationRepository.createCharacter`, voir son commentaire —
  /// un premier essai avec une valeur `null` littérale a échoué avec "null
  /// value ... violates not-null constraint") — écrire `null` ici ferait
  /// donc échouer *chaque* sauvegarde d'un champ tout juste vidé. Cette
  /// méthode coalesce donc chaque valeur `null` vers `''` juste avant
  /// l'écriture, exactement comme `createCharacter` le fait déjà pour ces
  /// mêmes colonnes : jamais un `null` littéral envoyé à PostgREST pour ces
  /// 9 colonnes.
  ///
  /// Mode hors ligne : mêmes règles que [useInventoryItem] (jamais mise en
  /// file — `PendingCharacterWriteQueue` reste scopée à `hp`, voir la
  /// documentation de classe de `PendingCharacterWriteKind`).
  Future<WriteOutcome> updateStoryFields({
    required String characterId,
    String? appearanceText,
    String? traitsText,
    String? idealsText,
    String? bondsText,
    String? flawsText,
    String? backstoryText,
    String? alliesText,
    String? featuresText,
    String? treasureText,
  });

  /// Supprime le rattachement [characterCampaignId] (`character_campaigns`)
  /// — lien "Quitter l'histoire", carte "Aventures" de l'onglet
  /// "Personnage" (`presentation/widgets/character_adventures_card.dart`).
  ///
  /// Aucun filtre explicite sur `owner_id` ici contrairement au reste de ce
  /// fichier : `character_campaigns` n'a pas de colonne `owner_id` propre
  /// (voir `20260830100100_create_character_campaigns.sql` côté dépôt web),
  /// la RLS (`owns_character(character_id)`) est donc la seule garantie
  /// d'isolation pour cette écriture, pas un filet de sécurité redondant
  /// côté client comme ailleurs dans ce fichier.
  Future<void> leaveStory({required String characterCampaignId});
}

/// Implémentation réelle, basée sur `Supabase.instance.client`.
///
/// La table `characters` est protégée par RLS (`owner_id = auth.uid()`,
/// voir `02-modele-donnees.md`) : le filtre explicite sur `owner_id`
/// ci-dessous est donc redondant avec la policy serveur, mais gardé pour la
/// clarté de la requête (et pour ne jamais dépendre implicitement d'une
/// policy qu'on ne voit pas depuis ce dépôt).
///
/// Note : les noms de race/classe sont résolus via la table `translations`
/// (colonnes réelles `entity_type`, `entity_id`, `field_name`, `locale`,
/// `value`) plutôt que par un `select` imbriqué unique. `translations` est
/// une table
/// polymorphe (un même `entity_id` peut désigner une ligne de `races`, de
/// `classes`, etc. selon `entity_type`) : PostgREST ne peut pas déduire de
/// relation de clé étrangère pour l'embarquer automatiquement dans le
/// `select` de `characters`. On récupère donc d'abord les personnages (avec
/// leurs `race_id`/`class_id` bruts), puis on résout les noms en une requête
/// `translations` par type d'entité, filtrée sur les identifiants
/// effectivement rencontrés.
///
/// ## Cache hors-ligne de la fiche personnage ouverte ([fetchCharacterDetail])
///
/// Même stratégie "réseau d'abord, cache en secours" que
/// `SupabaseCharacterCreationRepository` (`character_creation/data/
/// character_creation_repository.dart`, voir sa doc de classe pour le
/// rationale détaillé) : [fetchCharacterDetail] regroupe toutes les lignes
/// brutes nécessaires (row `characters` principal + toutes les
/// sous-requêtes de traduction/résolution) dans un seul payload JSON, écrit
/// dans [_cache] (best-effort) après un succès réseau, puis passe ce même
/// payload par [_mapCharacterDetailPayload] — le mapper pur partagé par les
/// deux chemins (réseau et cache), jamais de logique de parsing dupliquée.
///
/// Les écritures PV encore en file (`PendingCharacterWriteQueue`) sont
/// superposées au résultat renvoyé, quel que soit le chemin (réseau ou
/// cache) — voir [_withPendingWrites]. Le cache, lui, ne contient jamais que
/// le dernier état serveur connu : outre chaque lecture réseau réussie, une
/// écriture PV confirmée par le serveur (en ligne, ou synchronisée par
/// `PendingCharacterWriteSyncer`) y reporte les colonnes qu'elle vient
/// d'écrire (`CharacterDetailCache.applyConfirmedColumns`), jamais une
/// valeur seulement mise en file.
///
/// Seule [fetchCharacterDetail] utilise ce cache (`CharacterDetailCache`) :
/// les autres méthodes de ce repository restent des appels réseau directs
/// sans repli (écritures, ou lectures hors périmètre de la fiche elle-même
/// comme [fetchLevelUpLevelData] — voir la consigne de la tâche qui a
/// introduit ce cache), à l'exception de [fetchCharacters] qui a son propre
/// cache indépendant (voir la section suivante).
///
/// **Isolation par utilisateur (décision chef de projet, non négociable)** :
/// la clé de cache est `'character_detail:$ownerId:$characterId'`, jamais
/// `'character_detail:$characterId'` seul. Contrairement aux catalogues de
/// référence (données publiques), la fiche personnage est une donnée privée
/// protégée par RLS — sans le `ownerId` dans la clé, un changement de compte
/// sur le même appareil pourrait, dans un scénario improbable mais réel (un
/// futur lien profond vers une route `characterId`, réseau indisponible à ce
/// moment précis), faire relire les données mises en cache par un *autre*
/// joueur, sans jamais repasser par la vérification RLS. Pas besoin de vider
/// le cache à la déconnexion : une clé scoped par `ownerId` suffit, un autre
/// compte ne retombe jamais sur la même entrée.
///
/// ## Cache hors-ligne de la liste des personnages ([fetchCharacters])
///
/// Même stratégie "réseau d'abord, cache en secours" que
/// [fetchCharacterDetail] ci-dessus, extension volontaire du périmètre
/// initial de ce cache (le cahier des charges, `01-architecture-technique.md`,
/// ne couvrait explicitement que la fiche d'un personnage *ouvert* — décision
/// chef de projet d'étendre ce principe à l'écran d'accueil, pour qu'il reste
/// consultable hors ligne comme n'importe quelle autre lecture de ce
/// repository). [fetchCharacters] regroupe dans un seul payload JSON les
/// lignes `characters` brutes ET les maps `raceNames`/`classNames` déjà
/// résolues (voir [CharacterListCache]) — contrairement à
/// [fetchCharacterDetail], qui met en cache les lignes `translations` brutes
/// et les reparse à chaque lecture : ici, mettre en cache les noms déjà
/// résolus évite de refaire les deux requêtes [_fetchTranslatedNames] en cas
/// de repli cache, qui échoueraient de toute façon hors ligne. Ce payload est
/// écrit dans [_cache] (best-effort) après un succès réseau, puis passé par
/// [_mapCharacterListPayload] — le mapper pur partagé par les deux chemins
/// (réseau et cache), qui délègue lui-même à [CharacterRowMapper.toSummary]/
/// [CharacterListSorter.sort], jamais de logique de parsing dupliquée.
///
/// Cache indépendant de celui de [fetchCharacterDetail] : clé de préfixe
/// différent (`'character_list:$ownerId'`, voir [CharacterListCache.keyFor]),
/// même isolation par `ownerId` et même absence d'historique/d'expiration.
class SupabaseCharacterRepository implements CharacterRepository {
  /// [_pendingWrites]/[_connectivityChecker] requis explicitement (pas de
  /// valeur par défaut fabriquée en interne) : même philosophie que le reste
  /// de ce dépôt ("échouer/exiger explicitement plutôt que deviner", voir
  /// par ex. `_requireOwnerId`/`_applyAbilityScoreImprovement`) — et
  /// nécessaire en pratique pour les tests, qui doivent pouvoir injecter un
  /// [ConnectivityChecker] factice sans jamais toucher au canal de
  /// plateforme réel de `connectivity_plus` (indisponible dans `flutter
  /// test`).
  SupabaseCharacterRepository(
    this._client,
    this._cache,
    this._pendingWrites,
    this._connectivityChecker, {
    SyncStateStore? syncState,
    // ignore: prefer_initializing_formals -- paramètre nommé public.
  }) : _syncState = syncState;

  final SupabaseClient _client;
  final ReferenceDataCache _cache;
  final PendingCharacterWriteQueue _pendingWrites;
  final ConnectivityChecker _connectivityChecker;

  /// Date de dernière synchro réussie (T2 du chantier hors-ligne) : mise à jour
  /// après chaque lecture serveur réussie de la liste/fiche. Optionnelle.
  final SyncStateStore? _syncState;

  /// Clé, forme et correction ciblée de l'entrée de cache de la fiche — voir
  /// [CharacterDetailCache].
  late final CharacterDetailCache _detailCache = CharacterDetailCache(_cache);

  /// Construit à partir des dépendances déjà injectées ci-dessus (même
  /// principe que [_detailCache]) plutôt qu'un paramètre de constructeur
  /// supplémentaire : [PendingCharacterWriteSyncer] ne prend en entrée que
  /// [_client]/[_pendingWrites]/[_cache]/`this` (voir ci-dessous, D11), tous
  /// déjà présents ici — pas de nouvelle dépendance réelle à faire exiger
  /// explicitement par les ~60 sites de construction de test de cette classe
  /// pour un simple réassemblage d'objets déjà disponibles. `this` est
  /// passable sans risque dans un initialiseur `late final` : il n'est
  /// utilisé par [PendingCharacterWriteSyncer] qu'au moment où [sync] est
  /// effectivement appelée (pour rejouer un repos mis en file, voir
  /// [applyRestOnline]), bien après la fin de ce constructeur.
  ///
  /// Instance distincte de celle construite par
  /// `character_providers.dart::pendingCharacterWriteSyncerProvider`, mais
  /// sans conséquence : [PendingCharacterWriteSyncer] lui-même n'a aucun état
  /// mutable propre (le verrouillage anti-concurrence D33 vit dans
  /// [_pendingWrites], toujours la même instance partagée entre
  /// `SupabaseCharacterRepository` et le coordinateur de synchro — voir les
  /// providers `keepAlive` de `cache_providers.dart`) ; les deux instances se
  /// comportent donc de façon strictement identique vis-à-vis de la même
  /// file, y compris la nouvelle instance de `SupabaseCharacterRepository`
  /// que `pendingCharacterWriteSyncerProvider` construit pour son propre
  /// `this` (voir la doc de classe de [PendingCharacterWriteSyncer]).
  late final PendingCharacterWriteSyncer _pendingWriteSyncer =
      PendingCharacterWriteSyncer(_client, _pendingWrites, _cache, this);

  /// Kinds couverts par le garde-fou D35 ci-dessous — volontairement
  /// restreint à `hp`, voir [_blockIfPendingHpWrites] pour le
  /// rationale complet (deadlock corrigé en revue QA, D11).
  static const _hpKinds = {PendingCharacterWriteKind.hp};

  /// D35 du registre de dette technique : avant [applyRest]/[applyLevelUp],
  /// qui relisent toutes deux `characters.current_hp`/`max_hp` depuis le
  /// serveur pour y appliquer un delta, force d'abord la synchronisation
  /// (best-effort, voir [PendingCharacterWriteSyncer.sync]) de tout
  /// ajustement PV encore en file pour CE personnage — sans cela, ces deux
  /// opérations partiraient d'une valeur serveur périmée, que la
  /// synchronisation différée réécrirait ensuite par-dessus avec une valeur
  /// elle-même périmée après coup.
  ///
  /// **Restreint explicitement à `hp`** (`onlyKinds: _hpKinds`, et
  /// même filtre appliqué à la relecture [stillPending] ci-dessous) —
  /// jusqu'à D11 (09/10/2026), `PendingCharacterWriteKind` ne contenait que
  /// `hp`, donc cette restriction était vraie par construction sans
  /// avoir besoin d'être explicite. Depuis que `spellSlot`/`innateSpell`/
  /// `classFeature`/`rest` existent, l'absence de ce filtre causait deux
  /// défauts trouvés en revue QA :
  /// 1. **Deadlock** : [applyRestOnline] (appelée par [applyRest] en ligne
  ///    ET par `PendingCharacterWriteSyncer.sync` pour rejouer un repos mis
  ///    en file) applique ce garde-fou en tout premier pour un repos long
  ///    (ou `appliedGain > 0`). Un `sync()` NON filtré, appelé DEPUIS
  ///    L'INTÉRIEUR du rejeu d'une entrée `rest` déjà tenue par
  ///    `PendingCharacterWriteQueue.runExclusive(characterId, rest, '')`,
  ///    retenterait cette même clé (l'entrée `rest` est toujours en file à
  ///    ce stade, retirée seulement après le succès d'[applyRestOnline]) —
  ///    attente circulaire sur le verrou en mémoire, jamais résolue. Le
  ///    filtrer sur `hp` élimine cette ré-entrée : la synchronisation
  ///    imbriquée ne retente plus jamais la clé `rest`/`spellSlot`/
  ///    `innateSpell`/`classFeature` déjà tenue par l'appelant englobant.
  /// 2. **Message trompeur** : sans ce filtre, une entrée `classFeature` (ou
  ///    toute autre) encore en file pour CE personnage (ex. resynchro en
  ///    échec transitoire) faisait échouer [applyRest]/[applyLevelUp] avec
  ///    le message « Des ajustements de PV sont encore en attente... »
  ///    même quand aucun PV n'était en cause.
  ///
  /// [PendingCharacterWriteSyncer.sync] est best-effort sur TOUT le compte,
  /// jamais garanti d'avoir vidé les entrées de [characterId] précisément
  /// (vraiment hors ligne, ou refus non rejouable pas encore abandonné D34) :
  /// une fois la synchronisation tentée, revérifie donc explicitement
  /// [PendingCharacterWriteQueue.forCharacter] pour CE personnage — s'il y
  /// reste une entrée `hp`, bloque l'opération avec une
  /// [CharacterFailure] explicite plutôt que de continuer sur une valeur
  /// potentiellement périmée. [applyRest]/[applyLevelUp] sont déjà des
  /// opérations en ligne uniquement (aucun repli hors ligne existant avant
  /// D11, et [applyLevelUp] reste hors périmètre de cette extension, voir
  /// D05) : ce garde-fou rend simplement leur contrat plus strict pour
  /// `hp`, il ne le change pas.
  ///
  /// Appelée en tout début de chaque méthode, avant toute lecture/écriture —
  /// y compris avant la vérification d'appartenance du personnage, qui suit
  /// de toute façon normalement derrière (`CharacterFailure` sinon).
  Future<void> _blockIfPendingHpWrites({
    required String ownerId,
    required String characterId,
  }) async {
    await _pendingWriteSyncer.sync(onlyKinds: _hpKinds);

    final stillPending = await _pendingWrites.forCharacter(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (stillPending.any((write) => _hpKinds.contains(write.kind))) {
      throw const CharacterFailure(
        'Des ajustements de PV sont encore en attente de '
        'synchronisation — réessayez une fois la connexion rétablie.',
      );
    }
  }

  @override
  Future<List<CharacterSummary>> fetchCharacters() async {
    final ownerId = _requireOwnerId();
    // Scopée par ownerId — voir la documentation de classe ("Cache
    // hors-ligne de la liste des personnages").
    final cacheKey = CharacterListCache.keyFor(ownerId: ownerId);
    final cacheGeneration = _cache.clearGeneration;

    // Hors ligne déclaré (aucune interface réseau) : cartes du cache tout de
    // suite, sans attendre l'échec/délai de la requête réseau (V5-4). Sans
    // cache, on retombe sur la tentative réseau (erreur habituelle).
    if (!await _hasConnectionSafe()) {
      final cached = await _mappedFromCache(cacheKey, _mapCharacterListPayload);
      if (cached != null) {
        return _withPendingHp(cached, ownerId: ownerId);
      }
    }

    try {
      // Indices de FK : voir `_loadCharacterDetail` ci-dessous (#411).
      final characterRows = await _client
          .from('characters')
          .select('''
            id,
            name,
            portrait_url,
            is_dead,
            is_archived,
            race_id,
            current_hp,
            max_hp,
            armor_class_bonus,
            character_classes(class_id, subclass_id, level, is_primary),
            character_ability_scores(ability_id, score),
            character_class_options!character_class_options_character_id_fkey(id, class_feature_id, class_option_id, chosen_value),
            character_infused_items(character_class_option_id, inventory_id),
            character_inventory!character_inventory_character_id_fkey(
              id, item_id, quantity, equipped, is_attuned,
              custom_kind, custom_magic_bonus, custom_ac_base, custom_armor_category,
              custom_weight, custom_requires_attunement, custom_weapon_category,
              custom_weapon_range, price_override_amount, price_override_currency,
              items(
                category, requires_attunement, ac_bonus, ac_bonus_kind,
                armor_properties(ac_base, ac_dex_bonus, slot)
              )
            )
          ''')
          .eq('owner_id', ownerId)
          .order('created_at');

      final raceIds = CharacterRowMapper.collectRaceIds(characterRows);
      final classIds = CharacterRowMapper.collectClassIds(characterRows);

      final raceNames = await _fetchTranslatedNames(
        entityType: 'race',
        entityIds: raceIds,
      );
      final classNames = await _fetchTranslatedNames(
        entityType: 'class',
        entityIds: classIds,
      );

      // Pour la CA de la carte (P18) : Résilience draconique / Défense.
      final subclassNames = await _fetchTranslatedNames(
        entityType: 'subclass',
        entityIds: CharacterRowMapper.collectSubclassIds(characterRows),
      );
      final classFeatureNames = await _fetchTranslatedNames(
        entityType: 'class_feature',
        entityIds: CharacterRowMapper.collectClassFeatureIds(characterRows),
      );

      final payload = <String, dynamic>{
        CharacterListCache.characterRowsKey: characterRows,
        CharacterListCache.raceNamesKey: raceNames,
        CharacterListCache.classNamesKey: classNames,
        CharacterListCache.subclassNamesKey: subclassNames,
        CharacterListCache.classFeatureNamesKey: classFeatureNames,
      };
      // Jamais d'écriture si le compte a changé ou si le cache a été purgé
      // pendant les requêtes ci-dessus (D31, voir fetchCharacterDetail).
      final stillSameSession = await _writeAccountCacheGuarded(
        cacheKey,
        payload,
        ownerId: ownerId,
        generation: cacheGeneration,
      );
      if (stillSameSession) {
        unawaited(_syncState?.markSuccess(ownerId));
      }
      return _mapCharacterListPayload(payload);
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(cacheKey, _mapCharacterListPayload);
      if (cached != null) {
        return _withPendingHp(cached, ownerId: ownerId);
      }
      throw mapCharacterError(error);
    } catch (_) {
      final cached = await _mappedFromCache(cacheKey, _mapCharacterListPayload);
      if (cached != null) {
        return _withPendingHp(cached, ownerId: ownerId);
      }
      throw mapUnknownCharacterError();
    }
  }

  /// Hors ligne (repli cache de [fetchCharacters]) : superpose les écritures
  /// PV encore en file (`PendingCharacterWriteKind.hp`, dernière valeur
  /// gagnante) aux PV de la carte (P18), comme [_withPendingWrites] pour la
  /// fiche. Best-effort : une lecture de file en échec laisse les valeurs du
  /// cache. Une carte sans PV connus (ancien cache) n'est jamais touchée.
  Future<List<CharacterSummary>> _withPendingHp(
    List<CharacterSummary> summaries, {
    required String ownerId,
  }) async {
    try {
      final pending = await _pendingWrites.allForOwner(ownerId);
      final hpByCharacter = <String, int>{
        for (final write in pending)
          if (write.kind == PendingCharacterWriteKind.hp &&
              write.payload['currentHp'] is num)
            write.characterId: (write.payload['currentHp'] as num).toInt(),
      };
      if (hpByCharacter.isEmpty) return summaries;
      return [
        for (final summary in summaries)
          if (hpByCharacter[summary.id] != null && summary.maxHp != null)
            summary.copyWith(currentHp: hpByCharacter[summary.id])
          else
            summary,
      ];
    } catch (_) {
      return summaries;
    }
  }

  @override
  Future<CharacterDetail> fetchCharacterDetail(String characterId) =>
      _loadCharacterDetail(characterId);

  /// Préchargement en arrière-plan de la fiche (V5-5, voir
  /// `CharacterDetailPrefetcher`) : même lecture que [fetchCharacterDetail],
  /// mais le cache n'est écrit que si, au moment de l'écriture, aucune
  /// écriture n'est en attente pour ce personnage et si personne d'autre (ex.
  /// ouverture manuelle de la fiche) n'a écrit le cache depuis le départ.
  /// Sinon, le cache — base de la détection de modification concurrente
  /// (F19/D178) — serait remplacé par un état serveur d'avant l'écriture.
  Future<void> prefetchCharacterDetail(String characterId) async {
    // Tronqué à la seconde : `cachedAt` est stocké à la seconde par drift.
    final now = DateTime.now();
    final startedAt = DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
      now.minute,
      now.second,
    );
    await _loadCharacterDetail(
      characterId,
      mayWriteCache: (ownerId) async {
        try {
          final pending = await _pendingWrites.forCharacter(
            ownerId: ownerId,
            characterId: characterId,
          );
          if (pending.isNotEmpty) return false;
          final cachedAt = await _cache.cachedAt(
            CharacterDetailCache.keyFor(
              ownerId: ownerId,
              characterId: characterId,
            ),
          );
          return cachedAt == null || cachedAt.isBefore(startedAt);
        } catch (_) {
          return false;
        }
      },
    );
  }

  Future<CharacterDetail> _loadCharacterDetail(
    String characterId, {
    Future<bool> Function(String ownerId)? mayWriteCache,
  }) async {
    final ownerId = _requireOwnerId();
    final cacheGeneration = _cache.clearGeneration;
    // Scopée par ownerId — voir la documentation de classe
    // ("Isolation par utilisateur").
    final cacheKey = CharacterDetailCache.keyFor(
      ownerId: ownerId,
      characterId: characterId,
    );

    // Hors ligne déclaré (aucune interface réseau) : cache + écritures en
    // attente directement, sans tenter le réseau. Sans ce court-circuit, la
    // relecture qui suit chaque écriture mise en file attendait l'échec de la
    // requête (jusqu'à 15 s, `TimeoutHttpClient`, quand le DNS ne répond pas)
    // et l'onglet « Sac » restait verrouillé (`_isWritingInventory`) pendant
    // ce temps. Sans cache, on retombe sur le chemin réseau habituel.
    if (!await _connectivityChecker.hasConnection()) {
      final cached = await _mappedFromCache(
        cacheKey,
        _mapCharacterDetailPayload,
      );
      if (cached != null) {
        return _withPendingWrites(
          cached,
          ownerId: ownerId,
          characterId: characterId,
        );
      }
    }

    try {
      // Indices de FK `!..._character_id_fkey` (ticket Nexus #411).
      // PostgREST ne voit une table comme jonction plusieurs-à-plusieurs que
      // si ses deux FK font partie de sa clé primaire : c'est le cas de
      // `character_magical_tinkering_properties` (PK `(character_id,
      // inventory_item_id)`), qui rend `characters` -> `character_inventory`
      // ambigu (PGRST201) sans indice. `character_infused_items` a une PK
      // `id` et ne rend PAS `character_class_options` ambigu : son indice est
      // posé par précaution. Rappel d'une ligne dans les autres selects
      // concernés (`fetchCharacters`, `GroupRepository`,
      // `CharacterEditRepository`).
      final row = await _client
          .from('characters')
          .select('''
            id,
            name,
            edition,
            portrait_url,
            current_hp,
            max_hp,
            temporary_hp,
            is_dead,
            is_archived,
            inspiration,
            conditions,
            armor_class_bonus,
            active_weapon_slot,
            share_token,
            race_id,
            subrace_id,
            lineage_id,
            race_custom_text,
            background_id,
            background_custom_text,
            alignment_id,
            sexe,
            age,
            height,
            weight,
            eyes,
            skin,
            hair,
            currency_gp,
            currency_pp,
            currency_ep,
            currency_sp,
            currency_cp,
            appearance_text,
            traits_text,
            ideals_text,
            bonds_text,
            flaws_text,
            backstory_text,
            allies_text,
            features_text,
            treasure_text,
            character_classes(class_id, subclass_id, level, is_primary, hit_dice_spent, classes(saving_throw_proficiencies, hit_die, armor_proficiencies, weapon_proficiencies)),
            character_ability_scores(ability_id, score),
            character_skill_proficiencies(skill_id, proficiency),
            character_tool_proficiencies(tool_id, custom_text),
            character_languages(language_id),
            character_spells(spell_id, status, source_class_id, innate_uses_spent),
            character_spell_slots(slot_level, slots_total, slots_used),
            character_pact_slots(slot_level, slots_total, slots_used),
            character_feature_uses(class_feature_id, uses_remaining),
            character_magical_tinkering_properties(inventory_item_id, created_at),
            character_class_options!character_class_options_character_id_fkey(id, class_feature_id, class_option_id, level, chosen_value),
            character_infused_items(character_class_option_id, inventory_id),
            character_race_choices(kind, skill_id, tool_id),
            character_invocations(invocation_id),
            character_feats(feat_id, level_taken),
            character_feat_uses(feat_id, uses_remaining),
            character_race_trait_uses(race_trait_limited_use_id, uses_remaining),
            character_inventory!character_inventory_character_id_fkey(
              id, item_id, custom_name, quantity, equipped, weapon_slot, is_attuned, notes,
              custom_description, custom_damage_dice, custom_damage_type, custom_properties,
              custom_kind, custom_magic_bonus, custom_ac_base, custom_armor_category,
              custom_weight, custom_requires_attunement, custom_weapon_category,
              custom_weapon_range, price_override_amount, price_override_currency,
              items(
                category, weight, cost, rarity, requires_attunement, consumable,
                ac_bonus, ac_bonus_kind, is_wearable_accessory,
                weapon_properties(damage_dice, damage_type, properties, range, weapon_category),
                armor_properties(ac_base, ac_dex_bonus, strength_requirement, stealth_disadvantage, slot)
              )
            ),
            character_campaigns(id, story_id, stories(title, cover_image_path, gm_display_name:stories_gm_display_name)),
            character_photos(id, url, created_at),
            character_journal_entries(id, body, created_at)
          ''')
          .eq('id', characterId)
          .eq('owner_id', ownerId)
          .maybeSingle();

      if (row == null) {
        throw const CharacterFailure(
          'Personnage introuvable.',
          code: CharacterErrorCode.characterNotFound,
        );
      }

      final payload = await _buildCharacterDetailPayload(row);
      // Le cache garde l'état serveur brut : les écritures en attente ne
      // sont superposées qu'au résultat renvoyé (voir [_withPendingWrites]).
      //
      // Jamais d'écriture si le compte a changé ou si le cache a été purgé
      // (déconnexion, suppression de compte, D31) pendant les 10 à 23
      // requêtes ci-dessus : la fiche complète du compte parti survivrait
      // sinon à la purge.
      final stillSameSession = await _writeAccountCacheGuarded(
        cacheKey,
        payload,
        ownerId: ownerId,
        generation: cacheGeneration,
        precondition: mayWriteCache == null
            ? null
            : () => mayWriteCache(ownerId),
      );
      if (stillSameSession) {
        unawaited(_syncState?.markSuccess(ownerId));
      }
      return await _withPendingWrites(
        _mapCharacterDetailPayload(payload),
        ownerId: ownerId,
        characterId: characterId,
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      final cached = await _mappedFromCache(
        cacheKey,
        _mapCharacterDetailPayload,
      );
      if (cached != null) {
        return _withPendingWrites(
          cached,
          ownerId: ownerId,
          characterId: characterId,
        );
      }
      throw mapCharacterError(error);
    } catch (_) {
      final cached = await _mappedFromCache(
        cacheKey,
        _mapCharacterDetailPayload,
      );
      if (cached != null) {
        return _withPendingWrites(
          cached,
          ownerId: ownerId,
          characterId: characterId,
        );
      }
      // Hors ligne et rien en cache (V5-5) : « Impossible de contacter le
      // serveur » serait trompeur, le bandeau hors ligne étant déjà affiché.
      if (!await _hasConnectionSafe()) {
        throw const CharacterFailure(
          "Cette fiche n'a jamais été ouverte sur cet appareil. Elle sera "
          'disponible hors ligne après une première ouverture en ligne.',
          code: CharacterErrorCode.detailNotCachedOffline,
        );
      }
      throw mapUnknownCharacterError();
    }
  }

  /// [ConnectivityChecker.hasConnection] sans jamais lever : une erreur du
  /// canal de plateforme est traitée comme « en ligne » (jamais un faux
  /// hors-ligne).
  Future<bool> _hasConnectionSafe() async {
    try {
      return await _connectivityChecker.hasConnection();
    } catch (_) {
      return true;
    }
  }

  /// Superpose à [detail] (fiche relue du serveur ou du cache) les écritures
  /// encore en attente de synchronisation pour ce personnage et ce compte
  /// (`PendingCharacterWriteQueue.forCharacter`) : tant qu'une écriture mise
  /// en file n'est pas partie, la fiche renvoyée doit refléter cette
  /// écriture, pas la valeur serveur/cache qu'elle va remplacer.
  ///
  /// Sans cette superposition, une fiche fermée puis rouverte hors ligne
  /// réaffichait les PV d'avant l'ajustement ; l'ajustement suivant,
  /// calculé par l'écran en valeur absolue à partir de cette base périmée,
  /// remplaçait l'entrée en file et le premier ajustement était perdu sans
  /// message (voir `character_repository_pending_writes_test.dart`). Même
  /// perte en ligne, si la fiche était relue après le retour du réseau mais
  /// avant que la synchronisation n'ait abouti.
  ///
  /// Depuis D11 (09/10/2026), couvre aussi [PendingCharacterWriteKind
  /// .spellSlot]/[PendingCharacterWriteKind.innateSpell]/
  /// [PendingCharacterWriteKind.classFeature] — même rationale, appliquée à
  /// l'entrée du tableau/de la liste correspondante plutôt qu'à un champ
  /// scalaire de [detail] directement. Une entrée dont la cible
  /// (niveau d'emplacement, sort, aptitude) n'existe plus dans [detail] est
  /// silencieusement ignorée (ex. sort retiré depuis un autre appareil) :
  /// rien à superposer, jamais une erreur.
  ///
  /// **Exception** : [PendingCharacterWriteKind.rest] n'est volontairement
  /// JAMAIS superposée ici (voir la doc de classe de
  /// [PendingCharacterWriteKind]) — reproduire côté client tout ce qu'un
  /// repos recalcule sur le serveur (emplacements de sorts, dés de vie,
  /// aptitudes...) dupliquerait une grande partie de
  /// [SupabaseCharacterRepository.applyRestOnline] pour un gain cantonné au
  /// cas déjà couvert par l'état optimiste local de l'écran
  /// (`character_detail_screen.dart`, tant qu'il reste monté) : une fiche
  /// fermée puis rouverte hors ligne après un repos mis en file continue
  /// d'afficher l'état *avant* ce repos jusqu'à sa synchronisation — limite
  /// assumée, documentée sur `CharacterRepository.applyRest`.
  ///
  /// La file reste la seule source des écritures en attente : le cache de
  /// la fiche n'est jamais modifié ici. Une fois la synchronisation réussie,
  /// l'entrée disparaît de la file et le serveur porte exactement la valeur
  /// qui était superposée — la fiche relue ne change donc pas. Si la
  /// synchronisation échoue, l'entrée reste et continue d'être superposée.
  ///
  /// Limite assumée (comportement de synchronisation inchangé) : aucune
  /// résolution de conflit. Si le personnage a été modifié entre-temps
  /// depuis un autre appareil, la valeur en file masque la valeur serveur à
  /// l'affichage puis l'écrase à la synchronisation ("dernière écriture
  /// gagne") ; les champs sans entrée en file gardent leur valeur serveur.
  ///
  /// Lecture locale uniquement (aucune requête réseau), best-effort : une
  /// lecture de file en échec ou un payload illisible ne doit jamais
  /// empêcher d'afficher la fiche — [detail] est alors renvoyé tel quel.
  Future<CharacterDetail> _withPendingWrites(
    CharacterDetail detail, {
    required String ownerId,
    required String characterId,
  }) async {
    try {
      final pending = await _pendingWrites.forCharacter(
        ownerId: ownerId,
        characterId: characterId,
      );
      var result = detail;
      // T5b-2 : un ajout d'objet du catalogue en file est superposé avec ses
      // données complètes, lues dans le cache du catalogue (local, une seule
      // lecture, seulement si au moins un tel ajout est en file).
      final needsCatalog = pending.any(
        (write) =>
            write.kind == PendingCharacterWriteKind.inventoryItem &&
            write.payload[InventoryItemPayloadKeys.itemId] != null,
      );
      final catalog = needsCatalog
          ? await InventoryCatalogCache.read(_cache)
          : null;
      for (final write in pending) {
        switch (write.kind) {
          case PendingCharacterWriteKind.hp:
            final currentHp = write.payload['currentHp'];
            final temporaryHp = write.payload['temporaryHp'];
            if (currentHp is num && temporaryHp is num) {
              result = result.copyWith(
                currentHp: currentHp.toInt(),
                temporaryHp: temporaryHp.toInt(),
              );
            }
          case PendingCharacterWriteKind.spellSlot:
            final slotLevel = write.payload['slotLevel'];
            final slotsUsed = write.payload['slotsUsed'];
            final isPactSlot = write.payload['isPactSlot'] == true;
            if (slotLevel is! num || slotsUsed is! num) break;
            if (isPactSlot) {
              final pact = result.pactSpellSlot;
              if (pact != null && pact.level == slotLevel.toInt()) {
                result = result.copyWith(
                  pactSpellSlot: CharacterSpellSlot(
                    level: pact.level,
                    total: pact.total,
                    used: slotsUsed.toInt(),
                    isPact: true,
                  ),
                );
              }
            } else {
              result = result.copyWith(
                spellSlots: [
                  for (final slot in result.spellSlots)
                    if (slot.level == slotLevel.toInt())
                      CharacterSpellSlot(
                        level: slot.level,
                        total: slot.total,
                        used: slotsUsed.toInt(),
                      )
                    else
                      slot,
                ],
              );
            }
          case PendingCharacterWriteKind.innateSpell:
            final spellId = write.payload['spellId'];
            final usesSpent = write.payload['usesSpent'];
            if (spellId is! num || usesSpent is! num) break;
            result = result.copyWith(
              spells: [
                for (final spell in result.spells)
                  if (spell.id == spellId.toInt())
                    spell.copyWithInnateUsesSpent(usesSpent.toInt())
                  else
                    spell,
              ],
            );
          case PendingCharacterWriteKind.classFeature:
            final classFeatureId = write.payload['classFeatureId'];
            final usesRemaining = write.payload['usesRemaining'];
            if (classFeatureId is! num || usesRemaining is! num) break;
            result = result.copyWith(
              classFeatures: [
                for (final feature in result.classFeatures)
                  // Un palier masqué compte aussi : il a pu être dépensé
                  // hors ligne avant le passage de niveau (ticket #444).
                  feature.copyWithTierUses(
                    classFeatureId.toInt(),
                    usesRemaining.toInt(),
                  ),
              ],
            );
          case PendingCharacterWriteKind.feat:
            // Ticket Project #7 #372 : `copyWithUsesRemaining`, et non une
            // reconstruction manuelle de [CharacterFeatSummary] qui perdrait
            // tout champ ajouté après coup.
            final featId = write.payload['featId'];
            final featUsesRemaining = write.payload['usesRemaining'];
            if (featId is! num || featUsesRemaining is! num) break;
            result = result.copyWith(
              feats: [
                for (final feat in result.feats)
                  if (feat.id == featId.toInt())
                    feat.copyWithUsesRemaining(featUsesRemaining.toInt())
                  else
                    feat,
              ],
            );
          case PendingCharacterWriteKind.raceTrait:
            // Ticket Project #7 #373 : même principe EXACT que
            // [PendingCharacterWriteKind.feat] ci-dessus, pour les traits
            // raciaux à usage limité.
            final raceTraitLimitedUseId =
                write.payload['raceTraitLimitedUseId'];
            final raceTraitUsesRemaining = write.payload['usesRemaining'];
            if (raceTraitLimitedUseId is! num ||
                raceTraitUsesRemaining is! num) {
              break;
            }
            result = result.copyWith(
              racialTraits: [
                for (final trait in result.racialTraits)
                  if (trait.id == raceTraitLimitedUseId.toInt())
                    trait.copyWithUsesRemaining(raceTraitUsesRemaining.toInt())
                  else
                    trait,
              ],
            );
          case PendingCharacterWriteKind.currency:
            final totals = validCurrencyTotals(write.payload['totals']);
            if (totals == null) break;
            result = result.copyWith(
              currencyPp: totals['currency_pp'] ?? result.currencyPp,
              currencyGp: totals['currency_gp'] ?? result.currencyGp,
              currencyEp: totals['currency_ep'] ?? result.currencyEp,
              currencySp: totals['currency_sp'] ?? result.currencySp,
              currencyCp: totals['currency_cp'] ?? result.currencyCp,
            );
          case PendingCharacterWriteKind.conditions:
            // P6b : tableau complet de clés (dernière écriture gagnante),
            // clés inconnues préservées comprises.
            final raw = write.payload['conditions'];
            if (raw is! List) break;
            result = result.copyWith(
              conditions: ConditionType.parse(raw),
              unknownConditionKeys: ConditionType.unknownKeys(raw),
            );
          case PendingCharacterWriteKind.spellState:
            // T5a : préparé du sort `targetId`. Les dérivés (nombre de
            // sorts préparés, quota par classe) sont des getters de
            // [CharacterDetail] : ils suivent cet état effectif.
            final spellId = parseSpellTargetId(write.targetId);
            final patch = parseSpellStatePayload(write.payload);
            if (spellId == null || patch == null) break;
            result = result.copyWith(
              spells: [
                for (final spell in result.spells)
                  if (spell.id == spellId)
                    spell.copyWithPendingState(prepared: patch.prepared)
                  else
                    spell,
              ],
            );
          case PendingCharacterWriteKind.inventoryState:
            // T5a : équipé/set d'arme/harmonisé/surcharge de prix de l'objet
            // `targetId` (CA, nombre d'objets harmonisés : getters dérivés de
            // l'inventaire).
            final patch = parseInventoryStatePayload(write.payload);
            if (!isValidInventoryTargetId(write.targetId) || patch == null) {
              break;
            }
            result = result.copyWith(
              inventory: [
                for (final item in result.inventory)
                  if (item.id == write.targetId)
                    item.copyWithPendingState(
                      equipped: patch.equipped,
                      changeWeaponSlot: patch.hasWeaponSlot,
                      weaponSlot: patch.weaponSlot,
                      isAttuned: patch.attuned,
                      changePriceOverride: patch.hasPriceOverride,
                      priceOverrideAmount: patch.priceOverrideAmount,
                      priceOverrideCurrency: patch.priceOverrideCurrency,
                    )
                  else
                    item,
              ],
            );
          case PendingCharacterWriteKind.characterFlags:
            final patch = parseCharacterFlagsPayload(write.payload);
            if (patch == null) break;
            result = result.copyWith(
              inspiration: patch.inspiration ?? result.inspiration,
              armorClassBonus: patch.armorClassBonus ?? result.armorClassBonus,
              activeWeaponSlot:
                  patch.activeWeaponSlot ?? result.activeWeaponSlot,
            );
          case PendingCharacterWriteKind.journalEntry:
            // T4 : ajouts, modifications et suppressions du journal. Les
            // entrées restent triées de la plus récente à la plus ancienne
            // (comme `CharacterDetailRowMapper.parseJournalEntries`).
            final journalWrite = parseJournalPayload(write.payload);
            if (journalWrite == null ||
                !isValidJournalTargetId(write.targetId)) {
              break;
            }
            result = result.copyWith(
              journalEntries: _superposeJournalWrite(
                result.journalEntries,
                write.targetId,
                journalWrite,
              ),
            );
          case PendingCharacterWriteKind.inventoryItem:
            // T5b-1 : ajouts d'objets personnalisés (ligne complète, état
            // initial compris) et retraits (tombstones). Poids total,
            // harmonisés, CA, armes équipées : getters dérivés de l'inventaire.
            final itemWrite = parseInventoryItemPayload(write.payload);
            if (itemWrite == null ||
                !isValidInventoryItemTargetId(write.targetId)) {
              break;
            }
            result = result.copyWith(
              inventory: _superposeInventoryItemWrite(
                result.inventory,
                characterId,
                write.targetId,
                itemWrite,
                catalog,
              ),
            );
          case PendingCharacterWriteKind.magicalTinkering:
            // Ticket Project #7 #374 : voir
            // `domain/offline_magical_tinkering_writes.dart::applyMagicalTinkeringWrite`
            // pour la logique de superposition (retrait de l'effet éteint +
            // ajout/remplacement de l'effet investi).
            final magicalTinkeringWrite = parseMagicalTinkeringPayload(
              write.payload,
            );
            if (magicalTinkeringWrite == null ||
                !isValidMagicalTinkeringTargetId(write.targetId)) {
              break;
            }
            result = result.copyWith(
              magicalTinkeringActiveProperties: applyMagicalTinkeringWrite(
                result.magicalTinkeringActiveProperties,
                magicalTinkeringWrite,
              ),
            );
          case PendingCharacterWriteKind.rest:
          // Jamais superposée — voir la documentation de cette méthode.
        }
      }
      return AttunementRules.resolve(result);
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode — fiche non
      // résolue plutôt qu'un second appel qui pourrait échouer de même.
      return detail;
    }
  }

  /// Applique [write] à l'inventaire [items] (superposition d'une ligne de
  /// file `inventoryItem`, T5b-1) : un retrait masque la ligne ; un ajout
  /// insère la ligne complète (remplace la ligne du même id si le serveur
  /// l'a déjà, réponse d'un envoi précédent perdue). La ligne est construite
  /// par le même mapper qu'une ligne du serveur.
  ///
  /// Objet du catalogue (T5b-2) : la ligne `items` (poids, CA, rareté,
  /// propriétés...), le nom et la description viennent du cache du catalogue
  /// ([catalog]) ; objet absent du cache : ligne minimale, nom d'une ligne
  /// d'inventaire du même objet si connue, sinon « Objet #id » (jamais de
  /// crash).
  List<CharacterInventoryItem> _superposeInventoryItemWrite(
    List<CharacterInventoryItem> items,
    String characterId,
    String inventoryId,
    InventoryItemWrite write,
    InventoryCatalogSnapshot? catalog,
  ) {
    final others = [
      for (final item in items)
        if (item.id != inventoryId) item,
    ];
    if (write.op == InventoryItemOp.delete) return others;
    if (write.op == InventoryItemOp.updateCustom) {
      // Modification d'un objet personnalisé (P7 PR 4) : la ligne existante est
      // reconstruite par le même mapper qu'une ligne du serveur, avec les
      // colonnes `custom_*` de l'instantané (la CA, le poids, les armes
      // équipées se recalculent).
      return [
        for (final item in items)
          if (item.id == inventoryId)
            _withCustomUpdate(item, characterId, write)
          else
            item,
      ];
    }
    if (write.op == InventoryItemOp.quantity) {
      // Usage (T5b-3) : quantité effective ; une ligne à 0 est masquée comme
      // un tombstone. Poids total et dérivés suivent (recalculés).
      final quantity = write.quantity!;
      if (quantity <= 0) return others;
      return [
        for (final item in items)
          if (item.id == inventoryId) item.copyWithQuantity(quantity) else item,
      ];
    }
    final itemId = write.itemId;
    final key = '$itemId';
    var name = catalog?.names[key];
    if (itemId != null && name == null) {
      for (final item in items) {
        if (item.itemId == itemId) {
          name = item.name;
          break;
        }
      }
    }
    return [
      ...others,
      ...CharacterInventoryRowMapper.toCharacterInventoryItems(
        [
          write.toRow(
            inventoryId: inventoryId,
            characterId: characterId,
            itemRow: catalog?.itemRows[itemId],
          ),
        ],
        names: {key: ?name},
        descriptions: {key: ?catalog?.descriptions[key]},
      ),
    ];
  }

  CharacterInventoryItem _withCustomUpdate(
    CharacterInventoryItem item,
    String characterId,
    InventoryItemWrite write,
  ) {
    final row = write.applyToRow({
      'id': item.id,
      'character_id': characterId,
      'item_id': null,
      'custom_name': item.name,
      'quantity': item.quantity,
      'equipped': item.equipped,
      'notes': item.notes,
      'is_attuned': item.isAttuned,
      'weapon_slot': item.weaponSlot?.value,
    });
    final mapped = CharacterInventoryRowMapper.toCharacterInventoryItems(
      [row],
      names: const <String, String>{},
      descriptions: const <String, String>{},
    );
    return mapped.isEmpty ? item : mapped.first;
  }

  /// Applique [write] à la liste [entries] du journal (superposition d'une
  /// ligne de file `journalEntry`, T4).
  List<CharacterJournalEntry> _superposeJournalWrite(
    List<CharacterJournalEntry> entries,
    String entryId,
    JournalWrite write,
  ) {
    switch (write.op) {
      case JournalWriteOp.delete:
        return [
          for (final entry in entries)
            if (entry.id != entryId) entry,
        ];
      case JournalWriteOp.update:
        return [
          for (final entry in entries)
            if (entry.id == entryId)
              CharacterJournalEntry(
                id: entry.id,
                body: write.body!,
                createdAt: entry.createdAt,
              )
            else
              entry,
        ];
      case JournalWriteOp.add:
        DateTime? existingCreatedAt;
        for (final entry in entries) {
          if (entry.id == entryId) existingCreatedAt = entry.createdAt;
        }
        return [
          for (final entry in entries)
            if (entry.id != entryId) entry,
          CharacterJournalEntry(
            id: entryId,
            body: write.body!,
            createdAt: existingCreatedAt ?? write.createdAt!,
          ),
        ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
  }

  /// Relève, juste avant une écriture PV **en ligne**, l'entrée [kind]
  /// éventuellement restée en file pour ce personnage (réseau revenu mais
  /// synchronisation pas encore passée, ou en échec) — `null` s'il n'y en a
  /// pas. À passer à [_recordConfirmedWrite] une fois l'écriture réussie.
  ///
  /// Appelée uniquement depuis l'intérieur de
  /// `PendingCharacterWriteQueue.runExclusive` (voir `updateHp` et,
  /// depuis D11, `castSpell`/`setInnateSpellUsesSpent`/`useClassFeature`/
  /// `applyRest`) : aucune synchronisation de la file ne peut donc être en
  /// vol pour la même clé `(characterId, kind, targetId)` entre cette lecture
  /// et la fin de l'écriture en ligne qui suit (D33 du registre de dette
  /// technique) — sans ce verrou, cette lecture pouvait être périmée dès la
  /// ligne suivante.
  ///
  /// [targetId] : `''` pour `hp`/`rest`, voir
  /// [PendingCharacterWrite.targetId] pour sa forme exacte selon [kind].
  ///
  /// Lecture locale uniquement, best-effort : en cas d'échec, rien ne sera
  /// retiré de la file après l'écriture.
  Future<PendingCharacterWrite?> _pendingWriteBeforeOnlineWrite({
    required String characterId,
    required String ownerId,
    required PendingCharacterWriteKind kind,
    required String targetId,
  }) async {
    try {
      final pending = await _pendingWrites.forCharacter(
        ownerId: ownerId,
        characterId: characterId,
      );
      for (final write in pending) {
        if (write.kind == kind && write.targetId == targetId) return write;
      }
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode.
    }
    return null;
  }

  /// Met en file une écriture de PV en y joignant la **base serveur** connue
  /// (`baseCurrentHp`/`baseTemporaryHp`) : la dernière valeur confirmée par le
  /// serveur, lue dans le cache de la fiche. `PendingCharacterWriteSyncer` la
  /// compare à la valeur serveur au rejeu pour détecter une modification
  /// concurrente depuis un autre appareil du même compte (F19/D178).
  ///
  /// Une entrée déjà en file pour ce personnage garde **sa** base : la
  /// nouvelle valeur la remplace (upsert) mais la valeur serveur de référence
  /// reste celle d'avant le premier ajustement hors ligne. Sans base connue
  /// (fiche jamais mise en cache), l'écriture est mise en file sans base et
  /// aucune détection n'a lieu.
  Future<void> _enqueueHp({
    required String characterId,
    required String ownerId,
    required int currentHp,
    required int temporaryHp,
  }) async {
    final payload = <String, dynamic>{
      'currentHp': currentHp,
      'temporaryHp': temporaryHp,
    };
    final existing = await _pendingWriteBeforeOnlineWrite(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.hp,
      targetId: '',
    );
    final existingBaseCurrent = existing?.payload['baseCurrentHp'];
    final existingBaseTemporary = existing?.payload['baseTemporaryHp'];
    if (existingBaseCurrent is num && existingBaseTemporary is num) {
      payload['baseCurrentHp'] = existingBaseCurrent.toInt();
      payload['baseTemporaryHp'] = existingBaseTemporary.toInt();
    } else {
      final base = await _detailCache.readHp(
        ownerId: ownerId,
        characterId: characterId,
      );
      if (base != null) {
        payload['baseCurrentHp'] = base.currentHp;
        payload['baseTemporaryHp'] = base.temporaryHp;
      }
    }
    await _pendingWrites.enqueue(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.hp,
      targetId: '',
      payload: payload,
    );
  }

  /// `targetId` (voir [PendingCharacterWrite.targetId]) d'un emplacement de
  /// sort mis en file par [castSpell] : distingue [slotLevel] ET la table
  /// visée ([isPactSlot]) — un même niveau d'emplacement classique
  /// (`character_spell_slots`) et de pacte (`character_pact_slots`) ne doit
  /// jamais partager une entrée, ce sont deux pools indépendants (voir
  /// `domain/spell_slot_progression.dart`).
  String _spellSlotTargetId({
    required int slotLevel,
    required bool isPactSlot,
  }) => '${isPactSlot ? 'pact' : 'std'}_$slotLevel';

  /// Suites locales d'une écriture **en ligne** réussie ([columns], quand
  /// fourni, est le corps de l'`UPDATE` `characters` que le serveur vient
  /// d'accepter) :
  ///
  /// 1. retire de la file [supersededWrite], l'entrée du même type/cible
  ///    relevée **avant** l'écriture ([_pendingWriteBeforeOnlineWrite]) :
  ///    toutes les méthodes qui appellent cette méthode écrivent des valeurs
  ///    absolues, cette entrée est donc périmée — la laisser ferait réécrire
  ///    l'ancienne valeur par-dessus la nouvelle à la synchronisation
  ///    suivante, et la ferait réapparaître d'ici là dans la fiche relue
  ///    ([_withPendingWrites]). Le retrait est conditionnel
  ///    (`PendingCharacterWriteQueue.removeIfUnchanged`) : une entrée mise en
  ///    file **pendant** l'écriture réseau (connectivité retombée, nouveau
  ///    tap) est plus récente que celle-ci et doit rester ;
  /// 2. si [columns] est fourni, le reporte dans le cache de la fiche
  ///    (`CharacterDetailCache.applyConfirmedColumns`) — si la relecture qui
  ///    suit échoue (réseau retombé), la fiche relue depuis le cache porte
  ///    quand même la valeur écrite, pas celle d'avant. `null` pour
  ///    `castSpell`/`setInnateSpellUsesSpent`/`useClassFeature`/`applyRest`
  ///    (D11) : ces écritures ne touchent jamais `characters` directement
  ///    (`character_spell_slots`/`character_spells`/`character_feature_uses`/
  ///    multi-tables), et [CharacterDetailCache] ne sait patcher que la ligne
  ///    `characters` brute — voir la doc de classe de
  ///    [PendingCharacterWriteKind] pour la limite assumée que ça implique
  ///    (pas de correction du cache fiche fermée, seule la file superposée
  ///    par [_withPendingWrites] reste la source de vérité hors ligne).
  ///
  /// Opérations locales uniquement, best-effort : l'écriture serveur a déjà
  /// réussi, un échec ici ne doit pas la faire passer pour un échec.
  Future<void> _recordConfirmedWrite({
    required String characterId,
    required String ownerId,
    required Map<String, dynamic>? columns,
    required PendingCharacterWrite? supersededWrite,
  }) async {
    // Retrait d'abord, cache ensuite (ordre inverse de celui de
    // `PendingCharacterWriteSyncer.sync`) : tant qu'elle est en file,
    // l'entrée périmée peut être relevée par une synchro ou, si l'app est
    // tuée ici, superposée puis réécrite sur le serveur au redémarrage —
    // écrasant l'écriture qui vient d'être confirmée. Dans cet ordre, le
    // pire cas n'est qu'un cache en retard d'une écriture, corrigé à la
    // prochaine lecture en ligne.
    if (supersededWrite != null) {
      try {
        await _pendingWrites.removeIfUnchanged(supersededWrite);
      } catch (_) {
        // Best-effort : voir la documentation de cette méthode.
      }
    }
    if (columns != null) {
      await _detailCache.applyConfirmedColumns(
        ownerId: ownerId,
        characterId: characterId,
        columns: columns,
      );
    }
  }

  /// Écriture de monnaies (`characters.currency_*`, valeurs **absolues**) —
  /// partagée par [adjustCurrency] et [addReward] sans objet (T3, P15).
  ///
  /// Hors ligne, ou erreur de transport : mise en file
  /// ([PendingCharacterWriteKind.currency]) et [WriteOutcome.queued]. En
  /// ligne : écriture immédiate verrouillée (`runExclusive`) ; une entrée
  /// restée en file est fusionnée (les monnaies qu'elle porte et que
  /// [totals] ne touche pas sont écrites avec, sans quoi son retrait les
  /// perdrait), puis retirée par `removeIfUnchanged`. Un refus Postgrest ou
  /// zéro ligne affectée (RLS silencieuse) est un échec, jamais mis en file.
  ///
  /// [companionAdds] (T5b-2, butin avec objets) : ajouts d'objets mis en file
  /// **dans la même transaction** que la monnaie quand celle-ci est mise en
  /// file (hors ligne ou transport) — tout ou rien. Jamais écrits ici en ligne
  /// (l'appelant les insère quand la monnaie est [WriteOutcome.synced]).
  Future<WriteOutcome> _writeCurrencyTotals({
    required String characterId,
    required Map<CurrencyKind, int> totals,
    List<PendingInventoryAdd> companionAdds = const [],
  }) async {
    final ownerId = _requireOwnerId();
    final columns = <String, int>{
      for (final entry in totals.entries) entry.key.columnName: entry.value,
    };
    if (!await _connectivityChecker.hasConnection()) {
      await _enqueueCurrency(
        characterId: characterId,
        ownerId: ownerId,
        columns: columns,
        companionAdds: companionAdds,
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.currency,
        targetId: '',
        action: () async {
          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.currency,
            targetId: '',
          );
          final body = <String, dynamic>{
            ...?validCurrencyTotals(supersededWrite?.payload['totals']),
            ...columns,
          };
          final updated = await _client
              .from('characters')
              .update(body)
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .select('id');
          if (updated.isEmpty) {
            throw const CharacterFailure(
              "Vous n'avez pas accès à ce personnage.",
              code: CharacterErrorCode.accessDenied,
            );
          }
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: body,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Même traitement que `updateHp` (D12/D184).
        await _enqueueCurrency(
          characterId: characterId,
          ownerId: ownerId,
          columns: columns,
          companionAdds: companionAdds,
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : écriture monétaire, un bug
      // silencieux ici pourrait désynchroniser durablement la bourse
      // affichée de la valeur serveur réelle.
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Met en file des totaux de monnaie absolus. Payload :
  /// `{"totals": {"currency_gp": 12, ...}, "bases": {"currency_gp": 10, ...}}`.
  ///
  /// `totals` ne contient que les monnaies **touchées** (cumulées sur les
  /// mises en file successives : une seconde modification hors ligne d'une
  /// autre monnaie complète l'entrée au lieu de la remplacer) — rejouer les
  /// monnaies non touchées écraserait inutilement une modification faite
  /// ailleurs. `bases` mémorise, par monnaie, la valeur serveur connue au
  /// **premier** enfilage (lue dans le cache de la fiche) : base de la
  /// détection de modification concurrente (F19/D178), jamais réécrite par
  /// un enfilage suivant. Sans base connue (fiche jamais mise en cache), pas
  /// de détection pour cette monnaie.
  ///
  /// [companionAdds] : ajouts d'objets d'un butin, mis en file avec la monnaie
  /// par un seul [PendingCharacterWriteQueue.enqueueAll] (tout ou rien).
  Future<void> _enqueueCurrency({
    required String characterId,
    required String ownerId,
    required Map<String, int> columns,
    List<PendingInventoryAdd> companionAdds = const [],
  }) async {
    final existing = await _pendingWriteBeforeOnlineWrite(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.currency,
      targetId: '',
    );
    final totals = <String, int>{
      ...?validCurrencyTotals(existing?.payload['totals']),
      ...columns,
    };
    final bases = <String, int>{
      ...?validCurrencyTotals(existing?.payload['bases']),
    };
    final missingBase = [
      for (final column in columns.keys)
        if (!bases.containsKey(column)) column,
    ];
    if (missingBase.isNotEmpty) {
      final row = await _detailCache.readRow(
        ownerId: ownerId,
        characterId: characterId,
      );
      for (final column in missingBase) {
        final value = row?[column];
        if (value is num) bases[column] = value.toInt();
      }
    }
    await _pendingWrites.enqueueAll([
      PendingWriteRequest(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.currency,
        targetId: '',
        payload: {'totals': totals, 'bases': bases},
      ),
      for (final add in companionAdds)
        _inventoryAddRequest(characterId, ownerId, add),
    ]);
  }

  /// Moteur commun des réglages d'état **absolus** mis en file (T5a, P15) :
  /// `setSpellPrepared` (`spellState`),
  /// `setInventoryItemEquipped`/`equipWeaponToSlot`/`setInventoryItemAttuned`
  /// (`inventoryState`), `setInspiration`/`setArmorClassBonus`
  /// (`characterFlags`) — même schéma que `setConditions`/[_writeCurrencyTotals].
  ///
  /// - hors ligne, ou erreur de transport : [guardBeforeEnqueue] (bornes
  ///   métier sur l'état **effectif**, cache + file), puis mise en file avec
  ///   fusion champ par champ de l'entrée déjà en file pour cette cible
  ///   (dernière valeur gagnante), [WriteOutcome.queued] ;
  /// - en ligne : écriture immédiate dans `runExclusive(characterId, kind,
  ///   targetId)`. L'entrée restée en file (réseau revenu, synchro pas encore
  ///   passée) est **fusionnée** au changement avant l'écriture — sans quoi son
  ///   retrait perdrait ses autres champs — puis retirée par
  ///   `removeIfUnchanged`, et le cache de la fiche reçoit l'état confirmé ;
  /// - refus Postgrest (RLS, contrainte) ou zéro ligne affectée : échec, rien
  ///   en file.
  Future<WriteOutcome> _writeAbsoluteState<P extends Object>({
    required String characterId,
    required PendingCharacterWriteKind kind,
    required String targetId,
    required _StateCodec<P> codec,
    required P change,
    required Future<void> Function(String ownerId, P effective, P change)
    writeOnline,
    required Future<void> Function(String ownerId, P effective) recordInCache,
    Future<void> Function(String ownerId)? guardBeforeEnqueue,
  }) async {
    final ownerId = _requireOwnerId();

    Future<WriteOutcome> enqueue() async {
      await guardBeforeEnqueue?.call(ownerId);
      final existing = await _pendingWriteBeforeOnlineWrite(
        characterId: characterId,
        ownerId: ownerId,
        kind: kind,
        targetId: targetId,
      );
      final older = existing == null ? null : codec.parse(existing.payload);
      final effective = older == null ? change : codec.merge(older, change);
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: kind,
        targetId: targetId,
        payload: codec.toPayload(effective),
      );
      return WriteOutcome.queued;
    }

    if (!await _connectivityChecker.hasConnection()) {
      return enqueue();
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: kind,
        targetId: targetId,
        action: () async {
          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: kind,
            targetId: targetId,
          );
          final older = supersededWrite == null
              ? null
              : codec.parse(supersededWrite.payload);
          final effective = older == null ? change : codec.merge(older, change);
          await writeOnline(ownerId, effective, change);
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
          await recordInCache(ownerId, effective);
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Même traitement que `updateHp` (D12/D184).
        return enqueue();
      }
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Refus non rejouable : zéro ligne affectée (RLS silencieuse ou cible
  /// disparue). Même code que le refus RLS (`42501`) : en ligne, il devient un
  /// `accessDenied` (`mapCharacterError`) ; au rejeu, il est classé non
  /// rejouable (abandon au seuil, alerte persistée).
  PostgrestException _noRowAffected(String what) => PostgrestException(
    message: 'Aucune ligne affectée ($what).',
    code: '42501',
  );

  /// État effectif de la fiche hors ligne : cache (dernier état serveur
  /// connu) + écritures en file. `null` si la fiche n'est pas en cache.
  Future<CharacterDetail?> _effectiveDetailFromCache({
    required String ownerId,
    required String characterId,
  }) async {
    final cached = await _mappedFromCache(
      CharacterDetailCache.keyFor(ownerId: ownerId, characterId: characterId),
      _mapCharacterDetailPayload,
    );
    if (cached == null) return null;
    return _withPendingWrites(
      cached,
      ownerId: ownerId,
      characterId: characterId,
    );
  }

  /// Borne RAW de préparation, vérifiée hors ligne sur l'état **effectif**
  /// (cache + file : plusieurs préparations cumulées hors ligne ne peuvent pas
  /// dépasser la limite de la classe). Même message que la vérification
  /// serveur (`_resolvePreparingClassAndEnforceLimit`). Fail-open si la fiche
  /// n'est pas en cache ou si la classe d'origine est ambiguë.
  Future<void> _enforcePreparedLimitOffline({
    required String ownerId,
    required String characterId,
    required int spellId,
  }) async {
    final detail = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (detail == null) return;
    CharacterSpellEntry? spell;
    for (final entry in detail.spells) {
      if (entry.id == spellId) {
        spell = entry;
        break;
      }
    }
    if (spell == null ||
        spell.level <= 0 ||
        spell.status != SpellStatus.known ||
        spell.isAlwaysPrepared ||
        !spell.requiresPreparation) {
      return;
    }
    final limits = detail.preparedSpellsByClass;
    if (limits.isEmpty) return;
    ClassPreparedSpells? target;
    if (limits.length == 1) {
      target = limits.single;
    } else {
      final candidates = [
        for (final limit in limits)
          if (spell.sourceClassIds
              .map((id) => id.toString())
              .contains(limit.classId.toString()))
            limit,
      ];
      if (candidates.isEmpty) return;
      target = candidates.firstWhere(
        (limit) => !limit.isAtLimit,
        orElse: () => candidates.first,
      );
    }
    if (target.isAtLimit) {
      throw CharacterFailure(
        'Limite de sorts préparés atteinte pour ${target.className} '
        '(${target.preparedCount}/${target.limit}) : ne plus préparer un sort '
        "de cette classe avant d'en préparer un nouveau.",
      );
    }
  }

  /// Plafond réel d'objets harmonisés, vérifié hors ligne sur l'état
  /// **effectif** (cache + file). Fail-open si la fiche n'est pas en cache.
  Future<void> _enforceAttunementCapOffline({
    required String ownerId,
    required String characterId,
    required String inventoryId,
  }) async {
    final detail = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (detail == null) return;
    CharacterInventoryItem? item;
    for (final entry in detail.inventory) {
      if (entry.id == inventoryId) {
        item = entry;
        break;
      }
    }
    if (item == null || item.isAttuned) return;
    // Plafond réel du personnage (Artificier : 4/5/6, ticket Nexus #379).
    final cap = detail.attunementCap;
    if (detail.attunedItemCount >= cap) {
      throw CharacterFailure(
        'Vous ne pouvez pas harmoniser plus de $cap objets à la fois.',
      );
    }
  }

  /// Décision n° 37 : refuse d'équiper une seconde armure ou un second
  /// bouclier ([ArmorSlotRules.equipConflict]), vérifié sur l'état
  /// **effectif** (cache + file) **en ligne comme hors ligne** : une armure
  /// équipée hors ligne (encore en file) bloque la suivante, et une armure
  /// déséquipée hors ligne libère sa place, exactement comme l'affiche la
  /// fiche. Jamais revérifié au rejeu de la file (l'ordre de rejeu de deux
  /// objets distincts n'est pas celui d'un échange). Fail-open si la fiche
  /// n'est pas en cache ou si l'objet n'y figure pas.
  Future<void> _enforceArmorSlotFree({
    required String ownerId,
    required String characterId,
    required String inventoryId,
  }) async {
    final detail = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (detail == null) return;
    final conflict = ArmorSlotRules.equipConflict(
      inventory: detail.inventory,
      inventoryId: inventoryId,
    );
    if (conflict != null) throw conflict;
  }

  /// Périmètre du verrou des emplacements d'armure et de bouclier d'un
  /// personnage (décision n° 37), voir [_withArmorSlotsLock]. Public pour que
  /// les tests puissent tenir ce verrou et vérifier qui l'attend.
  static const String armorSlotsLockScope = 'armorSlots';

  /// Équiper [inventoryId] peut-il occuper un emplacement d'armure ou de
  /// bouclier ? Décision à bas coût, avant le verrou des emplacements et la
  /// vérification complète ([_enforceArmorSlotFree], qui reconstruit toute la
  /// fiche) : seule la ligne brute du cache est relue et passée au même
  /// mapper que la fiche, donc à la même règle ([ArmorSlotRules.slotOf]).
  ///
  /// Prudente : `true` (vérification complète) dès que la ligne en cache ne
  /// suffit pas — un ajout ou une modification de cette ligne en file (son
  /// type effectif peut différer du cache), ligne ou fiche absente du cache.
  /// `false` seulement pour une ligne en cache qui n'est ni armure ni
  /// bouclier : comportement d'avant la décision n° 37.
  Future<bool> _mayOccupyArmorSlot({
    required String ownerId,
    required String characterId,
    required String inventoryId,
  }) async {
    final pending = await _pendingWriteBeforeOnlineWrite(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.inventoryItem,
      targetId: inventoryId,
    );
    final pendingOp = pending == null
        ? null
        : parseInventoryItemPayload(pending.payload)?.op;
    if (pendingOp == InventoryItemOp.add ||
        pendingOp == InventoryItemOp.updateCustom) {
      return true;
    }
    try {
      final row = await _detailCache.readRow(
        ownerId: ownerId,
        characterId: characterId,
      );
      final lines = row?['character_inventory'];
      if (lines is! List) return true;
      for (final line in lines) {
        if (line is Map && line['id'] == inventoryId) {
          final items = CharacterInventoryRowMapper.toCharacterInventoryItems(
            [Map<String, dynamic>.from(line)],
            names: const <String, String>{},
            descriptions: const <String, String>{},
          );
          return items.isEmpty || ArmorSlotRules.slotOf(items.single) != null;
        }
      }
    } catch (_) {
      // Ligne en cache illisible : vérification complète (prudence).
    }
    return true;
  }

  /// Exécute [action] sous le verrou des emplacements d'armure et de bouclier
  /// de [characterId] (`PendingCharacterWriteQueue.runExclusiveScope`) : la
  /// vérification ([_enforceArmorSlotFree], [_enforceEquippedCustomItemUpdate])
  /// et l'écriture qui la suit (en ligne avec mise à jour du cache, ou mise
  /// en file) forment un tout ; un second équipement concurrent attend la fin
  /// du premier et lit l'état qu'il a laissé.
  ///
  /// **Ordre des verrous, toujours le même** : ligne d'inventaire
  /// (`inventoryItem`, X) → emplacements du personnage → état de la ligne
  /// (`inventoryState`, X, pris par l'écriture en ligne de
  /// [_writeAbsoluteState] ou par [_clearPendingAttunement]). Pris seulement
  /// par [_writeInventoryState] (équiper un objet qui peut occuper un
  /// emplacement, voir [_mayOccupyArmorSlot]) et [updateCustomInventoryItem],
  /// qui tiennent déjà le verrou de leur ligne ; sous ce verrou, on ne prend
  /// jamais le verrou d'une autre ligne ni de nouveau ce périmètre. Aucun
  /// détenteur d'un verrou `inventoryState` (rejeu du synchroniseur, purge,
  /// harmonisation) ne demande ce périmètre ni un verrou `inventoryItem` :
  /// aucun cycle d'attente possible. L'harmonisation (`attuned` seul), le
  /// déséquipement et l'équipement d'un objet hors emplacement (arme,
  /// anneau...) ne le prennent pas (ils ne peuvent pas créer un doublon).
  Future<T> _withArmorSlotsLock<T>(
    String characterId,
    Future<T> Function() action,
  ) => _pendingWrites.runExclusiveScope(
    characterId: characterId,
    scope: armorSlotsLockScope,
    action: action,
  );

  /// Modification d'un objet personnalisé **équipé** ([update], opération
  /// `updateCustom`), vérifiée sur l'état effectif (cache + file), sous
  /// [_withArmorSlotsLock] :
  /// 1. règle P7 (comme l'écran, `isCustomKindChangeBlocked`) : un objet
  ///    équipé ne change pas de type — sinon une arme équipée deviendrait une
  ///    armure (seconde armure, set d'arme incohérent) ;
  /// 2. décision n° 37 sur le **résultat** : si, sans changer de type, la
  ///    modification fait entrer l'objet dans un emplacement d'armure ou de
  ///    bouclier déjà occupé (ancienne armure personnalisée sans catégorie qui
  ///    en reçoit une), refus [ArmorSlotRules.equipConflict]. Seulement si
  ///    l'emplacement **change** : une fiche ancienne qui porte déjà deux
  ///    armures (décision n° 37) reste modifiable (nom, description, bonus
  ///    magique...) sans déséquiper.
  /// Objet non équipé, absent du cache ou fiche non mise en cache : rien à
  /// vérifier.
  Future<void> _enforceEquippedCustomItemUpdate({
    required String ownerId,
    required String characterId,
    required String inventoryId,
    required InventoryItemWrite update,
  }) async {
    final detail = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (detail == null) return;
    CharacterInventoryItem? current;
    for (final item in detail.inventory) {
      if (item.id == inventoryId) {
        current = item;
        break;
      }
    }
    if (current == null || !current.equipped) return;
    if (isCustomKindChangeBlocked(current, update.enrichment?.kind ?? '')) {
      throw const CharacterFailure(
        "Déséquipez l'objet avant de changer son type",
        code: CharacterErrorCode.customItemKindChangeBlocked,
      );
    }
    final updated = _withCustomUpdate(current, characterId, update);
    // L'objet n'entre dans aucun nouvel emplacement : rien à refuser, même si
    // la fiche porte déjà deux armures (données anciennes, décision n° 37).
    if (ArmorSlotRules.slotOf(updated) == ArmorSlotRules.slotOf(current)) {
      return;
    }
    final conflict = ArmorSlotRules.equipConflict(
      inventory: [
        for (final item in detail.inventory)
          if (item.id == inventoryId) updated else item,
      ],
      inventoryId: inventoryId,
    );
    if (conflict != null) throw conflict;
  }

  /// Écrit l'état d'un sort ([patch] : préparé). La limite de
  /// préparation n'est vérifiée que si [enforceLimit] : le rejeu de la file
  /// ne la revérifie jamais (elle l'a été à la mise en file, et une
  /// [CharacterFailure] ne serait de toute façon jamais classée non
  /// rejouable). Public comme [applyRestOnline] : appelé par
  /// `PendingCharacterWriteSyncer`. Ne vérifie pas la connectivité.
  Future<void> applySpellStateOnline({
    required String characterId,
    required int spellId,
    required SpellStatePatch patch,
    bool enforceLimit = false,
  }) async {
    final prepared = patch.prepared;
    if (prepared != null) {
      final resolvedSourceClassId = prepared
          ? await _resolvePreparingClassAndEnforceLimit(
              characterId: characterId,
              spellId: spellId,
              enforceLimit: enforceLimit,
            )
          : null;
      await _writePreparedStatus(
        characterId: characterId,
        spellId: spellId,
        prepared: prepared,
        resolvedSourceClassId: resolvedSourceClassId,
      );
    }
  }

  /// Écrit l'état d'un objet d'inventaire ([patch]). Public comme
  /// [applySpellStateOnline]. Zéro ligne affectée : [PostgrestException]
  /// `42501`.
  Future<void> applyInventoryStateOnline({
    required String characterId,
    required String inventoryId,
    required InventoryStatePatch patch,
  }) async {
    final updated = await _client
        .from('character_inventory')
        .update(patch.toColumns())
        .eq('id', inventoryId)
        .eq('character_id', characterId)
        .select('id');
    if (updated.isEmpty) throw _noRowAffected('character_inventory');
  }

  Future<void> _recordSpellStateInCache({
    required String ownerId,
    required String characterId,
    required int spellId,
    required SpellStatePatch patch,
  }) => _detailCache.applyConfirmedSpellState(
    ownerId: ownerId,
    characterId: characterId,
    spellId: spellId,
    patch: patch,
  );

  Future<void> _recordInventoryStateInCache({
    required String ownerId,
    required String characterId,
    required String inventoryId,
    required InventoryStatePatch patch,
  }) => _detailCache.applyConfirmedInventoryState(
    ownerId: ownerId,
    characterId: characterId,
    inventoryId: inventoryId,
    patch: patch,
  );

  Future<WriteOutcome> _writeCharacterFlags({
    required String characterId,
    required CharacterFlagsPatch change,
  }) => _writeAbsoluteState<CharacterFlagsPatch>(
    characterId: characterId,
    kind: PendingCharacterWriteKind.characterFlags,
    targetId: '',
    codec: _flagsCodec,
    change: change,
    writeOnline: (ownerId, effective, _) async {
      final updated = await _client
          .from('characters')
          .update(effective.toColumns())
          .eq('id', characterId)
          .eq('owner_id', ownerId)
          .select('id');
      if (updated.isEmpty) throw _noRowAffected('characters');
    },
    recordInCache: (ownerId, effective) => _detailCache.applyConfirmedColumns(
      ownerId: ownerId,
      characterId: characterId,
      columns: effective.toColumns(),
    ),
  );

  Future<WriteOutcome> _writeSpellState({
    required String characterId,
    required int spellId,
    required SpellStatePatch change,
  }) => _writeAbsoluteState<SpellStatePatch>(
    characterId: characterId,
    kind: PendingCharacterWriteKind.spellState,
    targetId: spellId.toString(),
    codec: _spellCodec,
    change: change,
    guardBeforeEnqueue: (ownerId) async {
      if (change.prepared == true) {
        await _enforcePreparedLimitOffline(
          ownerId: ownerId,
          characterId: characterId,
          spellId: spellId,
        );
      }
    },
    writeOnline: (ownerId, effective, change) => applySpellStateOnline(
      characterId: characterId,
      spellId: spellId,
      patch: effective,
      enforceLimit: change.prepared == true,
    ),
    recordInCache: (ownerId, effective) => _recordSpellStateInCache(
      ownerId: ownerId,
      characterId: characterId,
      spellId: spellId,
      patch: effective,
    ),
  );

  /// Réglage d'état d'un objet (équipé, set d'arme, harmonisé), T5a + T5b-1.
  ///
  /// Verrouillé par `runExclusive(characterId, inventoryItem, inventoryId)`
  /// (même verrou que l'ajout/retrait/rejeu de la ligne) : si l'**ajout** de la
  /// ligne est encore en file (la ligne n'existe pas côté serveur), le
  /// réglage est **fusionné dans le payload d'ajout** (un `INSERT` complet) et
  /// jamais mis en file comme `inventoryState` — y compris en ligne : un
  /// `UPDATE` sur zéro ligne échouerait ; la ligne part à la prochaine
  /// synchro ([WriteOutcome.queued]). Si un retrait de la ligne est en file,
  /// le réglage est refusé. Sinon : réglage d'état absolu habituel.
  ///
  /// Équiper ([InventoryStatePatch.equipped] vrai) une seconde armure ou un
  /// second bouclier est refusé avant toute écriture ou mise en file, sur
  /// tous ces chemins ([_enforceArmorSlotFree], décision n° 37). La
  /// vérification ET l'écriture (en ligne, cache compris) ou la mise en file
  /// se font sous le verrou des emplacements d'armure du personnage
  /// ([_withArmorSlotsLock]) : deux équipements concurrents de deux objets
  /// différents ne peuvent pas lire tous deux un emplacement libre. Un objet
  /// qui n'occupe aucun emplacement ([_mayOccupyArmorSlot], lecture de sa
  /// seule ligne en cache) garde le chemin d'avant : ni verrou ni relecture.
  Future<WriteOutcome> _writeInventoryState({
    required String characterId,
    required String inventoryId,
    required InventoryStatePatch change,
  }) async {
    final ownerId = _requireOwnerId();
    try {
      return await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryItem,
        targetId: inventoryId,
        action: () async {
          // Déséquiper, harmoniser, ou équiper un objet qui n'occupe aucun
          // emplacement d'armure (arme, anneau...) : comportement d'avant la
          // décision n° 37, sans verrou des emplacements ni relecture de la
          // fiche. Décidé sous le verrou de la ligne : son type ne peut pas
          // changer pendant ce temps.
          if (change.equipped != true ||
              !await _mayOccupyArmorSlot(
                ownerId: ownerId,
                characterId: characterId,
                inventoryId: inventoryId,
              )) {
            return _writeInventoryStateLocked(
              ownerId: ownerId,
              characterId: characterId,
              inventoryId: inventoryId,
              change: change,
            );
          }
          return _withArmorSlotsLock(characterId, () async {
            await _enforceArmorSlotFree(
              ownerId: ownerId,
              characterId: characterId,
              inventoryId: inventoryId,
            );
            return _writeInventoryStateLocked(
              ownerId: ownerId,
              characterId: characterId,
              inventoryId: inventoryId,
              change: change,
            );
          });
        },
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Corps de [_writeInventoryState], appelé sous le verrou de la ligne
  /// (et, pour équiper, sous celui des emplacements d'armure).
  Future<WriteOutcome> _writeInventoryStateLocked({
    required String ownerId,
    required String characterId,
    required String inventoryId,
    required InventoryStatePatch change,
  }) async {
    final pending = await _pendingWriteBeforeOnlineWrite(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.inventoryItem,
      targetId: inventoryId,
    );
    final pendingItem = pending == null
        ? null
        : parseInventoryItemPayload(pending.payload);
    // Un usage en file (`quantity`, T5b-3) touche une autre colonne :
    // indépendant du réglage d'état.
    if (pendingItem == null ||
        pendingItem.op == InventoryItemOp.quantity ||
        pendingItem.op == InventoryItemOp.updateCustom) {
      return _writeInventoryStateAbsolute(
        characterId: characterId,
        inventoryId: inventoryId,
        change: change,
      );
    }
    if (pendingItem.op == InventoryItemOp.delete) {
      throw const CharacterFailure(
        'Cet objet a déjà été retiré de l\'inventaire.',
      );
    }
    if (change.attuned == true) {
      await _enforceAttunementCapOffline(
        ownerId: ownerId,
        characterId: characterId,
        inventoryId: inventoryId,
      );
    }
    await _pendingWrites.enqueue(
      characterId: characterId,
      ownerId: ownerId,
      kind: PendingCharacterWriteKind.inventoryItem,
      targetId: inventoryId,
      payload: mergeStateIntoPendingAdd(pendingItem, change).toPayload(),
    );
    return WriteOutcome.queued;
  }

  Future<WriteOutcome> _writeInventoryStateAbsolute({
    required String characterId,
    required String inventoryId,
    required InventoryStatePatch change,
  }) => _writeAbsoluteState<InventoryStatePatch>(
    characterId: characterId,
    kind: PendingCharacterWriteKind.inventoryState,
    targetId: inventoryId,
    codec: _inventoryCodec,
    change: change,
    guardBeforeEnqueue: (ownerId) async {
      if (change.attuned == true) {
        await _enforceAttunementCapOffline(
          ownerId: ownerId,
          characterId: characterId,
          inventoryId: inventoryId,
        );
      }
    },
    writeOnline: (ownerId, effective, _) => applyInventoryStateOnline(
      characterId: characterId,
      inventoryId: inventoryId,
      patch: effective,
    ),
    recordInCache: (ownerId, effective) => _recordInventoryStateInCache(
      ownerId: ownerId,
      characterId: characterId,
      inventoryId: inventoryId,
      patch: effective,
    ),
  );

  @override
  Future<WriteOutcome> updateHp({
    required String characterId,
    required int currentHp,
    required int temporaryHp,
  }) async {
    final ownerId = _requireOwnerId();

    if (!await _connectivityChecker.hasConnection()) {
      await _enqueueHp(
        characterId: characterId,
        ownerId: ownerId,
        currentHp: currentHp,
        temporaryHp: temporaryHp,
      );
      return WriteOutcome.queued;
    }

    // Verrouillé (D33) : jamais en vol en même temps qu'une synchronisation
    // de la file pour ce même personnage et ce même type — voir la doc de
    // classe de `PendingCharacterWriteQueue.runExclusive`.
    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.hp,
        targetId: '',
        action: () async {
          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.hp,
            targetId: '',
          );
          final columns = <String, dynamic>{
            'current_hp': currentHp,
            'temporary_hp': temporaryHp,
          };
          await _client
              .from('characters')
              .update(columns)
              .eq('id', characterId)
              .eq('owner_id', ownerId);
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: columns,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dettes D12 et D184 (tout échec de transport, pas seulement le délai
        // dépassé — voir `isTransportFailure`) : `ConnectivityChecker
        // .hasConnection()` a déclaré une
        // interface active (sinon on ne serait jamais arrivé ici, voir la
        // branche ci-dessus), mais la requête réseau elle-même n'a jamais
        // abouti dans le délai global (`TimeoutHttpClient`,
        // `core/network/timeout_http_client.dart`) — un Wi-Fi sans débit réel
        // ou un signal faible, typiquement. Traité comme une absence de
        // connectivité (même mise en file que `!hasConnection()` ci-dessus)
        // plutôt que comme une [CharacterFailure] dure : contrairement à un
        // vrai échec serveur (`PostgrestException`/`catch` ci-dessous, jamais
        // mis en file, voir leur documentation), rien n'indique ici qu'un
        // nouvel essai échouerait de la même façon.
        await _enqueueHp(
          characterId: characterId,
          ownerId: ownerId,
          currentHp: currentHp,
          temporaryHp: temporaryHp,
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : la mise à jour PV elle-même a
      // pu réussir côté serveur avant qu'une étape locale inattendue
      // (`_recordConfirmedWrite`) échoue — un bug silencieux ici
      // désynchroniserait durablement le cache/la file hors-ligne sans
      // jamais être signalé.
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> setDead({
    required String characterId,
    required bool isDead,
  }) async {
    final ownerId = _requireOwnerId();
    if (!await _connectivityChecker.hasConnection()) {
      return WriteOutcome.rejectedOffline;
    }

    try {
      if (isDead) {
        await _breakAllAttunements(characterId: characterId, ownerId: ownerId);
      }
      await _client
          .from('characters')
          .update({'is_dead': isDead})
          .eq('id', characterId)
          .eq('owner_id', ownerId);
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  /// Rupture de toutes les harmonisations de [characterId] (mort, ticket
  /// Nexus #379) : une requête serveur (`is_attuned = false` sur toutes les
  /// lignes harmonisées, RLS du propriétaire), puis, pour chaque objet
  /// encore harmonisé dans l'état **effectif** en cache (file comprise), le
  /// chemin habituel [_writeInventoryState] — qui remplace une harmonisation
  /// encore en file (ou fusionne dans un ajout en file) et met le cache à
  /// jour. Sans fiche en cache (mort depuis la liste sans ouverture
  /// préalable), seule la requête serveur s'applique : rien n'est en file
  /// pour ce personnage sur cet appareil qui puisse la contredire.
  Future<void> _breakAllAttunements({
    required String characterId,
    required String ownerId,
  }) async {
    await _client
        .from('character_inventory')
        .update({'is_attuned': false})
        .eq('character_id', characterId)
        .eq('is_attuned', true);
    final detail = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    if (detail == null) return;
    for (final item in detail.inventory) {
      if (!item.isAttuned) continue;
      await _writeInventoryState(
        characterId: characterId,
        inventoryId: item.id,
        change: const InventoryStatePatch(attuned: false),
      );
    }
  }

  /// Fin de l'harmonisation d'objets qui viennent de perdre leur infusion
  /// (ticket Nexus #379, R2 : échange d'infusion à la montée de niveau) —
  /// même règle que le déclencheur DeepCore
  /// `character_infused_items_end_attunement` : seulement s'ils étaient
  /// harmonisés et ne requièrent pas l'harmonisation par eux-mêmes.
  /// [carrierRows] : lignes `character_infused_items` lues AVANT la
  /// suppression, avec l'état embarqué de leur objet (`character_inventory`)
  /// — jamais relu après coup (le déclencheur l'aurait déjà remis à faux).
  /// Passe par [_writeInventoryState] : cache mis à jour, harmonisation en
  /// file remplacée. Best-effort : la montée de niveau est déjà écrite, un
  /// échec ici est seulement signalé.
  Future<void> _endAttunementOfUninfusedItems({
    required String characterId,
    required List<Map<String, dynamic>> carrierRows,
  }) async {
    final ownerId = _requireOwnerId();
    final cached = await _effectiveDetailFromCache(
      ownerId: ownerId,
      characterId: characterId,
    );
    for (final carrier in carrierRows) {
      final inventoryId = carrier['inventory_id'];
      if (inventoryId is! String) continue;
      final line = carrier['character_inventory'];
      if (line is! Map) continue;
      final items = line['items'];
      final intrinsic =
          line['custom_requires_attunement'] == true ||
          (items is Map && items['requires_attunement'] == true);
      // Harmonisé côté serveur, ou seulement en file hors ligne (état
      // effectif du cache).
      final attunedOnServer = line['is_attuned'] == true;
      final attunedLocally =
          cached?.inventory.any(
            (item) => item.id == inventoryId && item.isAttuned,
          ) ??
          false;
      if (intrinsic || !(attunedOnServer || attunedLocally)) continue;
      try {
        await _writeInventoryState(
          characterId: characterId,
          inventoryId: inventoryId,
          change: const InventoryStatePatch(attuned: false),
        );
      } catch (error, stackTrace) {
        reportNonFatal(error, stackTrace);
      }
    }
  }

  @override
  Future<WriteOutcome> setArchived({
    required String characterId,
    required bool isArchived,
  }) async {
    final ownerId = _requireOwnerId();
    if (!await _connectivityChecker.hasConnection()) {
      return WriteOutcome.rejectedOffline;
    }

    try {
      await _client
          .from('characters')
          .update({'is_archived': isArchived})
          .eq('id', characterId)
          .eq('owner_id', ownerId);
      return WriteOutcome.synced;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> deleteCharacter({required String characterId}) async {
    final ownerId = _requireOwnerId();
    if (!await _connectivityChecker.hasConnection()) {
      return WriteOutcome.rejectedOffline;
    }

    try {
      await _client
          .from('characters')
          .delete()
          .eq('id', characterId)
          .eq('owner_id', ownerId);
      return WriteOutcome.synced;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      // Remonté à Crashlytics (dette D13) : suppression de personnage,
      // écriture destructive — un bug silencieux ici ne doit jamais rester
      // invisible.
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> setInspiration({
    required String characterId,
    required bool inspiration,
  }) => _writeCharacterFlags(
    characterId: characterId,
    change: CharacterFlagsPatch(inspiration: inspiration),
  );

  @override
  Future<WriteOutcome> setArmorClassBonus({
    required String characterId,
    required int bonus,
  }) async {
    // Même validation à l'enfilage et au rejeu : jamais accepté puis supprimé
    // en silence. La colonne est un `integer` Postgres sans autre contrainte.
    if (bonus < postgresIntMin || bonus > postgresIntMax) {
      throw const CharacterFailure(
        'Ce bonus de CA est hors de la plage autorisée.',
      );
    }
    return _writeCharacterFlags(
      characterId: characterId,
      change: CharacterFlagsPatch(armorClassBonus: bonus),
    );
  }

  @override
  Future<WriteOutcome> setActiveWeaponSlot({
    required String characterId,
    required WeaponSlot slot,
  }) => _writeCharacterFlags(
    characterId: characterId,
    change: CharacterFlagsPatch(activeWeaponSlot: slot),
  );

  @override
  Future<String> uploadPortrait({
    required String characterId,
    required Uint8List bytes,
  }) async {
    final ownerId = _requireOwnerId();
    // Un nom de fichier horodaté (plutôt qu'un chemin fixe par personnage)
    // évite tout problème de cache CDN/navigateur sur l'URL publique après
    // un remplacement de portrait — voir `removePortrait` pour la
    // suppression explicite de l'ancien fichier par le joueur.
    final path =
        '$ownerId/$characterId/${DateTime.now().millisecondsSinceEpoch}.png';

    try {
      await _client.storage
          .from(PortraitStoragePathResolver.bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              contentType: 'image/png',
              upsert: true,
            ),
          );
      final publicUrl = _client.storage
          .from(PortraitStoragePathResolver.bucket)
          .getPublicUrl(path);

      await _client
          .from('characters')
          .update({'portrait_url': publicUrl})
          .eq('id', characterId)
          .eq('owner_id', ownerId);

      return publicUrl;
    } on StorageException catch (error) {
      throw CharacterFailure(
        error.message.isNotEmpty
            ? error.message
            : "Impossible d'envoyer le portrait. Réessayez.",
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<void> removePortrait({
    required String characterId,
    required String portraitUrl,
  }) async {
    final ownerId = _requireOwnerId();
    try {
      final path = PortraitStoragePathResolver.resolve(portraitUrl);
      if (path != null) {
        await _client.storage.from(PortraitStoragePathResolver.bucket).remove([
          path,
        ]);
      }
      await _client
          .from('characters')
          .update({'portrait_url': null})
          .eq('id', characterId)
          .eq('owner_id', ownerId);
    } on StorageException catch (error) {
      throw CharacterFailure(
        error.message.isNotEmpty
            ? error.message
            : 'Impossible de retirer le portrait. Réessayez.',
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<void> addGalleryPhoto({
    required String characterId,
    required Uint8List bytes,
  }) async {
    final ownerId = _requireOwnerId();
    // Nom de fichier horodaté, même principe que [uploadPortrait] — chaque
    // appel ajoute un nouveau fichier, jamais de remplacement (`upsert`
    // laissé à sa valeur par défaut `false`, contrairement à
    // [uploadPortrait]).
    final path =
        '$ownerId/$characterId/${DateTime.now().millisecondsSinceEpoch}.png';

    try {
      await _client.storage
          .from(GalleryPhotoStoragePathResolver.bucket)
          .uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/png'),
          );
      final publicUrl = _client.storage
          .from(GalleryPhotoStoragePathResolver.bucket)
          .getPublicUrl(path);

      await _client.from('character_photos').insert({
        'character_id': characterId,
        'url': publicUrl,
      });
    } on StorageException catch (error) {
      throw CharacterFailure(
        error.message.isNotEmpty
            ? error.message
            : "Impossible d'envoyer la photo. Réessayez.",
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<void> removeGalleryPhoto({
    required String characterId,
    required String photoId,
    required String url,
  }) async {
    _requireOwnerId();
    try {
      final path = GalleryPhotoStoragePathResolver.resolve(url);
      if (path != null) {
        await _client.storage
            .from(GalleryPhotoStoragePathResolver.bucket)
            .remove([path]);
      }
      await _client
          .from('character_photos')
          .delete()
          .eq('id', photoId)
          .eq('character_id', characterId);
    } on StorageException catch (error) {
      throw CharacterFailure(
        error.message.isNotEmpty
            ? error.message
            : 'Impossible de retirer cette photo. Réessayez.',
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> addJournalEntry({
    required String characterId,
    required String body,
  }) async {
    _requireJournalBody(body);
    // L'UUID de l'entrée est généré ici (colonne `uuid` acceptant un `id`
    // explicite) : même identifiant en ligne, en file et au rejeu.
    return _writeJournalEntry(
      characterId: characterId,
      entryId: generateUuidV4(),
      requested: JournalWrite.add(body: body, createdAt: DateTime.now()),
    );
  }

  @override
  Future<WriteOutcome> updateJournalEntry({
    required String characterId,
    required String entryId,
    required String body,
  }) async {
    _requireJournalBody(body);
    return _writeJournalEntry(
      characterId: characterId,
      entryId: entryId,
      requested: JournalWrite.update(body: body),
    );
  }

  @override
  Future<WriteOutcome> removeJournalEntry({
    required String characterId,
    required String entryId,
  }) => _writeJournalEntry(
    characterId: characterId,
    entryId: entryId,
    requested: const JournalWrite.delete(),
  );

  void _requireJournalBody(String body) {
    if (!isValidJournalBody(body)) {
      throw const CharacterFailure(
        'Le texte de la note ne peut pas être vide.',
      );
    }
  }

  /// Moteur commun du journal hors-ligne-capable (T4, P15), verrouillé par
  /// `runExclusive(characterId, journalEntry, entryId)` (même verrou que le
  /// rejeu) :
  ///
  /// - la demande est fusionnée avec la ligne de file déjà présente pour cette
  ///   entrée ([planJournalWrite]) ;
  /// - hors ligne, ou erreur de transport : mise en file (ou, pour la
  ///   suppression d'un ajout jamais synchronisé, simple retrait de la ligne :
  ///   rien à écrire) et [WriteOutcome.queued] ;
  /// - en ligne : écriture immédiate ([applyJournalWriteOnline]), retrait de la
  ///   ligne devenue périmée (`removeIfUnchanged`) puis report dans le cache ;
  /// - refus Postgrest (RLS, contrainte) ou zéro ligne : échec, rien en file.
  Future<WriteOutcome> _writeJournalEntry({
    required String characterId,
    required String entryId,
    required JournalWrite requested,
  }) async {
    final ownerId = _requireOwnerId();
    try {
      return await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.journalEntry,
        targetId: entryId,
        action: () async {
          final pendingWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.journalEntry,
            targetId: entryId,
          );
          final plan = planJournalWrite(
            pending: pendingWrite == null
                ? null
                : parseJournalPayload(pendingWrite.payload),
            requested: requested,
          );
          final effective = plan.write;
          if (effective == null) {
            throw const CharacterFailure(
              'Cette note a déjà été supprimée.',
              code: CharacterErrorCode.noteAlreadyDeleted,
            );
          }

          Future<WriteOutcome> queue() async {
            if (plan.cancelsPendingAdd) {
              if (pendingWrite != null) {
                await _pendingWrites.removeIfUnchanged(pendingWrite);
              }
              return WriteOutcome.queued;
            }
            await _pendingWrites.enqueue(
              characterId: characterId,
              ownerId: ownerId,
              kind: PendingCharacterWriteKind.journalEntry,
              targetId: entryId,
              payload: effective.toPayload(),
            );
            return WriteOutcome.queued;
          }

          if (!await _connectivityChecker.hasConnection()) return queue();
          try {
            await applyJournalWriteOnline(
              characterId: characterId,
              entryId: entryId,
              write: effective,
            );
          } on CharacterFailure {
            rethrow;
          } on PostgrestException {
            rethrow;
          } catch (error) {
            if (isTransportFailure(error)) return queue();
            rethrow;
          }
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: pendingWrite,
          );
          await _detailCache.applyConfirmedJournalEntry(
            ownerId: ownerId,
            characterId: characterId,
            entryId: entryId,
            write: effective,
          );
          return WriteOutcome.synced;
        },
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  /// Écrit [write] sur `character_journal_entries` pour l'entrée [entryId] —
  /// partagé par l'écriture en ligne et par le rejeu de la file
  /// (`PendingCharacterWriteSyncer`), donc public comme
  /// [applySpellStateOnline]. Toujours filtré par `character_id` (la RLS reste
  /// la garantie d'isolation).
  ///
  /// - ajout : `INSERT` avec l'`id` client. **Idempotent** : un `23505`
  ///   (clé primaire déjà présente, réponse d'un envoi précédent perdue) n'est
  ///   pas une erreur, jamais de doublon — le texte est alors réaligné par un
  ///   `UPDATE` (il a pu être modifié depuis le premier envoi) ;
  /// - modification : `UPDATE` ; zéro ligne affectée = [PostgrestException]
  ///   `42501` (entrée supprimée ailleurs, ou refus RLS silencieux) ;
  /// - suppression : `DELETE` ; zéro ligne = déjà supprimée = succès.
  Future<void> applyJournalWriteOnline({
    required String characterId,
    required String entryId,
    required JournalWrite write,
  }) async {
    switch (write.op) {
      case JournalWriteOp.add:
        try {
          await _client.from('character_journal_entries').insert({
            'id': entryId,
            'character_id': characterId,
            'body': write.body,
            'created_at': write.createdAt!.toUtc().toIso8601String(),
          });
        } on PostgrestException catch (error) {
          if (error.code != '23505') rethrow;
          await _updateJournalBody(
            characterId: characterId,
            entryId: entryId,
            body: write.body!,
          );
        }
      case JournalWriteOp.update:
        await _updateJournalBody(
          characterId: characterId,
          entryId: entryId,
          body: write.body!,
        );
      case JournalWriteOp.delete:
        await _client
            .from('character_journal_entries')
            .delete()
            .eq('id', entryId)
            .eq('character_id', characterId);
    }
  }

  Future<void> _updateJournalBody({
    required String characterId,
    required String entryId,
    required String body,
  }) async {
    final updated = await _client
        .from('character_journal_entries')
        .update({'body': body})
        .eq('id', entryId)
        .eq('character_id', characterId)
        .select('id');
    if (updated.isEmpty) throw _noRowAffected('character_journal_entries');
  }

  @override
  Future<WriteOutcome> castSpell({
    required String characterId,
    required int slotLevel,
    required int slotsUsed,
    bool isPactSlot = false,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = _spellSlotTargetId(
      slotLevel: slotLevel,
      isPactSlot: isPactSlot,
    );

    // D11 du registre de dette technique (09/10/2026) : mise en file réelle,
    // même principe que [updateHp] — voir la documentation de
    // [CharacterRepository.castSpell].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.spellSlot,
        targetId: targetId,
        payload: {
          'slotLevel': slotLevel,
          'slotsUsed': slotsUsed,
          'isPactSlot': isPactSlot,
        },
      );
      return WriteOutcome.queued;
    }

    // Verrouillé (D33) : même rationale que `updateHp`, clé élargie à
    // `targetId` (deux sorts différents du même personnage ne s'attendent
    // jamais entre eux, voir la doc de classe de `PendingCharacterWriteQueue
    // .runExclusive`).
    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.spellSlot,
        targetId: targetId,
        action: () async {
          final characterRow = await _client
              .from('characters')
              .select('id')
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .maybeSingle();
          if (characterRow == null) {
            throw const CharacterFailure(
              'Personnage introuvable.',
              code: CharacterErrorCode.characterNotFound,
            );
          }

          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.spellSlot,
            targetId: targetId,
          );
          await _client
              .from(
                isPactSlot ? 'character_pact_slots' : 'character_spell_slots',
              )
              .update({'slots_used': slotsUsed})
              .eq('character_id', characterId)
              .eq('slot_level', slotLevel);
          // `columns: null` : voir la documentation de
          // [_recordConfirmedWrite] (aucune colonne `characters` à patcher
          // dans le cache de la fiche pour ce kind).
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
          // D185 : l'emplacement confirmé est reporté dans le cache de la
          // fiche (aucune colonne `characters` concernée, voir ci-dessus).
          await _detailCache.applyConfirmedSpellSlot(
            ownerId: ownerId,
            characterId: characterId,
            slotLevel: slotLevel,
            slotsUsed: slotsUsed,
            isPactSlot: isPactSlot,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 + D184 : tout échec de transport (délai dépassé, coupure
        // pendant la requête, réponse perdue) est mis en file — valeur
        // absolue, rejeu idempotent même si le serveur l'a déjà appliquée.
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.spellSlot,
          targetId: targetId,
          payload: {
            'slotLevel': slotLevel,
            'slotsUsed': slotsUsed,
            'isPactSlot': isPactSlot,
          },
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [updateHp].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> setSpellPrepared({
    required String characterId,
    required int spellId,
    required bool prepared,
  }) =>
      // La vérification de la limite RAW (en ligne : serveur, hors ligne :
      // état effectif cache + file) a lieu AVANT toute écriture ou mise en
      // file ; une [CharacterFailure] se propage telle quelle. Jamais pour
      // dé-préparer : voir la doc de [CharacterRepository.setSpellPrepared].
      _writeSpellState(
        characterId: characterId,
        spellId: spellId,
        change: SpellStatePatch(prepared: prepared),
      );

  /// Écrit le statut 'préparé'/'connu' de [spellId] (corps historique de
  /// `setSpellPrepared`, partagé avec [applySpellStateOnline]) : met à jour
  /// la ligne ordinaire existante, ou la crée pour un sort de la liste de
  /// classe d'un lanceur à préparation encore sans ligne. Échecs Postgrest
  /// relancés tels quels (le mapping est fait par l'appelant).
  Future<void> _writePreparedStatus({
    required String characterId,
    required int spellId,
    required bool prepared,
    required Object? resolvedSourceClassId,
  }) async {
    final updated = await _client
        .from('character_spells')
        .update({
          'status': (prepared ? SpellStatus.prepared : SpellStatus.known).value,
        })
        .eq('character_id', characterId)
        .eq('spell_id', spellId)
        // Jamais une ligne 'inné' : un sort inné n'a pas de préparation,
        // et la passer à 'préparé' puis 'connu' serait sans retour. Si le
        // sort a des lignes en double (une innée, une ordinaire), seule la
        // ligne ordinaire bouge.
        .neq('status', SpellStatus.innate.value)
        .select('id');
    // Sort de la liste de classe d'un lanceur à préparation, sans ligne
    // `character_spells` tant qu'il n'a jamais été préparé (voir
    // `_fetchPreparedCasterClassListSpellRows`) : la créer. Pas d'upsert
    // possible : la contrainte unique posée par D10
    // (`character_spells_unique_ordinary_per_spell`) est partielle (ne
    // porte que sur les lignes non-innées) et PostgREST n'expose pas de
    // moyen de cibler un upsert sur une contrainte partielle plutôt que
    // sur la clé primaire.
    if (updated.isEmpty && prepared) {
      // Aucune ligne modifiée : soit le sort n'a aucune ligne, soit il
      // n'a que des lignes 'inné' (exclues ci-dessus). Dans ce second
      // cas, ne rien écrire — surtout pas une ligne en double.
      final existing = await _client
          .from('character_spells')
          .select('id')
          .eq('character_id', characterId)
          .eq('spell_id', spellId)
          .limit(1);
      if (existing.isNotEmpty) return;
      try {
        await _client.from('character_spells').insert({
          'character_id': characterId,
          'spell_id': spellId,
          'status': SpellStatus.prepared.value,
          // D40 (`docs/dette-technique.md`) : cette colonne n'était encore
          // jamais écrite à l'insertion avant ce chantier — `null` si la
          // résolution ci-dessus n'a pas pu déterminer de classe (fail
          // open, voir sa documentation), jamais une valeur devinée.
          'source_class_id': resolvedSourceClassId,
        });
      } on PostgrestException catch (error) {
        // D42 : course entre la vérification `existing` ci-dessus et cet
        // insert — un appel concurrent (double appui rapide, ou synchro
        // hors ligne qui se déclenche en même temps qu'une action en
        // ligne) peut passer la même vérification avant que cet insert ne
        // soit confirmé. Depuis la contrainte unique posée par D10
        // (`character_spells_unique_ordinary_per_spell`, au plus une
        // ligne non-innée par (character_id, spell_id)), c'est désormais
        // cet insert qui échoue avec '23505' plutôt que de créer un
        // doublon silencieux. L'état voulu par le joueur (ce sort est
        // préparé) est de toute façon atteint — par cet appel ou par celui
        // qui a gagné la course — donc un succès, pas une erreur à
        // afficher. On vérifie le nom de la contrainte (pas seulement le
        // code '23505') pour ne jamais masquer une vraie violation
        // d'unicité sur une autre contrainte si cette table en gagnait une
        // un jour ; à ce jour c'est la seule contrainte unique sur les
        // lignes non-innées de `character_spells`.
        final isExpectedRaceCondition =
            error.code == '23505' &&
            error.message.contains(
              'character_spells_unique_ordinary_per_spell',
            );
        if (!isExpectedRaceCondition) rethrow;
      }
    }
  }

  /// Avant d'écrire `status: 'préparé'` pour un NOUVEAU sort (jamais pour
  /// dé-préparer, voir la doc de [setSpellPrepared]) : vérifie que la classe
  /// d'origine de [spellId] n'a pas déjà atteint sa propre limite RAW de
  /// sorts préparés (PHB, « Multiclassing — Spells Known and Prepared » :
  /// chaque classe qui prépare calcule sa propre limite séparément, jamais
  /// un total fusionné — voir `domain/prepared_spells_limit.dart`). Lève une
  /// [CharacterFailure] explicite (nom de la classe, décompte/limite) si la
  /// limite est déjà atteinte ou dépassée.
  ///
  /// Renvoie la classe d'origine résolue pour [spellId] (à écrire comme
  /// `source_class_id` sur l'éventuelle nouvelle ligne `character_spells`,
  /// voir [setSpellPrepared], D40 du registre de dette technique) — `null`
  /// si le personnage n'a aucune classe qui prépare (ne devrait pas arriver :
  /// un sort sans classe qui prépare n'est jamais proposé à la préparation
  /// par l'UI) ou si l'origine reste ambiguë après résolution (voir plus
  /// bas) : dans les deux cas, **fail-open** — ne bloque jamais sur une
  /// donnée qu'elle n'arrive pas à interpréter, seulement sur une limite
  /// RAW effectivement dépassée.
  ///
  /// **Requêtes dédiées, volontairement PAS `fetchCharacterDetail`** (la
  /// fiche complète, bien plus lourde : inventaire, compétences... tout ce
  /// dont cette vérification n'a pas besoin — et qui aurait aussi forcé à
  /// réécrire tous les tests déjà en place sur [setSpellPrepared], qui ne
  /// simulent QUE les appels `character_spells`). Coût pour le cas courant
  /// (une seule classe qui prépare, pas de sous-classe accordant de sort) :
  /// 3 requêtes (`character_classes`, `character_ability_scores` via
  /// [_fetchAllAbilityScores], `character_spells` déjà préparés) — une de
  /// plus (`subclass_spells`) dès qu'une sous-classe est choisie (voir D77
  /// ci-dessous), 2 de plus en multiclassage si l'origine n'est pas déjà
  /// connue (voir ci-dessous). [CharacterClass.fromId] donne le nom
  /// français de chaque classe sans requête `translations` supplémentaire
  /// (dette D04).
  ///
  /// **D77 (`docs/dette-technique.md`), corrigé le 13/10/2026** : cette
  /// vérification retranche désormais, exactement comme
  /// `CharacterDetail.preparedSpellCount`/`PreparedSpellsLimit.limitsByClass`
  /// (logique de référence, utilisée par l'affichage), un sort par ailleurs
  /// accordé automatiquement par une sous-classe (domaine de Clerc, serment
  /// de Paladin) qui porterait AUSSI une ligne ordinaire `character_spells`
  /// à 'préparé' (recoupement : un sort choisi normalement avant de devenir
  /// un sort de domaine/serment) — voir le calcul de `grantedSpellIds`
  /// ci-dessous, transmis à [_preparedSpellCountsByClass]. Avant ce
  /// correctif, trouvé par l'agent `regles-dnd` en relecture : l'écran
  /// pouvait présenter ce sort comme encore cochable (exclu du décompte
  /// affiché) alors que le serveur le comptait quand même, rejetant une
  /// action que l'écran venait de montrer comme permise.
  Future<Object?> _resolvePreparingClassAndEnforceLimit({
    required String characterId,
    required int spellId,
    bool enforceLimit = true,
  }) async {
    final classRows = await _client
        .from('character_classes')
        .select('class_id, level, subclass_id')
        .eq('character_id', characterId);

    final preparingClasses =
        <({Object classId, String className, int level})>[];
    // D77 (`docs/dette-technique.md`) : un sort choisi normalement PUIS
    // devenu accordé par une sous-classe (domaine de Clerc, serment de
    // Paladin) ne doit jamais compter dans la limite, exactement comme côté
    // affichage (`CharacterSpellEntry.isAlwaysPrepared`/`grantSource`,
    // `PreparedSpellsLimit._countsTowardPreparedLimit`) — sans cette
    // exclusion, le serveur pouvait rejeter un sort que l'écran présentait
    // pourtant comme encore cochable (contradiction visible par le joueur).
    // Toutes les lignes `character_classes` comptent ici (pas seulement
    // celles qui préparent) : `SubclassSpellGrantResolver` ne filtre pas
    // non plus par ce critère ailleurs dans le code.
    final subclassProgress = <({int subclassId, int classLevel})>[];
    for (final row in classRows) {
      final classId = row['class_id'];
      final subclassId = row['subclass_id'];
      final level = (row['level'] as num?)?.toInt() ?? 0;
      if (subclassId is num) {
        subclassProgress.add((
          subclassId: subclassId.toInt(),
          classLevel: level,
        ));
      }
      final characterClass = CharacterClass.fromId(classId);
      if (characterClass == null) continue;
      if (!PreparedSpellsLimit.preparesSpells(characterClass.frenchName)) {
        continue;
      }
      preparingClasses.add((
        classId: classId as Object,
        className: characterClass.frenchName,
        level: level,
      ));
    }
    if (preparingClasses.isEmpty) return null;

    final grantedSpellIds = await _grantedAlwaysPreparedSpellIds(
      subclassProgress,
    );

    final abilityScores = await _fetchAllAbilityScores(characterId);
    final countsByClassId = await _preparedSpellCountsByClass(
      characterId: characterId,
      classIds: [for (final c in preparingClasses) c.classId],
      excludedSpellIds: grantedSpellIds,
    );

    int limitOf(({Object classId, String className, int level}) target) =>
        PreparedSpellsLimit.limitFor(
          className: target.className,
          classLevel: target.level,
          abilityModifier: AbilityScoreRules.abilityModifier(
            abilityScores[PreparedSpellsLimit.abilityKeyFor(
                  target.className,
                )] ??
                10,
          ),
        ) ??
        1;

    Object? resolvedClassId;
    if (preparingClasses.length == 1) {
      // Cas courant, zéro requête supplémentaire par rapport à avant ce
      // chantier : une seule classe candidate, aucune ambiguïté possible.
      resolvedClassId = preparingClasses.single.classId;
    } else {
      // Multiclassage avec 2+ classes qui préparent (ex. Clerc/Paladin) :
      // l'origine DÉJÀ connue pour CE sort (n'importe quel statut, jamais
      // une ligne 'inné' — même garde que [setSpellPrepared]) est
      // autoritaire, jamais recalculée.
      final existingSourceRow = await _client
          .from('character_spells')
          .select('source_class_id')
          .eq('character_id', characterId)
          .eq('spell_id', spellId)
          .neq('status', SpellStatus.innate.value)
          .not('source_class_id', 'is', null)
          .limit(1)
          .maybeSingle();
      final existingSourceClassId = existingSourceRow?['source_class_id'];
      if (existingSourceClassId != null) {
        resolvedClassId = existingSourceClassId;
      } else {
        // Jamais préparé/choisi depuis aucune classe : sort de la liste
        // complète d'un lanceur à préparation (Clerc/Druide/Paladin/
        // Artificier) encore sans ligne pour ce sort. Résout via
        // `spell_classes` (liste RAW de la classe), restreint aux classes
        // PRÉPARANTES du personnage.
        final spellClassRows = await _client
            .from('spell_classes')
            .select('class_id')
            .eq('spell_id', spellId)
            .inFilter('class_id', [
              for (final c in preparingClasses) c.classId,
            ]);
        final candidateIds = {
          for (final row in spellClassRows) row['class_id'].toString(),
        };
        final candidates = [
          for (final c in preparingClasses)
            if (candidateIds.contains(c.classId.toString())) c,
        ];
        if (candidates.length == 1) {
          resolvedClassId = candidates.single.classId;
        } else if (candidates.length > 1) {
          // Ambiguïté RAW réelle (sort présent sur la liste de PLUSIEURS
          // classes préparantes du personnage, ex. Clerc/Druide partageant
          // un sort) : RAW laisserait le joueur choisir de quelle classe il
          // le prépare, notre UI ne propose pas ce choix — attribution par
          // défaut à celle qui a encore de la place, documentée pour la
          // revue RAW ; si aucune n'en a, à la première de la liste (le
          // rejet qui suit nommera alors cette classe).
          ({Object classId, String className, int level})? withRoom;
          for (final c in candidates) {
            final count = countsByClassId[c.classId.toString()] ?? 0;
            if (count < limitOf(c)) {
              withRoom = c;
              break;
            }
          }
          resolvedClassId = (withRoom ?? candidates.first).classId;
        }
        // `candidates.isEmpty` : origine réellement inconnue (ne devrait pas
        // arriver pour un sort proposé par l'UI) — `resolvedClassId` reste
        // `null`, fail-open (voir la doc de classe).
      }
    }

    if (resolvedClassId == null) return null;
    final target = preparingClasses.firstWhere(
      (c) => c.classId.toString() == resolvedClassId.toString(),
    );
    final limit = limitOf(target);
    final currentCount = countsByClassId[target.classId.toString()] ?? 0;
    if (enforceLimit && currentCount >= limit) {
      throw CharacterFailure(
        'Limite de sorts préparés atteinte pour ${target.className} '
        '($currentCount/$limit) : ne plus préparer un sort de cette classe '
        "avant d'en préparer un nouveau.",
      );
    }
    return resolvedClassId;
  }

  /// Sorts "toujours préparés" accordés par la/les sous-classe(s) décrites
  /// par [subclassProgress] (`subclass_spells`, `grant_kind =
  /// 'always_prepared'`, filtré par `class_level <= subclassProgress
  /// .classLevel`) — D77 (`docs/dette-technique.md`). Extrait de
  /// [_resolvePreparingClassAndEnforceLimit] pour que le troisième site de
  /// D79 (voir le bloc `initialSpellIds` de [applyLevelUp]) applique
  /// EXACTEMENT la même résolution avant d'appeler
  /// [_preparedSpellCountsByClass] en `excludedSpellIds`, sans dupliquer la
  /// requête/logique entre les deux appelants. Vide si [subclassProgress]
  /// est vide (aucune requête).
  Future<Set<int>> _grantedAlwaysPreparedSpellIds(
    List<({int subclassId, int classLevel})> subclassProgress,
  ) async {
    if (subclassProgress.isEmpty) return const {};
    final grantRows = await _client
        .from('subclass_spells')
        .select('subclass_id, spell_id, class_level')
        .eq('grant_kind', 'always_prepared')
        .inFilter('subclass_id', [
          for (final p in subclassProgress) p.subclassId,
        ]);
    final ids = <int>{};
    for (final grant in grantRows) {
      final grantSubclassId = grant['subclass_id'];
      final grantSpellId = grant['spell_id'];
      final grantClassLevel = grant['class_level'];
      if (grantSubclassId is! num ||
          grantSpellId is! num ||
          grantClassLevel is! num) {
        continue;
      }
      final applies = subclassProgress.any(
        (p) =>
            p.subclassId == grantSubclassId.toInt() &&
            grantClassLevel.toInt() <= p.classLevel,
      );
      if (applies) ids.add(grantSpellId.toInt());
    }
    return ids;
  }

  /// `{classId.toString(): count}` — sorts de niveau >= 1 au statut
  /// 'préparé' de [characterId], groupés par `character_spells
  /// .source_class_id`, restreint à [classIds] (les classes PRÉPARANTES du
  /// personnage, voir [_resolvePreparingClassAndEnforceLimit]). Le niveau du
  /// sort (pour exclure les sorts mineurs — jamais comptés, jamais limités,
  /// voir `PreparedSpellsLimit._countsTowardPreparedLimit`) est embarqué via
  /// la relation `character_spells.spell_id -> spells.id` plutôt qu'une
  /// requête séparée, puis filtré côté Dart (pas via PostgREST, pour rester
  /// indépendant d'une syntaxe de filtre sur colonne embarquée).
  ///
  /// [excludedSpellIds] (D77, `docs/dette-technique.md`) : identifiants de
  /// sorts par ailleurs accordés par une sous-classe (voir l'appelant) —
  /// jamais comptés, même si leur ligne `character_spells` est bien
  /// 'préparé' : exactement l'exclusion déjà appliquée côté affichage
  /// (`CharacterSpellEntry.isAlwaysPrepared`), pour ne jamais rejeter un
  /// sort que l'écran présente pourtant comme encore cochable.
  Future<Map<String, int>> _preparedSpellCountsByClass({
    required String characterId,
    required List<Object> classIds,
    Set<int> excludedSpellIds = const {},
  }) async {
    if (classIds.isEmpty) return const {};
    final rows = await _client
        .from('character_spells')
        .select('spell_id, source_class_id, spells(level)')
        .eq('character_id', characterId)
        .eq('status', SpellStatus.prepared.value)
        .inFilter('source_class_id', classIds);
    final counts = <String, int>{};
    for (final row in rows) {
      final spellId = row['spell_id'];
      if (spellId is num && excludedSpellIds.contains(spellId.toInt())) {
        continue;
      }
      final sourceClassId = row['source_class_id'];
      if (sourceClassId == null) continue;
      final spellRelation = row['spells'];
      final level = spellRelation is Map ? spellRelation['level'] : null;
      if (level is! num || level <= 0) continue;
      final key = sourceClassId.toString();
      counts[key] = (counts[key] ?? 0) + 1;
    }
    return counts;
  }

  @override
  Future<WriteOutcome> setInnateSpellUsesSpent({
    required String characterId,
    required int spellId,
    required int usesSpent,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = spellId.toString();

    // D11 : mise en file réelle, même principe que [castSpell].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.innateSpell,
        targetId: targetId,
        payload: {'spellId': spellId, 'usesSpent': usesSpent},
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.innateSpell,
        targetId: targetId,
        action: () async {
          final characterRow = await _client
              .from('characters')
              .select('id')
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .maybeSingle();
          if (characterRow == null) {
            throw const CharacterFailure(
              'Personnage introuvable.',
              code: CharacterErrorCode.characterNotFound,
            );
          }

          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.innateSpell,
            targetId: targetId,
          );
          await _client
              .from('character_spells')
              .update({'innate_uses_spent': usesSpent})
              .eq('character_id', characterId)
              .eq('spell_id', spellId)
              // Jamais une ligne ordinaire du même sort (lignes en double
              // possibles) : seul un sort inné porte un compteur d'usage.
              .eq('status', SpellStatus.innate.value);
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [updateHp].
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.innateSpell,
          targetId: targetId,
          payload: {'spellId': spellId, 'usesSpent': usesSpent},
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [updateHp].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> useClassFeature({
    required String characterId,
    required int classFeatureId,
    required int usesRemaining,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = classFeatureId.toString();

    // D11 : mise en file réelle, même principe que [castSpell].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.classFeature,
        targetId: targetId,
        payload: {
          'classFeatureId': classFeatureId,
          'usesRemaining': usesRemaining,
        },
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.classFeature,
        targetId: targetId,
        action: () async {
          final characterRow = await _client
              .from('characters')
              .select('id')
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .maybeSingle();
          if (characterRow == null) {
            throw const CharacterFailure(
              'Personnage introuvable.',
              code: CharacterErrorCode.characterNotFound,
            );
          }

          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.classFeature,
            targetId: targetId,
          );
          await _client.from('character_feature_uses').upsert({
            'character_id': characterId,
            'class_feature_id': classFeatureId,
            'uses_remaining': usesRemaining,
          }, onConflict: 'character_id,class_feature_id');
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [updateHp].
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.classFeature,
          targetId: targetId,
          payload: {
            'classFeatureId': classFeatureId,
            'usesRemaining': usesRemaining,
          },
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [updateHp].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> useFeat({
    required String characterId,
    required int featId,
    required int usesRemaining,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = featId.toString();

    // D11 : mise en file réelle, même principe que [useClassFeature].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.feat,
        targetId: targetId,
        payload: {'featId': featId, 'usesRemaining': usesRemaining},
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.feat,
        targetId: targetId,
        action: () async {
          final characterRow = await _client
              .from('characters')
              .select('id')
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .maybeSingle();
          if (characterRow == null) {
            throw const CharacterFailure(
              'Personnage introuvable.',
              code: CharacterErrorCode.characterNotFound,
            );
          }

          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.feat,
            targetId: targetId,
          );
          await _client.from('character_feat_uses').upsert({
            'character_id': characterId,
            'feat_id': featId,
            'uses_remaining': usesRemaining,
          }, onConflict: 'character_id,feat_id');
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [useClassFeature].
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.feat,
          targetId: targetId,
          payload: {'featId': featId, 'usesRemaining': usesRemaining},
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [useClassFeature].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Ticket Project #7 #373 : équivalent EXACT de [useFeat] pour un trait
  /// racial à usage limité plutôt qu'un don (`character_race_trait_uses`
  /// plutôt que `character_feat_uses`).
  @override
  Future<WriteOutcome> useRacialTrait({
    required String characterId,
    required int raceTraitLimitedUseId,
    required int usesRemaining,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = raceTraitLimitedUseId.toString();

    // D11 : mise en file réelle, même principe que [useFeat].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.raceTrait,
        targetId: targetId,
        payload: {
          'raceTraitLimitedUseId': raceTraitLimitedUseId,
          'usesRemaining': usesRemaining,
        },
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.raceTrait,
        targetId: targetId,
        action: () async {
          final characterRow = await _client
              .from('characters')
              .select('id')
              .eq('id', characterId)
              .eq('owner_id', ownerId)
              .maybeSingle();
          if (characterRow == null) {
            throw const CharacterFailure(
              'Personnage introuvable.',
              code: CharacterErrorCode.characterNotFound,
            );
          }

          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.raceTrait,
            targetId: targetId,
          );
          await _client.from('character_race_trait_uses').upsert({
            'character_id': characterId,
            'race_trait_limited_use_id': raceTraitLimitedUseId,
            'uses_remaining': usesRemaining,
          }, onConflict: 'character_id,race_trait_limited_use_id');
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [useFeat].
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.raceTrait,
          targetId: targetId,
          payload: {
            'raceTraitLimitedUseId': raceTraitLimitedUseId,
            'usesRemaining': usesRemaining,
          },
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [useFeat].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Ticket Project #7 #374 : "Bricolage magique" — voir la documentation de
  /// l'interface pour le rationale complet (jamais touché par [applyRest],
  /// [createdAt] choisi par l'appelant, suppression de
  /// [removedInventoryItemId] dans la MÊME action).
  ///
  /// Délègue le corps réel de l'écriture à [investMagicalTinkeringPropertyOnline]
  /// (public, comme [applySpellStateOnline]/[applyInventoryStateOnline]) —
  /// **jamais dupliqué dans `_applyWrite`** (contrairement à
  /// [useClassFeature]/[useFeat]/[useRacialTrait], qui réimplémentent leur
  /// upsert pour éviter d'appeler une méthode qui acquiert elle-même
  /// `runExclusive` depuis l'intérieur du verrou déjà tenu par le
  /// synchroniseur) : `investMagicalTinkeringPropertyOnline` n'acquiert
  /// JAMAIS ce verrou elle-même, seule cette méthode-ci le fait.
  @override
  Future<WriteOutcome> investMagicalTinkeringProperty({
    required String characterId,
    required String inventoryItemId,
    required DateTime createdAt,
    String? removedInventoryItemId,
  }) async {
    final ownerId = _requireOwnerId();
    final targetId = inventoryItemId;
    final write = MagicalTinkeringWrite(
      inventoryItemId: inventoryItemId,
      createdAt: createdAt,
      removedInventoryItemId: removedInventoryItemId,
    );

    // D11 : mise en file réelle, même principe que [useClassFeature].
    if (!await _connectivityChecker.hasConnection()) {
      await _pendingWrites.enqueue(
        characterId: characterId,
        ownerId: ownerId,
        kind: PendingCharacterWriteKind.magicalTinkering,
        targetId: targetId,
        payload: write.toPayload(),
      );
      return WriteOutcome.queued;
    }

    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.magicalTinkering,
        targetId: targetId,
        action: () async {
          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.magicalTinkering,
            targetId: targetId,
          );
          await investMagicalTinkeringPropertyOnline(
            characterId: characterId,
            ownerId: ownerId,
            inventoryItemId: inventoryItemId,
            createdAt: createdAt,
            removedInventoryItemId: removedInventoryItemId,
          );
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [useClassFeature].
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.magicalTinkering,
          targetId: targetId,
          payload: write.toPayload(),
        );
        return WriteOutcome.queued;
      }
      // Remonté à Crashlytics (dette D13) : même rationale que [useClassFeature].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Corps réel de l'écriture de [investMagicalTinkeringProperty] — public
  /// et appelable directement par [PendingCharacterWriteSyncer] (rejeu d'une
  /// entrée `magicalTinkering`, déjà protégé par SON PROPRE verrou
  /// `runExclusive` autour de `_applyWrite`) : **n'acquiert jamais elle-même
  /// ce verrou**, voir la documentation de [investMagicalTinkeringProperty]
  /// pour le rationale complet (même principe que
  /// [applySpellStateOnline]/[applyInventoryStateOnline]/
  /// [applyJournalWriteOnline]).
  Future<void> investMagicalTinkeringPropertyOnline({
    required String characterId,
    required String ownerId,
    required String inventoryItemId,
    required DateTime createdAt,
    String? removedInventoryItemId,
  }) async {
    final characterRow = await _client
        .from('characters')
        .select('id')
        .eq('id', characterId)
        .eq('owner_id', ownerId)
        .maybeSingle();
    if (characterRow == null) {
      throw const CharacterFailure(
        'Personnage introuvable.',
        code: CharacterErrorCode.characterNotFound,
      );
    }

    // L'extinction du plus ancien effet est faite AVANT l'upsert du
    // nouveau : si [removedInventoryItemId] == [inventoryItemId] (ne
    // devrait jamais arriver, l'appelant ne calcule jamais le plus ancien
    // pour un objet déjà actif), l'upsert qui suit resterait de toute
    // façon la dernière écriture, sans effet visible.
    if (removedInventoryItemId != null &&
        removedInventoryItemId != inventoryItemId) {
      await _client
          .from('character_magical_tinkering_properties')
          .delete()
          .eq('character_id', characterId)
          .eq('inventory_item_id', removedInventoryItemId);
    }
    await _client.from('character_magical_tinkering_properties').upsert({
      'character_id': characterId,
      'inventory_item_id': inventoryItemId,
      'created_at': createdAt.toUtc().toIso8601String(),
    }, onConflict: 'character_id,inventory_item_id');
  }

  /// Ticket Project #7 #375 (lève D93) : voir la documentation de
  /// l'interface pour le rationale complet. RPC `set_character_infused_item`
  /// directe — **aucune file de synchro** (même principe que
  /// `combat_repository.dart::_write`) : refus immédiat hors ligne, sans
  /// appel réseau.
  @override
  Future<void> setCharacterInfusedItem({
    required String characterId,
    required String characterClassOptionId,
    String? inventoryId,
    bool? replicaRequiresAttunement,
  }) async {
    if (!await _hasConnectionSafe()) {
      throw mapUnknownCharacterError();
    }
    try {
      await _client.rpc(
        'set_character_infused_item',
        params: {
          'p_character_id': characterId,
          'p_character_class_option_id': characterClassOptionId,
          'p_inventory_id': inventoryId,
          // Jamais envoyé pour une autre infusion que la réplique : leurs
          // appels restent à 3 paramètres (base sans la migration
          // 20261224090000 comprise).
          'p_replica_requires_attunement': ?replicaRequiresAttunement,
        },
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error) {
      if (error is CharacterFailure) rethrow;
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> useInventoryItem({
    required String characterId,
    required String inventoryId,
    required int newQuantity,
  }) async {
    // Session uniquement — voir la documentation de classe ("Isolation
    // cross-utilisateur") : `character_inventory` n'a pas de colonne
    // `owner_id` propre, la RLS (`owns_character(character_id)`) est la
    // garantie d'isolation, même principe que [leaveStory]. Le filtre
    // `.eq('character_id', characterId)` reste une redondance défensive.
    final ownerId = _requireOwnerId();
    try {
      return await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryItem,
        targetId: inventoryId,
        action: () async {
          final pending = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryItem,
            targetId: inventoryId,
          );
          final plan = planInventoryUse(
            pending: pending == null
                ? null
                : parseInventoryItemPayload(pending.payload),
            newQuantity: newQuantity,
            serverQuantity: await _cachedInventoryQuantity(
              ownerId: ownerId,
              characterId: characterId,
              inventoryId: inventoryId,
            ),
          );
          // Un retrait est déjà en file : la ligne est retirée, rien à
          // utiliser (échec explicite plutôt que `rejectedOffline`, qui
          // afficherait « non enregistré hors ligne » à tort).
          if (plan.isRejected) {
            throw const CharacterFailure(
              'Cet objet a déjà été retiré de l\'inventaire.',
            );
          }
          final write = plan.write!;
          final isRemoval = write.op == InventoryItemOp.delete;

          Future<WriteOutcome> queue() async {
            if (!isValidInventoryItemTargetId(inventoryId)) {
              throw const CharacterFailure(
                'Objet introuvable.',
                code: CharacterErrorCode.itemNotFound,
              );
            }
            await _pendingWrites.enqueue(
              characterId: characterId,
              ownerId: ownerId,
              kind: PendingCharacterWriteKind.inventoryItem,
              targetId: inventoryId,
              payload: write.toPayload(),
            );
            if (isRemoval) {
              await _purgePendingInventoryState(
                characterId: characterId,
                ownerId: ownerId,
                inventoryId: inventoryId,
              );
            }
            return WriteOutcome.queued;
          }

          // L'ajout de la ligne est en file : elle n'existe pas côté serveur,
          // l'usage est fusionné dans l'ajout (jamais d'`UPDATE` sur zéro
          // ligne), y compris réseau revenu.
          if (plan.mergedIntoPendingAdd) return queue();
          if (!await _connectivityChecker.hasConnection()) return queue();
          try {
            await applyInventoryItemWriteOnline(
              characterId: characterId,
              inventoryId: inventoryId,
              write: write,
            );
          } on CharacterFailure {
            rethrow;
          } on PostgrestException {
            rethrow;
          } catch (error) {
            if (isTransportFailure(error)) return queue();
            rethrow;
          }
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: pending,
          );
          if (isRemoval) {
            await _purgePendingInventoryState(
              characterId: characterId,
              ownerId: ownerId,
              inventoryId: inventoryId,
            );
          }
          await _detailCache.applyConfirmedInventoryItem(
            ownerId: ownerId,
            characterId: characterId,
            inventoryId: inventoryId,
            write: write,
          );
          return WriteOutcome.synced;
        },
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Quantité de la ligne [inventoryId] dans la fiche en cache : dernière
  /// valeur **confirmée par le serveur** connue (le cache ne reçoit jamais une
  /// valeur seulement mise en file), base de la détection de conflit d'un
  /// usage. `null` si la fiche ou la ligne n'est pas en cache.
  Future<int?> _cachedInventoryQuantity({
    required String ownerId,
    required String characterId,
    required String inventoryId,
  }) async {
    final row = await _detailCache.readRow(
      ownerId: ownerId,
      characterId: characterId,
    );
    final lines = row?['character_inventory'];
    if (lines is! List) return null;
    for (final line in lines) {
      if (line is Map && line['id'] == inventoryId) {
        final quantity = line['quantity'];
        return isValidInventoryUseQuantity(quantity) ? quantity as int : null;
      }
    }
    return null;
  }

  @override
  Future<WriteOutcome> setInventoryItemEquipped({
    required String characterId,
    required String inventoryId,
    required bool equipped,
  }) => _writeInventoryState(
    characterId: characterId,
    inventoryId: inventoryId,
    change: InventoryStatePatch(
      equipped: equipped,
      // Déséquiper efface aussi le set d'arme ; équiper ne le touche jamais.
      hasWeaponSlot: !equipped,
    ),
  );

  @override
  Future<WriteOutcome> equipWeaponToSlot({
    required String characterId,
    required String inventoryId,
    required WeaponSlot slot,
  }) => _writeInventoryState(
    characterId: characterId,
    inventoryId: inventoryId,
    change: InventoryStatePatch(
      equipped: true,
      hasWeaponSlot: true,
      weaponSlot: slot,
    ),
  );

  @override
  Future<WriteOutcome> setInventoryItemAttuned({
    required String characterId,
    required String inventoryId,
    required bool attuned,
  }) => _writeInventoryState(
    characterId: characterId,
    inventoryId: inventoryId,
    change: InventoryStatePatch(attuned: attuned),
  );

  @override
  Future<WriteOutcome> setInventoryItemPriceOverride({
    required String characterId,
    required String inventoryId,
    required num? amount,
    required CurrencyKind? currency,
  }) => _writeInventoryState(
    characterId: characterId,
    inventoryId: inventoryId,
    change: InventoryStatePatch(
      hasPriceOverride: true,
      priceOverrideAmount: amount,
      priceOverrideCurrency: currency,
    ),
  );

  @override
  Future<WriteOutcome> removeInventoryItem({
    required String characterId,
    required String inventoryId,
  }) => _writeInventoryItem(
    characterId: characterId,
    inventoryId: inventoryId,
    requested: const InventoryItemWrite.delete(),
  );

  /// Moteur commun de l'ajout d'objet personnalisé et du retrait (T5b-1, P15),
  /// verrouillé par `runExclusive(characterId, inventoryItem, inventoryId)`
  /// (même verrou que le rejeu et que le réglage d'état de la ligne) :
  ///
  /// - hors ligne, ou erreur de transport : mise en file
  ///   (`inventoryItem`) et [WriteOutcome.queued]. Un retrait met toujours en
  ///   file un **tombstone** (même pour une ligne dont l'ajout est encore en
  ///   file, voir [planInventoryRemoval]) et **purge** l'entrée
  ///   `inventoryState` de la ligne (son rejeu ferait un `UPDATE` sur zéro
  ///   ligne : refus 42501, abandon, alerte parasite) ; un retrait déjà en
  ///   file est idempotent ;
  /// - en ligne : écriture immédiate ([applyInventoryItemWriteOnline], l'ajout
  ///   avec l'UUID client : `INSERT` idempotent), retrait de l'entrée périmée
  ///   (`removeIfUnchanged`), purge de l'état en file (retrait), puis report
  ///   dans le cache de la fiche ;
  /// - refus Postgrest (RLS, contrainte) : échec, rien en file.
  Future<WriteOutcome> _writeInventoryItem({
    required String characterId,
    required String inventoryId,
    required InventoryItemWrite requested,
  }) async {
    final ownerId = _requireOwnerId();
    final isRemoval = requested.op == InventoryItemOp.delete;
    try {
      return await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryItem,
        targetId: inventoryId,
        action: () async {
          final pending = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryItem,
            targetId: inventoryId,
          );
          if (isRemoval &&
              planInventoryRemoval(
                pending: pending == null
                    ? null
                    : parseInventoryItemPayload(pending.payload),
              ).alreadyRemoved) {
            return WriteOutcome.queued;
          }

          Future<WriteOutcome> queue() async {
            // Un identifiant illisible serait supprimé au rejeu : jamais
            // accepté puis perdu en silence.
            if (!isValidInventoryItemTargetId(inventoryId)) {
              throw const CharacterFailure(
                'Objet introuvable.',
                code: CharacterErrorCode.itemNotFound,
              );
            }
            await _pendingWrites.enqueue(
              characterId: characterId,
              ownerId: ownerId,
              kind: PendingCharacterWriteKind.inventoryItem,
              targetId: inventoryId,
              payload: requested.toPayload(),
            );
            if (isRemoval) {
              await _purgePendingInventoryState(
                characterId: characterId,
                ownerId: ownerId,
                inventoryId: inventoryId,
              );
            }
            return WriteOutcome.queued;
          }

          if (!await _connectivityChecker.hasConnection()) return queue();
          try {
            await applyInventoryItemWriteOnline(
              characterId: characterId,
              inventoryId: inventoryId,
              write: requested,
            );
          } on CharacterFailure {
            rethrow;
          } on PostgrestException {
            rethrow;
          } catch (error) {
            if (isTransportFailure(error)) return queue();
            rethrow;
          }
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: pending,
          );
          if (isRemoval) {
            await _purgePendingInventoryState(
              characterId: characterId,
              ownerId: ownerId,
              inventoryId: inventoryId,
            );
          }
          await _detailCache.applyConfirmedInventoryItem(
            ownerId: ownerId,
            characterId: characterId,
            inventoryId: inventoryId,
            write: requested,
          );
          return WriteOutcome.synced;
        },
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Retire l'entrée `inventoryState` en file de la ligne [inventoryId]
  /// (verrou `inventoryState` de la ligne, donc jamais pendant son rejeu), par
  /// `removeIfUnchanged`. Appelée au retrait de la ligne : un réglage d'état
  /// sur une ligne supprimée n'a plus de sens. Best-effort.
  Future<void> _purgePendingInventoryState({
    required String characterId,
    required String ownerId,
    required String inventoryId,
  }) async {
    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryState,
        targetId: inventoryId,
        action: () async {
          final state = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryState,
            targetId: inventoryId,
          );
          if (state != null) await _pendingWrites.removeIfUnchanged(state);
        },
      );
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode.
    }
  }

  /// Écrit [write] sur `character_inventory` pour la ligne [inventoryId] —
  /// partagé par l'écriture en ligne et par le rejeu de la file
  /// (`PendingCharacterWriteSyncer`), donc public comme
  /// [applyJournalWriteOnline]. Toujours filtré par `character_id` (la RLS
  /// reste la garantie d'isolation).
  ///
  /// - ajout : `INSERT` avec l'`id` client. **Idempotent** : un `23505` (clé
  ///   primaire déjà présente, réponse d'un envoi précédent perdue) n'est pas
  ///   une erreur, jamais de doublon — le nom et l'état initial sont alors
  ///   réalignés par un `UPDATE` filtré `id` + `character_id` (zéro ligne :
  ///   [PostgrestException] `42501`, non rejouable) ;
  /// - retrait : `DELETE` ; zéro ligne = déjà supprimée = succès.
  Future<void> applyInventoryItemWriteOnline({
    required String characterId,
    required String inventoryId,
    required InventoryItemWrite write,
  }) async {
    switch (write.op) {
      case InventoryItemOp.add:
        try {
          await _client
              .from('character_inventory')
              .insert(
                write.toInsertColumns(
                  inventoryId: inventoryId,
                  characterId: characterId,
                ),
              );
        } on PostgrestException catch (error) {
          if (error.code != '23505') rethrow;
          final updated = await _client
              .from('character_inventory')
              .update(write.toRealignColumns())
              .eq('id', inventoryId)
              .eq('character_id', characterId)
              .select('id');
          if (updated.isEmpty) throw _noRowAffected('character_inventory');
        }
      case InventoryItemOp.delete:
        await _client
            .from('character_inventory')
            .delete()
            .eq('id', inventoryId)
            .eq('character_id', characterId);
      case InventoryItemOp.quantity:
        // Usage (T5b-3) : quantité absolue (rejeu idempotent) ; 0 = retrait
        // (zéro ligne = succès, comme un tombstone). Sinon `UPDATE` filtré
        // id + personnage : zéro ligne = ligne supprimée ailleurs ou refus
        // RLS silencieux, non rejouable (42501).
        if (write.quantity! <= 0) {
          await _client
              .from('character_inventory')
              .delete()
              .eq('id', inventoryId)
              .eq('character_id', characterId);
          return;
        }
        final updated = await _client
            .from('character_inventory')
            .update({'quantity': write.quantity})
            .eq('id', inventoryId)
            .eq('character_id', characterId)
            .select('id');
        if (updated.isEmpty) throw _noRowAffected('character_inventory');
      case InventoryItemOp.updateCustom:
        // Modification d'un objet personnalisé (P7 PR 4) : instantané complet
        // des colonnes `custom_*`, `null` explicites compris (le client
        // Supabase envoie les `null` d'un `update` tels quels). Zéro ligne =
        // ligne supprimée ailleurs ou refus RLS silencieux : non rejouable
        // (42501), comme l'usage d'un objet.
        final updated = await _client
            .from('character_inventory')
            .update(write.toUpdateColumns())
            .eq('id', inventoryId)
            .eq('character_id', characterId)
            .select('id');
        if (updated.isEmpty) throw _noRowAffected('character_inventory');
    }
  }

  @override
  Future<WriteOutcome> adjustCurrency({
    required String characterId,
    required CurrencyKind currency,
    required int newAmount,
  }) => _writeCurrencyTotals(
    characterId: characterId,
    totals: {currency: newAmount},
  );

  @override
  Future<WriteOutcome> addInventoryItem({
    required String characterId,
    required int itemId,
    required int quantity,
  }) async {
    // Mêmes bornes à l'enfilage et au rejeu : jamais accepté puis supprimé en
    // silence de la file.
    if (!isValidInventoryItemId(itemId)) {
      throw const CharacterFailure(
        'Objet introuvable.',
        code: CharacterErrorCode.itemNotFound,
      );
    }
    if (!isValidInventoryQuantity(quantity)) {
      throw const CharacterFailure(
        'La quantité doit être au moins 1.',
        code: CharacterErrorCode.invalidQuantity,
      );
    }
    // T5b-2 : UUID de ligne généré côté client (même rôle que pour un objet
    // personnalisé) : `INSERT` idempotent, en ligne comme au rejeu. Une ligne
    // par ajout, jamais de fusion de quantité avec une ligne existante.
    return _writeInventoryItem(
      characterId: characterId,
      inventoryId: generateUuidV4(),
      requested: InventoryItemWrite.add(itemId: itemId, quantity: quantity),
    );
  }

  @override
  Future<WriteOutcome> addCustomInventoryItem({
    required String characterId,
    required String customName,
    required int quantity,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
    CustomItemEnrichment? enrichment,
  }) async {
    // Mêmes bornes à l'enfilage et au rejeu : jamais accepté puis supprimé en
    // silence de la file.
    if (!isValidInventoryCustomName(customName)) {
      throw const CharacterFailure(
        'Le nom de l\'objet ne peut pas être vide (200 caractères au plus).',
      );
    }
    if (!isValidInventoryQuantity(quantity)) {
      throw const CharacterFailure(
        'La quantité doit être au moins 1.',
        code: CharacterErrorCode.invalidQuantity,
      );
    }
    if (enrichment != null && !enrichment.isValid) {
      throw const CharacterFailure(
        "Les caractéristiques de l'objet ne sont pas valides.",
      );
    }
    String? nonEmpty(String? value) =>
        value == null || value.isEmpty ? null : value;
    final storedEnrichment = enrichment == null || enrichment.isEmpty
        ? null
        : enrichment;
    // L'UUID de la ligne est généré ici (colonne `uuid` acceptant un `id`
    // explicite) : même identifiant en ligne, en file et au rejeu, donc un
    // `INSERT` idempotent.
    return _writeInventoryItem(
      characterId: characterId,
      inventoryId: generateUuidV4(),
      requested: InventoryItemWrite.add(
        customName: customName,
        quantity: quantity,
        customDescription: nonEmpty(description),
        customDamageDice: nonEmpty(damageDice),
        customDamageType: nonEmpty(damageType),
        customProperties: properties,
        enrichment: storedEnrichment,
        // « Harmoniser maintenant » : état initial de la ligne (jamais pour
        // un objet qui ne requiert pas l'harmonisation).
        state:
            enrichment != null &&
                enrichment.attuneNow &&
                enrichment.requiresAttunement
            ? const InventoryStatePatch(attuned: true)
            : null,
      ),
    );
  }

  @override
  Future<WriteOutcome> updateCustomInventoryItem({
    required String characterId,
    required String inventoryId,
    required String customName,
    required CustomItemEnrichment enrichment,
    String? description,
    String? damageDice,
    String? damageType,
    List<String> properties = const [],
  }) async {
    // Mêmes bornes à l'enfilage et au rejeu : jamais accepté puis supprimé en
    // silence de la file.
    if (!isValidInventoryCustomName(customName)) {
      throw const CharacterFailure(
        'Le nom de l\'objet ne peut pas être vide (200 caractères au plus).',
      );
    }
    if (!enrichment.isValid) {
      throw const CharacterFailure(
        "Les caractéristiques de l'objet ne sont pas valides.",
      );
    }
    if (!isValidInventoryItemTargetId(inventoryId)) {
      throw const CharacterFailure(
        'Objet introuvable.',
        code: CharacterErrorCode.itemNotFound,
      );
    }
    String? nonEmpty(String? value) =>
        value == null || value.isEmpty ? null : value;
    final isWeapon = enrichment.kind == CustomItemKinds.weapon;
    final requested = InventoryItemWrite.updateCustom(
      customName: customName,
      customDescription: nonEmpty(description),
      customDamageDice: isWeapon ? nonEmpty(damageDice) : null,
      customDamageType: isWeapon ? nonEmpty(damageType) : null,
      customProperties: isWeapon ? properties : const [],
      // « Harmoniser maintenant » n'existe pas à l'édition : jamais
      // d'harmonisation automatique.
      enrichment: CustomItemEnrichment(
        kind: enrichment.kind,
        magicBonus: enrichment.magicBonus,
        weight: enrichment.weight,
        requiresAttunement: enrichment.requiresAttunement,
        weaponCategory: enrichment.weaponCategory,
        weaponRange: enrichment.weaponRange,
        acBase: enrichment.acBase,
        armorCategory: enrichment.armorCategory,
      ),
    );
    final ownerId = _requireOwnerId();
    try {
      return await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryItem,
        targetId: inventoryId,
        // Verrou des emplacements d'armure pris après celui de la ligne (ordre
        // documenté sur [_withArmorSlotsLock]) : la vérification de l'objet
        // équipé et l'écriture qui suit ne s'intercalent jamais avec un
        // équipement concurrent.
        action: () => _withArmorSlotsLock(characterId, () async {
          final pending = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryItem,
            targetId: inventoryId,
          );
          final plan = planInventoryCustomUpdate(
            pending: pending == null
                ? null
                : parseInventoryItemPayload(pending.payload),
            requested: requested,
          );
          // Un retrait est déjà en file : la ligne est retirée, rien à modifier.
          if (plan.isRejected) {
            throw const CharacterFailure(
              'Cet objet a déjà été retiré de l\'inventaire.',
            );
          }
          // P7 et décision n° 37 pour un objet équipé : avant toute écriture
          // ou mise en file.
          await _enforceEquippedCustomItemUpdate(
            ownerId: ownerId,
            characterId: characterId,
            inventoryId: inventoryId,
            update: requested,
          );
          final write = plan.write!;
          final dropsAttunement = !(requested.enrichment!.requiresAttunement);

          Future<WriteOutcome> queue() async {
            await _pendingWrites.enqueue(
              characterId: characterId,
              ownerId: ownerId,
              kind: PendingCharacterWriteKind.inventoryItem,
              targetId: inventoryId,
              payload: write.toPayload(),
            );
            if (dropsAttunement) {
              await _clearPendingAttunement(
                characterId: characterId,
                ownerId: ownerId,
                inventoryId: inventoryId,
              );
            }
            return WriteOutcome.queued;
          }

          // L'ajout de la ligne est en file : elle n'existe pas côté serveur,
          // la modification est fusionnée dans l'ajout (jamais d'`UPDATE` sur
          // zéro ligne), y compris réseau revenu.
          if (plan.mergedIntoPendingAdd) return queue();
          if (!await _connectivityChecker.hasConnection()) return queue();
          try {
            await applyInventoryItemWriteOnline(
              characterId: characterId,
              inventoryId: inventoryId,
              write: write,
            );
          } on CharacterFailure {
            rethrow;
          } on PostgrestException {
            rethrow;
          } catch (error) {
            if (isTransportFailure(error)) return queue();
            rethrow;
          }
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: pending,
          );
          if (dropsAttunement) {
            await _clearPendingAttunement(
              characterId: characterId,
              ownerId: ownerId,
              inventoryId: inventoryId,
            );
          }
          await _detailCache.applyConfirmedInventoryItem(
            ownerId: ownerId,
            characterId: characterId,
            inventoryId: inventoryId,
            write: write,
          );
          return WriteOutcome.synced;
        }),
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Retire l'harmonisation d'un éventuel réglage d'état `inventoryState` en
  /// file de la ligne [inventoryId] : un objet qui ne requiert plus
  /// l'harmonisation ne doit pas être ré-harmonisé par le rejeu d'un réglage
  /// plus ancien (ordre de rejeu des entrées non garanti). Best-effort.
  Future<void> _clearPendingAttunement({
    required String characterId,
    required String ownerId,
    required String inventoryId,
  }) async {
    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.inventoryState,
        targetId: inventoryId,
        action: () async {
          final state = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryState,
            targetId: inventoryId,
          );
          if (state == null) return;
          final patch = parseInventoryStatePayload(state.payload);
          if (patch == null || patch.attuned != true) return;
          await _pendingWrites.enqueue(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.inventoryState,
            targetId: inventoryId,
            payload: InventoryStatePatch(
              equipped: patch.equipped,
              hasWeaponSlot: patch.hasWeaponSlot,
              weaponSlot: patch.weaponSlot,
              attuned: false,
            ).toPayload(),
          );
        },
      );
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode.
    }
  }

  @override
  Future<WriteOutcome> addReward({
    required String characterId,
    required Map<CurrencyKind, int> newCurrencyTotals,
    required List<RewardItemDraft> items,
  }) async {
    // T3 : une récompense en monnaie seule (gain/dépense, conversion de
    // pièces) est hors-ligne-capable.
    if (items.isEmpty && newCurrencyTotals.isNotEmpty) {
      return _writeCurrencyTotals(
        characterId: characterId,
        totals: newCurrencyTotals,
      );
    }
    final ownerId = _requireOwnerId();
    if (items.isEmpty) return WriteOutcome.synced;
    return _addRewardWithItems(
      characterId: characterId,
      ownerId: ownerId,
      newCurrencyTotals: newCurrencyTotals,
      items: items,
    );
  }

  /// Butin avec objets (T5b-2) : monnaie (si non vide) puis objets, chaque objet
  /// avec un **UUID client** (`INSERT` idempotent, rejouable sans doublon).
  ///
  /// - hors ligne, ou erreur de transport : tout le butin est mis en file en
  ///   **une seule transaction** ([PendingCharacterWriteQueue.enqueueAll] :
  ///   `currency` + N `inventoryItem`, tout ou rien) — [WriteOutcome.queued] ;
  /// - en ligne : `UPDATE` monnaie ([_writeCurrencyTotals]), puis `INSERT`
  ///   batché des objets. Un échec de transport à l'`INSERT` met **tous** les
  ///   objets en file (si la réponse s'est perdue après un `INSERT` appliqué,
  ///   le rejeu rencontre `23505` = succès : jamais deux fois le même objet) ;
  ///   un refus Postgrest est un échec (rien d'autre n'est mis en file), la
  ///   monnaie déjà écrite le restant. Non atomique côté serveur (monnaie puis
  ///   objets), accepté : chaque ligne est rejouable et idempotente.
  ///
  /// Un objet invalide (ni catalogue ni nom, nom/quantité hors bornes) refuse
  /// tout le butin avant la moindre écriture.
  Future<WriteOutcome> _addRewardWithItems({
    required String characterId,
    required String ownerId,
    required Map<CurrencyKind, int> newCurrencyTotals,
    required List<RewardItemDraft> items,
  }) async {
    String? nonEmpty(String? value) =>
        value == null || value.isEmpty ? null : value;
    final adds = <PendingInventoryAdd>[];
    for (final item in items) {
      final itemId = item.itemId;
      if (itemId != null && !isValidInventoryItemId(itemId)) {
        throw const CharacterFailure(
          'Objet introuvable.',
          code: CharacterErrorCode.itemNotFound,
        );
      }
      if (itemId == null && !isValidInventoryCustomName(item.customName)) {
        throw const CharacterFailure(
          "Le nom de l'objet ne peut pas être vide (200 caractères au plus).",
        );
      }
      if (!isValidInventoryQuantity(item.quantity)) {
        throw const CharacterFailure(
          'La quantité doit être au moins 1.',
          code: CharacterErrorCode.invalidQuantity,
        );
      }
      // Formulaire en deux temps (décision 91) : mêmes règles que
      // [addCustomInventoryItem] (invalide refusé, vide non écrit).
      final enrichment = itemId == null ? item.customEnrichment : null;
      if (enrichment != null && !enrichment.isValid) {
        throw const CharacterFailure(
          "Les caractéristiques de l'objet ne sont pas valides.",
        );
      }
      adds.add(
        PendingInventoryAdd(
          inventoryId: generateUuidV4(),
          write: itemId != null
              ? InventoryItemWrite.add(itemId: itemId, quantity: item.quantity)
              : InventoryItemWrite.add(
                  customName: item.customName,
                  quantity: item.quantity,
                  customDescription: nonEmpty(item.customDescription),
                  customDamageDice: nonEmpty(item.customDamageDice),
                  customDamageType: nonEmpty(item.customDamageType),
                  customProperties: item.customProperties,
                  enrichment: enrichment == null || enrichment.isEmpty
                      ? null
                      : enrichment,
                ),
        ),
      );
    }

    if (newCurrencyTotals.isNotEmpty) {
      // Hors ligne ou transport : la monnaie ET les objets sont mis en file
      // dans la même transaction (`companionAdds`).
      final outcome = await _writeCurrencyTotals(
        characterId: characterId,
        totals: newCurrencyTotals,
        companionAdds: adds,
      );
      if (outcome == WriteOutcome.queued) return outcome;
    } else if (!await _connectivityChecker.hasConnection()) {
      await _enqueueInventoryAdds(characterId, ownerId, adds);
      return WriteOutcome.queued;
    }

    try {
      await _client.from('character_inventory').insert([
        for (final add in adds)
          add.write.toInsertColumns(
            inventoryId: add.inventoryId,
            characterId: characterId,
          ),
      ]);
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        await _enqueueInventoryAdds(characterId, ownerId, adds);
        return WriteOutcome.queued;
      }
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
    for (final add in adds) {
      await _detailCache.applyConfirmedInventoryItem(
        ownerId: ownerId,
        characterId: characterId,
        inventoryId: add.inventoryId,
        write: add.write,
      );
    }
    return WriteOutcome.synced;
  }

  /// Met en file les ajouts d'objets [adds] en une seule transaction.
  Future<void> _enqueueInventoryAdds(
    String characterId,
    String ownerId,
    List<PendingInventoryAdd> adds,
  ) => _pendingWrites.enqueueAll([
    for (final add in adds) _inventoryAddRequest(characterId, ownerId, add),
  ]);

  PendingWriteRequest _inventoryAddRequest(
    String characterId,
    String ownerId,
    PendingInventoryAdd add,
  ) => PendingWriteRequest(
    characterId: characterId,
    ownerId: ownerId,
    kind: PendingCharacterWriteKind.inventoryItem,
    targetId: add.inventoryId,
    payload: add.write.toPayload(),
  );

  @override
  Future<List<InventoryCatalogItem>> fetchInventoryCatalog() async {
    // Frais d'abord (aucun appel réseau), puis réseau, puis repli sur le cache
    // périmé (T5b-2, F20) : même stratégie que
    // `SupabaseCharacterCreationRepository.fetchItemCatalog`. Un cache d'une
    // version antérieure du payload n'est jamais « frais » (refetch en ligne).
    final fresh = await _inventoryCatalogFromCache(maxAge: _catalogCacheTtl);
    if (fresh != null) return fresh;
    // Hors ligne : pas d'appel réseau voué à l'échec (délai), repli direct.
    if (!await _connectivityChecker.hasConnection()) {
      final stale = await _inventoryCatalogFromCache();
      if (stale != null) return stale;
      throw mapUnknownCharacterError();
    }
    try {
      var version = InventoryCatalogCache.payloadVersion;
      List<Map<String, dynamic>> rows;
      try {
        rows = await _client
            .from('items')
            .select(inventoryCatalogItemColumns)
            .order('id', ascending: true);
      } on PostgrestException catch (error) {
        // Ticket Nexus #379 : DeepCore sans `attunement_prerequisites`.
        if (!isMissingColumnErrorCode(error.code)) rethrow;
        version = InventoryCatalogCache.legacyPayloadVersion;
        rows = await _client
            .from('items')
            .select(inventoryCatalogItemColumnsWithoutPrerequisites)
            .order('id', ascending: true);
      }
      final ids = InventoryCatalogRowMapper.collectIds(rows);
      final nameRows = await _fetchTranslationRows(
        entityType: 'item',
        fieldName: 'name',
        entityIds: ids,
      );
      final descriptionRows = await _fetchTranslationRows(
        entityType: 'item',
        fieldName: 'description',
        entityIds: ids,
      );
      final payload = InventoryCatalogCache.buildPayload(
        itemRows: rows,
        nameRows: nameRows,
        descriptionRows: descriptionRows,
        version: version,
      );
      await _writeCacheBestEffort(InventoryCatalogCache.key, payload);
      return _mapInventoryCatalogPayload(payload);
    } on PostgrestException catch (error) {
      final stale = await _inventoryCatalogFromCache();
      if (stale != null) return stale;
      throw mapCharacterError(error);
    } catch (_) {
      final stale = await _inventoryCatalogFromCache();
      if (stale != null) return stale;
      throw mapUnknownCharacterError();
    }
  }

  /// Durée de fraîcheur du cache du catalogue (comme `item_catalog`).
  static const Duration _catalogCacheTtl = Duration(hours: 48);

  /// Catalogue relu du cache : [maxAge] `null` = quel que soit l'âge (repli),
  /// sinon seulement s'il est frais ET au format courant. `null` si absent,
  /// périmé, d'une ancienne version (en mode frais) ou illisible.
  Future<List<InventoryCatalogItem>?> _inventoryCatalogFromCache({
    Duration? maxAge,
  }) async {
    try {
      final cached = maxAge == null
          ? await _cache.get(InventoryCatalogCache.key)
          : await _cache.getFresh(InventoryCatalogCache.key, maxAge: maxAge);
      if (cached is! Map<String, dynamic>) return null;
      if (maxAge != null && !InventoryCatalogCache.isCurrent(cached)) {
        return null;
      }
      return _mapInventoryCatalogPayload(cached);
    } catch (_) {
      // Traité comme « pas de cache » (cache corrompu).
      return null;
    }
  }

  List<InventoryCatalogItem> _mapInventoryCatalogPayload(
    Map<String, dynamic> payload,
  ) {
    final snapshot = InventoryCatalogSnapshot.fromPayload(payload)!;
    return InventoryCatalogRowMapper.toInventoryCatalogItems([
      ...snapshot.itemRows.values,
    ], names: snapshot.names);
  }

  @override
  Future<LevelUpLevelData> fetchLevelUpLevelData({
    required Object classId,
    required int targetLevel,
  }) async {
    try {
      final featureRows = await _client
          .from('class_features')
          .select('id, level, choice_type, uses_per_rest')
          .eq('class_id', classId)
          .eq('level', targetLevel)
          .order('id', ascending: true);

      // `'amelioration_caracteristiques'` (ASI, niveaux 4/8/12/16/19) est
      // traité comme une aptitude automatique, pas une ligne de choix : ce
      // niveau ne déclenche déjà le flux ASI-ou-don qu'au travers de
      // `LevelUpBlockRules.abilityScoreImprovementLevels` (codé en dur, même
      // rationale que l'exclusion de `'invocation'` dans
      // `LevelUpPendingChoiceResolver.resolve`) — sans cette exclusion, cette
      // ligne devient `choiceRow` et bloque tout le flux via
      // `LevelUpBlockRules.evaluate` (`choice_type` non nul et absent de
      // `resolvedChoiceTypes`).
      final choiceRow = featureRows.firstWhere(
        (row) =>
            row['choice_type'] != null &&
            row['choice_type'] != 'amelioration_caracteristiques',
        orElse: () => const <String, dynamic>{},
      );
      final automaticRows = [
        for (final row in featureRows)
          if (row['choice_type'] == null ||
              row['choice_type'] == 'amelioration_caracteristiques')
            row,
      ];

      final featureNames = await _fetchTranslatedNames(
        entityType: 'class_feature',
        entityIds: ClassFeatureRowMapper.collectIds(automaticRows),
      );

      final choiceType = choiceRow.isEmpty
          ? null
          : choiceRow['choice_type'] as String?;
      final choiceClassFeatureId = choiceRow.isEmpty
          ? null
          : (choiceRow['id'] as num).toInt();

      // `'sous_classe'` uniquement : les 2 autres choix résolus (increment 2,
      // `style_combat`/`ennemi_jure`) n'ont pas de table de référence en
      // base, voir `domain/level_up_choice_options.dart` (listes codées en
      // dur, résolues directement dans l'écran).
      final availableSubclasses = choiceType == 'sous_classe'
          ? await _fetchAvailableSubclasses(
              classId: classId,
              targetLevel: targetLevel,
            )
          : const <LevelUpSubclassOption>[];

      return LevelUpLevelData(
        choiceType: choiceType,
        choiceClassFeatureId: choiceClassFeatureId,
        availableSubclasses: availableSubclasses,
        automaticFeatures: [
          for (final row in automaticRows)
            ClassFeatureRowMapper.toCharacterClassFeature(
              row,
              names: featureNames,
              // Ni description ni utilisation à afficher ici (pas la carte
              // "Aptitudes de classe" de l'onglet Compétences, juste le
              // récapitulatif de montée de niveau) : maps vides, jamais
              // consommées puisque ces aptitudes viennent d'être obtenues.
              descriptions: const {},
              usesRemaining: const {},
            ),
        ],
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  /// Sous-classes disponibles pour [classId] à [targetLevel]
  /// (`subclasses.available_from_level = targetLevel`), noms/descriptions
  /// résolus via `translations` — étape "Choix à faire", variante
  /// [LevelUpChoiceKind.subclass]. Appelée uniquement quand
  /// `fetchLevelUpLevelData` a déjà déterminé `choiceType == 'sous_classe'`
  /// pour ce niveau (une requête réseau évitée pour tous les autres cas).
  Future<List<LevelUpSubclassOption>> _fetchAvailableSubclasses({
    required Object classId,
    required int targetLevel,
  }) async {
    final rows = await _client
        .from('subclasses')
        .select('id, available_from_level')
        .eq('class_id', classId)
        .eq('available_from_level', targetLevel)
        .order('id', ascending: true);

    final ids = LevelUpChoiceRowMapper.collectSubclassIds(rows);
    final names = await _fetchTranslatedNames(
      entityType: 'subclass',
      entityIds: ids,
    );
    final descriptions = await _fetchTranslatedField(
      entityType: 'subclass',
      fieldName: 'description',
      entityIds: ids,
    );

    return LevelUpChoiceRowMapper.toSubclassOptions(
      rows,
      names: names,
      descriptions: descriptions,
    );
  }

  /// Lit `feats` avec les colonnes d'étiquette `category`/`source` (P13).
  /// Tolérance de schéma : sur une base antérieure à la migration
  /// `20261112120000_feats_category_source_edition` (colonne inexistante,
  /// SQLSTATE 42703 ou PGRST204), relit sans ces colonnes : aucune pastille
  /// n'est alors affichée. La production possède les colonnes.
  Future<List<Map<String, dynamic>>> _selectFeatsWithTags() async {
    try {
      return await _client
          .from('feats')
          .select('id, prerequisites, ability_increase, category, source');
    } on PostgrestException catch (error) {
      if (error.code != '42703' && error.code != 'PGRST204') rethrow;
      return _client
          .from('feats')
          .select('id, prerequisites, ability_increase');
    }
  }

  @override
  Future<List<LevelUpFeatOption>> fetchAvailableFeats({
    required String characterId,
  }) async {
    try {
      final ownedRows = await _client
          .from('character_feats')
          .select('feat_id')
          .eq('character_id', characterId);
      final ownedIds = {
        for (final row in ownedRows) (row['feat_id'] as num).toInt(),
      };

      final allRows = await _selectFeatsWithTags();
      final availableRows = [
        for (final row in allRows)
          if (!ownedIds.contains((row['id'] as num).toInt())) row,
      ];

      final ids = LevelUpFeatRowMapper.collectFeatIds(availableRows);
      final names = await _fetchTranslatedNames(
        entityType: 'feat',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'feat',
        fieldName: 'description',
        entityIds: ids,
      );

      return LevelUpFeatRowMapper.toFeatOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpInvocationOption>> fetchAvailableInvocations({
    required String characterId,
  }) async {
    try {
      final ownedRows = await _client
          .from('character_invocations')
          .select('invocation_id')
          .eq('character_id', characterId);
      final ownedIds = {
        for (final row in ownedRows) (row['invocation_id'] as num).toInt(),
      };

      final allRows = await _client
          .from('invocations')
          .select('id, prerequisites');
      final availableRows = [
        for (final row in allRows)
          if (!ownedIds.contains((row['id'] as num).toInt())) row,
      ];

      final ids = LevelUpInvocationRowMapper.collectInvocationIds(
        availableRows,
      );
      final names = await _fetchTranslatedNames(
        entityType: 'invocation',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'invocation',
        fieldName: 'description',
        entityIds: ids,
      );

      final cantripNames = await _fetchTranslatedNames(
        entityType: 'spell',
        entityIds: LevelUpInvocationRowMapper.collectCantripSpellIds(
          availableRows,
        ),
      );

      return LevelUpInvocationRowMapper.toInvocationOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
        cantripNames: cantripNames,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpElementalDisciplineOption>>
  fetchAvailableElementalDisciplines({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async {
    try {
      // Ligne `class_features` de ce `choice_type` — une seule dans TOUTE
      // la base (`'discipline_elementaire'` est globalement unique, confirmé
      // par `regles-dnd`), repérée SANS filtre `class_id`/`subclass_id` (voir
      // la documentation de [fetchAvailableElementalDisciplines] :
      // `class_features.class_id` est NULL sur cette ligne de sous-classe, un
      // filtre `.eq('class_id', classId)` ne la retrouve structurellement
      // jamais — régression corrigée, voir D85 du registre de dette
      // technique, `docs/dette-technique.md`). Réutilisée pour CHAQUE palier
      // (voir la documentation de [applyLevelUp]), jamais filtrée par
      // niveau. `null` si introuvable (défensif : ne devrait pas arriver,
      // cette méthode n'est appelée que pour une classe/sous-classe qui
      // déclenche effectivement cette étape) — dans ce cas, aucune
      // discipline n'est jamais considérée "déjà connue" (le filtre
      // ci-dessous reste vide).
      final disciplineFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'discipline_elementaire')
          .limit(1);

      final knownNames = <String>{};
      if (disciplineFeatureRows.isNotEmpty) {
        final disciplineFeatureId = (disciplineFeatureRows.first['id'] as num)
            .toInt();
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .eq('class_feature_id', disciplineFeatureId);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      final allRows = await _client
          .from('class_options')
          .select('id, min_level')
          .eq('subclass_id', subclassId)
          .eq('option_type', 'discipline_elementaire')
          .lte('min_level', targetLevel);

      final ids = LevelUpElementalDisciplineRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpElementalDisciplineRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpManeuverOption>> fetchAvailableManeuvers({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async {
    try {
      // Ligne `class_features` de ce `choice_type` — une seule dans TOUTE
      // la base (`'manoeuvre'` est globalement unique, confirmé par
      // `regles-dnd`), repérée SANS filtre `class_id`/`subclass_id` (voir la
      // documentation de [CharacterRepository.fetchAvailableManeuvers] :
      // contrairement à [fetchAvailableElementalDisciplines],
      // `class_features.class_id` est NULL sur cette ligne de sous-classe,
      // un filtre `.eq('class_id', classId)` ne la retrouverait jamais).
      // `null` si introuvable (défensif) — dans ce cas, aucune manœuvre
      // n'est jamais considérée "déjà connue" (le filtre ci-dessous reste
      // vide).
      final maneuverFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'manoeuvre')
          .limit(1);

      final knownNames = <String>{};
      if (maneuverFeatureRows.isNotEmpty) {
        final maneuverFeatureId = (maneuverFeatureRows.first['id'] as num)
            .toInt();
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .eq('class_feature_id', maneuverFeatureId);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      final allRows = await _client
          .from('class_options')
          .select('id, min_level')
          .eq('subclass_id', subclassId)
          .eq('option_type', 'manoeuvre')
          .lte('min_level', targetLevel);

      final ids = LevelUpManeuverRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpManeuverRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpArcaneShotOption>> fetchAvailableArcaneShots({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async {
    try {
      // Même résolution que [fetchAvailableManeuvers] : `choice_type =
      // 'tir_arcanique'` SEUL (globalement unique, confirmé par
      // `regles-dnd`), jamais `.eq('class_id', classId)` —
      // `class_features.class_id` est NULL sur cette ligne de sous-classe
      // (voir D85/D86 du registre de dette technique,
      // `docs/dette-technique.md`). `null` si introuvable (défensif) — dans
      // ce cas, aucun tir arcanique n'est jamais considéré "déjà connu".
      final arcaneShotFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'tir_arcanique')
          .limit(1);

      final knownNames = <String>{};
      if (arcaneShotFeatureRows.isNotEmpty) {
        final arcaneShotFeatureId = (arcaneShotFeatureRows.first['id'] as num)
            .toInt();
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .eq('class_feature_id', arcaneShotFeatureId);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      final allRows = await _client
          .from('class_options')
          .select('id, min_level')
          .eq('subclass_id', subclassId)
          .eq('option_type', 'tir_arcanique')
          .lte('min_level', targetLevel);

      final ids = LevelUpArcaneShotRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpArcaneShotRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpRuneOption>> fetchAvailableRunes({
    required String characterId,
    required Object classId,
    required int subclassId,
    required int targetLevel,
  }) async {
    try {
      // Même résolution que [fetchAvailableManeuvers] : `choice_type =
      // 'rune'` SEUL (globalement unique, confirmé par `regles-dnd`),
      // jamais `.eq('class_id', classId)` — `class_features.class_id` est
      // NULL sur cette ligne de sous-classe (voir D85/D86 du registre de
      // dette technique, `docs/dette-technique.md`). `null` si introuvable
      // (défensif) — dans ce cas, aucune rune n'est jamais considérée "déjà
      // connue".
      final runeFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'rune')
          .limit(1);

      final knownNames = <String>{};
      if (runeFeatureRows.isNotEmpty) {
        final runeFeatureId = (runeFeatureRows.first['id'] as num).toInt();
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .eq('class_feature_id', runeFeatureId);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      // `min_level <= targetLevel` matérialise à lui seul la règle "2 des 6
      // runes n'ont `min_level = 7` qu'en prérequis, pas en palier de gain"
      // (voir la doc de classe de [RunesKnownProgression]) : au niveau 3
      // seules les 4 runes `min_level = 3` sont candidates, à partir du
      // niveau 10 les 6 le sont.
      final allRows = await _client
          .from('class_options')
          .select('id, min_level')
          .eq('subclass_id', subclassId)
          .eq('option_type', 'rune')
          .lte('min_level', targetLevel);

      final ids = LevelUpRuneRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpRuneRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpInfusionOption>> fetchAvailableInfusions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async {
    try {
      // Aptitude de CLASSE (contrairement à `tir_arcanique`/`rune`/
      // `manoeuvre`, des aptitudes de sous-classe) : `choice_type =
      // 'infusion'` repéré SEUL malgré tout, même prudence que
      // [fetchAvailableManeuvers] plutôt qu'un filtre `.eq('class_id',
      // classId)` — voir la documentation de
      // [CharacterRepository.fetchAvailableInfusions]. `null` si introuvable
      // (défensif) — dans ce cas, aucune infusion n'est jamais considérée
      // "déjà connue".
      final infusionFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'infusion')
          .limit(1);

      final knownNames = <String>{};
      if (infusionFeatureRows.isNotEmpty) {
        final infusionFeatureId = (infusionFeatureRows.first['id'] as num)
            .toInt();
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .eq('class_feature_id', infusionFeatureId);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      final allRows = await _client
          .from('class_options')
          .select('id, min_level, prerequisites')
          .eq('class_id', classId)
          .eq('option_type', 'infusion')
          .lte('min_level', targetLevel);

      final ids = LevelUpInfusionRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpInfusionRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<String>> fetchKnownInfusionNames({
    required String characterId,
  }) async {
    try {
      final infusionFeatureRows = await _client
          .from('class_features')
          .select('id')
          .eq('choice_type', 'infusion')
          .limit(1);
      if (infusionFeatureRows.isEmpty) return const [];
      final infusionFeatureId = (infusionFeatureRows.first['id'] as num)
          .toInt();
      final knownRows = await _client
          .from('character_class_options')
          .select('chosen_value')
          .eq('character_id', characterId)
          .eq('class_feature_id', infusionFeatureId);
      return [
        for (final row in knownRows)
          if (row['chosen_value'] is String) row['chosen_value'] as String,
      ];
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  /// Édition de règles (`characters.edition`) du personnage [characterId] —
  /// `'2014'` par défaut si la colonne ne peut pas être résolue (ne devrait
  /// arriver que pour un personnage déjà rejeté ailleurs par la vérification
  /// d'appartenance). Requête séparée et minimale plutôt que de faire porter
  /// `edition` par chaque méthode publique de ce repository qui en a besoin
  /// (`fetchKnownMetamagicNames`/`fetchAvailableMetamagicOptions` n'ont que
  /// [characterId] comme donnée d'entrée côté personnage, pas
  /// `CharacterDetail.edition` directement) — voir
  /// `presentation/providers/level_up_provider.dart`, qui a déjà cette
  /// valeur sous la main (chargée une seule fois par
  /// `characterDetailProvider`) et ne passe donc jamais par ce chemin pour
  /// son propre gating (échange de Métamagie/substitution outils de voleur).
  Future<String> _fetchCharacterEdition(String characterId) async {
    final rows = await _client
        .from('characters')
        .select('edition')
        .eq('id', characterId)
        .limit(1);
    final edition = rows.firstOrNull?['edition'];
    return edition is String ? edition : '2014';
  }

  /// Lignes `class_features` (`id`, `level`) de [classId] dont `choice_type
  /// = 'metamagie'`, filtrées sur l'édition du personnage [characterId] via
  /// [EditionContentResolver] (préfère la ligne `edition` correspondante,
  /// sinon retombe sur la ligne `edition IS NULL`) — chantier "choix
  /// d'édition 2014/2024 par personnage" : Métamagie (Ensorceleur) a
  /// désormais 2 jeux de lignes par niveau (`edition='2014'` aux niveaux
  /// 3/10/17, `edition='2024'` aux niveaux 2/10/17), qui ne doivent jamais
  /// être mélangés pour un même personnage (sans ce filtre, les niveaux
  /// 10/17, communs aux deux éditions, remonteraient deux lignes chacun).
  /// Triées par `level` croissant — la première (la plus basse) sert
  /// d'ancre unique pour TOUTE écriture de Métamagie (nouvelles options ET
  /// échange), voir la documentation de [fetchAvailableMetamagicOptions].
  /// Liste vide si aucune ligne de ce `choice_type` n'existe pour [classId]
  /// (défensif, contenu non peuplé).
  Future<List<Map<String, dynamic>>> _fetchMetamagicFeatureRows(
    Object classId,
    String characterId,
  ) async {
    final edition = await _fetchCharacterEdition(characterId);
    final rows = await _client
        .from('class_features')
        .select('id, level, edition')
        .eq('class_id', classId)
        .eq('choice_type', 'metamagie')
        .order('level', ascending: true);
    final resolved = EditionContentResolver.resolve(
      _rowsOf(rows),
      edition: edition,
      keyOf: (row) => row['level'],
    )..sort((a, b) => (a['level'] as num).compareTo(b['level'] as num));
    return resolved;
  }

  @override
  Future<List<LevelUpMetamagicOption>> fetchAvailableMetamagicOptions({
    required String characterId,
    required Object classId,
    required int targetLevel,
  }) async {
    try {
      final metamagicFeatureRows = await _fetchMetamagicFeatureRows(
        classId,
        characterId,
      );
      final metamagicFeatureIds = [
        for (final row in metamagicFeatureRows) (row['id'] as num).toInt(),
      ];

      final knownNames = <String>{};
      if (metamagicFeatureIds.isNotEmpty) {
        final knownRows = await _client
            .from('character_class_options')
            .select('chosen_value')
            .eq('character_id', characterId)
            .inFilter('class_feature_id', metamagicFeatureIds);
        knownNames.addAll([
          for (final row in knownRows)
            if (row['chosen_value'] is String) row['chosen_value'] as String,
        ]);
      }

      final allRows = await _client
          .from('class_options')
          .select('id, min_level, prerequisites')
          .eq('class_id', classId)
          .eq('option_type', 'metamagie')
          .lte('min_level', targetLevel);

      final ids = LevelUpMetamagicRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      final availableRows = [
        for (final row in allRows)
          if (!knownNames.contains(names[row['id'].toString()])) row,
      ];

      return LevelUpMetamagicRowMapper.toOptions(
        availableRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<String>> fetchKnownMetamagicNames({
    required String characterId,
    required Object classId,
  }) async {
    try {
      final metamagicFeatureRows = await _fetchMetamagicFeatureRows(
        classId,
        characterId,
      );
      final metamagicFeatureIds = [
        for (final row in metamagicFeatureRows) (row['id'] as num).toInt(),
      ];
      if (metamagicFeatureIds.isEmpty) return const [];
      final knownRows = await _client
          .from('character_class_options')
          .select('chosen_value')
          .eq('character_id', characterId)
          .inFilter('class_feature_id', metamagicFeatureIds);
      return [
        for (final row in knownRows)
          if (row['chosen_value'] is String) row['chosen_value'] as String,
      ];
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<List<LevelUpDraconicAncestryOption>>
  fetchAvailableDraconicAncestryOptions({required Object subclassId}) async {
    try {
      final allRows = await _client
          .from('class_options')
          .select('id, min_level, prerequisites')
          .eq('subclass_id', subclassId)
          .eq('option_type', 'ancetre_draconique');

      final ids = LevelUpDraconicAncestryRowMapper.collectIds(allRows);
      final names = await _fetchTranslatedNames(
        entityType: 'class_option',
        entityIds: ids,
      );
      final descriptions = await _fetchTranslatedField(
        entityType: 'class_option',
        fieldName: 'description',
        entityIds: ids,
      );

      return LevelUpDraconicAncestryRowMapper.toOptions(
        allRows,
        names: names,
        descriptions: descriptions,
      );
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<LevelUpApplyResult> applyLevelUp({
    required String characterId,
    required Object classId,
    required String className,
    required bool isMulticlassing,
    required int hpRolled,
    required String hpMethod,
    required int hpGain,
    LevelUpChoiceSelection? choice,
    List<int> initialSpellIds = const [],
    List<int> invocationIds = const [],
    List<String> elementalDisciplineNames = const [],
    List<String> maneuverNames = const [],
    List<String> arcaneShotNames = const [],
    List<String> runeNames = const [],
    List<String> infusionNames = const [],
    LevelUpInfusionSwap? infusionSwap,
    List<String> metamagicNames = const [],
    LevelUpMetamagicSwap? metamagicSwap,
    List<int> expertiseSkillIds = const [],
    bool expertiseThievesToolsSubstitution = false,
    String? draconicAncestryDamageType,
    List<int> racialInnateSpellIds = const [],
  }) async {
    final ownerId = _requireOwnerId();
    try {
      // D35 du registre de dette technique — voir la documentation de
      // [_blockIfPendingHpWrites] : avant toute lecture/écriture,
      // synchronise puis bloque si un ajustement PV hors ligne reste en
      // attente pour ce personnage (cette méthode relit `current_hp`/
      // `max_hp` depuis le serveur plus bas, et ne doit jamais partir d'une
      // valeur périmée).
      await _blockIfPendingHpWrites(ownerId: ownerId, characterId: characterId);

      final classRows = await _client
          .from('character_classes')
          .select('id, class_id, level')
          .eq('character_id', characterId);
      if (classRows.isEmpty) {
        throw const CharacterFailure(
          'Aucune classe trouvée pour ce personnage : impossible de monter '
          'de niveau.',
        );
      }

      final targetClassIdInt = _classIdAsInt(classId);
      Map<String, dynamic>? existingTargetRow;
      for (final row in classRows) {
        if (_classIdAsInt(row['class_id'] as Object) == targetClassIdInt) {
          existingTargetRow = row;
          break;
        }
      }

      if (isMulticlassing) {
        if (existingTargetRow != null) {
          throw const CharacterFailure(
            'Ce personnage possède déjà cette classe : impossible de la '
            'multiclasser à nouveau.',
          );
        }
        // Défense en profondeur : revérifie les prérequis RAW pour la
        // nouvelle classe ET pour toutes les classes déjà possédées (voir la
        // documentation de [CharacterRepository.applyLevelUp]) — l'UI filtre
        // déjà ces options en amont (`multiclassOptions`,
        // `presentation/providers/level_up_provider.dart`), mais cette
        // méthode ne doit jamais faire confiance uniquement à l'UI pour une
        // écriture, même discipline que le plafond ASI à 20
        // ([_applyAbilityScoreImprovement]).
        final abilityScores = await _fetchAllAbilityScores(characterId);
        if (!MulticlassPrerequisites.meetsRequirement(
          className,
          abilityScores,
        )) {
          throw CharacterFailure(
            "Prérequis de caractéristique non rempli pour '$className' : "
            'multiclassage refusé.',
          );
        }
        final existingClassIds = {
          for (final row in classRows) row['class_id'] as Object,
        };
        final existingClassNames = await _fetchTranslatedNames(
          entityType: 'class',
          entityIds: {for (final id in existingClassIds) id.toString()},
        );
        for (final row in classRows) {
          final existingName =
              existingClassNames[(row['class_id'] as Object).toString()];
          if (existingName == null) {
            // Ne devrait pas arriver (chaque classe possédée a une
            // traduction résolue), mais fail-closed comme partout ailleurs
            // dans cette méthode : impossible de revérifier le prérequis
            // d'une classe déjà possédée sans son nom, donc on refuse le
            // multiclassage par prudence plutôt que de le laisser passer
            // silencieusement sans avoir revérifié son prérequis.
            throw const CharacterFailure(
              "Impossible de vérifier les prérequis d'une classe déjà "
              'possédée : multiclassage refusé par prudence.',
            );
          }
          if (!MulticlassPrerequisites.meetsRequirement(
            existingName,
            abilityScores,
          )) {
            throw CharacterFailure(
              "Prérequis de caractéristique non rempli pour la classe déjà "
              "possédée '$existingName' : multiclassage refusé.",
            );
          }
        }
      } else if (existingTargetRow == null) {
        throw const CharacterFailure(
          'Classe introuvable pour ce personnage : impossible de monter de '
          'niveau.',
        );
      }

      final beforeClassLevel = existingTargetRow == null
          ? 0
          : (existingTargetRow['level'] as num).toInt();
      final newClassLevel = beforeClassLevel + 1;

      final characterRow = await _client
          .from('characters')
          .select('max_hp, current_hp')
          .eq('id', characterId)
          .eq('owner_id', ownerId)
          .maybeSingle();
      if (characterRow == null) {
        throw const CharacterFailure(
          'Personnage introuvable.',
          code: CharacterErrorCode.characterNotFound,
        );
      }
      final newMaxHp = (characterRow['max_hp'] as num).toInt() + hpGain;
      final newCurrentHp = (characterRow['current_hp'] as num).toInt() + hpGain;

      // Compromis assumé, même rationale que
      // `CharacterCreationRepository.createCharacter` (voir sa
      // documentation) : pas de RPC Postgres atomique à cet incrément, ces
      // écritures sont séquentielles côté client. Ordre choisi pour limiter
      // les dégâts d'un échec partiel :
      // 1. `characters` d'abord (si cet update échoue, rien d'autre n'a
      //    encore été écrit) ;
      // 2. `character_classes` (`UPDATE` du niveau si on continue, `INSERT`
      //    d'une nouvelle ligne si on multiclasse) : le choix `subclass_id`
      //    est combiné dans cette même écriture quand [choice] est une
      //    sous-classe, plutôt qu'un appel séparé — même écriture, même
      //    niveau de risque, une requête de moins.
      // 3. `character_spell_slots` (voir [_upsertSpellSlots]), placé ici
      //    plutôt qu'après le choix : ce recalcul ne dépend que des classes/
      //    niveaux déjà écrits à l'étape 2, jamais de [choice], donc rien ne
      //    justifie de le faire attendre derrière un choix optionnel. Même
      //    donnée de jeu vivante que le choix ci-dessous (pas un pur
      //    historique) : un échec à cette étape doit laisser le niveau déjà
      //    incrémenté (visible, corrigible), même rationale que 4.
      // 4. Le choix restant (ASI ou `character_class_options`) et les sorts
      //    de départ d'une nouvelle classe à sorts connus, s'il y en a —
      //    placés ici (juste après le niveau, avant l'historique PV) car ce
      //    sont des données de jeu vivantes au moins aussi significatives
      //    que le niveau lui-même (contrairement à `character_level_hp`, pur
      //    historique) : mieux vaut qu'un échec à cette étape laisse le
      //    niveau déjà incrémenté (visible, corrigible) plutôt que de la
      //    reporter après l'historique, qui doit rester la toute dernière
      //    écriture (voir 5.).
      // 5. `character_level_hp`, purement un historique, toujours en
      //    dernier. Contrairement à `createCharacter`, aucun nettoyage
      //    ("best effort") n'est possible ici : il n'y a pas de ligne
      //    fraîchement créée à supprimer, seulement des colonnes déjà
      //    existantes mises à jour (ou une nouvelle ligne `character_classes`
      //    déjà insérée, cas multiclassage).
      await _client
          .from('characters')
          .update({'max_hp': newMaxHp, 'current_hp': newCurrentHp})
          .eq('id', characterId)
          .eq('owner_id', ownerId);

      if (isMulticlassing) {
        final insertPayload = <String, dynamic>{
          'character_id': characterId,
          'class_id': classId,
          'level': 1,
          'is_primary': false,
          'hit_dice_spent': 0,
        };
        if (choice != null && choice.kind == LevelUpChoiceKind.subclass) {
          insertPayload['subclass_id'] = choice.subclassId;
        }
        await _client.from('character_classes').insert(insertPayload);
      } else {
        final classUpdate = <String, dynamic>{'level': newClassLevel};
        if (choice != null && choice.kind == LevelUpChoiceKind.subclass) {
          classUpdate['subclass_id'] = choice.subclassId;
        }
        await _client
            .from('character_classes')
            .update(classUpdate)
            .eq('id', existingTargetRow!['id']);
      }

      // Classes du personnage avant/après ce niveau, toutes classes
      // confondues — nécessaire au calcul combiné multiclasse des
      // emplacements de sorts (voir [_upsertSpellSlots]). Les noms des
      // classes déjà possédées ont déjà été résolus ci-dessus dans la
      // branche multiclassage ; sinon (branche "continuer"), il faut encore
      // les résoudre ici pour les éventuelles AUTRES classes du personnage
      // (multiclassage antérieur).
      final coClassIds = {
        for (final row in classRows)
          if (_classIdAsInt(row['class_id'] as Object) != targetClassIdInt)
            row['class_id'] as Object,
      };
      final coClassNames = await _fetchTranslatedNames(
        entityType: 'class',
        entityIds: {for (final id in coClassIds) id.toString()},
      );
      final beforeClasses = [
        for (final row in classRows)
          (
            className:
                _classIdAsInt(row['class_id'] as Object) == targetClassIdInt
                ? className
                : (coClassNames[(row['class_id'] as Object).toString()] ?? ''),
            level: (row['level'] as num).toInt(),
          ),
      ];
      final afterClasses = isMulticlassing
          ? [...beforeClasses, (className: className, level: 1)]
          : [
              for (final entry in beforeClasses)
                entry.className == className
                    ? (className: className, level: newClassLevel)
                    : entry,
            ];

      await _upsertSpellSlots(
        characterId: characterId,
        afterClasses: afterClasses,
      );
      await _upsertPactSlot(
        characterId: characterId,
        afterClasses: afterClasses,
      );

      final newTotalLevel = afterClasses.fold(
        0,
        (sum, entry) => sum + entry.level,
      );

      var finalMaxHp = newMaxHp;
      var finalCurrentHp = newCurrentHp;
      if (choice != null) {
        // PV rétroactifs du choix (Constitution augmentée, don Robuste),
        // voir `domain/hit_point_bonus_rules.dart`.
        final retroactiveHp = await _applyChoice(
          characterId: characterId,
          level: newClassLevel,
          totalLevel: newTotalLevel,
          choice: choice,
        );
        if (retroactiveHp != 0) {
          finalMaxHp += retroactiveHp;
          finalCurrentHp += retroactiveHp;
          await _client
              .from('characters')
              .update({'max_hp': finalMaxHp, 'current_hp': finalCurrentHp})
              .eq('id', characterId)
              .eq('owner_id', ownerId);
        }
      }

      if (initialSpellIds.isNotEmpty) {
        // Sorts de départ d'une nouvelle classe "à sorts connus" démarrée au
        // niveau 1 (Barde/Ensorceleur/Occultiste/Rôdeur) — même forme de
        // ligne (`character_spells`, `source_class_id`) que
        // `CharacterCreationRepository.createCharacter` pour les sorts
        // initiaux à la création (voir la documentation de
        // [CharacterRepository.applyLevelUp]) : réutilise la même règle de
        // statut (`SpellcastingRules.statusFor`), sans dupliquer de logique
        // de quotas ici (déjà appliquée côté écran avant d'arriver jusqu'à
        // cette méthode).
        //
        // Revérifiés contre les lignes ORDINAIRES déjà existantes (classe
        // actuelle, autre classe multiclassée...) juste avant l'écriture —
        // même discipline que le bloc [racialInnateSpellIds] plus bas : un
        // multiclassage vers une classe dont la liste de sorts initiaux
        // recoupe un sort déjà connu via sa route ORDINAIRE (ex. "Soins",
        // présent sur plusieurs listes) ne doit jamais tenter de réécrire ce
        // sort (ce qui violerait l'index unique partiel sur
        // `character_spells`, voir dette D10) ; il est ignoré silencieusement
        // et garde son statut/sa classe source d'origine.
        //
        // Jamais filtré contre une ligne 'inné' existante (voir la doc de
        // [initialSpellIds] ci-dessus, D43) : un sort déjà connu UNIQUEMENT
        // via sa route innée garde malgré tout le droit à sa ligne ORDINAIRE
        // séparée — sans conflit avec l'index unique partiel, les deux
        // lignes étant de statuts différents.
        final alreadyOrdinarySpellIds = await _fetchAlreadyOrdinarySpellIds(
          characterId,
        );
        final newInitialSpellIds = {
          for (final spellId in initialSpellIds)
            if (!alreadyOrdinarySpellIds.contains(spellId)) spellId,
        };
        if (newInitialSpellIds.isNotEmpty) {
          final status = SpellcastingRules.statusFor(className);
          var rows = [
            for (final spellId in newInitialSpellIds)
              (spellId: spellId, status: status),
          ];
          // Troisième site de D79 (`docs/dette-technique.md`) : [status]
          // ci-dessus marque TOUT nouveau sort/cantrip d'une classe à
          // préparation (Clerc, Druide, Magicien, Paladin, Artificier)
          // comme `'préparé'`, sans jamais tenir compte du vrai plafond RAW
          // (`PreparedSpellsLimit.limitFor`) — même bug que les deux
          // premiers sites (`CharacterCreationRepository.createCharacter`,
          // `CharacterEditPlanner.plan`), déjà corrigés via
          // `SpellSelectionResolver.capToPreparedLimit`. En pratique,
          // n'affecte QUE le Magicien : c'est la seule classe à préparation
          // présente dans `domain/spells_known_progression.dart
          // ::SpellsKnownProgression.spellsKnownByLevel` (croissance du
          // grimoire, +2 sorts de niveau >= 1 par montée de niveau) —
          // Clerc/Druide/Paladin/Artificier n'y figurent que côté cantrips
          // (toujours niveau 0, jamais plafonnés, voir
          // [SpellSelectionResolver.capRowsToPreparedLimit]), donc
          // [newInitialSpellIds] ne contient jamais de sort de niveau >= 1
          // pour eux à ce stade (voir
          // `presentation/providers/level_up_provider.dart::requiresSpellSelection`).
          // Couvre aussi bien la croissance normale du grimoire À CHAQUE
          // niveau qu'un multiclassage TARDIF vers le Magicien (après le
          // niveau 1 total) : ce dernier ne passe jamais par
          // `CharacterEditPlanner` (réservé au niveau 1 total, voir
          // [CharacterEditPlanner.plan]), seulement par cette méthode.
          //
          // Contrairement aux deux premiers sites (toujours 0 sort déjà
          // préparé de cette classe, personnage fraîchement créé/édité au
          // niveau 1) : ici le plafond doit tenir compte du TOTAL CUMULÉ,
          // pas seulement de [rows] — [alreadyPreparedCounts] rouvre le
          // compteur de [SpellSelectionResolver.capRowsToPreparedLimit] là
          // où `_resolvePreparingClassAndEnforceLimit` (vérification
          // bloquante de [setSpellPrepared]) l'aurait trouvé, même requête
          // ([_preparedSpellCountsByClass]) — jamais recalculé à la main
          // ici. Un multiclassage tardif (classe fraîchement ajoutée) donne
          // naturellement 0 (aucune ligne encore écrite pour [classId]),
          // donc le même code couvre aussi ce cas sans branche séparée.
          //
          // D77 (`docs/dette-technique.md`) : [_preparedSpellCountsByClass]
          // n'exclut les sorts mineurs et les sorts accordés par une
          // sous-classe (domaine de Clerc, serment de Paladin...) QUE si
          // l'appelant lui passe `excludedSpellIds` — jamais automatiquement
          // (point relevé en relecture de code, cette méthode appelait la
          // fonction sans cet argument). [grantedSpellIds] ci-dessous
          // reproduit donc, via [_grantedAlwaysPreparedSpellIds], exactement
          // la même résolution que `_resolvePreparingClassAndEnforceLimit` :
          // sans elle, un sort "toujours préparé" d'une sous-classe du
          // Magicien (aucune à ce jour, mais le code ne doit pas dépendre
          // d'une coïncidence de contenu) porterait AUSSI une ligne
          // ordinaire `character_spells` à 'préparé' et serait compté deux
          // fois, sur-comptant la limite déjà atteinte et rétrogradant à
          // tort un sort de grimoire légitimement préparé.
          if (PreparedSpellsLimit.preparesSpells(className)) {
            final spellLevelRows = await _client
                .from('spells')
                .select('id, level')
                .inFilter('id', newInitialSpellIds.toList());
            final levelById = {
              for (final row in spellLevelRows)
                (row['id'] as num).toInt(): (row['level'] as num).toInt(),
            };
            final abilityKey = PreparedSpellsLimit.abilityKeyFor(className);
            final abilityScores = await _fetchAllAbilityScores(characterId);
            final score = abilityKey == null
                ? 10
                : (abilityScores[abilityKey] ?? 10);
            final limit =
                PreparedSpellsLimit.limitFor(
                  className: className,
                  classLevel: newClassLevel,
                  abilityModifier: AbilityScoreRules.abilityModifier(score),
                ) ??
                1;
            final currentSubclassRows = await _client
                .from('character_classes')
                .select('level, subclass_id')
                .eq('character_id', characterId);
            final currentSubclassProgress =
                <({int subclassId, int classLevel})>[
                  for (final row in currentSubclassRows)
                    if (row['subclass_id'] is num)
                      (
                        subclassId: (row['subclass_id'] as num).toInt(),
                        classLevel: (row['level'] as num?)?.toInt() ?? 0,
                      ),
                ];
            final grantedSpellIds = await _grantedAlwaysPreparedSpellIds(
              currentSubclassProgress,
            );
            final alreadyPreparedCounts = await _preparedSpellCountsByClass(
              characterId: characterId,
              classIds: [classId],
              excludedSpellIds: grantedSpellIds,
            );
            rows = SpellSelectionResolver.capRowsToPreparedLimit(
              rows: rows,
              levelById: levelById,
              limit: limit,
              initialPreparedCount:
                  alreadyPreparedCounts[classId.toString()] ?? 0,
            );
          }
          await _client.from('character_spells').insert([
            for (final row in rows)
              {
                'character_id': characterId,
                'spell_id': row.spellId,
                'status': row.status.value,
                'source_class_id': classId,
              },
          ]);
        }
      }

      if (invocationIds.isNotEmpty) {
        // Invocations occultistes nouvellement choisies (étape
        // "Invocations", voir la documentation de
        // [CharacterRepository.applyLevelUp]) — quota déjà appliqué côté
        // écran (quota effectif, voir `domain/invocations_known_progression.dart`),
        // cette méthode se contente d'écrire les identifiants reçus.
        await _client.from('character_invocations').insert([
          for (final invocationId in invocationIds)
            {'character_id': characterId, 'invocation_id': invocationId},
        ]);
      }

      if (elementalDisciplineNames.isNotEmpty) {
        // Disciplines élémentaires nouvellement choisies (étape
        // "Disciplines élémentaires", Moine/Voie des quatre éléments, voir
        // la documentation de [CharacterRepository.applyLevelUp]) — quota
        // déjà appliqué côté écran (même discipline que [invocationIds]
        // ci-dessus), cette méthode se contente de résoudre le
        // `class_feature_id` et d'écrire les `chosen_value` reçus.
        //
        // Repérée via `choice_type = 'discipline_elementaire'` SEUL (ce
        // `choice_type` est globalement unique dans toute la base, confirmé
        // par `regles-dnd`), jamais via `.eq('class_id', classId)` —
        // `class_features.class_id` est NULL sur cette ligne de sous-classe,
        // un tel filtre ne la retrouve structurellement jamais (régression
        // corrigée, voir D85 du registre de dette technique,
        // `docs/dette-technique.md`, et la documentation de
        // [fetchAvailableElementalDisciplines]). Une seule ligne
        // `class_features` de ce `choice_type` existe en base à ce jour
        // (voir `domain/level_up_block_reason.dart`) — réutilisée pour
        // CHAQUE palier (3/6/11/17), jamais une par palier : contrairement à
        // `fetchLevelUpLevelData` (scopé au niveau ciblé), cette recherche
        // n'est PAS filtrée par niveau.
        final disciplineFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'discipline_elementaire')
            .limit(1);
        if (disciplineFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Discipline élémentaire : aptitude de classe introuvable pour '
            'cette classe.',
          );
        }
        final disciplineFeatureId = (disciplineFeatureRows.first['id'] as num)
            .toInt();
        await _client.from('character_class_options').insert([
          for (final name in elementalDisciplineNames)
            {
              'character_id': characterId,
              'class_feature_id': disciplineFeatureId,
              'level': newClassLevel,
              'chosen_value': name,
            },
        ]);
      }

      if (maneuverNames.isNotEmpty) {
        // Manœuvres nouvellement choisies (étape "Manœuvres", Guerrier
        // Maître de guerre, voir la documentation de
        // [CharacterRepository.applyLevelUp]) — quota déjà appliqué côté
        // écran (même discipline que [invocationIds]/
        // [elementalDisciplineNames] ci-dessus).
        //
        // **Résolution plus prudente que [elementalDisciplineNames]** :
        // repérée SEULE via `choice_type = 'manoeuvre'` (globalement unique
        // dans toute la base, confirmé par `regles-dnd`), jamais via
        // `.eq('class_id', classId)` — `class_features.class_id` est NULL
        // sur cette ligne de sous-classe (voir D85 du registre de dette
        // technique, `docs/dette-technique.md`, et la documentation de
        // [fetchAvailableManeuvers]). Une seule ligne existe en base à ce
        // jour (niveau 3 uniquement) — réutilisée pour CHAQUE palier
        // (3/7/10/15), jamais une par palier, même convention que
        // [elementalDisciplineNames].
        final maneuverFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'manoeuvre')
            .limit(1);
        if (maneuverFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Manœuvre : aptitude de classe introuvable.',
          );
        }
        final maneuverFeatureId = (maneuverFeatureRows.first['id'] as num)
            .toInt();
        await _client.from('character_class_options').insert([
          for (final name in maneuverNames)
            {
              'character_id': characterId,
              'class_feature_id': maneuverFeatureId,
              'level': newClassLevel,
              'chosen_value': name,
            },
        ]);
      }

      if (arcaneShotNames.isNotEmpty) {
        // Tirs arcaniques nouvellement choisis (étape "Tirs arcaniques",
        // Guerrier Archer arcanique) — même patron que [maneuverNames]
        // ci-dessus (résolution `choice_type` SEUL, une seule ligne
        // `class_features` réutilisée pour CHAQUE palier 3/7/10/15/18).
        final arcaneShotFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'tir_arcanique')
            .limit(1);
        if (arcaneShotFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Tir arcanique : aptitude de classe introuvable.',
          );
        }
        final arcaneShotFeatureId = (arcaneShotFeatureRows.first['id'] as num)
            .toInt();
        await _client.from('character_class_options').insert([
          for (final name in arcaneShotNames)
            {
              'character_id': characterId,
              'class_feature_id': arcaneShotFeatureId,
              'level': newClassLevel,
              'chosen_value': name,
            },
        ]);
      }

      if (runeNames.isNotEmpty) {
        // Runes nouvellement choisies (étape "Runes", Guerrier Chevalier
        // runique) — même patron que [maneuverNames] ci-dessus (résolution
        // `choice_type` SEUL, une seule ligne `class_features` réutilisée
        // pour CHAQUE palier 3/10/18).
        final runeFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'rune')
            .limit(1);
        if (runeFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Rune : aptitude de classe introuvable.',
          );
        }
        final runeFeatureId = (runeFeatureRows.first['id'] as num).toInt();
        await _client.from('character_class_options').insert([
          for (final name in runeNames)
            {
              'character_id': characterId,
              'class_feature_id': runeFeatureId,
              'level': newClassLevel,
              'chosen_value': name,
            },
        ]);
      }

      // Infusions nouvellement choisies ET/OU échange d'une infusion déjà
      // connue (étape "Infusions", Artificier) — [infusionNames]/
      // [infusionSwap] partagent la même ligne `class_features`
      // (`choice_type = 'infusion'`, aptitude de CLASSE, id=1296), résolue
      // une seule fois si l'un ou l'autre est non vide/non nul — voir la
      // documentation de [CharacterRepository.applyLevelUp] pour la
      // divergence de modèle assumée de [infusionSwap] (D93 du registre de
      // dette technique, `docs/dette-technique.md`).
      if (infusionNames.isNotEmpty || infusionSwap != null) {
        final infusionFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'infusion')
            .limit(1);
        if (infusionFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Infusion : aptitude de classe introuvable.',
          );
        }
        final infusionFeatureId = (infusionFeatureRows.first['id'] as num)
            .toInt();

        // Ticket Project #7 #375 (lève D93) : ancrage `class_option_id`
        // (PR DeepCore #92), résolu par correspondance de nom contre
        // `class_options` (`option_type = 'infusion'`) — voir
        // [_resolveInfusionClassOptionIds]. `null` pour un nom sans
        // correspondance (jamais bloquant, `chosen_value` reste la source de
        // vérité d'affichage).
        final infusionClassOptionIdsByName =
            await _resolveInfusionClassOptionIds(
              classId: classId,
              names: {
                ...infusionNames,
                if (infusionSwap != null) infusionSwap.addedName,
              },
            );

        if (infusionNames.isNotEmpty) {
          await _client.from('character_class_options').insert([
            for (final name in infusionNames)
              {
                'character_id': characterId,
                'class_feature_id': infusionFeatureId,
                'level': newClassLevel,
                'chosen_value': name,
                'class_option_id':
                    infusionClassOptionIdsByName[name.toLowerCase()],
              },
          ]);
        }

        if (infusionSwap != null) {
          // Jamais un simple `UPDATE` du `chosen_value` (voir la
          // documentation de [infusionSwap] : une ligne porte aussi `level`,
          // celui où l'infusion a été APPRISE à l'origine — un `UPDATE`
          // réécrirait silencieusement ce niveau d'origine sur l'infusion de
          // remplacement). Revérifié contre la base juste avant l'écriture
          // (même discipline défensive que [_applyAbilityScoreImprovement]/
          // [_fetchAlreadyOrdinarySpellIds], jamais de confiance aveugle
          // dans la lecture de l'appelant) : `INSERT` d'abord, puis `DELETE`
          // par `id` explicite (jamais par `chosen_value` directement, pour
          // ne supprimer qu'UNE seule ligne même en cas d'homonymie
          // improbable) — ordre volontairement inversé par rapport à un
          // DELETE-puis-INSERT naïf (revue de code-reviewer avant merge) :
          // si l'INSERT échoue (coupure réseau...), aucune infusion connue
          // n'est perdue ; si c'est le DELETE qui échoue après un INSERT
          // réussi, le pire résultat est un doublon visible et inoffensif,
          // jamais une perte de donnée silencieuse.
          final removedRows = await _client
              .from('character_class_options')
              .select('id')
              .eq('character_id', characterId)
              .eq('class_feature_id', infusionFeatureId)
              .eq('chosen_value', infusionSwap.removedName)
              .limit(1);
          if (removedRows.isEmpty) {
            throw CharacterFailure(
              'Infusion "${infusionSwap.removedName}" introuvable parmi les '
              'infusions déjà connues.',
            );
          }
          await _client.from('character_class_options').insert({
            'character_id': characterId,
            'class_feature_id': infusionFeatureId,
            'level': newClassLevel,
            'chosen_value': infusionSwap.addedName,
            'class_option_id':
                infusionClassOptionIdsByName[infusionSwap.addedName
                    .toLowerCase()],
          });
          // Ticket Nexus #379 (R2) : l'objet qui portait l'infusion retirée
          // la perd (suppression en cascade de `character_infused_items`) —
          // son harmonisation aussi, sauf s'il la requiert par lui-même. Le
          // déclencheur DeepCore `character_infused_items_end_attunement`
          // (20261224090000) le fait côté base ; refait ici pour le cache et
          // pour une base sans ce déclencheur (idempotent).
          // État du porteur lu AVANT le DELETE : une fois le déclencheur
          // actif, une relecture verrait déjà `is_attuned = false` et ni le
          // cache ni une harmonisation en file ne seraient corrigés.
          final carrierRows = await _client
              .from('character_infused_items')
              .select(
                'inventory_id, character_inventory(is_attuned, '
                'custom_requires_attunement, items(requires_attunement))',
              )
              .eq('character_class_option_id', removedRows.first['id']);
          await _client
              .from('character_class_options')
              .delete()
              .eq('id', removedRows.first['id']);
          await _endAttunementOfUninfusedItems(
            characterId: characterId,
            carrierRows: carrierRows,
          );
        }
      }

      // Options de Métamagie nouvellement choisies ET/OU échange d'une
      // option déjà connue (étape "Métamagie", Ensorceleur) —
      // [metamagicNames]/[metamagicSwap] partagent la même ancre
      // `class_features` (3 lignes en base, une par palier 3/10/17 — la
      // plus basse prise comme ancre unique, voir
      // [_fetchMetamagicFeatureRows] et la documentation de
      // [CharacterRepository.applyLevelUp]), résolue une seule fois si l'un
      // ou l'autre est non vide/non nul. Même patron défensif que
      // [infusionSwap] (INSERT puis DELETE par `id` explicite, jamais
      // l'inverse) pour la même raison : ne jamais perdre une option connue
      // si le DELETE échoue après un INSERT réussi.
      if (metamagicNames.isNotEmpty || metamagicSwap != null) {
        final metamagicFeatureRows = await _fetchMetamagicFeatureRows(
          classId,
          characterId,
        );
        if (metamagicFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Métamagie : aptitude de classe introuvable.',
          );
        }
        final metamagicFeatureId = (metamagicFeatureRows.first['id'] as num)
            .toInt();

        if (metamagicNames.isNotEmpty) {
          await _client.from('character_class_options').insert([
            for (final name in metamagicNames)
              {
                'character_id': characterId,
                'class_feature_id': metamagicFeatureId,
                'level': newClassLevel,
                'chosen_value': name,
              },
          ]);
        }

        if (metamagicSwap != null) {
          final removedRows = await _client
              .from('character_class_options')
              .select('id')
              .eq('character_id', characterId)
              .eq('class_feature_id', metamagicFeatureId)
              .eq('chosen_value', metamagicSwap.removedName)
              .limit(1);
          if (removedRows.isEmpty) {
            throw CharacterFailure(
              'Métamagie "${metamagicSwap.removedName}" introuvable parmi '
              'les options déjà connues.',
            );
          }
          await _client.from('character_class_options').insert({
            'character_id': characterId,
            'class_feature_id': metamagicFeatureId,
            'level': newClassLevel,
            'chosen_value': metamagicSwap.addedName,
          });
          await _client
              .from('character_class_options')
              .delete()
              .eq('id', removedRows.first['id']);
        }
      }

      // Expertise (Barde/Roublard) : contrairement à tout ce qui précède,
      // n'écrit jamais `character_class_options` pour les compétences
      // elles-mêmes — voir la documentation de
      // [CharacterRepository.applyLevelUp] : l'effet RAW se matérialise
      // directement sur `character_skill_proficiencies.proficiency`, déjà
      // la source de vérité lue par `CharacterDetail.skills`/
      // `SkillBonusCalculator`.
      if (expertiseSkillIds.isNotEmpty) {
        final currentRows = await _client
            .from('character_skill_proficiencies')
            .select('skill_id, proficiency')
            .eq('character_id', characterId)
            .inFilter('skill_id', expertiseSkillIds);
        final currentProficiencyBySkillId = {
          for (final row in currentRows)
            (row['skill_id'] as num).toInt(): row['proficiency'] as String?,
        };
        for (final skillId in expertiseSkillIds) {
          if (currentProficiencyBySkillId[skillId] != 'competente') {
            throw const CharacterFailure(
              'Expertise : une des compétences choisies n\'est plus '
              'maîtrisée — revenez en arrière et choisissez à nouveau.',
            );
          }
        }
        await _client
            .from('character_skill_proficiencies')
            .update({'proficiency': 'expertise'})
            .eq('character_id', characterId)
            .inFilter('skill_id', expertiseSkillIds);
      }

      // Substitution Roublard "Expertise des outils de voleur" (édition
      // 2014 UNIQUEMENT — voir la documentation de
      // [CharacterRepository.applyLevelUp]) : simple marqueur texte libre
      // (aucun bonus calculé n'existe pour les outils dans l'app
      // aujourd'hui), `class_feature_id` résolu via [classId]+[newClassLevel]
      // (une seule ligne `class_features` existe pour `('expertise',
      // classId, newClassLevel)`, contrairement à la Métamagie qui en a 3
      // pour la même classe) — cette ligne a `edition` NULL (s'applique aux
      // deux éditions, voir `docs/cahier-des-charges`), donc pas besoin de
      // [EditionContentResolver] ici : seul le comportement (proposer ou
      // non cette substitution à l'appelant) diffère par édition, pas le
      // contenu lui-même.
      if (expertiseThievesToolsSubstitution) {
        final expertiseFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('class_id', classId)
            .eq('choice_type', 'expertise')
            .eq('level', newClassLevel)
            .limit(1);
        if (expertiseFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Expertise : aptitude de classe introuvable à ce niveau.',
          );
        }
        final expertiseFeatureId = (expertiseFeatureRows.first['id'] as num)
            .toInt();
        await _client.from('character_class_options').insert({
          'character_id': characterId,
          'class_feature_id': expertiseFeatureId,
          'level': newClassLevel,
          'chosen_value': 'Outils de voleur',
        });
      }

      // Ascendance draconique (Ensorceleur, Lignage draconique, niveau 1 de
      // sous-classe UNIQUEMENT) : choix figé à vie, `class_feature_id`
      // résolu via `choice_type` SEUL (aptitude de SOUS-CLASSE, `class_id`
      // NULL sur cette ligne — même prudence que [maneuverNames]/
      // [runeNames]).
      if (draconicAncestryDamageType != null) {
        final draconicFeatureRows = await _client
            .from('class_features')
            .select('id')
            .eq('choice_type', 'ancetre_draconique')
            .limit(1);
        if (draconicFeatureRows.isEmpty) {
          throw const CharacterFailure(
            'Ancêtre draconique : aptitude de sous-classe introuvable.',
          );
        }
        final draconicFeatureId = (draconicFeatureRows.first['id'] as num)
            .toInt();
        await _client.from('character_class_options').insert({
          'character_id': characterId,
          'class_feature_id': draconicFeatureId,
          'level': newClassLevel,
          'chosen_value': draconicAncestryDamageType,
        });
      }

      if (racialInnateSpellIds.isNotEmpty) {
        // Sorts innés raciaux devenus accessibles à ce nouveau niveau TOTAL
        // (voir la documentation de [CharacterRepository.applyLevelUp]) —
        // revérifiés contre les lignes 'inné' DÉJÀ EXISTANTES juste avant
        // l'écriture (jamais de confiance aveugle dans la lecture de
        // l'appelant, même discipline que [_applyAbilityScoreImprovement]) :
        // une ligne 'inné' déjà écrite à un niveau antérieur n'est jamais
        // réécrite (violerait l'index unique partiel dédié, D10).
        //
        // Jamais filtré contre `_fetchKnownSpellIds` (toute route confondue)
        // : décision de Matthias du 10/10/2026, cohérente avec D43 — un sort
        // déjà connu par sa seule route ORDINAIRE (classe) garde malgré tout
        // le droit à sa ligne 'inné' séparée, les deux routes RAW étant
        // indépendantes (voir la doc de [racialInnateSpellIds] ci-dessus).
        // Avant cette décision, filtrer ici aussi (en plus du filtre déjà
        // retiré côté `level_up_provider.dart`) aurait rendu ce correctif
        // sans effet : la ligne 'inné' aurait quand même été silencieusement
        // abandonnée à l'écriture.
        final alreadyInnateSpellIds = await _fetchAlreadyInnateSpellIds(
          characterId,
        );
        final newRacialSpellIds = {
          for (final spellId in racialInnateSpellIds)
            if (!alreadyInnateSpellIds.contains(spellId)) spellId,
        };
        if (newRacialSpellIds.isNotEmpty) {
          await _client.from('character_spells').insert([
            for (final spellId in newRacialSpellIds)
              {
                'character_id': characterId,
                'spell_id': spellId,
                'status': SpellStatus.innate.value,
                'source_class_id': null,
              },
          ]);
        }
      }

      await _client.from('character_level_hp').insert({
        'character_id': characterId,
        'level': newTotalLevel,
        'hp_rolled': hpRolled,
        'method': hpMethod,
      });

      return LevelUpApplyResult(
        newLevel: newTotalLevel,
        newMaxHp: finalMaxHp,
        newCurrentHp: finalCurrentHp,
      );
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      // Remonté à Crashlytics (dette D13) : montée de niveau, écriture
      // multi-tables sans vraie transaction — un bug silencieux ici
      // pourrait laisser le personnage dans un état de niveau partiellement
      // appliqué sans jamais être signalé.
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<WriteOutcome> applyRest({
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) async {
    final ownerId = _requireOwnerId();

    // D11 du registre de dette technique (09/10/2026) : mise en file réelle
    // si hors ligne — voir la documentation de
    // [CharacterRepository.applyRest]. Contrairement à [castSpell]/
    // [setInnateSpellUsesSpent]/[useClassFeature] (qui vérifient toujours
    // l'appartenance du personnage même hors ligne avant... non, en fait eux
    // non plus : ce cas retourne directement [WriteOutcome.queued] sans
    // tenter aucune lecture/écriture serveur, y compris le garde-fou D35 de
    // [applyRestOnline] (qui ferait un aller-retour réseau best-effort pour
    // rien tant qu'il n'y a aucune connectivité).
    if (!await _connectivityChecker.hasConnection()) {
      return _enqueueRestUnlessPending(
        characterId: characterId,
        ownerId: ownerId,
        type: type,
        className: className,
        hitDiceSpentByClassId: hitDiceSpentByClassId,
        appliedGain: appliedGain,
        hitDiceRecoveredByClassId: hitDiceRecoveredByClassId,
      );
    }

    // Verrouillé (D33) : même rationale que `updateHp`, cette fois contre une
    // synchronisation différée du MÊME repos mis en file (voir
    // `PendingCharacterWriteSyncer.sync`, qui appelle [applyRestOnline] sous
    // le même verrou `(characterId, rest, '')`).
    try {
      await _pendingWrites.runExclusive(
        characterId: characterId,
        kind: PendingCharacterWriteKind.rest,
        targetId: '',
        action: () async {
          // Relevé AVANT l'écriture en ligne (même principe que `updateHp`) :
          // un repos resté en file depuis une tentative hors ligne
          // précédente, pas encore synchronisée, est désormais périmé par ce
          // nouveau repos EN LIGNE qui vient de (re)calculer l'état correct
          // depuis des lectures serveur fraîches — le laisser serait rejoué
          // par erreur à la prochaine synchro et appliquerait un second
          // repos non désiré par-dessus celui-ci.
          final supersededWrite = await _pendingWriteBeforeOnlineWrite(
            characterId: characterId,
            ownerId: ownerId,
            kind: PendingCharacterWriteKind.rest,
            targetId: '',
          );
          await applyRestOnline(
            ownerId: ownerId,
            characterId: characterId,
            type: type,
            className: className,
            hitDiceSpentByClassId: hitDiceSpentByClassId,
            appliedGain: appliedGain,
            hitDiceRecoveredByClassId: hitDiceRecoveredByClassId,
          );
          // `columns: null` : un repos touche de nombreuses tables, jamais
          // réductible aux colonnes `characters` que
          // [CharacterDetailCache.applyConfirmedColumns] sait patcher — voir
          // la documentation de [_recordConfirmedWrite].
          await _recordConfirmedWrite(
            characterId: characterId,
            ownerId: ownerId,
            columns: null,
            supersededWrite: supersededWrite,
          );
        },
      );
      return WriteOutcome.synced;
    } on CharacterFailure {
      rethrow;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (error, stackTrace) {
      if (isTransportFailure(error)) {
        // Dette D12 : même rationale que [updateHp] — connectivité déclarée
        // active, mais la requête n'a jamais abouti dans le délai global.
        return _enqueueRestUnlessPending(
          characterId: characterId,
          ownerId: ownerId,
          type: type,
          className: className,
          hitDiceSpentByClassId: hitDiceSpentByClassId,
          appliedGain: appliedGain,
          hitDiceRecoveredByClassId: hitDiceRecoveredByClassId,
        );
      }
      // Remonté à Crashlytics (dette D13) : repos, écriture multi-étapes
      // sans vraie transaction — même rationale que [applyLevelUp].
      reportNonFatal(error, stackTrace);
      throw mapUnknownCharacterError();
    }
  }

  /// Met un repos en file **seulement si aucun repos n'y est déjà en
  /// attente** pour ce personnage (D187) : la file n'a qu'une entrée `rest`
  /// par personnage (rejouer deux repos à partir d'un état serveur périmé
  /// n'aurait pas de sens RAW) et un second repos remplaçait silencieusement
  /// le premier. Retourne [WriteOutcome.queued] (mis en file) ou
  /// [WriteOutcome.restAlreadyPending] (rien n'a été écrit ni mis en file, le
  /// repos en attente est intact). Sous le verrou de la clé `(rest)` : la
  /// vérification et l'ajout ne peuvent pas s'intercaler avec un rejeu.
  Future<WriteOutcome> _enqueueRestUnlessPending({
    required String characterId,
    required String ownerId,
    required RestType type,
    required String className,
    required Map<String, int> hitDiceSpentByClassId,
    required int appliedGain,
    required Map<String, int> hitDiceRecoveredByClassId,
  }) {
    return _pendingWrites.runExclusive(
      characterId: characterId,
      kind: PendingCharacterWriteKind.rest,
      targetId: '',
      action: () async {
        final existing = await _pendingWriteBeforeOnlineWrite(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.rest,
          targetId: '',
        );
        if (existing != null) return WriteOutcome.restAlreadyPending;
        await _pendingWrites.enqueue(
          characterId: characterId,
          ownerId: ownerId,
          kind: PendingCharacterWriteKind.rest,
          targetId: '',
          payload: {
            'type': type.name,
            'className': className,
            'hitDiceSpentByClassId': hitDiceSpentByClassId,
            'appliedGain': appliedGain,
            'hitDiceRecoveredByClassId': hitDiceRecoveredByClassId,
          },
        );
        return WriteOutcome.queued;
      },
    );
  }

  /// Exécute la logique complète d'un repos **déjà en ligne** — ancien corps
  /// intégral d'[applyRest] avant D11, extrait dans sa propre méthode pour
  /// être rejouable à l'identique par [PendingCharacterWriteSyncer] quand un
  /// repos mis en file (hors ligne) est enfin synchronisé, sans dupliquer
  /// cette logique à deux endroits (un repos touche trop de tables pour que
  /// la dupliquer soit raisonnable, contrairement aux quelques lignes de
  /// `castSpell`/`setInnateSpellUsesSpent`/`useClassFeature` que
  /// `PendingCharacterWriteSyncer` réimplémente directement).
  ///
  /// Méthode volontairement PUBLIQUE (pas de préfixe `_`) bien que jamais
  /// destinée à un écran : `PendingCharacterWriteSyncer` vit dans un autre
  /// fichier (`pending_character_write_syncer.dart`) et ne peut pas appeler
  /// une méthode privée de cette classe. **Un écran ne doit jamais l'appeler
  /// directement** — toujours via [applyRest] (interface
  /// [CharacterRepository]), seule à gérer la vérification de connectivité
  /// et la mise en file (voir sa documentation).
  ///
  /// Ne catch/mappe plus aucune exception elle-même (contrairement à l'ancien
  /// [applyRest] avant son extraction) : [CharacterFailure]/
  /// [PostgrestException]/toute autre erreur remontent telles quelles — ses
  /// deux appelants ([applyRest] ci-dessus, et
  /// `PendingCharacterWriteSyncer.sync`) ont besoin d'inspecter des choses
  /// différentes sur l'erreur brute ([applyRest] la mappe en
  /// [CharacterFailure] pour l'écran ; le synchroniseur inspecte le `code`
  /// brut d'une [PostgrestException] pour la classification D34) — un seul
  /// mapping ici aurait cassé l'un des deux usages.
  Future<void> applyRestOnline({
    required String ownerId,
    required String characterId,
    required RestType type,
    required String className,
    Map<String, int> hitDiceSpentByClassId = const {},
    int appliedGain = 0,
    Map<String, int> hitDiceRecoveredByClassId = const {},
  }) async {
    // D35 du registre de dette technique — voir la documentation de
    // [_blockIfPendingHpWrites], appelée en tout premier (avant même
    // la vérification d'appartenance ci-dessous) UNIQUEMENT quand cette
    // méthode va effectivement relire/réécrire `current_hp` plus bas : un
    // repos long (toujours), ou un repos court avec [appliedGain] > 0
    // (seule condition qui déclenche la relecture/écriture de
    // `current_hp`/`max_hp` plus bas, voir le bloc `if (appliedGain > 0)`
    // ci-dessous — un repos court avec seulement [hitDiceSpentByClassId] non
    // vide écrit `hit_dice_spent` mais jamais `current_hp`, par exemple
    // quand les PV sont déjà au maximum). Le RAW 5e interdit `appliedGain >
    // 0` sans dé de vie dépensé, donc cette condition ne risque jamais de
    // sous-bloquer un repos court qui touche réellement `current_hp`. Un
    // repos court sans dé de vie dépensé (ou sans PV restauré) ne lit ni
    // n'écrit jamais ces colonnes et n'a donc aucune raison d'être bloqué
    // par un ajustement PV hors ligne encore en attente pour ce
    // personnage.
    if (type == RestType.long || appliedGain > 0) {
      await _blockIfPendingHpWrites(ownerId: ownerId, characterId: characterId);
    }

    // Vérification d'appartenance explicite — avant toute écriture, y
    // compris pour un repos court qui ne touche jamais `characters` : sans
    // ce garde-fou, un repos court n'aurait aucune requête filtrée sur
    // `owner_id`, ne reposant que sur la RLS de
    // `character_classes`/`class_features` (lecture seule) pour
    // l'isolation — insuffisant pour l'écriture `character_feature_uses`
    // qui suit. Existence/`owner_id` uniquement à ce stade : `current_hp`/
    // `max_hp` sont relus juste avant chaque écriture de `current_hp` (plus
    // bas), pas ici — voir la note sur la fenêtre de course dans la
    // documentation de [applyRest], pour que les étapes qui n'en dépendent
    // pas (`character_classes`, dés de vie) soient faites en premier.
    final ownerCheck = await _client
        .from('characters')
        .select('id')
        .eq('id', characterId)
        .eq('owner_id', ownerId)
        .maybeSingle();
    if (ownerCheck == null) {
      throw const CharacterFailure(
        'Personnage introuvable.',
        code: CharacterErrorCode.characterNotFound,
      );
    }

    // Toutes les classes du personnage (multiclassage inclus) — utilisées
    // pour retrouver la classe primaire (savoir à quelle ligne s'applique
    // [className]), pour recalculer les emplacements de sorts (niveau de
    // lanceur combiné de *toutes* les classes, voir [_resetSpellSlots]),
    // pour retrouver un éventuel Occultiste (magie de pacte), pour
    // réinitialiser les aptitudes de *toutes* les classes ET de leurs
    // éventuelles sous-classes déjà choisies (voir [_resetFeatureUses] : la
    // lecture de la fiche, `_buildCharacterDetailPayload`/
    // `_mapCharacterDetailPayload`, gère déjà explicitement ce cas, un repos
    // doit suivre la même règle plutôt qu'ignorer silencieusement les
    // classes secondaires ou les sous-classes — `subclass_id` sélectionné
    // ci-dessous pour cette seule raison, [className]/dés de vie ne s'en
    // servent pas), et pour le suivi des dés de vie de *toutes* les classes
    // (dépense/récupération ci-dessous, décision chef de projet du
    // 10/10/2026 — avant elle, seule la classe primaire était lue/écrite,
    // RAW-incorrect dès qu'il y avait une deuxième classe).
    final classRows = await _client
        .from('character_classes')
        .select('id, class_id, subclass_id, level, is_primary, hit_dice_spent')
        .eq('character_id', characterId);

    // Classe primaire : ne sert plus qu'à savoir à quelle ligne s'applique
    // [className] (emplacements de sorts ci-dessous) — le suivi des dés de
    // vie porte maintenant sur *toutes* les lignes de [classRows], voir
    // plus bas. Reste une map vide (jamais `null`) si aucune classe n'est
    // marquée primaire : chaque site d'utilisation ci-dessous garde déjà
    // cette garde (`isNotEmpty`).
    final primaryClassRow = classRows.firstWhere(
      (row) => row['is_primary'] == true,
      orElse: () => const <String, dynamic>{},
    );

    // Noms (français) de toutes les classes du personnage, résolus une
    // seule fois pour les deux usages ci-dessous : emplacements de sorts
    // multiclasses (repos long) et recherche de l'Occultiste (magie de
    // pacte, repos court ET long). Lecture seule, placée avant toute
    // écriture : si elle échoue, le repos échoue sans avoir rien écrit.
    // Aucune requête si le personnage n'a aucune classe.
    final restClassNames = await _fetchTranslatedNames(
      entityType: 'class',
      entityIds: {
        for (final row in classRows) (row['class_id'] as Object).toString(),
      },
    );
    // Pour [_resetFeatureUses], mais lus avant toute écriture : un repos coupé
    // après la récupération des dés de vie est rejoué en entier, et les rend
    // une seconde fois. Chaque lecture placée après elle augmente ce risque.
    final levelScaledFeatureNames = await _fetchLevelScaledFeatureNames(
      restClassNames.values,
    );

    if (type == RestType.long) {
      if (classRows.isNotEmpty) {
        // Même convention que [applyLevelUp] pour construire la liste des
        // classes : [className] (résolu par l'appelant) nomme la classe
        // primaire, les autres classes sont nommées depuis `translations`
        // (chaîne vide si la traduction manque : classe alors traitée
        // comme non lanceuse, jamais une erreur).
        await _resetSpellSlots(
          characterId: characterId,
          classes: [
            for (final row in classRows)
              (
                className: identical(row, primaryClassRow)
                    ? className
                    : (restClassNames[(row['class_id'] as Object).toString()] ??
                          ''),
                level: (row['level'] as num).toInt(),
              ),
          ],
        );
      }

      // Sorts innés de niveau >= 1 (lancés sans emplacement, une fois par
      // repos long — `domain/innate_spell_usage.dart`) : compteur d'usages
      // dépensés remis à 0 au repos LONG uniquement, jamais au repos court.
      // Hors du bloc `classRows.isNotEmpty` : un sort inné vient de la
      // race, pas d'une classe. Filtré sur les seules lignes réellement
      // dépensées.
      //
      // Placé ICI, avant la récupération des dés de vie ci-dessous : cette
      // dernière est RELATIVE (`hit_dice_spent - max(1, level ~/ 2)`), donc
      // non rejouable. Tout ce qui précède cette remise à zéro (emplacements
      // de sorts) et elle-même sont idempotents : si elle échoue, le repos
      // peut être rejoué sans que le joueur récupère deux fois ses dés de
      // vie.
      await _client
          .from('character_spells')
          .update({'innate_uses_spent': 0})
          .eq('character_id', characterId)
          .gt('innate_uses_spent', 0);

      // Récupération RAW 5e des dés de vie, par classe/pool (décision chef
      // de projet du 10/10/2026) : le NOMBRE récupéré (moitié du niveau
      // TOTAL du personnage, au moins 1) et sa répartition entre pools sont
      // déjà entièrement calculés côté appelant
      // (`domain/hit_dice_recovery_calculator.dart`, voir
      // [hitDiceRecoveredByClassId]) — cette méthode ne fait qu'écrire le
      // résultat, jamais une classe primaire seule comme avant ce correctif
      // (RAW-incorrect dès qu'il y avait une deuxième classe : le niveau
      // total était ignoré). Silencieux côté UI si [hitDiceRecoveredByClassId]
      // est vide (personnage sans aucun dé dépensé) — aucune écriture, pour
      // ne pas générer d'`UPDATE` inutile. Faite avant la relecture de
      // `max_hp` ci-dessous (indépendante de `characters`) — même discipline
      // que le repos court : les étapes qui ne dépendent pas de
      // `current_hp`/`max_hp` sont faites en premier, pour minimiser la
      // fenêtre entre la lecture et l'écriture finale de `current_hp`.
      await _applyHitDiceDeltas(
        classRows,
        deltaByClassId: hitDiceRecoveredByClassId,
        nextSpent: (currentSpent, delta, level) =>
            math.max(0, currentSpent - delta),
      );

      // Relecture de `max_hp` juste avant l'écriture de `current_hp` —
      // dernière chose lue avant cette écriture, voir la documentation de
      // [applyRest]. Moins critique que le delta du repos court
      // (`current_hp = max_hp` reste idempotent quel que soit l'ordre
      // d'arrivée d'écritures concurrentes), mais même discipline
      // appliquée par cohérence.
      final characterRow = await _client
          .from('characters')
          .select('max_hp')
          .eq('id', characterId)
          .eq('owner_id', ownerId)
          .maybeSingle();
      if (characterRow == null) {
        throw const CharacterFailure(
          'Personnage introuvable.',
          code: CharacterErrorCode.characterNotFound,
        );
      }
      final maxHp = (characterRow['max_hp'] as num).toInt();

      await _client
          .from('characters')
          .update({
            'current_hp': maxHp,
            'temporary_hp': 0,
            // `characters.last_long_rest_at` (chantier "Notifications" —
            // `docs/cahier-des-charges/15-profil-parametres.md` section 3) :
            // alimente le rappel de repos long côté backend
            // (edge function/table `notification_preferences`, dépôt web).
            // Même requête que `current_hp`/`temporary_hp` ci-dessus, jamais
            // un aller-retour réseau séparé.
            'last_long_rest_at': DateTime.now().toUtc().toIso8601String(),
          })
          .eq('id', characterId)
          .eq('owner_id', ownerId);
    } else {
      // Repos court avec dépense de dés de vie (règle RAW 5e) : les dés
      // sont dépensés que le jet restaure ou non des PV (ex. PV déjà au
      // maximum, voir `rest_sheet.dart`) — ces deux écritures sont donc
      // indépendantes l'une de l'autre, et doivent chacune pouvoir
      // s'exécuter sans l'autre : [appliedGain] > 0 ne doit JAMAIS dépendre
      // de [hitDiceSpentByClassId] non vide (correctif code-reviewer —
      // avant lui, un repos mis en file par une version antérieure de
      // l'app, avec l'ancien payload `diceSpent`/`appliedGain` scalaires
      // (sans les clés `hitDiceSpentByClassId`/`hitDiceRecoveredByClassId`),
      // décodait silencieusement [hitDiceSpentByClassId] en map vide — le
      // bloc entier était alors sauté, perdant les PV restaurés par un dé
      // de vie déjà dépensé par le joueur, sans jamais lever d'erreur ni
      // laisser l'entrée rejouable). Le joueur choisit lui-même, pool par
      // pool, combien de dés de CHAQUE classe il dépense (décision chef de
      // projet du 10/10/2026) : cette méthode ne fait qu'écrire le résultat
      // déjà calculé côté appelant, jamais une classe primaire seule comme
      // avant ce correctif.
      if (hitDiceSpentByClassId.isNotEmpty) {
        await _applyHitDiceDeltas(
          classRows,
          deltaByClassId: hitDiceSpentByClassId,
          nextSpent: (currentSpent, delta, level) =>
              math.min(level, currentSpent + delta),
        );
      }

      if (appliedGain > 0) {
        // Relit `current_hp`/`max_hp` ici, juste avant le calcul et
        // l'écriture du delta — dernière chose lue avant cette écriture,
        // après l'étape ci-dessus (dés de vie) qui n'en dépend pas. Ajoute
        // ensuite [appliedGain] à cette valeur *serveur* fraîchement lue
        // (jamais un `UPDATE` en valeur absolue) puis reclampe à `max_hp`
        // par sécurité — voir la documentation de [applyRest] pour la
        // rationale (même principe que [applyLevelUp]).
        final characterRow = await _client
            .from('characters')
            .select('current_hp, max_hp')
            .eq('id', characterId)
            .eq('owner_id', ownerId)
            .maybeSingle();
        if (characterRow == null) {
          throw const CharacterFailure(
            'Personnage introuvable.',
            code: CharacterErrorCode.characterNotFound,
          );
        }
        final currentHp = (characterRow['current_hp'] as num).toInt();
        final maxHp = (characterRow['max_hp'] as num).toInt();
        final newCurrentHp = math.min(currentHp + appliedGain, maxHp);
        await _client
            .from('characters')
            .update({'current_hp': newCurrentHp})
            .eq('id', characterId)
            .eq('owner_id', ownerId);
      }
    }

    // Magie de pacte de l'Occultiste (RAW 5e) : recharge au repos COURT ET
    // long, contrairement aux emplacements classiques ci-dessus (repos long
    // uniquement) — placé ici, en dehors du `if/else` ci-dessus, pour
    // s'exécuter dans les deux cas. L'Occultiste peut être une classe
    // SECONDAIRE (contrairement à [primaryClassRow], qui ne sert plus qu'à
    // nommer la classe primaire pour les emplacements de sorts ci-dessus) :
    // résolue depuis [classRows] (TOUTES les classes) et [restClassNames]
    // (noms déjà résolus plus haut). Circuit indépendant des emplacements
    // classiques :
    // l'Occultiste n'entre jamais dans le niveau de lanceur combiné
    // ([SpellSlotProgression.totalsForClasses] l'ignore), donc ses charges
    // ne sont jamais comptées deux fois.
    if (classRows.isNotEmpty) {
      Map<String, dynamic>? occultisteRow;
      for (final row in classRows) {
        if (restClassNames[(row['class_id'] as Object).toString()] ==
            'Occultiste') {
          occultisteRow = row;
          break;
        }
      }
      if (occultisteRow != null) {
        await _resetPactSlot(
          characterId: characterId,
          occultisteLevel: (occultisteRow['level'] as num).toInt(),
        );
      }
    }

    if (classRows.isNotEmpty) {
      final classIds = <Object>{
        for (final row in classRows) row['class_id'] as Object,
      };
      final classLevels = <String, int>{
        for (final row in classRows)
          (row['class_id'] as Object).toString(): (row['level'] as num).toInt(),
      };
      final subclassIds = <Object>{
        for (final row in classRows)
          if (row['subclass_id'] != null) row['subclass_id'] as Object,
      };
      final subclassLevels = <String, int>{
        for (final row in classRows)
          if (row['subclass_id'] != null)
            (row['subclass_id'] as Object).toString(): (row['level'] as num)
                .toInt(),
      };
      await _resetFeatureUses(
        characterId: characterId,
        classIds: classIds,
        classLevels: classLevels,
        subclassIds: subclassIds,
        subclassLevels: subclassLevels,
        classNames: restClassNames,
        subclassClassNames: CharacterDetailRowMapper.subclassClassNamesOf(
          classRows,
          classNames: restClassNames,
        ),
        levelScaledFeatureNames: levelScaledFeatureNames,
        onlyShortRest: type == RestType.short,
      );
    }

    // Ticket Project #7 #372 : recharge des dons à usage limité par repos
    // (`feats.uses_per_rest`/`character_feat_uses`) — chemin RÉEL de reset
    // (ce `applyRestOnline`, pas la RPC SQL `apply_rest`, voir la
    // documentation de [applyRest]), hors du `if (classRows.isNotEmpty)`
    // ci-dessus : un don n'est jamais lié à une classe (contrairement aux
    // aptitudes de classe), ce bloc doit s'exécuter même pour un personnage
    // sans classe connue (ne devrait pas arriver en pratique).
    await _resetFeatUses(
      characterId: characterId,
      onlyShortRest: type == RestType.short,
    );

    // Ticket Project #7 #373 : équivalent EXACT du bloc ci-dessus pour les
    // traits raciaux à usage limité (`race_trait_limited_uses`/
    // `character_race_trait_uses`) — chemin RÉEL de reset, voir
    // [_resetRaceTraitUses]. Un trait racial n'est jamais lié à une classe
    // (comme un don), même rationale pour le placer hors du `if
    // (classRows.isNotEmpty)` ci-dessus.
    await _resetRaceTraitUses(
      characterId: characterId,
      onlyShortRest: type == RestType.short,
    );
  }

  /// Écrit `character_classes.hit_dice_spent` pour chaque ligne de
  /// [classRows] concernée par [deltaByClassId] (clé = `class_id` en
  /// chaîne, voir [applyRest]/[applyRestOnline]) — un `UPDATE` par ligne
  /// réellement modifiée, jamais pour les autres (même garde-fou "aucune
  /// écriture inutile" que l'ancien code mono-classe-primaire qu'elle
  /// remplace). [nextSpent] calcule la nouvelle valeur à partir du dépensé
  /// courant, du delta demandé et du niveau de CETTE classe (plafond
  /// `level` à la dépense via [math.min], plancher `0` à la récupération via
  /// [math.max] — voir les deux appelants). Une entrée de [deltaByClassId]
  /// dont la clé ne correspond à aucune ligne de [classRows] est simplement
  /// ignorée (défensif, voir la documentation de [applyRest]).
  Future<void> _applyHitDiceDeltas(
    List<Map<String, dynamic>> classRows, {
    required Map<String, int> deltaByClassId,
    required int Function(int currentSpent, int delta, int level) nextSpent,
  }) async {
    if (deltaByClassId.isEmpty) return;
    for (final row in classRows) {
      final delta = deltaByClassId[(row['class_id'] as Object).toString()];
      if (delta == null || delta == 0) continue;
      final level = (row['level'] as num).toInt();
      final currentSpent = (row['hit_dice_spent'] as num?)?.toInt() ?? 0;
      final updatedSpent = nextSpent(currentSpent, delta, level);
      if (updatedSpent != currentSpent) {
        await _client
            .from('character_classes')
            .update({'hit_dice_spent': updatedSpent})
            .eq('id', row['id']);
      }
    }
  }

  @override
  Future<WriteOutcome> updateStoryFields({
    required String characterId,
    String? appearanceText,
    String? traitsText,
    String? idealsText,
    String? bondsText,
    String? flawsText,
    String? backstoryText,
    String? alliesText,
    String? featuresText,
    String? treasureText,
  }) async {
    final ownerId = _requireOwnerId();

    // Voir la documentation de [CharacterRepository.updateStoryFields] :
    // jamais mis en file, même règle que [useInventoryItem].
    if (!await _connectivityChecker.hasConnection()) {
      return WriteOutcome.rejectedOffline;
    }

    try {
      await _client
          .from('characters')
          .update({
            // Coalescé vers `''` (jamais `null` littéral) — voir la
            // documentation de [CharacterRepository.updateStoryFields].
            'appearance_text': appearanceText ?? '',
            'traits_text': traitsText ?? '',
            'ideals_text': idealsText ?? '',
            'bonds_text': bondsText ?? '',
            'flaws_text': flawsText ?? '',
            'backstory_text': backstoryText ?? '',
            'allies_text': alliesText ?? '',
            'features_text': featuresText ?? '',
            'treasure_text': treasureText ?? '',
          })
          .eq('id', characterId)
          .eq('owner_id', ownerId);
      return WriteOutcome.synced;
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  @override
  Future<void> leaveStory({required String characterCampaignId}) async {
    // Garde-fou session — voir la documentation de
    // [CharacterRepository.leaveStory] : ce filtre n'est *pas* réutilisé
    // dans la requête ci-dessous (aucune colonne `owner_id` sur
    // `character_campaigns`), la RLS reste la seule garantie réelle.
    _requireOwnerId();
    try {
      await _client
          .from('character_campaigns')
          .delete()
          .eq('id', characterCampaignId);
    } on PostgrestException catch (error) {
      throw mapCharacterError(error);
    } catch (_) {
      throw mapUnknownCharacterError();
    }
  }

  /// Repos long uniquement : réinitialise `character_spell_slots` pour
  /// [classes] — TOUTES les classes du personnage, multiclassage inclus — en
  /// recalculant les totaux via [SpellSlotProgression.totalsForClasses], la
  /// même fonction que [_upsertSpellSlots] (montée de niveau) : une seule
  /// classe lanceuse garde sa propre table, deux ou plus passent au niveau
  /// de lanceur combiné, l'Occultiste est toujours ignoré (magie de pacte,
  /// voir [_resetPactSlot]). Un calcul sur la seule classe primaire laissait
  /// un Guerrier/Magicien sans aucun emplacement restauré et écrasait à la
  /// baisse les totaux d'un personnage à deux classes lanceuses.
  ///
  /// Recalcul plutôt que simple remise à 0 des lignes existantes (décision
  /// chef de projet, revue QA) : `character_spell_slots` est désormais
  /// initialisée à la création de personnage et à l'import XML
  /// (`CharacterCreationRepository.createCharacter`/
  /// `XmlImportRepository.saveImportedCharacter`, via
  /// [SpellSlotProgression.nonZeroSlotTotals] — voir D14 du registre de
  /// dette), mais ce correctif est seulement partiel : un personnage lanceur
  /// de sorts créé avant ce chantier, ou créé par un autre chemin que ces
  /// deux-là, peut toujours avoir zéro ligne `character_spell_slots`. Un
  /// simple `UPDATE` ne ferait alors rien, et un repos long resterait sans
  /// effet visible sur ses emplacements.
  ///
  /// Pour chaque niveau de sort dont le total calculé est `> 0` : upsert de
  /// `slots_total` (valeur calculée, qui remplace la valeur stockée même si
  /// celle-ci était supérieure — comportement inchangé) et `slots_used = 0`
  /// (jamais préservé, contrairement à [_upsertSpellSlots] : c'est tout le
  /// sens d'un repos long). Aucune ligne créée pour un niveau de sort à 0,
  /// même convention que [_upsertSpellSlots]/
  /// `CharacterDetailRowMapper.parseSpellSlots`.
  ///
  /// Lignes déjà en base pour un niveau de sort HORS calcul (total calculé
  /// à 0 — ex. donnée héritée d'un ancien état du personnage) : jamais
  /// supprimées, `slots_total` jamais modifié, seul `slots_used` est remis à
  /// 0 quand il ne l'est pas déjà (un repos long restaure tous les
  /// emplacements existants ; décider de supprimer ces lignes relèverait
  /// d'un autre chantier). Aucune écriture si rien n'est à restaurer (classe
  /// non lanceuse ou Occultiste seul, sans ligne consommée).
  Future<void> _resetSpellSlots({
    required String characterId,
    required List<({String className, int level})> classes,
  }) async {
    final totals = SpellSlotProgression.totalsForClasses(classes);
    final payload = [
      for (var i = 0; i < totals.length; i++)
        if (totals[i] > 0)
          {
            'character_id': characterId,
            'slot_level': i + 1,
            'slots_total': totals[i],
            'slots_used': 0,
          },
    ];

    final existingRows = await _client
        .from('character_spell_slots')
        .select('slot_level, slots_used')
        .eq('character_id', characterId);
    final staleUsedLevels = <int>[];
    for (final row in existingRows) {
      final slotLevel = (row['slot_level'] as num?)?.toInt();
      if (slotLevel == null) continue;
      final isComputed =
          slotLevel >= 1 &&
          slotLevel <= totals.length &&
          totals[slotLevel - 1] > 0;
      final used = (row['slots_used'] as num?)?.toInt() ?? 0;
      if (!isComputed && used != 0) staleUsedLevels.add(slotLevel);
    }
    staleUsedLevels.sort();

    if (payload.isNotEmpty) {
      await _client
          .from('character_spell_slots')
          .upsert(payload, onConflict: 'character_id,slot_level');
    }
    if (staleUsedLevels.isNotEmpty) {
      await _client
          .from('character_spell_slots')
          .update({'slots_used': 0})
          .eq('character_id', characterId)
          .inFilter('slot_level', staleUsedLevels);
    }
  }

  /// Réinitialise (upsert) `character_feature_uses.uses_remaining` pour les
  /// `class_features` de **toutes** les classes du personnage ([classIds])
  /// ET de leurs éventuelles sous-classes déjà choisies ([subclassIds])
  /// atteintes par leur niveau respectif ([classLevels]/[subclassLevels]) —
  /// personnage multiclassé inclus. Réutilise littéralement
  /// [ClassFeatureRowMapper.filterAttained], même règle de filtrage que la
  /// lecture de la fiche (`_buildCharacterDetailPayload`/
  /// `_mapCharacterDetailPayload`, qui gère déjà explicitement ce cas pour la
  /// même raison : "pour un personnage multiclassé où plusieurs
  /// `class_id`... sont mélangés").
  ///
  /// [subclassIds]/[subclassLevels] ajoutés en même temps que le correctif
  /// d'affichage de `_buildCharacterDetailPayload` (voir sa documentation) —
  /// avant cet ajout, une aptitude de sous-classe à usage limité (ex. une
  /// discipline du Moine Voie des quatre éléments hors coût en ki) n'était
  /// de toute façon jamais affichée nulle part, donc jamais utilisable
  /// (`useClassFeature` n'est atteignable que depuis la carte "APTITUDES DE
  /// CLASSE") ; une fois le correctif d'affichage appliqué seul, une telle
  /// aptitude serait devenue utilisable sans jamais être rechargée par un
  /// repos — corrigé ici en même temps plutôt que livré comme régression
  /// connue.
  ///
  /// [onlyShortRest] détermine quelles aptitudes à usage limité sont
  /// rechargées (voir [_rechargedAmount]) : `false` pour un repos long
  /// (toutes, quel que soit leur `rest_type`), `true` pour un repos court
  /// (seulement `rest_type == 'repos_court'`).
  ///
  /// Upsert (jamais un simple `UPDATE`) : `character_feature_uses` n'est
  /// jamais initialisée à la création de personnage ni à la montée de
  /// niveau (gap pré-existant documenté, voir `_upsertSpellSlots`) — une
  /// aptitude jamais encore utilisée n'a donc pas de ligne, et doit malgré
  /// tout ressortir avec son plein total après un repos. `onConflict`
  /// explicite sur la clé primaire composite réelle de la table
  /// (`character_id, class_feature_id` — voir `02-modele-donnees.md`),
  /// même principe que [_upsertSpellSlots].
  ///
  /// Tous les paliers d'un même pouvoir sont remplis, y compris ceux que la
  /// fiche masque (`ClassFeatureUseRules.collapseTiers`, ticket Nexus #444) :
  /// une dépense restée sur un palier inférieur serait sinon déduite du total
  /// pour toujours.
  ///
  /// [classNames]/[subclassClassNames] : voir
  /// [ClassFeatureRowMapper.ownerClassNameOf]. [levelScaledFeatureNames] : voir
  /// [_fetchLevelScaledFeatureNames].
  Future<void> _resetFeatureUses({
    required String characterId,
    required Set<Object> classIds,
    required Map<String, int> classLevels,
    Set<Object> subclassIds = const {},
    Map<String, int> subclassLevels = const {},
    required Map<String, String> classNames,
    required Map<String, String> subclassClassNames,
    required Map<String, String> levelScaledFeatureNames,
    required bool onlyShortRest,
  }) async {
    if (classIds.isEmpty) return;

    // `choice_type` ajouté (override du dé de supériorité du Guerrier
    // Maître de guerre, voir [_rechargedAmount] et
    // `ClassFeatureRowMapper.effectiveUsesMax`) : sans lui, un repos
    // rechargerait toujours la réserve à la valeur statique de la base
    // (4, RAW-exacte seulement aux niveaux 3-6), en désaccord avec le total
    // affiché par `_mapCharacterDetailPayload` à partir du niveau 7.
    // `edition` ajouté (chantier "choix d'édition 2014/2024 par
    // personnage") : sans lui, [ClassFeatureRowMapper.filterAttained] ne
    // pourrait jamais exclure une ligne spécifique à l'AUTRE édition que
    // celle du personnage — rechargeant alors au repos une aptitude qui
    // n'est même pas affichée sur sa fiche.
    const featureSelect =
        'id, class_id, subclass_id, level, uses_per_rest, choice_type, '
        'edition';
    final featureRowsById = <Object, Map<String, dynamic>>{};
    final baseRows = await _client
        .from('class_features')
        .select(featureSelect)
        .inFilter('class_id', classIds.toList());
    for (final featureRow in baseRows) {
      final id = featureRow['id'];
      if (id != null) featureRowsById[id] = featureRow;
    }
    if (subclassIds.isNotEmpty) {
      final subclassFeatureRows = await _client
          .from('class_features')
          .select(featureSelect)
          .inFilter('subclass_id', subclassIds.toList());
      for (final featureRow in subclassFeatureRows) {
        final id = featureRow['id'];
        if (id != null) featureRowsById[id] = featureRow;
      }
    }

    final attainedRows = ClassFeatureRowMapper.filterAttained(
      featureRowsById.values.toList(),
      classLevels: classLevels,
      subclassLevels: subclassLevels,
      characterEdition: await _fetchCharacterEdition(characterId),
    );

    final payload = [
      for (final row in attainedRows)
        if (_rechargedAmount(
              row,
              ownerLevel: ClassFeatureRowMapper.ownerLevelOf(
                row,
                classLevels: classLevels,
                subclassLevels: subclassLevels,
              ),
              ownerClassName: ClassFeatureRowMapper.ownerClassNameOf(
                row,
                classNames: classNames,
                subclassClassNames: subclassClassNames,
              ),
              name: levelScaledFeatureNames[row['id'].toString()],
              onlyShortRest: onlyShortRest,
            )
            case final amount?)
          {
            'character_id': characterId,
            'class_feature_id': row['id'],
            'uses_remaining': amount,
          },
    ];
    if (payload.isEmpty) return;

    await _client
        .from('character_feature_uses')
        .upsert(payload, onConflict: 'character_id,class_feature_id');
  }

  /// Total d'utilisations à écrire pour l'aptitude décrite par [row] si ce
  /// repos doit la recharger, `null` sinon — jamais rien à écrire dans
  /// `character_feature_uses` dans ce cas (aptitude non rechargée par ce
  /// type de repos, ou pas d'usage limité du tout).
  ///
  /// `null` dans 3 cas distincts, tous traités identiquement (aucune ligne
  /// écrite) :
  /// - `row['uses_per_rest']` nul — aptitude passive, voir
  ///   `CharacterClassFeature.isPassive`.
  /// - `uses_per_rest->>'amount'` absent alors que `rest_type` est renseigné
  ///   — cas réel constaté côté seed (ex. `class_features.id = 6`,
  ///   `{amount: null, rest_type: 'repos_court'}`, vérifié contre le stack
  ///   local) : même convention que
  ///   `ClassFeatureRowMapper.toCharacterClassFeature` (`usesMax` nul ⇒
  ///   `isPassive`), pour ne jamais écrire un total inconnu.
  /// - aptitude illimitée au niveau courant (Rage, Forme sauvage au niveau 20).
  ///
  /// Le total réellement écrit passe par
  /// `ClassFeatureRowMapper.effectiveUsesMax` — jamais directement
  /// `uses_per_rest->>'amount'` — pour recharger au total RAW du niveau
  /// courant, le même que celui affiché, et pas à la valeur statique de la
  /// base.
  int? _rechargedAmount(
    Map<String, dynamic> row, {
    required int? ownerLevel,
    required String? ownerClassName,
    required String? name,
    required bool onlyShortRest,
  }) {
    final usesPerRest = row['uses_per_rest'] as Map<String, dynamic>?;
    if (usesPerRest == null) return null;
    if (onlyShortRest && usesPerRest['rest_type'] != 'repos_court') {
      return null;
    }
    return ClassFeatureRowMapper.effectiveUsesMax(
      row,
      ownerLevel: ownerLevel,
      ownerClassName: ownerClassName,
      name: name,
    );
  }

  /// Réinitialise (upsert) `character_feat_uses.uses_remaining` pour les
  /// dons à usage limité ([CharacterFeatSummary.isPassive] faux) possédés
  /// par [characterId] (`character_feats`) — ticket Project #7 #372,
  /// équivalent EXACT de [_resetFeatureUses] pour les dons plutôt que les
  /// aptitudes de classe : même structure, même upsert (jamais un simple
  /// `UPDATE`, un don jamais encore utilisé n'a pas de ligne
  /// `character_feat_uses` existante), même onConflict sur la clé primaire
  /// composite réelle de la table (`character_id, feat_id`).
  ///
  /// Volontairement plus simple que [_resetFeatureUses] : un don n'est
  /// jamais lié à une classe/sous-classe (pas de [ClassFeatureRowMapper
  /// .filterAttained]/`ownerLevel` à résoudre, pas d'override comme celui du
  /// Guerrier Maître de guerre — [_rechargedFeatAmount] lit directement
  /// `uses_per_rest->>'amount'`), et un personnage possède directement ses
  /// dons (`character_feats`, sans notion de niveau atteint : un don
  /// possédé l'est pour de bon, jamais filtré par niveau comme une aptitude
  /// de classe).
  ///
  /// [onlyShortRest] détermine quels dons à usage limité sont rechargés
  /// (voir [_rechargedFeatAmount]) : `false` pour un repos long (tous, quel
  /// que soit leur `rest_type`), `true` pour un repos court (seulement
  /// `rest_type == 'repos_court'` — ex. "Adepte martial", validé RAW par
  /// `regles-dnd` au sens strict "se recharge aussi à un repos long" grâce à
  /// cette même règle : `onlyShortRest` ne vaut jamais `true` pour un repos
  /// long, donc un repos long recharge bien TOUT don à usage limité, y
  /// compris ceux tagués `repos_court`).
  Future<void> _resetFeatUses({
    required String characterId,
    required bool onlyShortRest,
  }) async {
    final ownedRows = await _client
        .from('character_feats')
        .select('feat_id')
        .eq('character_id', characterId);
    if (ownedRows.isEmpty) return;
    final featIds = <Object>{
      for (final row in ownedRows)
        if (row['feat_id'] != null) row['feat_id'] as Object,
    };
    if (featIds.isEmpty) return;

    final featRows = await _client
        .from('feats')
        .select('id, uses_per_rest')
        .inFilter('id', featIds.toList());

    final payload = [
      for (final row in featRows)
        if (_rechargedFeatAmount(row, onlyShortRest: onlyShortRest)
            case final amount?)
          {
            'character_id': characterId,
            'feat_id': row['id'],
            'uses_remaining': amount,
          },
    ];
    if (payload.isEmpty) return;

    await _client
        .from('character_feat_uses')
        .upsert(payload, onConflict: 'character_id,feat_id');
  }

  /// Total d'utilisations à écrire pour le don décrit par [row] si ce repos
  /// doit le recharger, `null` sinon — même principe que [_rechargedAmount],
  /// sans `ownerLevel`/override (voir la documentation de [_resetFeatUses]).
  int? _rechargedFeatAmount(
    Map<String, dynamic> row, {
    required bool onlyShortRest,
  }) {
    final usesPerRest = row['uses_per_rest'] as Map<String, dynamic>?;
    if (usesPerRest == null) return null;
    if (onlyShortRest && usesPerRest['rest_type'] != 'repos_court') {
      return null;
    }
    return (usesPerRest['amount'] as num?)?.toInt();
  }

  /// Réinitialise (upsert) `character_race_trait_uses.uses_remaining` pour
  /// les traits raciaux à usage limité de [characterId] — ticket Project #7
  /// #373, équivalent EXACT de [_resetFeatUses] pour les traits raciaux
  /// plutôt que les dons : même structure, même upsert (jamais un simple
  /// `UPDATE`, un trait jamais encore utilisé n'a pas de ligne
  /// `character_race_trait_uses` existante), même onConflict sur la clé
  /// primaire composite réelle de la table (`character_id,
  /// race_trait_limited_use_id`).
  ///
  /// Contrairement à [_resetFeatUses] (dons directement possédés via
  /// `character_feats`), un trait racial à usage limité n'est jamais
  /// "possédé" par une ligne de jonction dédiée : il est résolu depuis
  /// `characters.race_id`/`subrace_id`/`edition` directement (voir le
  /// commentaire de tête de `20261222170000_apply_rest_race_trait_uses.sql`
  /// côté dépôt DeepCore — même jointure reproduite ici côté Dart). Un
  /// personnage sans race connue (`race_id`/`subrace_id` tous deux `null`,
  /// ne devrait pas arriver pour un personnage créé via l'assistant) ne
  /// déclenche aucune requête supplémentaire.
  ///
  /// Édition : mêmes lignes que la fiche affichée, voir
  /// [CharacterDetailRowMapper.limitedUseRowsFor].
  ///
  /// [onlyShortRest] : même convention EXACTE que [_resetFeatUses] — `false`
  /// pour un repos long (tous, quel que soit leur `rest_type`), `true` pour
  /// un repos court (seulement `rest_type == 'repos_court'`).
  Future<void> _resetRaceTraitUses({
    required String characterId,
    required bool onlyShortRest,
  }) async {
    final characterRow = await _client
        .from('characters')
        .select('race_id, subrace_id, edition')
        .eq('id', characterId)
        .maybeSingle();
    if (characterRow == null) return;
    final raceId = characterRow['race_id'];
    final subraceId = characterRow['subrace_id'];
    if (raceId == null && subraceId == null) return;
    final edition = CharacterDetailRowMapper.editionOf(characterRow);

    // [entityTable] : `races` ou `subraces`, [column] : sa clé dans
    // `race_trait_limited_uses`. Le texte 2024 est joint à la lecture (FK
    // nommée, #411), jamais demandé à part : un repos coupé ici est rejoué en
    // entier et rend les dés de vie une seconde fois, et chaque requête de plus
    // augmente ce risque.
    Future<List<Map<String, dynamic>>> rowsFor(
      String entityTable,
      String column,
      Object? entityId,
    ) async {
      if (entityId == null) return const [];
      final rows = await _client
          .from('race_trait_limited_uses')
          .select(
            'id, trait_name, uses_per_rest, edition, '
            '$entityTable!race_trait_limited_uses_${column}_fkey(traits_2024)',
          )
          .eq(column, entityId);
      return CharacterDetailRowMapper.limitedUseRowsFor(
        rows,
        edition: edition,
        has2024Traits: rows.any(
          (row) => (row[entityTable] as Map?)?['traits_2024'] != null,
        ),
      );
    }

    final limitedUseRows = [
      ...await rowsFor('races', 'race_id', raceId),
      ...await rowsFor('subraces', 'subrace_id', subraceId),
    ];
    if (limitedUseRows.isEmpty) return;

    final payload = [
      for (final row in limitedUseRows)
        if (_rechargedRaceTraitAmount(row, onlyShortRest: onlyShortRest)
            case final amount?)
          {
            'character_id': characterId,
            'race_trait_limited_use_id': row['id'],
            'uses_remaining': amount,
          },
    ];
    if (payload.isEmpty) return;

    await _client
        .from('character_race_trait_uses')
        .upsert(payload, onConflict: 'character_id,race_trait_limited_use_id');
  }

  /// Total d'utilisations à écrire pour le trait racial décrit par [row] si
  /// ce repos doit le recharger, `null` sinon — même principe EXACT que
  /// [_rechargedFeatAmount].
  int? _rechargedRaceTraitAmount(
    Map<String, dynamic> row, {
    required bool onlyShortRest,
  }) {
    final usesPerRest = row['uses_per_rest'] as Map<String, dynamic>?;
    if (usesPerRest == null) return null;
    if (onlyShortRest && usesPerRest['rest_type'] != 'repos_court') {
      return null;
    }
    return (usesPerRest['amount'] as num?)?.toInt();
  }

  /// Recalcule `character_spell_slots` pour [afterClasses] (TOUTES les
  /// classes du personnage après ce niveau, multiclassage inclus — voir
  /// [SpellSlotProgression.totalsForClasses]). **Recalcul complet depuis
  /// zéro** (upsert de tous les paliers dont le total théorique est `> 0`),
  /// jamais un delta incrémental : `character_spell_slots` est aussi écrite
  /// à la création de personnage et à l'import XML
  /// (`CharacterCreationRepository.createCharacter`/
  /// `XmlImportRepository.saveImportedCharacter`, via
  /// [SpellSlotProgression.nonZeroSlotTotals] — voir D14 du registre de
  /// dette, correctif partiel), mais pas ailleurs dans ce dépôt ; pour un
  /// personnage créé avant ce chantier ou par un autre chemin, l'état
  /// antérieur en base n'est donc pas fiable comme point de départ (voir le
  /// point critique de la spec
  /// visuelle direction-artistique de l'étape "Sorts",
  /// `presentation/level_up_screen.dart`).
  ///
  /// Aucune ligne écrite pour un niveau de sort à 0 — même convention que la
  /// lecture existante (`CharacterDetailRowMapper.parseSpellSlots` : absence
  /// de ligne == 0).
  ///
  /// Préserve `slots_used` d'une ligne déjà existante (un joueur peut avoir
  /// déjà consommé des emplacements avant de monter de niveau) tant qu'il
  /// reste cohérent avec le nouveau total (`slots_used <= slots_total`) ; le
  /// replie sur `slots_total` sinon plutôt que de laisser une valeur
  /// incohérente ou de planter — ne devrait jamais arriver en pratique pour
  /// une classe continuée (les totaux ne font que croître avec le niveau),
  /// mais reste un filet de sécurité valide aussi pour le passage au calcul
  /// combiné multiclasse (le total combiné ne décroît jamais non plus quand
  /// un niveau s'ajoute, RAW ou pas).
  ///
  /// Ne fait rien si aucune classe de [afterClasses] n'est lanceuse
  /// "non-pacte" ([SpellSlotProgression.isNonPactCasterClass]) — classe non
  /// lanceuse ou Occultiste seul (magie de pacte, mécanisme différent, hors
  /// périmètre) : [SpellSlotProgression.totalsForClasses] retourne alors 9
  /// zéros, donc [nonZeroLevels] est vide.
  Future<void> _upsertSpellSlots({
    required String characterId,
    required List<({String className, int level})> afterClasses,
  }) async {
    final totals = SpellSlotProgression.totalsForClasses(afterClasses);
    final nonZeroLevels = [
      for (var i = 0; i < totals.length; i++)
        if (totals[i] > 0) i + 1,
    ];
    if (nonZeroLevels.isEmpty) {
      return;
    }

    final existingRows = await _client
        .from('character_spell_slots')
        .select('slot_level, slots_used')
        .eq('character_id', characterId)
        .inFilter('slot_level', nonZeroLevels);
    final usedByLevel = <int, int>{
      for (final row in existingRows)
        (row['slot_level'] as num).toInt():
            (row['slots_used'] as num?)?.toInt() ?? 0,
    };

    final payload = [
      for (final spellLevel in nonZeroLevels)
        _spellSlotUpsertRow(
          characterId: characterId,
          spellLevel: spellLevel,
          total: totals[spellLevel - 1],
          existingUsed: usedByLevel[spellLevel] ?? 0,
        ),
    ];

    // `onConflict` explicite sur la clé primaire réelle de la table
    // (`character_spell_slots_pkey`, `(character_id, slot_level)` — vérifié
    // contre le schéma du stack Supabase local) : sans lui, `upsert` de ce
    // package retombe sur la contrainte `UNIQUE`/`PRIMARY KEY` par défaut de
    // la table, ce qui fonctionnerait ici aussi, mais le rendre explicite
    // documente l'intention et évite une ambiguïté si une autre contrainte
    // unique était ajoutée un jour.
    await _client
        .from('character_spell_slots')
        .upsert(payload, onConflict: 'character_id,slot_level');
  }

  /// Une ligne de payload `character_spell_slots` — factorisé hors de
  /// [_upsertSpellSlots] pour isoler le filet de sécurité `slots_used`
  /// (documenté sur l'appelant) dans un simple `return`, plutôt qu'une
  /// expression de collection `for` moins lisible.
  Map<String, dynamic> _spellSlotUpsertRow({
    required String characterId,
    required int spellLevel,
    required int total,
    required int existingUsed,
  }) {
    final used = existingUsed > total ? total : existingUsed;
    return {
      'character_id': characterId,
      'slot_level': spellLevel,
      'slots_total': total,
      'slots_used': used,
    };
  }

  /// Recalcule `character_pact_slots` (magie de pacte de l'Occultiste, table
  /// séparée de `character_spell_slots` — voir
  /// `domain/spell_slot_progression.dart`) pour [afterClasses] (TOUTES les
  /// classes du personnage après ce niveau). Ne fait rien si le personnage
  /// n'a pas (ou plus) la classe Occultiste parmi [afterClasses], ou si
  /// [SpellSlotProgression.pactMagicFor] retourne `null` pour son niveau
  /// (défensif, ne devrait pas arriver pour un niveau 1-20 valide).
  ///
  /// Préserve `slots_used` d'une ligne déjà existante (clampé à
  /// `min(existingUsed, charges)`), même filet de sécurité que
  /// [_spellSlotUpsertRow] — factorisé séparément plutôt que réutilisé
  /// littéralement : la table cible est différente et sa clé primaire
  /// (`character_id` seul, une seule ligne par personnage — jamais deux fois
  /// la classe Occultiste, jamais deux niveaux de charge de pacte actifs à la
  /// fois, voir la documentation de la table côté dépôt web) rend un helper
  /// dédié plus simple qu'une généralisation du helper existant.
  Future<void> _upsertPactSlot({
    required String characterId,
    required List<({String className, int level})> afterClasses,
  }) async {
    ({String className, int level})? occultisteEntry;
    for (final entry in afterClasses) {
      if (entry.className == 'Occultiste') {
        occultisteEntry = entry;
        break;
      }
    }
    if (occultisteEntry == null) return;

    final pact = SpellSlotProgression.pactMagicFor(occultisteEntry.level);
    if (pact == null) return;

    final existingRow = await _client
        .from('character_pact_slots')
        .select('slots_used')
        .eq('character_id', characterId)
        .maybeSingle();
    final existingUsed = (existingRow?['slots_used'] as num?)?.toInt() ?? 0;
    final used = existingUsed > pact.charges ? pact.charges : existingUsed;

    await _client.from('character_pact_slots').upsert({
      'character_id': characterId,
      'slot_level': pact.slotLevel,
      'slots_total': pact.charges,
      'slots_used': used,
    }, onConflict: 'character_id');
  }

  /// Réinitialise complètement `character_pact_slots` pour l'Occultiste au
  /// niveau [occultisteLevel] — appelée par [applyRest] pour les DEUX types
  /// de repos (court ET long, RAW 5e unique à l'Occultiste : contrairement
  /// aux emplacements classiques, la magie de pacte recharge aussi au repos
  /// court). Recalcul complet depuis zéro (`slots_used` toujours remis à 0,
  /// `slots_total` recalculé via [SpellSlotProgression.pactMagicFor]), même
  /// philosophie que [_resetSpellSlots] (repos long, emplacements
  /// classiques) — upsert plutôt qu'un simple `UPDATE`, la ligne pouvant ne
  /// pas encore exister (gap assumé documenté sur
  /// [CharacterDetail.pactSpellSlot]). Ne fait rien si [occultisteLevel] est
  /// hors 1-20 (défensif).
  Future<void> _resetPactSlot({
    required String characterId,
    required int occultisteLevel,
  }) async {
    final pact = SpellSlotProgression.pactMagicFor(occultisteLevel);
    if (pact == null) return;

    await _client.from('character_pact_slots').upsert({
      'character_id': characterId,
      'slot_level': pact.slotLevel,
      'slots_total': pact.charges,
      'slots_used': 0,
    }, onConflict: 'character_id');
  }

  /// Écrit [choice] pour la table concernée — voir la documentation de
  /// [CharacterRepository.applyLevelUp]. Ne fait rien pour
  /// [LevelUpChoiceKind.subclass] : déjà écrit dans le même `UPDATE` que
  /// `character_classes.level` par l'appelant.
  ///
  /// Renvoie les PV maximum à ajouter rétroactivement ([totalLevel] = niveau
  /// total du personnage après cette montée) : don Robuste pris, ou
  /// modificateur de Constitution augmenté — voir
  /// `domain/hit_point_bonus_rules.dart`. 0 sinon.
  Future<int> _applyChoice({
    required String characterId,
    required int level,
    required int totalLevel,
    required LevelUpChoiceSelection choice,
  }) async {
    switch (choice.kind) {
      case LevelUpChoiceKind.subclass:
        return 0;
      case LevelUpChoiceKind.abilityScoreImprovement:
        if (choice.featId != null) {
          // Don choisi en alternative à l'ASI (spec visuelle
          // direction-artistique section 1) — mutuellement exclusif avec
          // `character_ability_scores`/`character_ability_increases`, voir
          // la documentation de [LevelUpChoiceSelection.featId].
          await _client.from('character_feats').insert({
            'character_id': characterId,
            'feat_id': choice.featId,
            'level_taken': level,
          });
          final featName =
              (await _fetchTranslationRows(
                    entityType: 'feat',
                    fieldName: 'name',
                    entityIds: {'${choice.featId}'},
                  )).firstOrNull?['value']
                  as String?;
          final abilityHp = await _applyFeatAbilityIncrease(
            characterId: characterId,
            featId: choice.featId!,
            ability: choice.featAbility,
            level: level,
            totalLevel: totalLevel,
          );
          return abilityHp +
              HitPointBonusRules.featTakenBonus(
                featName: featName,
                totalLevel: totalLevel,
              );
        }
        return _applyAbilityScoreImprovement(
          characterId: characterId,
          level: level,
          totalLevel: totalLevel,
          allocations: choice.abilityAllocations!,
        );
      case LevelUpChoiceKind.fightingStyle:
      case LevelUpChoiceKind.favoredEnemy:
      case LevelUpChoiceKind.pact:
        await _client.from('character_class_options').insert({
          'character_id': characterId,
          'class_feature_id': choice.classFeatureId,
          'level': level,
          'chosen_value': choice.chosenValue,
        });
        return 0;
    }
  }

  /// Écrit une augmentation de caractéristique sur **les deux** tables
  /// concernées (voir l'avertissement de la tâche qui a produit cette
  /// méthode) :
  /// 1. `character_ability_scores.score` — la table des scores
  ///    actuels/vivants, celle que lit tout le reste de l'app
  ///    (`CharacterDetail.abilityScores`, modificateurs, jets de
  ///    sauvegarde...). Le score final est recalculé ici depuis le score
  ///    *actuellement* en base (relu juste avant, jamais fait confiance à
  ///    une valeur mise en cache côté écran) + l'allocation — même principe
  ///    que `newMaxHp`/`newCurrentHp` ci-dessus (delta appliqué à une valeur
  ///    fraîchement relue, pas une expression SQL : PostgREST ne supporte
  ///    pas `score = score + increase` dans un payload `UPDATE`).
  /// 2. `character_ability_increases` — historique/audit, une ligne par
  ///    caractéristique augmentée (`source: 'asi'`). N'alimente aucun
  ///    affichage : oublier cette table ne casse rien de visible
  ///    immédiatement, d'où l'insistance de la documentation de la tâche à
  ///    ne jamais l'omettre.
  ///
  /// [allocations] ne contient que les caractéristiques effectivement
  /// augmentées (1 ou 2 entrées, jamais de valeur à 0 — voir
  /// [LevelUpChoiceSelection.abilityAllocations]). Avec une répartition
  /// "+1/+1" sur deux caractéristiques, la boucle ci-dessous écrit les deux
  /// séquentiellement (pas de transaction/RPC, même compromis assumé que le
  /// reste de cette méthode) : un échec réseau entre les deux itérations
  /// laisserait une seule caractéristique augmentée alors que le niveau/PV
  /// auraient déjà été appliqués — incohérence mineure et déjà dans la même
  /// famille de compromis que `createCharacter`, pas une régression propre à
  /// cette méthode.
  ///
  /// Renvoie les PV maximum à ajouter rétroactivement si la Constitution
  /// augmentée change de modificateur (× [totalLevel]), 0 sinon.
  Future<int> _applyAbilityScoreImprovement({
    required String characterId,
    required int level,
    required int totalLevel,
    required Map<String, int> allocations,
  }) async {
    var retroactiveHp = 0;
    final abilityIds = allocations.keys.toList();
    final currentRows = await _client
        .from('character_ability_scores')
        .select('ability_id, score')
        .eq('character_id', characterId)
        .inFilter('ability_id', abilityIds);
    final currentScores = <String, int>{
      for (final row in currentRows)
        row['ability_id'] as String: (row['score'] as num).toInt(),
    };

    for (final abilityId in abilityIds) {
      final increase = allocations[abilityId]!;
      final currentScore = currentScores[abilityId];
      if (currentScore == null) {
        // Ne devrait pas arriver (une ligne `character_ability_scores`
        // existe pour les 6 caractéristiques dès la création, voir
        // `character_creation_repository.dart::createCharacter`) : échoue
        // explicitement plutôt que de deviner un score de départ, même
        // philosophie que `hitDie` (`CharacterDetailClassRow`).
        throw CharacterFailure(
          "Score actuel introuvable pour la caractéristique '$abilityId' : "
          "impossible d'appliquer l'augmentation de caractéristique.",
        );
      }
      final newScore = currentScore + increase;
      if (newScore > 20) {
        // Plafond RAW 5e : un score de caractéristique ne dépasse jamais 20.
        // Filet de sécurité serveur — l'écran (`level_up_screen.dart`)
        // désactive déjà le stepper avant d'atteindre ce cas, mais cette
        // méthode ne doit jamais faire confiance uniquement à l'UI pour une
        // écriture. Échoue explicitement plutôt que de plafonner
        // silencieusement à 20 : un plafonnage silencieux livrerait moins de
        // points que promis sans jamais le signaler au joueur.
        throw CharacterFailure(
          "Caractéristique '$abilityId' déjà à $currentScore : "
          'impossible de dépasser le plafond de 20.',
        );
      }

      await _client
          .from('character_ability_scores')
          .update({'score': newScore})
          .eq('character_id', characterId)
          .eq('ability_id', abilityId);

      await _client.from('character_ability_increases').insert({
        'character_id': characterId,
        'level': level,
        'ability_id': abilityId,
        'increase': increase,
        'source': 'asi',
      });

      if (abilityId == 'con') {
        retroactiveHp += HitPointBonusRules.constitutionRetroactiveBonus(
          oldScore: currentScore,
          newScore: newScore,
          totalLevel: totalLevel,
        );
      }
    }
    return retroactiveHp;
  }

  /// +1 d'un demi-don (`feats.ability_increase`) sur [ability] : relu en
  /// base (caractéristiques éligibles, montant, plafond 20 ou 30) plutôt que
  /// pris de l'écran, plafonné sans erreur (un don reste prenable même à
  /// 20), tracé dans `character_ability_increases` (`source: 'feat'`).
  /// Renvoie les PV rétroactifs si la Constitution change de modificateur.
  /// Ne fait rien pour un don sans augmentation ou sans [ability] valide.
  Future<int> _applyFeatAbilityIncrease({
    required String characterId,
    required Object featId,
    required String? ability,
    required int level,
    required int totalLevel,
  }) async {
    if (ability == null) return 0;
    final featRow = await _client
        .from('feats')
        .select('ability_increase')
        .eq('id', featId)
        .maybeSingle();
    final increase = featRow?['ability_increase'];
    if (increase is! Map) return 0;
    final abilities = (increase['abilities'] as List?)?.whereType<String>();
    if (abilities == null || !abilities.contains(ability)) return 0;
    final amount = (increase['amount'] as num?)?.toInt() ?? 1;
    final max = (increase['max'] as num?)?.toInt() ?? 20;

    final scoreRow = await _client
        .from('character_ability_scores')
        .select('score')
        .eq('character_id', characterId)
        .eq('ability_id', ability)
        .maybeSingle();
    if (scoreRow == null) return 0;
    final currentScore = (scoreRow['score'] as num).toInt();
    final newScore = (currentScore + amount).clamp(currentScore, max);
    if (newScore == currentScore) return 0;

    await _client
        .from('character_ability_scores')
        .update({'score': newScore})
        .eq('character_id', characterId)
        .eq('ability_id', ability);
    await _client.from('character_ability_increases').insert({
      'character_id': characterId,
      'level': level,
      'ability_id': ability,
      'increase': newScore - currentScore,
      'source': 'feat',
    });

    return ability == 'con'
        ? HitPointBonusRules.constitutionRetroactiveBonus(
            oldScore: currentScore,
            newScore: newScore,
            totalLevel: totalLevel,
          )
        : 0;
  }

  /// Tous les scores de caractéristiques finaux de [characterId]
  /// (`character_ability_scores.score`, clé `ability_id`) — nécessaire à la
  /// revérification des prérequis de multiclassage
  /// (`domain/multiclass_prerequisites.dart::MulticlassPrerequisites.meetsRequirement`)
  /// côté écriture ([applyLevelUp]), qui doit connaître TOUTES les
  /// caractéristiques (pas seulement celles d'une classe précise, calculée à
  /// l'avance côté UI) pour couvrir n'importe quelle classe candidate.
  Future<Map<String, int>> _fetchAllAbilityScores(String characterId) async {
    final rows = await _client
        .from('character_ability_scores')
        .select('ability_id, score')
        .eq('character_id', characterId);
    return {
      for (final row in rows)
        row['ability_id'] as String: (row['score'] as num).toInt(),
    };
  }

  /// Normalise un `classId` (`Object`, toujours un entier côté Supabase en
  /// pratique — voir `CharacterDetailClassRow.classId`) en `int`, pour
  /// comparer deux identifiants de classe indépendamment de leur type Dart
  /// exact (`int` vs `num`) — voir [applyLevelUp].
  int _classIdAsInt(Object classId) => (classId as num).toInt();

  /// `spell_id` de [characterId] ayant DÉJÀ une ligne `character_spells`
  /// ORDINAIRE ('connu' ou 'préparé', jamais 'inné') — lecture fraîche
  /// utilisée par [applyLevelUp] juste avant l'écriture des sorts initiaux
  /// d'une nouvelle classe à sorts connus ([initialSpellIds]) pour ne jamais
  /// tenter de réécrire une ligne ORDINAIRE déjà existante (violerait
  /// l'index unique partiel sur `character_spells`, voir dette D10).
  ///
  /// Contrairement à [_fetchAlreadyInnateSpellIds] : ignore délibérément
  /// toute ligne 'inné' existante du même sort — décision de Matthias du
  /// 12/10/2026, symétrique de celle du 10/10/2026 sur
  /// [_fetchAlreadyInnateSpellIds] (cohérente avec D43 du registre de dette
  /// technique, `docs/dette-technique.md`) : un sort déjà connu uniquement
  /// via sa route innée (trait racial) garde malgré tout le droit à sa
  /// ligne ORDINAIRE séparée, les deux routes RAW étant indépendantes.
  Future<Set<int>> _fetchAlreadyOrdinarySpellIds(String characterId) async {
    final ordinaryRows = await _client
        .from('character_spells')
        .select('spell_id')
        .eq('character_id', characterId)
        .neq('status', SpellStatus.innate.value);
    return {
      for (final row in ordinaryRows)
        if (row['spell_id'] is num) (row['spell_id'] as num).toInt(),
    };
  }

  /// `spell_id` de [characterId] ayant DÉJÀ une ligne `character_spells` au
  /// statut 'inné' — lecture fraîche utilisée par [applyLevelUp] juste avant
  /// l'écriture des sorts innés raciaux ([racialInnateSpellIds]) pour ne
  /// jamais réécrire une ligne 'inné' déjà existante (violerait l'index
  /// unique partiel dédié, D10, dont [fetchApplicableGrants] cumulatif
  /// réexpose les grants déjà accordés à un niveau antérieur).
  ///
  /// Contrairement à [_fetchAlreadyOrdinarySpellIds] : ignore délibérément
  /// toute ligne ORDINAIRE existante du même sort — décision de Matthias du
  /// 10/10/2026, cohérente avec D43 du registre de dette technique
  /// (`docs/dette-technique.md`) : un sort déjà connu uniquement via sa
  /// route de classe garde malgré tout le droit à sa ligne 'inné' séparée,
  /// les deux routes RAW étant indépendantes.
  Future<Set<int>> _fetchAlreadyInnateSpellIds(String characterId) async {
    final innateRows = await _client
        .from('character_spells')
        .select('spell_id')
        .eq('character_id', characterId)
        .eq('status', SpellStatus.innate.value);
    return {
      for (final row in innateRows)
        if (row['spell_id'] is num) (row['spell_id'] as num).toInt(),
    };
  }

  /// Identifiant du joueur connecté, ou lève une [CharacterFailure] "session
  /// expirée" — factorisé depuis [fetchCharacters] pour être réutilisé par
  /// toutes les méthodes ajoutées pour la fiche personnage.
  String _requireOwnerId() {
    final ownerId = _client.auth.currentUser?.id;
    if (ownerId == null) {
      throw const CharacterFailure(
        'Session expirée. Reconnectez-vous pour continuer.',
      );
    }
    return ownerId;
  }

  /// Résout `class_options.id` (catalogue, `option_type = 'infusion'`,
  /// `class_id` = [classId]) pour chacun des [names], par correspondance
  /// EXACTE (insensible à la casse) du nom traduit (fr) — même convention
  /// que le backfill SQL `20261222210000_character_class_options_stable_fk
  /// .sql` ("ancrage stable `class_option_id`", ticket Project #7 #375, lève
  /// D93). Alimente `character_class_options.class_option_id` à l'écriture
  /// d'une infusion nouvellement choisie/échangée (voir [applyLevelUp],
  /// [infusionNames]/[infusionSwap]) : contrairement à `chosen_value` (texte
  /// libre, jamais revérifié), ne bloque JAMAIS l'écriture en cas d'absence
  /// de correspondance — un nom absent de la map renvoyée laisse simplement
  /// `class_option_id` NULL (dette documentée, sans perte d'affichage
  /// puisque `chosen_value` reste la source de vérité).
  ///
  /// Une seule requête `class_options`/`translations` quel que soit le
  /// nombre de [names] (jamais une requête par nom) — clés de la map
  /// renvoyée déjà en minuscules, l'appelant fait `map[name.toLowerCase()]`.
  /// Map vide sans requête si [names] est vide.
  Future<Map<String, int>> _resolveInfusionClassOptionIds({
    required Object classId,
    required Set<String> names,
  }) async {
    if (names.isEmpty) return const {};
    final optionRows = await _client
        .from('class_options')
        .select('id')
        .eq('class_id', classId)
        .eq('option_type', 'infusion');
    final optionIds = LevelUpInfusionRowMapper.collectIds(optionRows);
    final optionNames = await _fetchTranslatedNames(
      entityType: 'class_option',
      entityIds: optionIds,
    );
    final result = <String, int>{};
    for (final entry in optionNames.entries) {
      final id = int.tryParse(entry.key);
      if (id != null) result[entry.value.toLowerCase()] = id;
    }
    return result;
  }

  /// Récupère `{entity_id: name}` pour toutes les traductions `entityType`
  /// dont l'identifiant est dans [entityIds]. Retourne une map vide sans
  /// requête si [entityIds] est vide (rien à résoudre). Le parsing de la
  /// réponse est délégué à [CharacterRowMapper.parseTranslatedNames] (testé
  /// indépendamment du réseau).
  Future<Map<String, String>> _fetchTranslatedNames({
    required String entityType,
    required Set<String> entityIds,
  }) {
    return _fetchTranslatedField(
      entityType: entityType,
      fieldName: 'name',
      entityIds: entityIds,
    );
  }

  /// `{class_feature_id: nom}` des aptitudes dont le total suit le niveau
  /// (`ClassFeatureUseRules`) parmi les classes [classNames]. Cherchées par nom,
  /// donc sans attendre la lecture de `class_features` ; aucune requête pour les
  /// autres classes.
  Future<Map<String, String>> _fetchLevelScaledFeatureNames(
    Iterable<String> classNames,
  ) async {
    final names = {
      for (final className in classNames)
        ...ClassFeatureUseRules.levelScaledNamesOf(className),
    };
    if (names.isEmpty) return const {};
    return CharacterRowMapper.parseTranslatedNames(
      await _client
          .from('translations')
          .select('entity_id, value')
          .eq('entity_type', 'class_feature')
          .eq('field_name', 'name')
          .eq('locale', _locale)
          .inFilter('value', names.toList()),
    );
  }

  /// Généralisation de [_fetchTranslatedNames] à un [fieldName] arbitraire
  /// (ex. `'description'` pour les sous-classes de l'étape "Choix à faire",
  /// increment 2) — même règles (map vide sans requête si [entityIds] est
  /// vide, parsing délégué à [CharacterRowMapper.parseTranslatedNames]).
  Future<Map<String, String>> _fetchTranslatedField({
    required String entityType,
    required String fieldName,
    required Set<String> entityIds,
  }) async {
    final rows = await _fetchTranslationRows(
      entityType: entityType,
      fieldName: fieldName,
      entityIds: entityIds,
    );
    return CharacterRowMapper.parseTranslatedNames(rows);
  }

  /// Récupère les lignes brutes de `translations` (colonnes réelles
  /// `entity_id`/`value`) pour [entityType]/[fieldName] dont l'identifiant
  /// est dans [entityIds]. Retourne une liste vide sans requête si
  /// [entityIds] est vide.
  ///
  /// Séparée de [_fetchTranslatedField] (qui l'appelle puis parse le
  /// résultat) pour que [_buildCharacterDetailPayload] puisse mettre en
  /// cache les lignes brutes plutôt que la map déjà résolue — même principe
  /// que `SupabaseCharacterCreationRepository._fetchTranslationRows`
  /// (`character_creation/data/character_creation_repository.dart`) : le
  /// parsing reste le point unique partagé entre le chemin réseau et le
  /// chemin cache (voir [_mapCharacterDetailPayload]).
  Future<List<Map<String, dynamic>>> _fetchTranslationRows({
    required String entityType,
    required String fieldName,
    required Set<String> entityIds,
  }) async {
    if (entityIds.isEmpty) {
      return const [];
    }

    return await _client
        .from('translations')
        .select('entity_id, value')
        .eq('entity_type', entityType)
        .eq('field_name', fieldName)
        .eq('locale', _locale)
        .inFilter('entity_id', entityIds.toList());
  }

  /// Construit le payload complet mis en cache par [fetchCharacterDetail] :
  /// [row] (le row `characters` principal, avec ses relations déjà
  /// imbriquées par le `select`) accompagné de toutes les lignes brutes de
  /// sous-requêtes nécessaires à la reconstruction complète d'un
  /// [CharacterDetail] (traductions, `skills`, `class_features`, `spells`).
  /// Jamais de mapping ici (voir [_mapCharacterDetailPayload], le seul point
  /// de mapping, partagé par le chemin réseau et le chemin cache).
  Future<Map<String, dynamic>> _buildCharacterDetailPayload(
    Map<String, dynamic> row,
  ) async {
    final raceNameRows = await _fetchTranslationRows(
      entityType: 'race',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectRaceIds(row),
    );
    // Vitesse de déplacement (onglet "Personnage", `CharacterStatPillsRow`)
    // ET traits raciaux (onglet "Aptitudes", carte "TRAITS RACIAUX") :
    // contrairement au nom de race (résolu via `translations` ci-dessus),
    // `speed`/`traits` sont des colonnes directes de `races` — requête
    // dédiée plutôt qu'un ajout à `_fetchTranslationRows` (qui ne connaît
    // que la table `translations`). `race_id` est unique par personnage (pas
    // un ensemble comme les classes), un simple `.maybeSingle()` suffit.
    final raceId = row['race_id'];
    final raceRow = raceId == null
        ? null
        : await _client
              .from('races')
              .select('id, speed, traits, traits_2024')
              .eq('id', raceId)
              .maybeSingle();
    final subraceNameRows = await _fetchTranslationRows(
      entityType: 'subrace',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectSubraceIds(row),
    );
    // Traits raciaux de la sous-race (si le personnage en a une), à la
    // suite de ceux de la race de base ci-dessus — même rationale que
    // [raceRow] : `traits` est une colonne directe de `subraces`, hors de
    // portée de `_fetchTranslationRows`.
    final subraceId = row['subrace_id'];
    final subraceRow = subraceId == null
        ? null
        : await _client
              .from('subraces')
              .select('id, traits, traits_2024')
              .eq('id', subraceId)
              .maybeSingle();
    // Catalogue des traits raciaux à usage limité (ticket Project #7 #373) —
    // table de « promotion » minimale `race_trait_limited_uses`, filtrée à la
    // race/sous-race de CE personnage par la requête (jamais toute la table :
    // même discipline que [raceRow]/[subraceRow] ci-dessus), puis à l'édition
    // par [CharacterDetailRowMapper.limitedUseRowsFor].
    // `character_race_trait_uses.uses_remaining` est directement embarquée
    // dans [row] (voir le `select` principal) : ce catalogue ne porte que les
    // colonnes qui ne varient jamais par personnage. Deux requêtes distinctes
    // (race puis sous-race) plutôt qu'un filtre `.or(...)` — jamais utilisé
    // ailleurs dans ce dépôt, voir le rapport de tâche de ce ticket — et
    // chacune des deux est sautée si le personnage n'a pas l'identifiant
    // correspondant. Gardées dans DEUX listes distinctes (jamais concaténées)
    // pour que [CharacterDetailRowMapper.parseRaceTraits] ne matche les
    // traits de race QUE contre le catalogue race, et les traits de sous-race
    // QUE contre le catalogue sous-race — relecture `code-reviewer` du ticket
    // #373 : un futur trait de race et un trait de sous-race du même
    // personnage qui partageraient un nom identique ne doivent jamais
    // s'attacher au mauvais enregistrement `race_trait_limited_uses`.
    final raceTraitEdition = CharacterDetailRowMapper.editionOf(row);
    final raceTraitLimitedUseRows = raceId == null
        ? const <Map<String, dynamic>>[]
        : CharacterDetailRowMapper.limitedUseRowsFor(
            await _client
                .from('race_trait_limited_uses')
                .select(
                  'id, trait_name, uses_per_rest, counter_kind, min_level, '
                  'edition',
                )
                .eq('race_id', raceId),
            edition: raceTraitEdition,
            has2024Traits: raceRow?['traits_2024'] != null,
          );
    final subraceTraitLimitedUseRows = subraceId == null
        ? const <Map<String, dynamic>>[]
        : CharacterDetailRowMapper.limitedUseRowsFor(
            await _client
                .from('race_trait_limited_uses')
                .select(
                  'id, trait_name, uses_per_rest, counter_kind, min_level, '
                  'edition',
                )
                .eq('subrace_id', subraceId),
            edition: raceTraitEdition,
            has2024Traits: subraceRow?['traits_2024'] != null,
          );
    final classNameRows = await _fetchTranslationRows(
      entityType: 'class',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectClassIds(row),
    );
    final backgroundNameRows = await _fetchTranslationRows(
      entityType: 'background',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectBackgroundIds(row),
    );
    final alignmentNameRows = await _fetchTranslationRows(
      entityType: 'alignment',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectAlignmentIds(row),
    );
    // Nom de sous-classe, carte "CHOIX DE CLASSE" (`character_classes
    // .subclass_id`) — gap de lecture trouvé en construisant l'export XML
    // (voir le README) : cette colonne était déjà écrite par la montée de
    // niveau mais jamais relue par cette méthode avant cet ajout.
    final subclassNameRows = await _fetchTranslationRows(
      entityType: 'subclass',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectSubclassIds(row),
    );
    // Noms d'invocations occultistes connues, carte "INVOCATIONS CONNUES"
    // (`character_invocations`, déjà embarquée dans [row]) — même gap de
    // lecture que ci-dessus.
    final invocationNameRows = await _fetchTranslationRows(
      entityType: 'invocation',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectInvocationIds(
        CharacterDetailRowMapper.invocationRowsOf(row),
      ).map((id) => id.toString()).toSet(),
    );
    // Noms des dons possédés (`character_feats`) — bonus de PV du don
    // Robuste, voir `domain/hit_point_bonus_rules.dart`. Descriptions +
    // prérequis textuels ajoutés pour la carte "DONS" de l'onglet
    // "Aptitudes" (`character_feats_card.dart`) : même résolution que
    // `LevelUpFeatRowMapper`/`fetchAvailableFeats` côté montée de niveau,
    // dupliquée ici (voir la doc de classe de `CharacterFeatSummary`).
    final featIds = CharacterDetailRowMapper.collectFeatIds(
      CharacterDetailRowMapper.featRowsOf(row),
    );
    final featNameRows = await _fetchTranslationRows(
      entityType: 'feat',
      fieldName: 'name',
      entityIds: featIds,
    );
    final featDescriptionRows = await _fetchTranslationRows(
      entityType: 'feat',
      fieldName: 'description',
      entityIds: featIds,
    );
    // `activation`/`reaction_trigger`/`range` ajoutées (ticket Project #7
    // #371, "Fiche V3") : panneau "Infos" d'un don
    // (`presentation/widgets/feat_info_panel.dart`) — voir
    // `CharacterDetailRowMapper.parseFeatActivations`/
    // `parseFeatReactionTriggers`/`parseFeatRanges`. `uses_per_rest` ajoutée
    // (ticket Project #7 #372) : compteur d'usage limité par repos, carte
    // "DONS" — voir `CharacterDetailRowMapper.parseFeatUsesMax`/
    // `parseFeatRestTypes`. `counter_kind` volontairement PAS lue ici (seule
    // la valeur `'repos'` est peuplée à ce stade, voir sa documentation côté
    // migration ; `plafond_concurrence`/`pool_variable` sont une
    // infrastructure pour plus tard, hors périmètre de ce ticket).
    final featPrerequisiteRows = featIds.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _client
              .from('feats')
              .select(
                'id, prerequisites, activation, reaction_trigger, range, '
                'uses_per_rest',
              )
              .inFilter('id', featIds.map(int.parse).toList());

    // Les 18 [CharacterSkillRow] de l'onglet "Compétences" : `skills` est
    // une table de référence à peuplement fixe (pas liée à `characters`),
    // donc interrogée intégralement ici plutôt qu'embarquée dans le `select`
    // principal — contrairement à `character_skill_proficiencies`, qui
    // l'est (relation réelle vers `characters`).
    //
    // `ascending: true` explicite : le package `postgrest` (2.9.1) a un
    // défaut `ascending: false` contre-intuitif pour `.order(...)` — bug
    // trouvé en corrigeant le même défaut plus bas sur `class_features`
    // (revue QA) : sans ce paramètre, les 18 compétences ressortaient dans
    // l'ordre alphabétique français *inversé* plutôt que l'ordre attendu
    // (voir la maquette de `character_skills_card.dart`).
    final skillRows = await _client
        .from('skills')
        .select('id, ability_id')
        .order('id', ascending: true);
    final skillNameRows = await _fetchTranslationRows(
      entityType: 'skill',
      fieldName: 'name',
      entityIds: CharacterSkillRowMapper.collectIds(skillRows),
    );

    // Aptitudes de classe ET de sous-classe, carte "APTITUDES DE CLASSE" —
    // `class_features` n'est pas liée directement à `characters` (seulement
    // via `classes`/`subclasses`), donc interrogée séparément : une requête
    // filtrée sur les `class_id` du personnage (aptitudes de classe de
    // base), et, si le personnage a déjà choisi au moins une sous-classe
    // (`character_classes.subclass_id`), une seconde filtrée sur ces
    // `subclass_id` (aptitudes de sous-classe). Aucune requête (ni l'une ni
    // l'autre, ni `translations`) si le personnage n'a aucune classe
    // (brouillon incomplet) : listes vides.
    //
    // **Bug architectural corrigé** (trouvé par l'agent `regles-dnd` en
    // investiguant le Guerrier Maître de guerre, périmètre élargi à toutes
    // les sous-classes) : avant ce correctif, seule la requête `class_id`
    // existait — aucune aptitude de sous-classe n'était jamais résolue ni
    // affichée, pour aucune sous-classe du jeu, voir la documentation de
    // classe de `domain/character_class_feature.dart` et
    // `ClassFeatureRowMapper.filterAttained`.
    //
    // Les deux résultats sont fusionnés dans une map par `id` (jamais une
    // simple concaténation) : défense en profondeur contre un doublon
    // (ne devrait jamais arriver en pratique, `class_id`/`subclass_id` étant
    // mutuellement exclusifs en base, mais une ligne comptée deux fois
    // afficherait l'aptitude deux fois sur la carte).
    //
    // `.order('level', ascending: true)` sur chaque requête : affichage
    // déterministe, important pour un personnage multiclassé où plusieurs
    // `class_id`/`subclass_id` (donc plusieurs jeux d'aptitudes) sont
    // mélangés — sans quoi PostgREST ne garantit aucun ordre particulier.
    // Signalé en revue QA. `ascending: true` explicite, pas la valeur par
    // défaut, même correctif que `skills` ci-dessus. Sans conséquence sur
    // l'ordre final affiché (tri alphabétique français, voir
    // [_mapCharacterDetailPayload]) : seulement sur le déterminisme de ce
    // qui est mis en cache.
    final classIds = CharacterDetailRowMapper.collectClassIdsRaw(row);
    final subclassIds = CharacterDetailRowMapper.collectSubclassIdsRaw(row);
    var classFeatureRows = const <Map<String, dynamic>>[];
    var classFeatureNameRows = const <Map<String, dynamic>>[];
    var classFeatureDescriptionRows = const <Map<String, dynamic>>[];
    // Noms des sorts innés liés par `innate_spell_id` (ticket Project #7
    // #371, badge violet "Sort : {nom}") — résolus via `translations`
    // (`entity_type = 'spell'`), même table que `spellNameRows` plus bas
    // mais une requête séparée : un sort QUI N'EST PAS par ailleurs connu/
    // préparé du personnage (ex. "Déguisement du basilic" de "Mille
    // formes") ne serait sinon jamais dans `spellIds`.
    var classFeatureInnateSpellNameRows = const <Map<String, dynamic>>[];
    if (classIds.isNotEmpty) {
      // Pas de colonne `description` directe sur `class_features` (vérifié
      // contre le schéma réel — une régression avait supposé le contraire,
      // faisant échouer *tout* fetch de fiche avec un personnage classé :
      // 42703 `column class_features.description does not exist`, PostgREST
      // ne renvoyant alors qu'un replis silencieux sur le cache). Elle vit
      // dans `translations`, même pattern que `spells`/`items` ci-dessous.
      //
      // `choice_type` ajouté (override du dé de supériorité du Guerrier
      // Maître de guerre, voir
      // `ClassFeatureRowMapper.effectiveUsesMax`/
      // `domain/superiority_dice_progression.dart`) : seul moyen de repérer
      // "Supériorité martiale" sans dépendre d'un `id` câblé en dur.
      // `edition` ajouté (chantier "choix d'édition 2014/2024 par
      // personnage") : sans lui, [ClassFeatureRowMapper.filterAttained]
      // (appelée ci-dessous ET par `_mapCharacterDetailPayload` sur ces
      // mêmes lignes mises en cache) ne pourrait jamais exclure une ligne
      // spécifique à l'AUTRE édition que celle du personnage — affichant
      // alors EN DOUBLE toute aptitude dont le contenu diffère entre
      // éditions (ex. Métamagie, Expertise).
      // `innate_spell_id`/`activation`/`reaction_trigger`/`range` ajoutées
      // (ticket Project #7 #371, "Fiche V3") : badge violet "Sort : {nom}"
      // et champs "Activation"/"Portée" du panneau "Infos"
      // (`class_feature_info_panel.dart`) — voir
      // `ClassFeatureRowMapper.toCharacterClassFeature`.
      //
      // `counter_kind` ajoutée (ticket Project #7 #374, "Bricolage
      // magique") : colonne confirmée directement en base par le chef de
      // projet (lecture seule) — `'repos'` par défaut (comportement
      // inchangé pour toute aptitude existante), `'plafond_concurrence'`
      // pour la seule ligne "Bricolage magique" (id 1294, jamais câblé en
      // dur ici, voir `CharacterClassFeature.isConcurrencyCap`).
      const featureSelect =
          'id, class_id, subclass_id, level, uses_per_rest, choice_type, '
          'edition, innate_spell_id, activation, reaction_trigger, range, '
          'counter_kind';
      final featureRowsById = <Object, Map<String, dynamic>>{};
      final baseRows = await _client
          .from('class_features')
          .select(featureSelect)
          .inFilter('class_id', classIds.toList())
          .order('level', ascending: true);
      for (final featureRow in baseRows) {
        final id = featureRow['id'];
        if (id != null) featureRowsById[id] = featureRow;
      }
      if (subclassIds.isNotEmpty) {
        final subclassFeatureRows = await _client
            .from('class_features')
            .select(featureSelect)
            .inFilter('subclass_id', subclassIds.toList())
            .order('level', ascending: true);
        for (final featureRow in subclassFeatureRows) {
          final id = featureRow['id'];
          if (id != null) featureRowsById[id] = featureRow;
        }
      }
      classFeatureRows = featureRowsById.values.toList();
      final attainedRows = ClassFeatureRowMapper.filterAttained(
        classFeatureRows,
        classLevels: CharacterDetailRowMapper.collectClassLevels(row),
        subclassLevels: CharacterDetailRowMapper.collectSubclassLevels(row),
        characterEdition: CharacterDetailRowMapper.editionOf(row),
      );
      final attainedIds = ClassFeatureRowMapper.collectIds(attainedRows);
      classFeatureNameRows = await _fetchTranslationRows(
        entityType: 'class_feature',
        fieldName: 'name',
        entityIds: attainedIds,
      );
      classFeatureDescriptionRows = await _fetchTranslationRows(
        entityType: 'class_feature',
        fieldName: 'description',
        entityIds: attainedIds,
      );
      classFeatureInnateSpellNameRows = await _fetchTranslationRows(
        entityType: 'spell',
        fieldName: 'name',
        entityIds: ClassFeatureRowMapper.collectInnateSpellIds(attainedRows),
      );
    }

    // Noms de maîtrise d'outils, carte "MAÎTRISES D'OUTILS" —
    // `character_tool_proficiencies` est déjà embarquée dans [row] (relation
    // réelle vers `characters`), seuls les noms d'outils du catalogue
    // restent à résoudre via `translations`.
    final toolNameRows = await _fetchTranslationRows(
      entityType: 'tool',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectToolIds(
        CharacterDetailRowMapper.toolProficiencyRowsOf(row),
      ).map((id) => id.toString()).toSet(),
    );

    // Noms de langues connues, carte "LANGUES CONNUES" — même principe que
    // les outils ci-dessus.
    final languageNameRows = await _fetchTranslationRows(
      entityType: 'language',
      fieldName: 'name',
      entityIds: CharacterDetailRowMapper.collectLanguageIds(
        CharacterDetailRowMapper.languageRowsOf(row),
      ).map((id) => id.toString()).toSet(),
    );

    // Sorts connus/préparés, section "SORTS" — `character_spells` est déjà
    // embarquée dans [row], seuls `spells.level`/`school` et les noms
    // restent à résoudre. Aucune requête si le personnage n'a aucun sort.
    // `spells` n'a pas de colonne `description` directe (vérifié contre
    // `20260825090300_create_reference_spells_items_tables.sql` côté dépôt
    // web) — elle vit dans `translations` au même titre que le nom, même
    // pattern que `itemDescriptionRows` ci-dessous pour les objets.
    //
    // Sorts "toujours préparés" des sous-classes (`subclass_spells`, Clerc/
    // Paladin) : table de référence lue en entier pour la/les sous-classe(s)
    // du personnage (jamais filtrée par niveau ici — le filtrage par niveau de
    // classe est fait au mapping, voir [_mapCharacterDetailPayload], pour que
    // le cache hors-ligne reste cohérent) ; seuls les sorts déjà atteints sont
    // ajoutés aux `spells`/`translations` à résoudre. Aucune écriture dans
    // `character_spells`.
    final subclassProgress = CharacterDetailRowMapper.collectSubclassProgress(
      row,
      classNames: CharacterRowMapper.parseTranslatedNames(classNameRows),
    );
    var subclassSpellRows = const <Map<String, dynamic>>[];
    if (subclassProgress.isNotEmpty) {
      subclassSpellRows = await _client
          .from('subclass_spells')
          .select('subclass_id, spell_id, class_level')
          // Les listes ÉTENDUES des patrons d'Occultiste ('extends_list')
          // n'accordent aucun sort d'office.
          .eq('grant_kind', 'always_prepared')
          .inFilter('subclass_id', [
            for (final entry in subclassProgress) entry.subclassId,
          ]);
    }
    final grantedSpellIds = SubclassSpellGrantResolver.resolve(
      progress: subclassProgress,
      grants: CharacterDetailRowMapper.parseSubclassSpellGrants(
        subclassSpellRows,
      ),
    ).keys;
    final classListSpellClassRows =
        await _fetchPreparedCasterClassListSpellRows(
          row,
          classNames: CharacterRowMapper.parseTranslatedNames(classNameRows),
        );
    final classListSpellIds = CharacterSpellRowMapper.collectSpellIds(
      classListSpellClassRows,
    );
    final spellIds = <int>{
      ...CharacterSpellRowMapper.collectSpellIds(
        CharacterDetailRowMapper.characterSpellRowsOf(row),
      ),
      ...grantedSpellIds,
      ...classListSpellIds,
    };
    var spellRows = const <Map<String, dynamic>>[];
    var spellNameRows = const <Map<String, dynamic>>[];
    var spellDescriptionRows = const <Map<String, dynamic>>[];
    if (spellIds.isNotEmpty) {
      spellRows = await _client
          .from('spells')
          .select(
            'id, level, school, casting_time, range, reaction_trigger, '
            'components, duration, concentration, ritual, '
            'duration_kind, duration_value, duration_unit',
          )
          .inFilter('id', spellIds.toList());
      final spellIdStrings = spellIds.map((id) => id.toString()).toSet();
      spellNameRows = await _fetchTranslationRows(
        entityType: 'spell',
        fieldName: 'name',
        entityIds: spellIdStrings,
      );
      spellDescriptionRows = await _fetchTranslationRows(
        entityType: 'spell',
        fieldName: 'description',
        entityIds: spellIdStrings,
      );
    }

    // Inventaire résolu, onglet "Inventaire" — `character_inventory` est
    // déjà embarquée dans [row], `items` avec elle (relation de clé
    // étrangère réelle, contrairement à `translations`) : seuls les noms
    // d'objets du catalogue restent à résoudre via `translations`.
    final inventoryItemIds = CharacterInventoryRowMapper.collectItemIds(
      CharacterInventoryRowMapper.rowsOf(row),
    );
    final itemNameRows = await _fetchTranslationRows(
      entityType: 'item',
      fieldName: 'name',
      entityIds: inventoryItemIds,
    );
    // Description de chaque objet du catalogue présent dans l'inventaire —
    // même pattern de résolution que `itemNameRows` : `items` n'a pas de
    // colonne `description` directe (contrairement à `weight`/`cost`/
    // `rarity`...), elle vit dans `translations` (vérifié contre
    // `20260825091000_seed_items_equipment.sql` côté dépôt web, chaque
    // objet y insère sa description via `translations` au même titre que
    // son nom).
    final itemDescriptionRows = await _fetchTranslationRows(
      entityType: 'item',
      fieldName: 'description',
      entityIds: inventoryItemIds,
    );

    // Ticket Nexus #379 : prérequis d'harmonisation des objets du catalogue
    // qui requièrent l'harmonisation, noms de leurs références (espèce,
    // objet), et harmonisation requise par les infusions connues
    // (`class_options.requires_attunement`, D349). Lectures séparées du
    // `select` principal, tolérantes à l'absence des colonnes (migration
    // DeepCore 20261223100000 pas encore appliquée) : une base sans ces
    // colonnes donne simplement « aucun prérequis » et des infusions sans
    // harmonisation, jamais une fiche qui ne charge plus.
    final itemAttunementRows = await _fetchItemAttunementPrerequisiteRows(
      CharacterInventoryRowMapper.collectAttunableItemIds(
        CharacterInventoryRowMapper.rowsOf(row),
      ),
    );
    final attunementRaceNameRows = await _fetchTranslationRows(
      entityType: 'race',
      fieldName: 'name',
      entityIds: {
        for (final attunementRow in itemAttunementRows)
          ...AttunementPrerequisites.referencedRaceIds(
            attunementRow['attunement_prerequisites'],
          ).map((id) => '$id'),
      },
    );
    final attunementItemNameRows = await _fetchTranslationRows(
      entityType: 'item',
      fieldName: 'name',
      entityIds: {
        for (final attunementRow in itemAttunementRows)
          ...AttunementPrerequisites.referencedItemIds(
            attunementRow['attunement_prerequisites'],
          ).map((id) => '$id'),
      },
    );
    final infusionAttunementRows = await _fetchInfusionAttunementRows(
      CharacterDetailRowMapper.collectInfusionClassOptionIds(row),
    );
    // `character_infused_items.replica_requires_attunement` (20261224090000) :
    // lecture séparée et tolérante, comme ci-dessus, plutôt qu'un ajout à
    // l'embed du `select` principal (une base sans la colonne ferait échouer
    // toute la fiche).
    final infusedReplicaRows =
        CharacterDetailRowMapper.infusedItemRowsOf(row).isEmpty
        ? const <Map<String, dynamic>>[]
        : await _toleratingMissingColumn(
            () => _client
                .from('character_infused_items')
                .select(
                  'character_class_option_id, replica_requires_attunement',
                )
                .eq('character_id', row['id'] as String),
          );

    // Sorts innés raciaux (ticket Nexus #384) : `racial_innate_spells` de la
    // race et de la lignée du personnage (« lancé comme un sort de niveau
    // N », lancer avec emplacement, caractéristique d'incantation) et
    // `characters.racial_spellcasting_ability` — lus seulement si le
    // personnage a au moins une ligne 'inné', en lectures séparées et
    // tolérantes plutôt qu'un ajout au `select` principal : une base DeepCore
    // sans la migration `20261225090000` ne doit jamais faire échouer la
    // fiche (colonnes de `racial_innate_spells` : repli sans elles ;
    // colonne de `characters` : liste vide).
    final hasInnateSpellRows = CharacterDetailRowMapper.characterSpellRowsOf(
      row,
    ).any((spellRow) => spellRow['status'] == SpellStatus.innate.value);
    final racialInnateRaceId = row['race_id'];
    // Donnée accessoire de la fiche : toute autre erreur (réseau, RLS,
    // forme inattendue) est tracée (`reportNonFatal`) et laisse la fiche se
    // charger sans annotation raciale, plutôt que de la faire échouer.
    final racialInnateSpellRows =
        hasInnateSpellRows && racialInnateRaceId is num
        ? await _bestEffortRows(
            () => selectRacialInnateSpellRows(
              _client,
              raceId: racialInnateRaceId.toInt(),
              lineageId: (row['lineage_id'] as num?)?.toInt(),
            ),
            reason: 'racial_innate_spells (fiche)',
          )
        : const <Map<String, dynamic>>[];
    final racialSpellcastingAbilityRows = racialInnateSpellRows.isEmpty
        ? const <Map<String, dynamic>>[]
        : await _bestEffortRows(
            () => _toleratingMissingColumn(
              () => _client
                  .from('characters')
                  .select('racial_spellcasting_ability')
                  .eq('id', row['id'] as String),
            ),
            reason: 'characters.racial_spellcasting_ability (fiche)',
          );

    // Forme courante de l'arme de pacte (Pacte de la lame,
    // `character_pact_weapons`) : lue seulement si le personnage a choisi ce
    // pacte, pour ne coûter aucune requête aux autres personnages. Absente
    // (`null`) des payloads mis en cache avant cet ajout.
    Map<String, dynamic>? pactWeaponItemRow;
    var pactWeaponNameRows = const <Map<String, dynamic>>[];
    final hasBladePact = CharacterDetailRowMapper.classOptionRowsOf(row)
        .any((option) => option['chosen_value'] == WarlockPact.blade.key);
    if (hasBladePact) {
      // Carte accessoire : un échec de lecture ne doit jamais empêcher la
      // fiche de se charger (la forme reste simplement non affichée).
      try {
        final pactWeaponRow = await _client
            .from('character_pact_weapons')
            .select('item_id')
            .eq('character_id', row['id'] as String)
            .maybeSingle();
        final pactItemId = pactWeaponRow?['item_id'];
        if (pactItemId != null) {
          final itemRow = await _client
              .from('items')
              .select(
                'id, category, '
                'weapon_properties(damage_dice, damage_type, properties)',
              )
              .eq('id', pactItemId)
              .maybeSingle();
          final nameRows = await _fetchTranslationRows(
            entityType: 'item',
            fieldName: 'name',
            entityIds: {pactItemId.toString()},
          );
          pactWeaponItemRow = itemRow;
          pactWeaponNameRows = nameRows;
        }
      } catch (_) {
        pactWeaponItemRow = null;
        pactWeaponNameRows = const <Map<String, dynamic>>[];
      }
    }

    return <String, dynamic>{
      CharacterDetailCache.rowKey: row,
      'raceRow': raceRow,
      'subraceRow': subraceRow,
      'raceTraitLimitedUseRows': raceTraitLimitedUseRows,
      'subraceTraitLimitedUseRows': subraceTraitLimitedUseRows,
      'pactWeaponItemRow': pactWeaponItemRow,
      'pactWeaponNameRows': pactWeaponNameRows,
      'raceNameRows': raceNameRows,
      'subraceNameRows': subraceNameRows,
      'classNameRows': classNameRows,
      'backgroundNameRows': backgroundNameRows,
      'alignmentNameRows': alignmentNameRows,
      'subclassNameRows': subclassNameRows,
      'invocationNameRows': invocationNameRows,
      'featNameRows': featNameRows,
      'featDescriptionRows': featDescriptionRows,
      'featPrerequisiteRows': featPrerequisiteRows,
      'skillRows': skillRows,
      'skillNameRows': skillNameRows,
      'classFeatureRows': classFeatureRows,
      'classFeatureNameRows': classFeatureNameRows,
      'classFeatureDescriptionRows': classFeatureDescriptionRows,
      'classFeatureInnateSpellNameRows': classFeatureInnateSpellNameRows,
      'toolNameRows': toolNameRows,
      'languageNameRows': languageNameRows,
      'spellRows': spellRows,
      'subclassSpellRows': subclassSpellRows,
      'classListSpellClassRows': classListSpellClassRows,
      'spellNameRows': spellNameRows,
      'spellDescriptionRows': spellDescriptionRows,
      'itemNameRows': itemNameRows,
      'itemDescriptionRows': itemDescriptionRows,
      'itemAttunementRows': itemAttunementRows,
      'attunementRaceNameRows': attunementRaceNameRows,
      'attunementItemNameRows': attunementItemNameRows,
      'infusionAttunementRows': infusionAttunementRows,
      'infusedReplicaRows': infusedReplicaRows,
      'racialInnateSpellRows': racialInnateSpellRows,
      'racialSpellcastingAbilityRows': racialSpellcastingAbilityRows,
    };
  }

  /// Lignes `{id, attunement_prerequisites}` des objets [itemIds] (ticket
  /// Nexus #379). Aucune requête si [itemIds] est vide ; colonne absente
  /// (DeepCore antérieur à `20261223100000`, SQLSTATE 42703 ou PGRST204) :
  /// liste vide — même tolérance que [_selectFeatsWithTags].
  Future<List<Map<String, dynamic>>> _fetchItemAttunementPrerequisiteRows(
    Set<int> itemIds,
  ) async {
    if (itemIds.isEmpty) return const [];
    return _toleratingMissingColumn(
      () => _client
          .from('items')
          .select('id, attunement_prerequisites')
          .inFilter('id', itemIds.toList()),
    );
  }

  /// Lignes `{id, requires_attunement}` des `class_options` [classOptionIds]
  /// (infusions connues, D349) — même tolérance que
  /// [_fetchItemAttunementPrerequisiteRows].
  Future<List<Map<String, dynamic>>> _fetchInfusionAttunementRows(
    Set<int> classOptionIds,
  ) async {
    if (classOptionIds.isEmpty) return const [];
    return _toleratingMissingColumn(
      () => _client
          .from('class_options')
          .select('id, requires_attunement')
          .inFilter('id', classOptionIds.toList()),
    );
  }

  /// [query], ou une liste vide (erreur tracée par `reportNonFatal`) pour
  /// toute erreur — lecture accessoire de la fiche (ticket Nexus #384).
  Future<List<Map<String, dynamic>>> _bestEffortRows(
    Future<List<Map<String, dynamic>>> Function() query, {
    required String reason,
  }) async {
    try {
      return await query();
    } catch (error, stackTrace) {
      reportNonFatal(error, stackTrace, reason: reason);
      return const [];
    }
  }

  /// [query], ou une liste vide si la colonne demandée n'existe pas encore
  /// côté DeepCore (42703/PGRST204) ; toute autre erreur remonte.
  Future<List<Map<String, dynamic>>> _toleratingMissingColumn(
    Future<List<Map<String, dynamic>>> Function() query,
  ) async {
    try {
      return await query();
    } on PostgrestException catch (error) {
      if (!isMissingColumnErrorCode(error.code)) rethrow;
      return const [];
    }
  }

  /// Sorts de la liste de classe d'un lanceur à préparation (Clerc, Druide,
  /// Paladin, Artificier — voir `domain/prepared_caster_spell_list.dart`) :
  /// tous les sorts de la classe du niveau 1 au plus haut niveau lançable,
  /// hors contenu incomplet. Ils rejoignent `spellRows` comme les autres ;
  /// ceux sans ligne `character_spells` sont affichés "connu, non préparé"
  /// et [setSpellPrepared] crée leur ligne quand le joueur les prépare.
  ///
  /// Renvoie une ligne `{spell_id, class_id}` par (sort, classe) — PAS un
  /// simple ensemble d'identifiants de sort comme avant ce chantier : un
  /// même sort peut apparaître sur la liste de PLUSIEURS classes préparantes
  /// du personnage (ex. Clerc/Druide multiclassés partageant un sort), et
  /// cette origine est nécessaire pour ventiler la limite de sorts préparés
  /// PAR CLASSE (`CharacterSpellEntry.sourceClassIds`, voir
  /// `domain/prepared_spells_limit.dart::PreparedSpellsLimit.limitsByClass`)
  /// — jusqu'ici perdue dès la sortie de cette méthode (seul l'ENSEMBLE des
  /// identifiants de sort survivait, pas leur classe d'origine). Mise en
  /// cache telle quelle par l'appelant (`payload['classListSpellClassRows']`,
  /// voir [_buildCharacterDetailPayload]/[_mapCharacterDetailPayload]) pour
  /// rester disponible hors ligne — un ancien cache sans cette clé retombe
  /// sur une liste vide, jamais de crash.
  ///
  /// Liste vide (aucune requête) pour un personnage sans classe de ce type.
  Future<List<Map<String, dynamic>>> _fetchPreparedCasterClassListSpellRows(
    Map<String, dynamic> row, {
    required Map<String, String> classNames,
  }) async {
    final rows = <Map<String, dynamic>>[];
    for (final classRow in CharacterDetailRowMapper.classRowsOf(row)) {
      final classId = classRow['class_id'];
      if (classId is! num) continue;
      final maxLevel = PreparedCasterSpellList.maxSpellLevelFor(
        classNames[classId.toString()] ?? '',
        (classRow['level'] as num?)?.toInt() ?? 0,
      );
      if (maxLevel < 1) continue;

      final spellClassRows = await _client
          .from('spell_classes')
          .select('spell_id')
          .eq('class_id', classId);
      final candidateIds = CharacterSpellRowMapper.collectSpellIds(
        spellClassRows,
      );
      if (candidateIds.isEmpty) continue;

      final spellRows = await _client
          .from('spells')
          .select('id')
          .inFilter('id', candidateIds.toList())
          .gte('level', 1)
          .lte('level', maxLevel)
          .not('is_incomplete', 'is', true);
      for (final spellRow in spellRows) {
        final id = spellRow['id'];
        if (id is num) {
          rows.add({'spell_id': id.toInt(), 'class_id': classId});
        }
      }
    }
    return rows;
  }

  /// Reconstruit un [CharacterDetail] complet à partir d'un [payload] déjà
  /// construit par [_buildCharacterDetailPayload] — jamais d'accès réseau
  /// ici, seul point de mapping partagé par le chemin réseau (juste après un
  /// succès) et le chemin cache (`_mappedFromCache`, dans
  /// [fetchCharacterDetail]).
  CharacterDetail _mapCharacterDetailPayload(Map<String, dynamic> payload) {
    final row = Map<String, dynamic>.from(
      payload[CharacterDetailCache.rowKey] as Map,
    );

    final raceNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['raceNameRows']),
    );
    final subraceNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['subraceNameRows']),
    );
    final classNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['classNameRows']),
    );
    final backgroundNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['backgroundNameRows']),
    );
    final alignmentNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['alignmentNameRows']),
    );
    final subclassNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['subclassNameRows']),
    );
    final invocationNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['invocationNameRows']),
    );
    final knownInvocationNames = CharacterDetailRowMapper.parseInvocationNames(
      CharacterDetailRowMapper.invocationRowsOf(row),
      invocationNames: invocationNames,
    );
    // Absente d'un cache écrit avant l'ajout des dons : `_rowsOf` renvoie
    // alors une liste vide (aucun don connu, comportement antérieur).
    final featNameMap = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['featNameRows']),
    );
    final featNames = featNameMap.values.toList()..sort();
    // Carte "DONS" de l'onglet "Aptitudes" — absente (listes vides) d'un
    // cache écrit avant l'ajout de la description/du prérequis : chaque don
    // retombe alors sur une description vide et aucun prérequis, jamais de
    // crash (voir `CharacterDetailRowMapper.parseFeats`).
    final featMetaRows = _rowsOf(payload['featPrerequisiteRows']);
    // Ticket Project #7 #372 : absent (maps vides) d'un cache écrit avant
    // l'ajout de `uses_per_rest`/`character_feat_uses` — chaque don retombe
    // alors sur [CharacterFeatSummary.isPassive], jamais de crash (même
    // convention que le reste de cette méthode).
    final featUsesRemaining = CharacterDetailRowMapper.parseFeatUsesRemaining(
      CharacterDetailRowMapper.featUsesRowsOf(row),
    );
    final feats = CharacterDetailRowMapper.parseFeats(
      CharacterDetailRowMapper.featRowsOf(row),
      names: featNameMap,
      descriptions: CharacterRowMapper.parseTranslatedNames(
        _rowsOf(payload['featDescriptionRows']),
      ),
      prerequisiteTexts: CharacterDetailRowMapper.parseFeatPrerequisiteTexts(
        featMetaRows,
      ),
      activations: CharacterDetailRowMapper.parseFeatActivations(featMetaRows),
      reactionTriggers: CharacterDetailRowMapper.parseFeatReactionTriggers(
        featMetaRows,
      ),
      ranges: CharacterDetailRowMapper.parseFeatRanges(featMetaRows),
      usesMax: CharacterDetailRowMapper.parseFeatUsesMax(featMetaRows),
      restTypes: CharacterDetailRowMapper.parseFeatRestTypes(featMetaRows),
      usesRemaining: featUsesRemaining,
    );

    final skillNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['skillNameRows']),
    );
    final skills = CharacterSkillRowMapper.toCharacterSkillRows(
      _rowsOf(payload['skillRows']),
      names: skillNames,
      proficiencies: CharacterSkillRowMapper.parseProficiencies(
        CharacterDetailRowMapper.skillProficiencyRowsOf(row),
      ),
    );

    final classLevelsForFeatures = CharacterDetailRowMapper.collectClassLevels(
      row,
    );
    final subclassLevelsForFeatures =
        CharacterDetailRowMapper.collectSubclassLevels(row);
    final attainedFeatureRows = ClassFeatureRowMapper.filterAttained(
      _rowsOf(payload['classFeatureRows']),
      classLevels: classLevelsForFeatures,
      subclassLevels: subclassLevelsForFeatures,
      characterEdition: CharacterDetailRowMapper.editionOf(row),
    );
    final classFeatureNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['classFeatureNameRows']),
    );
    final classFeatureDescriptions = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['classFeatureDescriptionRows']),
    );
    final usesRemaining = ClassFeatureRowMapper.parseUsesRemaining(
      CharacterDetailRowMapper.featureUsesRowsOf(row),
    );
    // Ticket Project #7 #371, badge violet "Sort : {nom}" — absent (map
    // vide) d'un cache écrit avant l'ajout de `innate_spell_id`, jamais de
    // crash dans ce cas (voir `ClassFeatureRowMapper.toCharacterClassFeature`).
    final classFeatureInnateSpellNames =
        CharacterRowMapper.parseTranslatedNames(
          _rowsOf(payload['classFeatureInnateSpellNameRows']),
        );
    // Tri alphabétique (demande utilisateur, 2026-10-03) pour l'affichage
    // de la carte "APTITUDES DE CLASSE" — l'ordre `level` de la requête
    // ci-dessus reste utile pour la déterminisme du fetch lui-même (voir le
    // commentaire plus haut), mais n'est plus l'ordre final présenté au
    // joueur. Revient sur l'exclusion initiale de ce chantier de tri
    // alphabétique (ordre de niveau jugé a priori plus parlant) : le chef
    // de projet a confirmé vouloir l'alphabétique ici aussi malgré la
    // perte du regroupement chronologique.
    final classFeatures = ClassFeatureRowMapper.toCharacterClassFeatures(
      attainedFeatureRows,
      names: classFeatureNames,
      descriptions: classFeatureDescriptions,
      usesRemaining: usesRemaining,
      classLevels: classLevelsForFeatures,
      subclassLevels: subclassLevelsForFeatures,
      classNames: classNames,
      subclassClassNames: CharacterDetailRowMapper.subclassClassNamesOf(
        CharacterDetailRowMapper.classRowsOf(row),
        classNames: classNames,
      ),
      innateSpellNames: classFeatureInnateSpellNames,
    )..sort((a, b) => FrenchTextNormalizer.compare(a.name, b.name));
    final classChoices = CharacterDetailRowMapper.parseClassChoices(
      CharacterDetailRowMapper.classOptionRowsOf(row),
      featureNames: classFeatureNames,
    );

    final toolNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['toolNameRows']),
    );
    final toolProficiencyNames =
        CharacterDetailRowMapper.parseToolProficiencyNames(
          CharacterDetailRowMapper.toolProficiencyRowsOf(row),
          toolNames: toolNames,
        );

    // Carte "CHOIX DE RACE" — `character_race_choices` est déjà embarquée
    // dans [row] (relation réelle vers `characters`), aucune requête
    // supplémentaire : [skillNames] (toutes les 18 compétences, déjà
    // résolues ci-dessus) et [toolNames] (déjà résolues pour la carte
    // "MAÎTRISES D'OUTILS") couvrent déjà tout `skill_id`/`tool_id` qu'une
    // ligne `character_race_choices` peut porter (voir
    // `character_creation/data/character_creation_repository.dart
    // ::createCharacter`, qui écrit toujours la ligne
    // `character_skill_proficiencies`/`character_tool_proficiencies`
    // correspondante en même temps).
    final raceChoiceRows = CharacterDetailRowMapper.raceChoiceRowsOf(row);
    final raceSkillChoiceNames =
        CharacterDetailRowMapper.parseRaceSkillChoiceNames(
          raceChoiceRows,
          skillNames: skillNames,
        );
    final raceToolChoiceNames =
        CharacterDetailRowMapper.parseRaceToolChoiceNames(
          raceChoiceRows,
          toolNames: toolNames,
        );

    final languageNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['languageNameRows']),
    );
    final knownLanguageNames = CharacterDetailRowMapper.parseLanguageNames(
      CharacterDetailRowMapper.languageRowsOf(row),
      languageNames: languageNames,
    );

    final spellNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['spellNameRows']),
    );
    final spellDescriptions = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['spellDescriptionRows']),
    );
    // Absent des payloads mis en cache avant l'introduction de
    // `subclass_spells` : `_rowsOf(null)` retombe sur une liste vide, donc
    // aucun sort accordé (jamais de crash sur un ancien cache).
    final spellGrants = SubclassSpellGrantResolver.resolve(
      progress: CharacterDetailRowMapper.collectSubclassProgress(
        row,
        classNames: classNames,
      ),
      grants: CharacterDetailRowMapper.parseSubclassSpellGrants(
        _rowsOf(payload['subclassSpellRows']),
      ),
    );
    // Origine connue de chaque sort : priorité à une vraie ligne
    // `character_spells` (`parseSourceClassIds`, autoritaire — un sort
    // réellement choisi/préparé depuis une classe précise) ; repli, pour un
    // sort SANS ligne réelle (jamais encore préparé), sur la liste de classe
    // complète d'un lanceur à préparation (`parseClassListClassIds`, voir la
    // doc de [_fetchPreparedCasterClassListSpellRows]) — un ancien cache
    // sans `classListSpellClassRows` retombe sur une liste vide pour ce
    // repli, jamais de crash. Voir `CharacterSpellEntry.sourceClassIds`.
    final realSourceClassIds = CharacterSpellRowMapper.parseSourceClassIds(
      CharacterDetailRowMapper.characterSpellRowsOf(row),
    );
    final classListClassIds = CharacterSpellRowMapper.parseClassListClassIds(
      _rowsOf(payload['classListSpellClassRows']),
    );
    final sourceClassIds = <int, Set<int>>{...realSourceClassIds};
    for (final entry in classListClassIds.entries) {
      if (sourceClassIds[entry.key]?.isNotEmpty ?? false) continue;
      sourceClassIds[entry.key] = entry.value;
    }
    final spells = CharacterSpellRowMapper.toCharacterSpellEntries(
      _rowsOf(payload['spellRows']),
      grants: spellGrants,
      names: spellNames,
      descriptions: spellDescriptions,
      statuses: CharacterSpellRowMapper.parseStatuses(
        CharacterDetailRowMapper.characterSpellRowsOf(row),
      ),
      // `source_class_id` est absent d'un payload mis en cache avant sa
      // lecture : aucune origine connue, donc règle « origine inconnue »
      // (à préparer, sauf si toutes les classes lanceuses du personnage sont
      // à sorts connus), jamais de crash.
      classes: CharacterDetailRowMapper.parseClasses(
        row,
        classNames: classNames,
      ),
      sourceClassIds: sourceClassIds,
      // `innate_uses_spent` est absent d'un payload mis en cache avant sa
      // lecture : aucun usage dépensé connu, le sort inné est affiché
      // disponible (jamais de crash).
      innateUsesSpent: CharacterSpellRowMapper.parseInnateUsesSpent(
        CharacterDetailRowMapper.characterSpellRowsOf(row),
      ),
      // D43 du registre de dette technique (`docs/dette-technique.md`) :
      // un sort à la fois inné et connu/préparé garde sa route innée,
      // indépendamment du statut que [parseStatuses] retient ci-dessus —
      // voir `CharacterSpellRowMapper.parseInnateSpellIds`.
      innateSpellIds: CharacterSpellRowMapper.parseInnateSpellIds(
        CharacterDetailRowMapper.characterSpellRowsOf(row),
      ),
    );

    final itemNames = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['itemNameRows']),
    );
    final itemDescriptions = CharacterRowMapper.parseTranslatedNames(
      _rowsOf(payload['itemDescriptionRows']),
    );
    final inventory = CharacterInventoryRowMapper.toCharacterInventoryItems(
      CharacterInventoryRowMapper.rowsOf(row),
      names: itemNames,
      descriptions: itemDescriptions,
      // Ticket Nexus #379 : clés absentes d'un ancien cache -> aucun
      // prérequis (comportement d'avant ce ticket).
      attunementPrerequisitesByItemId:
          CharacterInventoryRowMapper.parseAttunementPrerequisiteRows(
            _rowsOf(payload['itemAttunementRows']),
          ),
      prerequisiteRaceNames: CharacterRowMapper.parseTranslatedNames(
        _rowsOf(payload['attunementRaceNameRows']),
      ),
      prerequisiteItemNames: CharacterRowMapper.parseTranslatedNames(
        _rowsOf(payload['attunementItemNameRows']),
      ),
    );

    final adventures = CharacterDetailRowMapper.parseAdventures(
      row,
      resolveCoverUrl: _resolveStoryCoverUrl,
    );

    final raceRow = payload['raceRow'] as Map<String, dynamic>?;
    final speed = (raceRow?['speed'] as num?)?.toInt();
    // Carte "TRAITS RACIAUX" de l'onglet "Aptitudes" — race de base d'abord,
    // puis sous-race à la suite (ordre authored en base préservé dans
    // chacune des deux listes, voir `CharacterDetailRowMapper.parseRaceTraits`).
    // `traits_2024` préféré à `traits` en édition 2024 quand cette race/
    // sous-race a effectivement un contenu 2024 distinct — chantier
    // "différenciation 2014/2024 pour les races" (24/10/2026), voir
    // `CharacterDetailRowMapper.preferredTraitsRaw`.
    final subraceRow = payload['subraceRow'] as Map<String, dynamic>?;
    final traitsEdition = CharacterDetailRowMapper.editionOf(row);
    // Ticket Project #7 #373 : catalogues des traits à usage limité (déjà
    // filtrés à la race/sous-race/édition de ce personnage, voir
    // [_buildCharacterDetailPayload]) et compteurs déjà consommés
    // (`character_race_trait_uses`, embarqués dans [row]) — absents (listes/
    // maps vides) d'un payload mis en cache avant cet ajout, jamais de
    // crash : tout trait retombe alors sur son comportement historique
    // (passif). DEUX catalogues distincts (jamais concaténés, relecture
    // `code-reviewer` du ticket #373) : le catalogue race n'est passé qu'au
    // parse des traits de race, le catalogue sous-race qu'au parse des
    // traits de sous-race — un même nom de trait entre les deux ne peut donc
    // jamais s'attacher au mauvais enregistrement `race_trait_limited_uses`.
    final raceTraitLimitedUseRows = _rowsOf(payload['raceTraitLimitedUseRows']);
    final subraceTraitLimitedUseRows = _rowsOf(
      payload['subraceTraitLimitedUseRows'],
    );
    final raceTraitUsesRemaining =
        CharacterDetailRowMapper.parseRaceTraitUsesRemaining(
          CharacterDetailRowMapper.raceTraitUsesRowsOf(row),
        );
    final racialTraits = [
      ...CharacterDetailRowMapper.parseRaceTraits(
        CharacterDetailRowMapper.preferredTraitsRaw(
          raceRow,
          edition: traitsEdition,
        ),
        limitedUseCatalog: raceTraitLimitedUseRows,
        usesRemaining: raceTraitUsesRemaining,
      ),
      ...CharacterDetailRowMapper.parseRaceTraits(
        CharacterDetailRowMapper.preferredTraitsRaw(
          subraceRow,
          edition: traitsEdition,
        ),
        limitedUseCatalog: subraceTraitLimitedUseRows,
        usesRemaining: raceTraitUsesRemaining,
      ),
    ];

    // Ticket Project #7 #374 : "Bricolage magique" — liste vide pour tout
    // personnage sans cette aptitude ou pour un ancien cache hors-ligne
    // écrit avant l'ajout de cette relation, jamais de crash (voir
    // `CharacterDetailRowMapper.magicalTinkeringRowsOf`).
    final magicalTinkeringActiveProperties = MagicalTinkeringRowMapper.parse(
      CharacterDetailRowMapper.magicalTinkeringRowsOf(row),
    );

    // Ticket Project #7 #375 (lève D93) : "Infusion d'objets" (Artificier) —
    // `class_feature_id` résolu via `choice_type = 'infusion'` SEUL, même
    // convention que [fetchKnownInfusionNames]/[fetchAvailableInfusions],
    // jamais un id câblé en dur — depuis les lignes `class_features` déjà
    // chargées pour la carte "APTITUDES DE CLASSE" (`payload['classFeatureRows']`,
    // aucune requête supplémentaire). `null` si introuvable (personnage sans
    // classe d'Artificier, ou ancien cache hors-ligne écrit avant l'ajout de
    // `choice_type`) — dans ce cas, [CharacterDetailRowMapper
    // .parseKnownInfusions] renvoie toujours une liste vide.
    final infusionFeatureRow = _rowsOf(payload['classFeatureRows'])
        .cast<Map<String, dynamic>?>()
        .firstWhere(
          (featureRow) => featureRow?['choice_type'] == 'infusion',
          orElse: () => null,
        );
    final knownInfusions = CharacterDetailRowMapper.parseKnownInfusions(
      CharacterDetailRowMapper.classOptionRowsOf(row),
      CharacterDetailRowMapper.infusedItemRowsOf(row),
      infusionFeatureId: infusionFeatureRow?['id'],
      attunementClassOptionIds:
          CharacterDetailRowMapper.parseAttunementClassOptionIds(
            _rowsOf(payload['infusionAttunementRows']),
          ),
      replicaAttunementOptionIds:
          CharacterDetailRowMapper.parseReplicaAttunementOptionIds(
            _rowsOf(payload['infusedReplicaRows']),
          ),
    );

    // Absente des payloads mis en cache avant l'arme de pacte : `null`.
    final pactWeaponItemRow = payload['pactWeaponItemRow'];
    final pactWeapon = pactWeaponItemRow is Map
        ? PactWeaponRowMapper.toOption(
            Map<String, dynamic>.from(pactWeaponItemRow),
            names: CharacterRowMapper.parseTranslatedNames(
              _rowsOf(payload['pactWeaponNameRows']),
            ),
          )
        : null;

    final detail = CharacterDetailRowMapper.toCharacterDetail(
      row,
      speed: speed,
      raceNames: raceNames,
      subraceNames: subraceNames,
      classNames: classNames,
      backgroundNames: backgroundNames,
      alignmentNames: alignmentNames,
      subclassNames: subclassNames,
      skills: skills,
      classFeatures: classFeatures,
      magicalTinkeringActiveProperties: magicalTinkeringActiveProperties,
      knownInfusions: knownInfusions,
      racialTraits: racialTraits,
      classChoices: classChoices,
      raceSkillChoiceNames: raceSkillChoiceNames,
      raceToolChoiceNames: raceToolChoiceNames,
      toolProficiencyNames: toolProficiencyNames,
      knownLanguageNames: knownLanguageNames,
      spells: spells,
      spellSlots: CharacterDetailRowMapper.parseSpellSlots(row),
      knownInvocationNames: knownInvocationNames,
      featNames: featNames,
      feats: feats,
      inventory: inventory,
      adventures: adventures,
      pactWeapon: pactWeapon,
    );
    // Ticket Nexus #384 : clés absentes d'un ancien cache -> listes vides,
    // fiche identique à avant ce ticket.
    final racialAbilityRows = _rowsOf(payload['racialSpellcastingAbilityRows']);
    final storedRacialAbility = RacialSpellcastingAbility.parseStored(
      racialAbilityRows.firstOrNull?['racial_spellcasting_ability'],
    );
    final racialTraitsBySpellId =
        RacialInnateSpellRowMapper.parseTraitsBySpellId(
          rows: _rowsOf(payload['racialInnateSpellRows']),
          subraceId: (row['subrace_id'] as num?)?.toInt(),
        );
    if (racialTraitsBySpellId.isEmpty && storedRacialAbility == null) {
      return detail;
    }
    return detail.copyWith(
      racialSpellcastingAbility: storedRacialAbility,
      racialSpellcastingAbilityOptions: RacialSpellcastingAbility.choiceOptions(
        racialTraitsBySpellId.values.map((traits) => traits.abilityRule),
      ),
      spells: RacialInnateSpellAnnotator.annotate(
        detail.spells,
        traitsBySpellId: racialTraitsBySpellId,
        storedAbility: storedRacialAbility,
        edition: detail.edition,
        abilityScores: detail.abilityScores,
        proficiencyBonus: ProficiencyBonusRules.forTotalLevel(
          detail.totalLevel,
        ),
      ),
    );
  }

  /// Reconstruit la liste triée de [CharacterSummary] à partir d'un
  /// [payload] déjà construit par [fetchCharacters] (lignes `characters`
  /// brutes + maps `raceNames`/`classNames` déjà résolues, voir
  /// [CharacterListCache]) — jamais d'accès réseau ici, seul point de
  /// mapping partagé par le chemin réseau (juste après un succès) et le
  /// chemin cache (`_mappedFromCache`, dans [fetchCharacters]).
  List<CharacterSummary> _mapCharacterListPayload(
    Map<String, dynamic> payload,
  ) {
    final characterRows = _rowsOf(payload[CharacterListCache.characterRowsKey]);
    final raceNames = _namesOf(payload[CharacterListCache.raceNamesKey]);
    final classNames = _namesOf(payload[CharacterListCache.classNamesKey]);
    final subclassNames = _namesOf(
      payload[CharacterListCache.subclassNamesKey],
    );
    final classFeatureNames = _namesOf(
      payload[CharacterListCache.classFeatureNamesKey],
    );

    final summaries = characterRows
        .map(
          (row) => CharacterRowMapper.toSummary(
            row,
            raceNames: raceNames,
            classNames: classNames,
            subclassNames: subclassNames,
            classFeatureNames: classFeatureNames,
          ),
        )
        .toList();
    return CharacterListSorter.sort(summaries);
  }

  /// Bucket Storage des couvertures d'histoire (dépôt web,
  /// `20260716212008_create_stories.sql`) — lecture publique, jamais écrit
  /// depuis ce dépôt (voir `features/join_story/data/story_invite_repository.dart`,
  /// qui résout la même URL pour le flux "Rejoindre une histoire").
  static const String _storyCoversBucket = 'story-covers';

  /// Résout `stories.cover_image_path` (chemin de stockage brut) en URL
  /// publique — appelable même sur le chemin cache (pas d'accès réseau,
  /// simple construction de chaîne à partir de l'URL du projet Supabase),
  /// même principe que le reste de [_mapCharacterDetailPayload].
  String? _resolveStoryCoverUrl(String? path) {
    if (path == null || path.isEmpty) return null;
    return _client.storage.from(_storyCoversBucket).getPublicUrl(path);
  }

  /// Écriture best-effort d'une entrée de cache **liée au compte** [ownerId]
  /// (liste, fiche) — voir [ReferenceDataCache.putGuarded] : jamais d'écriture
  /// si le cache a été purgé depuis [generation] ou si le compte connecté n'est
  /// plus [ownerId] (D31). Retourne `true` si la session est restée la même
  /// jusqu'à la fin (que l'écriture ait eu lieu ou ait été refusée par
  /// [precondition]).
  Future<bool> _writeAccountCacheGuarded(
    String key,
    Map<String, dynamic> payload, {
    required String ownerId,
    required int generation,
    Future<bool> Function()? precondition,
  }) async {
    bool sameSession() =>
        _client.auth.currentUser?.id == ownerId &&
        _cache.clearGeneration == generation;
    try {
      await _cache.putGuarded(
        key,
        payload,
        generation: generation,
        isStillValid: () => _client.auth.currentUser?.id == ownerId,
        precondition: precondition,
      );
    } catch (_) {
      // Best-effort : voir [_writeCacheBestEffort].
    }
    return sameSession();
  }

  /// Écrit [payload] dans [_cache] sous [key]. Best-effort : une écriture
  /// cache en échec (ex. disque plein) ne doit jamais faire échouer un fetch
  /// réseau qui a lui-même réussi — avalée silencieusement, même principe
  /// que `SupabaseCharacterCreationRepository._writeCacheBestEffort`.
  Future<void> _writeCacheBestEffort(
    String key,
    Map<String, dynamic> payload,
  ) async {
    try {
      await _cache.put(key, payload);
    } catch (_) {
      // Best-effort : voir la documentation de cette méthode.
    }
  }

  /// Relit [key] depuis [_cache] et la passe par [mapPayload]
  /// ([_mapCharacterDetailPayload], le même mapper que le chemin réseau) si
  /// une entrée existe. Retourne `null` si aucune entrée de cache n'existe,
  /// ou si la lecture/le mapping échoue (cache corrompu, format inattendu) —
  /// traité comme "pas de cache" par l'appelant, qui relance alors l'erreur
  /// réseau d'origine plutôt que de propager une erreur de cache qui
  /// masquerait la vraie cause. Même principe que
  /// `SupabaseCharacterCreationRepository._mappedFromCache`.
  Future<T?> _mappedFromCache<T>(
    String key,
    T Function(Map<String, dynamic> payload) mapPayload,
  ) async {
    try {
      final cached = await _cache.get(key);
      if (cached is Map<String, dynamic>) {
        return mapPayload(cached);
      }
    } catch (_) {
      // Traité comme "pas de cache" — voir la documentation de cette
      // méthode.
    }
    return null;
  }

  /// Normalise une valeur potentiellement issue de `jsonDecode` (types
  /// `dynamic` non garantis, notamment sur les maps imbriquées) ou
  /// directement d'une réponse PostgREST (`List<Map<String, dynamic>>` déjà
  /// bien typée) en `List<Map<String, dynamic>>`. Une valeur absente ou d'un
  /// type inattendu retombe sur une liste vide plutôt que de crasher — même
  /// principe défensif que
  /// `SupabaseCharacterCreationRepository._rowsOf`.
  static List<Map<String, dynamic>> _rowsOf(Object? value) {
    if (value is! List) {
      return const [];
    }
    return value
        .whereType<Object>()
        .map((row) => Map<String, dynamic>.from(row as Map))
        .toList();
  }

  /// Normalise une valeur potentiellement issue de `jsonDecode` (clés/valeurs
  /// `dynamic` non garanties) ou directement d'une map déjà bien typée
  /// (chemin réseau, construite par [_fetchTranslatedNames] avant tout
  /// passage par le cache) en `Map<String, String>` — même principe
  /// défensif que [_rowsOf], pour `raceNames`/`classNames` du payload de
  /// [fetchCharacters] (voir [CharacterListCache]). Une valeur absente ou
  /// d'un type inattendu retombe sur une map vide plutôt que de crasher.
  static Map<String, String> _namesOf(Object? value) {
    if (value is! Map) {
      return const {};
    }
    return value.map(
      (key, value) => MapEntry(key.toString(), value.toString()),
    );
  }
}

/// Format de file d'une famille de réglages d'état absolus (T5a) : analyse
/// stricte du payload, fusion champ par champ « dernière valeur gagnante » et
/// sérialisation — voir `domain/offline_state_writes.dart`.
class _StateCodec<P extends Object> {
  const _StateCodec({
    required this.parse,
    required this.merge,
    required this.toPayload,
  });

  final P? Function(Object? payload) parse;
  final P Function(P older, P newer) merge;
  final Map<String, dynamic> Function(P patch) toPayload;
}

final _spellCodec = _StateCodec<SpellStatePatch>(
  parse: parseSpellStatePayload,
  merge: (older, newer) => older.merge(newer),
  toPayload: (patch) => patch.toPayload(),
);

final _inventoryCodec = _StateCodec<InventoryStatePatch>(
  parse: parseInventoryStatePayload,
  merge: (older, newer) => older.merge(newer),
  toPayload: (patch) => patch.toPayload(),
);

final _flagsCodec = _StateCodec<CharacterFlagsPatch>(
  parse: parseCharacterFlagsPayload,
  merge: (older, newer) => older.merge(newer),
  toPayload: (patch) => patch.toPayload(),
);
