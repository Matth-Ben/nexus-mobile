/// Une classe du personnage en construction DIRECTE à un niveau N (étape
/// "Niveau" de l'assistant de création, ticket Project #7) — type d'entrée
/// partagé par les calculateurs de `docs/regles-creation-niveau-n.md`.
///
/// Section 0 de cette doc : seul un total de niveaux par classe et la
/// désignation de la classe de départ ([isPrimary]) comptent pour ces
/// calculs, jamais un ordre chronologique entre les N niveaux.
typedef DirectCreationClassBuild = ({
  String className,
  int hitDie,
  String? subclassName,
  int level,
  bool isPrimary,
});
