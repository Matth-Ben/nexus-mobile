import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

/// Zone de tap minimale d'une cible tactile (Q2 de
/// `docs/audit-maquettes-fiche-v3.md`, 44×44 dp).
const Size kMinTapTargetSize = Size(44, 44);

/// Étend la zone de tap de [child] à [minSize] (44×44 par défaut) **sans
/// agrandir son dessin** (T13 de `docs/audit-maquettes-fiche-v3.md`, ticket
/// Project #7 #416) : la taille de layout reste celle de l'enfant (une puce de
/// 20 dp de haut reste une puce de 20 dp dans son `Wrap`), seul le test de
/// toucher accepte le rectangle de l'enfant gonflé à [minSize], centré.
///
/// À placer à l'extérieur du `Semantics`/`InkWell` de la cible : le nœud
/// sémantique reste unique (celui de l'enfant), cet objet de rendu n'en
/// produit aucun. Ce nœud garde la taille du dessin (dette D413).
///
/// Limite de Flutter : un parent ne transmet un toucher à ses enfants que
/// s'il tombe dans ses propres limites. Un toucher à 10 dp au-dessus d'une
/// puce de la première rangée d'un `Wrap` tombe hors du `Wrap` et ne lui
/// parviendrait jamais : envelopper le parent (ou la carte) dans un
/// [TapTargetHost], qui accepte les zones gonflées de ses descendants
/// (`SheetCard` le fait d'office).
///
/// Sous un [TapTargetHost], c'est l'hôte seul qui distribue les zones
/// gonflées, après avoir vérifié qu'aucune cible n'est dessinée sous le doigt
/// (sauf [overlap]). Sans hôte, la zone gonflée peut passer avant une cible
/// voisine peinte avant elle.
class TapTargetExtender extends SingleChildRenderObjectWidget {
  const TapTargetExtender({
    required Widget super.child,
    this.minSize = kMinTapTargetSize,
    this.enabled = true,
    this.overlap = 0,
    this.maxAbove = double.infinity,
    super.key,
  }) : assert(overlap >= 0, 'overlap ne peut pas être négatif'),
       assert(maxAbove >= 0, 'maxAbove ne peut pas être négatif');

  /// Taille minimale de la zone de tap, centrée sur l'enfant (en hauteur, dans
  /// la limite de [maxAbove]).
  final Size minSize;

  /// Place libre au-dessus de l'enfant, sans limite par défaut : la zone n'y
  /// monte pas plus haut, le reste de sa hauteur est reporté dessous. Pour une
  /// cible serrée sous une autre (lien sous un bouton).
  final double maxAbove;

  /// Priorité limitée sur les cibles voisines, 0 par défaut : sous un
  /// [TapTargetHost], la zone gonflée peut mordre sur une cible dessinée
  /// ordinaire (une ligne), d'au plus [overlap] dp au-delà du dessin de
  /// [child]. Jamais sur un autre [TapTargetExtender] dont le centre est plus
  /// proche du doigt. Réservé à un geste fréquent coincé entre deux lignes
  /// (« Prendre en main », arbitrage du 30/12/2026, ticket Project #7 #416).
  final double overlap;

  /// `false` : zone de tap limitée à l'enfant (cible inerte, ex. puce sans
  /// `onTap`), comme si ce widget n'existait pas.
  final bool enabled;

  @override
  RenderTapTargetExtender createRenderObject(BuildContext context) =>
      RenderTapTargetExtender(
        minSize: minSize,
        enabled: enabled,
        overlap: overlap,
        maxAbove: maxAbove,
      );

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTapTargetExtender renderObject,
  ) {
    renderObject
      ..minSize = minSize
      ..enabled = enabled
      ..overlap = overlap
      ..maxAbove = maxAbove;
  }
}

/// Objet de rendu de [TapTargetExtender].
class RenderTapTargetExtender extends RenderProxyBox {
  RenderTapTargetExtender({
    required this.minSize,
    required this.enabled,
    this.overlap = 0,
    this.maxAbove = double.infinity,
  });

  /// Taille minimale de la zone de tap (lue au test de toucher seulement :
  /// la changer ne demande ni layout ni peinture).
  Size minSize;

  /// Voir [TapTargetExtender.enabled].
  bool enabled;

  /// Voir [TapTargetExtender.overlap].
  double overlap;

  /// Voir [TapTargetExtender.maxAbove].
  double maxAbove;

  /// Rectangle de l'enfant gonflé à [minSize], centré sauf [maxAbove], en
  /// coordonnées locales (égal aux limites de l'enfant si [enabled] est faux ou
  /// si l'enfant dépasse déjà [minSize]).
  Rect get extendedRect {
    final bounds = Offset.zero & size;
    if (!enabled) return bounds;
    final width = math.max(size.width, minSize.width);
    final height = math.max(size.height, minSize.height);
    return Rect.fromLTWH(
      (size.width - width) / 2,
      -math.min((height - size.height) / 2, maxAbove),
      width,
      height,
    );
  }

