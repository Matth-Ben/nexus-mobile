import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../domain/dice3d/die_geometries.dart';
import '../../../domain/dice3d/die_geometry.dart';
import '../../../domain/dice3d/die_math.dart';
import 'die_flight.dart';
import 'die_flight_runner.dart';
import 'die_skin.dart';

/// Rayon du dé (sphère circonscrite) en fraction du plateau.
const double kDieRadiusFraction = 0.42;

/// Mise en valeur d'un résultat naturel (halo autour du dé).
enum DieNatural { none, twenty, one }

/// Niveau de rendu effectif du dé.
enum DieRenderLevel {
  /// Géométrie + couleurs de sommets + shader de texture.
  shader,

  /// Même géométrie, couleurs de sommets seules (shader indisponible ou
  /// skin sans texture).
  vertexColors,
}

/// Dessine le dé : un seul `CustomPainter`, `drawVertices` pour les faces
/// (ombrage Lambertien par paliers + reflet spéculaire approché calculés ici,
/// texture par [ui.FragmentShader] quand il est disponible), arêtes, chiffres
/// décoratifs à 40 %, ombre, halo.
///
/// [geometry] (par défaut l'icosaèdre, seul câblé sur un écran pour
/// l'instant) : les 5 autres formes (voir `die_geometries.dart`) sont
/// dessinées par ce même painter mais ne sont exercées que par des tests
/// dédiés (PR "Dé 3D : moteur de rendu", 1/2) jusqu'à leur câblage (PR 2/2).
/// Faces à plus de 3 sommets (carré, cerf-volant, pentagone) : remplies en
/// éventail de triangles **à couleur uniforme** (jamais de dégradé sur une
/// diagonale de triangulation) ; les arêtes tracées se limitent au contour
/// réel de la face (jamais les diagonales), sous peine d'un effet "rayons de
/// roue" qui casserait l'aspect facetté voulu.
///
/// Tous les tampons (positions, couleurs, matrices, pastilles de chiffres)
/// sont alloués à la construction (leur taille dépend de [geometry] : nombre
/// de triangles et d'arêtes de contour, calculés une fois) ; `paint` ne crée
/// ni `Path`, ni `Paint`, ni liste, ni `saveLayer`. Seuls subsistent de
/// minuscules objets valeur (`Color`, `Rect`, `Offset`) et la poignée
/// `ui.Vertices` d'une image (immuable par conception du moteur, détruite
/// aussitôt dessinée).
///
/// Si `paint` lève, l'erreur est interceptée : le dessin s'arrête, [onFailure]
/// est appelé une fois et le widget parent bascule sur le rendu statique
/// (niveau 2) — aucune erreur n'est affichée.
class DieSurfacePainter extends CustomPainter {
  DieSurfacePainter({
    required this.progress,
    required this.runner,
    required this.value,
    required this.skin,
    this.geometry = const IcosahedronGeometry(),
    this.shader,
    this.natural = DieNatural.none,
    this.struck = false,
    this.opacity = 1,
    this.onFailure,
    this.debugProbe,
  }) : _targetFace = geometry.faceIndexOf(value),
       super(repaint: progress) {
    // Tampons dimensionnés sur la géométrie : `k - 2` triangles par face de
    // `k` sommets (éventail), `k` segments de contour (jamais les
    // diagonales).
    var triangleCount = 0;
    var edgeSegmentCount = 0;
    for (final face in geometry.faces) {
      triangleCount += face.length - 2;
      edgeSegmentCount += face.length;
    }
    _rotated = Float64List(geometry.vertexCount * 3);
    _positions = Float32List(triangleCount * 6);
    _colors = Int32List(triangleCount * 3);
    _edges = Float32List(edgeSegmentCount * 4);
    _digits = List<TextPainter?>.filled(geometry.faceCount, null);

    for (var step = 0; step < skin.shadeSteps; step++) {
      _stepColors[step] = skin.faceColorArgb(step, opacity: opacity);
    }
    final digitStyle = TextStyle(
      fontFamily: 'WorkSans',
      fontSize: _digitFontSize,
      fontWeight: FontWeight.w800,
      color: skin.numberColor.withValues(alpha: 0.4 * opacity),
    );
    for (var v = 1; v <= geometry.faceCount; v++) {
      _digits[v - 1] = TextPainter(
        text: TextSpan(text: '$v', style: digitStyle),
        textDirection: TextDirection.ltr,
      )..layout();
    }
    _facePaint
      ..isAntiAlias = true
      ..style = PaintingStyle.fill;
    final tex = shader;
    if (tex != null) _facePaint.shader = tex;
    _edgePaint
      ..style = PaintingStyle.stroke
      ..strokeWidth = skin.edgeWidth
      ..strokeCap = StrokeCap.round
      ..color = skin.edgeColor.withValues(alpha: opacity);
  }

