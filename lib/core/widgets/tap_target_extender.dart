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
/// gonflées, après avoir vérifié qu'aucune cible n'est dessinée sous le
/// doigt. Sans hôte, la zone gonflée peut passer avant une cible voisine
/// peinte avant elle.
class TapTargetExtender extends SingleChildRenderObjectWidget {
  const TapTargetExtender({
    required Widget super.child,
    this.minSize = kMinTapTargetSize,
    this.enabled = true,
    super.key,
  });

  /// Taille minimale de la zone de tap, centrée sur l'enfant.
  final Size minSize;

  /// `false` : zone de tap limitée à l'enfant (cible inerte, ex. puce sans
  /// `onTap`), comme si ce widget n'existait pas.
  final bool enabled;

  @override
  RenderTapTargetExtender createRenderObject(BuildContext context) =>
      RenderTapTargetExtender(minSize: minSize, enabled: enabled);

  @override
  void updateRenderObject(
    BuildContext context,
    RenderTapTargetExtender renderObject,
  ) {
    renderObject
      ..minSize = minSize
      ..enabled = enabled;
  }
}

/// Objet de rendu de [TapTargetExtender].
class RenderTapTargetExtender extends RenderProxyBox {
  RenderTapTargetExtender({required this.minSize, required this.enabled});

  /// Taille minimale de la zone de tap (lue au test de toucher seulement :
  /// la changer ne demande ni layout ni peinture).
  Size minSize;

  /// Voir [TapTargetExtender.enabled].
  bool enabled;

  /// Rectangle de l'enfant gonflé à [minSize], centré, en coordonnées
  /// locales (égal aux limites de l'enfant si [enabled] est faux ou si
  /// l'enfant dépasse déjà [minSize]).
  Rect get extendedRect {
    final bounds = Offset.zero & size;
    if (!enabled) return bounds;
    return Rect.fromCenter(
      center: bounds.center,
      width: math.max(size.width, minSize.width),
      height: math.max(size.height, minSize.height),
    );
  }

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
/// Une cible **dessinée** sous le doigt l'emporte toujours, qu'elle soit un
/// [TapTargetExtender] ou non (un lien ou une ligne `InkWell` ordinaire) : la
/// zone gonflée ne sert que là où rien d'interactif n'est dessiné. Quand
/// plusieurs zones gonflées se chevauchent là (puces voisines d'un `Wrap`),
/// la cible dont le centre est le plus proche l'emporte, sinon la dernière
/// peinte.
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
    // pas seulement un [TapTargetExtender]) garde le toucher : la zone
    // gonflée n'est cherchée qu'à défaut.
    if (!_drawnTargetAt(position)) {
      final target = _extendedTargetAt(position);
      if (target != null) {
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
  RenderTapTargetExtender? _extendedTargetAt(Offset position) {
    RenderTapTargetExtender? best;
    var bestDistance = double.infinity;
    for (final candidate in _extenders()) {
      if (!candidate.attached || !candidate.hasSize) continue;
      final extended = MatrixUtils.transformRect(
        candidate.getTransformTo(this),
        candidate.extendedRect,
      );
      if (!extended.contains(position)) continue;
      // La zone gonflée est centrée sur le dessin : même centre. Parcours
      // dans l'ordre de peinture : à égalité, la dernière peinte (`<=`).
      final distance = (extended.center - position).distanceSquared;
      if (distance <= bestDistance) {
        best = candidate;
        bestDistance = distance;
      }
    }
    return best;
  }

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
