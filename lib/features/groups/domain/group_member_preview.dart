import 'package:freezed_annotation/freezed_annotation.dart';

part 'group_member_preview.freezed.dart';

/// Membre d'un groupe tel qu'exposé par la RPC `api_v1.my_groups_overview`
/// (champ `members`, voir `docs/api-v1/contrat-lecture-nexus.md` du dépôt
/// DeepCore) — strictement ce qu'il faut à [MemberPortraitsRow]
/// (`presentation/widgets/member_portraits_row.dart`) pour afficher la
/// rangée de portraits de `group_list_screen.dart::_GroupRow` : minimisation
/// volontaire côté serveur, jamais de nom, d'identifiant de compte, de rôle
/// ni de classe de personnage (contrairement à `GroupMember`, le modèle
/// complet du tableau de bord groupe, qui porte ces champs pour un groupe
/// déjà ouvert).
@freezed
abstract class GroupMemberPreview with _$GroupMemberPreview {
  const factory GroupMemberPreview({
    required String membershipId,
    String? characterId,
    String? portraitUrl,
    @Default(false) bool isGameMaster,
  }) = _GroupMemberPreview;
}