  /// Part de [extendedRect] qui passe devant une cible voisine dessinée : le
  /// dessin gonflé de [overlap], [Rect.zero] si [overlap] est nul.
  Rect get overlapRect => enabled && overlap > 0
      ? (Offset.zero & size).inflate(overlap).intersect(extendedRect)
      : Rect.zero;

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!enabled || size.contains(position)) {
      return super.hitTest(result, position: position);
    }
    if (_hasHost) return false;
    return hitTestExtended(result, position: position);
  }

  /// `true` si un [TapTargetHost] ancêtre distribue les zones gonflées.
  bool get _hasHost {
    for (var node = parent; node != null; node = node.parent) {
      if (node is RenderTapTargetHost) return true;
    }
    return false;
  }

  /// Test de toucher dans la zone gonflée ([extendedRect]) : [position] y
  /// est ramenée dans l'enfant. Appelé par [RenderTapTargetHost], ou par
  /// [hitTest] sans hôte.
  bool hitTestExtended(BoxHitTestResult result, {required Offset position}) {
    if (!extendedRect.contains(position)) return false;
    // Hors du dessin mais dans la zone gonflée : le toucher est ramené
    // dans l'enfant (axe par axe, sur son milieu) pour que ses détecteurs
    // (`InkWell`…) le reçoivent. Les évènements de pointeur gardent leur
    // position réelle : seul le choix des cibles est concerné.
    final inside = Offset(
      position.dx >= 0 && position.dx < size.width
          ? position.dx
          : size.width / 2,
      position.dy >= 0 && position.dy < size.height
          ? position.dy
          : size.height / 2,
    );
    if (hitTestChildren(result, position: inside)) {
      result.add(BoxHitTestEntry(this, position));
      return true;
    }
    return false;
  }
}

/// Hôte des [TapTargetExtender] de son sous-arbre (T13, ticket Project #7
/// #416) : accepte un toucher qui tombe dans la zone gonflée d'un
/// descendant, même hors des limites de [child] ou d'un parent
/// intermédiaire (`Wrap`, `Row`…), et le transmet directement à ce
/// descendant.
///
/// Seule la cible dont le centre est le plus proche, parmi celles dont la zone
/// gonflée contient le doigt, peut prendre le toucher (à égalité, la dernière
/// peinte). Elle le prend là où rien d'interactif n'est dessiné, ou dans la
/// bande étroite de son [TapTargetExtender.overlap]. Partout ailleurs, la cible
/// **dessinée** sous le doigt l'emporte, qu'elle soit un [TapTargetExtender]
/// ou non (un lien ou une ligne `InkWell` ordinaire).
///
/// Le toucher doit encore parvenir jusqu'à l'hôte : il reste soumis aux
/// limites de ses ancêtres. Envelopper donc le conteneur le plus large
/// raisonnable (la carte entière, comme `SheetCard`) et ne pas compter sur la
/// part d'une zone gonflée qui dépasse l'hôte : elle n'est pas garantie
/// (dette D406 de `docs/dette-technique.md`).
class TapTargetHost extends SingleChildRenderObjectWidget {
  const TapTargetHost({required Widget super.child, super.key});

  @override
  RenderTapTargetHost createRenderObject(BuildContext context) =>
      RenderTapTargetHost();
}

/// Objet de rendu de [TapTargetHost].
class RenderTapTargetHost extends RenderProxyBox {
  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    // Une cible dessinée sous le doigt (n'importe quel détecteur de geste,
    // pas seulement un [TapTargetExtender]) garde le toucher, hors
    // [TapTargetExtender.overlap].
    final target = _nearestTargetAt(position);
    if (target != null &&
        (_zoneOf(target, target.overlapRect).contains(position) ||
            !_drawnTargetAt(position))) {
      final hit = result.addWithPaintTransform(
        transform: target.getTransformTo(this),
        position: position,
        hitTest: (result, local) =>
            target.hitTestExtended(result, position: local),
      );
      if (hit) {
        result.add(BoxHitTestEntry(this, position));
        return true;
      }
    }
    return super.hitTest(result, position: position);
  }

  /// `true` si le test de toucher normal à [position] atteint un descendant
  /// qui écoute les pointeurs (`InkWell`, `GestureDetector`… passent tous par
  /// un [RenderPointerListener]).
  bool _drawnTargetAt(Offset position) {
    final probe = BoxHitTestResult();
    super.hitTest(probe, position: position);
    return probe.path.any((entry) => entry.target is RenderPointerListener);
  }

  /// Cible [RenderTapTargetExtender] dont la zone gonflée contient [position]
  /// (coordonnées de l'hôte) et dont le centre est le plus proche, `null` si
  /// aucune.
  RenderTapTargetExtender? _nearestTargetAt(Offset position) {
    RenderTapTargetExtender? best;
    var bestDistance = double.infinity;
    for (final candidate in _extenders()) {
      if (!candidate.attached || !candidate.hasSize) continue;
      final zone = _zoneOf(candidate, candidate.extendedRect);
      if (!zone.contains(position)) continue;
      // Parcours dans l'ordre de peinture : à égalité, la dernière peinte
      // (`<=`).
      final distance = (zone.center - position).distanceSquared;
      if (distance <= bestDistance) {
        best = candidate;
        bestDistance = distance;
      }
    }
    return best;
  }

  /// [rect], en coordonnées de [target], dans celles de l'hôte.
  Rect _zoneOf(RenderTapTargetExtender target, Rect rect) =>
      MatrixUtils.transformRect(target.getTransformTo(this), rect);

  /// Descendants [RenderTapTargetExtender] actifs, dans l'ordre de peinture
  /// (on ne descend pas sous une cible trouvée).
  List<RenderTapTargetExtender> _extenders() {
    final found = <RenderTapTargetExtender>[];
    void visit(RenderObject node) {
      if (node is RenderTapTargetExtender) {
        if (node.enabled) found.add(node);
        return;
      }
      node.visitChildren(visit);
    }

    final child = this.child;
    if (child != null) visit(child);
    return found;
  }
}