  static const double _digitFontSize = 14;

  /// Nombre maximal de sommets d'une face gérée (pentagone) : dimensionne
  /// les tampons de travail (projection d'une face avant triangulation).
  static const int _maxFaceVertices = 5;

  /// Exposant de Blinn-Phong du reflet spéculaire (tache resserrée).
  static const double _specularShininess = 24;

  /// Force maximale (0..1) du reflet spéculaire, atteinte quand la face est
  /// quasi alignée avec le demi-vecteur lumière/caméra.
  static const double _specularStrength = 0.5;

  /// Valeur (0..1) du contrôleur linéaire : seule source de repeinte.
  final Animation<double> progress;

  /// Lecteur de la piste : position, orientation, échelle, squash, fondu.
  final DieFlightRunner runner;
  final int value;
  final DieSkin skin;

  /// Géométrie dessinée (par défaut l'icosaèdre, d20).
  final DieGeometry geometry;

  /// Shader de texture déjà instancié (uniformes réglés) ou `null`.
  final ui.FragmentShader? shader;
  final DieNatural natural;

  /// Trait de rature du dé écarté (apparaît avec le fondu de fin).
  final bool struck;

  /// Opacité globale (0,55 pour le dé écarté).
  final double opacity;

  final void Function(Object error)? onFailure;

  /// Appelé au début de chaque dessin (tests : simuler une panne).
  final VoidCallback? debugProbe;

  DieRenderLevel get level =>
      shader == null ? DieRenderLevel.vertexColors : DieRenderLevel.shader;

  bool get failed => _failed;
  bool _failed = false;

  final int _targetFace;

  // Tampons réutilisés, dimensionnés dans le corps du constructeur (leur
  // taille dépend de [geometry]).
  late final Float64List _rotated;
  late final Float32List _positions;
  late final Int32List _colors;
  late final Float32List _edges;
  final Float64List _matrix = Float64List(16)
    ..[10] = 1
    ..[15] = 1;
  final Int32List _stepColors = Int32List(5);
  late final List<TextPainter?> _digits;

  /// Sommets projetés (écran) d'une face, avant triangulation en éventail —
  /// taille fixe (pentagone = plus grand cas géré), réutilisé pour chaque
  /// face visible.
  final Float64List _faceScratchX = Float64List(_maxFaceVertices);
  final Float64List _faceScratchY = Float64List(_maxFaceVertices);

  /// Nombre de segments d'arête écrits par le dernier [_fillFaces] (contour
  /// réel des faces visibles uniquement).
  int _visibleEdgeSegments = 0;

  final Paint _facePaint = Paint();
  final Paint _edgePaint = Paint();
  final Paint _haloPaint = Paint();
  final Paint _strikePaint = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 2
    ..strokeCap = StrokeCap.round;

  // Lumière fixe (vers le haut-gauche, côté observateur).
  static final Vec3 _light = const Vec3(-0.35, 0.65, 0.68).normalized();

  /// Libère les ressources natives des chiffres.
  void dispose() {
    for (final digit in _digits) {
      digit?.dispose();
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (_failed) return;
    try {
      _paint(canvas, size);
    } on Object catch (error) {
      _failed = true;
      if (kDebugMode) debugPrint('DieSurfacePainter : rendu échoué ($error)');
      onFailure?.call(error);
    }
  }

  void _paint(Canvas canvas, Size size) {
    debugProbe?.call();
    runner.update(progress.value);
    final fade = runner.fade;

    // Le dé est dessiné au centre de sa boîte ; la couche déplace la boîte
    // (position, hauteur) et l'ombre est un widget à part.
    final side = math.min(size.width, size.height);
    final baseRadius = kDieRadiusFraction / DiceFlightLayout.boxFactor * side;
    final radius = baseRadius * runner.scale;
    final cx =
        size.width / 2 + (natural == DieNatural.one ? runner.shakeDp : 0);
    final cy = size.height / 2;

    _paintHalo(canvas, size, baseRadius, fade);
    _rotateVertices();
    _updateShaderUniforms(cx, cy);
    final squashed = runner.squashX != 1 || runner.squashY != 1;
    if (squashed) {
      // Squash d'impact autour du centre du dé (pas de saveLayer).
      canvas
        ..save()
        ..translate(cx, cy)
        ..scale(runner.squashX, runner.squashY)
        ..translate(-cx, -cy);
    }
    final visible = _fillFaces(cx, cy, radius);
    if (visible > 0) {
      final vertices = ui.Vertices.raw(
        ui.VertexMode.triangles,
        Float32List.sublistView(_positions, 0, visible * 6),
        colors: Int32List.sublistView(_colors, 0, visible * 3),
      );
      canvas.drawVertices(
        vertices,
        shader == null ? BlendMode.srcOver : BlendMode.modulate,
        _facePaint,
      );
      vertices.dispose();
    }
    _paintDigits(canvas, cx, cy, radius, hideTarget: fade > 0);
    if (_visibleEdgeSegments > 0) {
      canvas.drawRawPoints(
        ui.PointMode.lines,
        Float32List.sublistView(_edges, 0, _visibleEdgeSegments * 4),
        _edgePaint,
      );
    }
    if (squashed) canvas.restore();
    if (struck && fade > 0) {
      // Trait parchemin de 3 dp cerné de bois foncé (1 dp de chaque côté).
      final from = Offset(size.width * 0.25, size.height * 0.75);
      final to = Offset(size.width * 0.75, size.height * 0.25);
      _strikePaint
        ..strokeWidth = 5
        ..color = AppColors.woodDark.withValues(alpha: fade);
      canvas.drawLine(from, to, _strikePaint);
      _strikePaint
        ..strokeWidth = 3
        ..color = AppColors.parchmentCard.withValues(alpha: fade);
      canvas.drawLine(from, to, _strikePaint);
    }
  }

  void _paintHalo(Canvas canvas, Size size, double baseRadius, double fade) {
    if (natural == DieNatural.none || fade <= 0) return;
    final isGold = natural == DieNatural.twenty;
    final peak = isGold ? 0.35 : 0.25;
    // Trois cercles (aplats) qui, superposés, totalisent `peak`.
    final each = 1 - math.pow(1 - peak, 1 / 3);
    _haloPaint.color = (isGold ? AppColors.goldStart : AppColors.accentBrick)
        .withValues(alpha: each * fade);
    final center = Offset(size.width / 2, size.height / 2);
    canvas
      ..drawCircle(center, baseRadius * 1.1, _haloPaint)
      ..drawCircle(center, baseRadius * 1.25, _haloPaint)
      ..drawCircle(center, baseRadius * 1.4, _haloPaint);
  }

  void _rotateVertices() {
    final w = runner.qw, x = runner.qx, y = runner.qy, z = runner.qz;
    final r00 = 1 - 2 * (y * y + z * z);
    final r01 = 2 * (x * y - z * w);
    final r02 = 2 * (x * z + y * w);
    final r10 = 2 * (x * y + z * w);
    final r11 = 1 - 2 * (x * x + z * z);
    final r12 = 2 * (y * z - x * w);
    final r20 = 2 * (x * z - y * w);
    final r21 = 2 * (y * z + x * w);
    final r22 = 1 - 2 * (x * x + y * y);
    _rot
      ..[0] = r00
      ..[1] = r01
      ..[2] = r02
      ..[3] = r10
      ..[4] = r11
      ..[5] = r12
      ..[6] = r20
      ..[7] = r21
      ..[8] = r22;
    final vs = geometry.vertices;
    for (var i = 0; i < vs.length; i++) {
      final v = vs[i];
      _rotated[i * 3] = r00 * v.x + r01 * v.y + r02 * v.z;
      _rotated[i * 3 + 1] = r10 * v.x + r11 * v.y + r12 * v.z;
      _rotated[i * 3 + 2] = r20 * v.x + r21 * v.y + r22 * v.z;
    }
  }

  final Float64List _rot = Float64List(9);

  /// Met à jour, chaque image, les uniformes du shader qui dépendent de la
  /// rotation courante — voir `shaders/die_texture.frag` : `drawVertices` ne
  /// transmet pas de coordonnées de texture par face à un
  /// [ui.FragmentShader], donc la texture ne peut pas suivre une rotation 3D
  /// complète ; elle suit le spin apparent du dé à l'écran (rotation autour
  /// de l'axe caméra, déduite de l'axe X local projeté), ce qui couvre
  /// l'essentiel du mouvement perceptible en fin de lancer.
  void _updateShaderUniforms(double cx, double cy) {
    final tex = shader;
    if (tex == null) return;
    final angle = math.atan2(-_rot[3], _rot[0]);
    tex
      ..setFloat(2, angle)
      ..setFloat(3, cx)
      ..setFloat(4, cy);
  }

  /// Remplit positions/couleurs/arêtes des faces tournées vers l'observateur
  /// (éventail de triangles à couleur uniforme par face, contour réel pour
  /// les arêtes) ; renvoie le nombre de triangles écrits (arêtes : voir
  /// [_visibleEdgeSegments]).
  int _fillFaces(double cx, double cy, double radius) {
    var triCount = 0;
    var edgeCount = 0;
    final steps = skin.shadeSteps;
    final faces = geometry.faces;
    final normals = geometry.normals;
    for (var f = 0; f < faces.length; f++) {
      final n = normals[f];
      final nx = _rot[0] * n.x + _rot[1] * n.y + _rot[2] * n.z;
      final ny = _rot[3] * n.x + _rot[4] * n.y + _rot[5] * n.z;
      final nz = _rot[6] * n.x + _rot[7] * n.y + _rot[8] * n.z;
      if (nz <= 0.001) continue;
      final lambert = nx * _light.x + ny * _light.y + nz * _light.z;
      final tone = ((lambert + 0.25) / 1.25).clamp(0.0, 0.9999);
      // Reflet spéculaire approché (Blinn-Phong) : demi-vecteur entre la
      // lumière et la caméra (+Z, repère de l'observateur), tache resserrée
      // par [_specularShininess] — calculé ici (par face, couleur plate)
      // plutôt que dans le shader : `drawVertices` ne transmet qu'une
      // couleur par sommet au `FragmentProgram`, jamais la normale, donc un
      // reflet qui varie par face ne peut se calculer que côté Dart.
      final hx = _light.x, hy = _light.y, hz = _light.z + 1;
      final hLen = math.sqrt(hx * hx + hy * hy + hz * hz);
      final nDotH = ((nx * hx + ny * hy + nz * hz) / hLen).clamp(0.0, 1.0);
      final specular = math.pow(nDotH, _specularShininess) * _specularStrength;
      var color = _stepColors[(tone * steps).floor()];
      if (specular > 0.003) {
        color = Color.lerp(
          Color(color),
          skin.lightTint,
          specular.toDouble().clamp(0.0, 1.0),
        )!.toARGB32();
      }
      final face = faces[f];
      final k = face.length;
      for (var i = 0; i < k; i++) {
        final vi = face[i] * 3;
        _faceScratchX[i] = cx + _rotated[vi] * radius;
        _faceScratchY[i] = cy - _rotated[vi + 1] * radius;
      }
      // Éventail de triangles (k - 2), couleur uniforme (jamais de dégradé
      // sur la diagonale de triangulation).
      for (var t = 0; t < k - 2; t++) {
        final i1 = t + 1, i2 = t + 2;
        _positions[triCount * 6] = _faceScratchX[0];
        _positions[triCount * 6 + 1] = _faceScratchY[0];
        _positions[triCount * 6 + 2] = _faceScratchX[i1];
        _positions[triCount * 6 + 3] = _faceScratchY[i1];
        _positions[triCount * 6 + 4] = _faceScratchX[i2];
        _positions[triCount * 6 + 5] = _faceScratchY[i2];
        _colors[triCount * 3] = color;
        _colors[triCount * 3 + 1] = color;
        _colors[triCount * 3 + 2] = color;
        triCount++;
      }
      // Contour réel de la face (k côtés) : jamais les diagonales de
      // triangulation, sous peine d'un effet "rayons de roue".
      for (var i = 0; i < k; i++) {
        final j = (i + 1) % k;
        _edges[edgeCount * 4] = _faceScratchX[i];
        _edges[edgeCount * 4 + 1] = _faceScratchY[i];
        _edges[edgeCount * 4 + 2] = _faceScratchX[j];
        _edges[edgeCount * 4 + 3] = _faceScratchY[j];
        edgeCount++;
      }
    }
    _visibleEdgeSegments = edgeCount;
    return triCount;
  }

  void _paintDigits(
    Canvas canvas,
    double cx,
    double cy,
    double radius, {
    required bool hideTarget,
  }) {
    final faceCount = geometry.faceCount;
    for (var f = 0; f < faceCount; f++) {
      if (hideTarget && f == _targetFace) continue;
      final n = geometry.normals[f];
      final nz = _rot[6] * n.x + _rot[7] * n.y + _rot[8] * n.z;
      // Faces trop obliques : chiffres illisibles, on les omet.
      if (nz < 0.3) continue;
      final c = geometry.centers[f];
      final u = geometry.ups[f];
      final r = geometry.rights[f];
      final rx = _rot[0] * r.x + _rot[1] * r.y + _rot[2] * r.z;
      final ry = _rot[3] * r.x + _rot[4] * r.y + _rot[5] * r.z;
      final ux = _rot[0] * u.x + _rot[1] * u.y + _rot[2] * u.z;
      final uy = _rot[3] * u.x + _rot[4] * u.y + _rot[5] * u.z;
      final cxm = _rot[0] * c.x + _rot[1] * c.y + _rot[2] * c.z;
      final cym = _rot[3] * c.x + _rot[4] * c.y + _rot[5] * c.z;
      // Repère local du chiffre : x vers la droite de la face, y vers le bas
      // (le « haut » du chiffre est l'axe `up` du modèle), 1 unité = 1 px.
      _matrix[0] = rx;
      _matrix[1] = -ry;
      _matrix[4] = -ux;
      _matrix[5] = uy;
      _matrix[12] = cx + cxm * radius;
      _matrix[13] = cy - cym * radius;
      final digit = _digits[geometry.faceValues[f] - 1]!;
      canvas
        ..save()
        ..transform(_matrix);
      digit.paint(canvas, Offset(-digit.width / 2, -digit.height / 2));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(DieSurfacePainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.value != value ||
      oldDelegate.skin != skin ||
      oldDelegate.geometry != geometry ||
      oldDelegate.shader != shader ||
      oldDelegate.natural != natural ||
      oldDelegate.struck != struck ||
      oldDelegate.opacity != opacity ||
      oldDelegate.runner != runner;
}
