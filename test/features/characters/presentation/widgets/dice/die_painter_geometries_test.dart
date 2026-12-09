// Moteur de rendu généralisé (ticket "Dé 3D façon Baldur's Gate 3 : étendre
// à tous les types de dé", PR 1/2) : `DieSurfacePainter` dessine les 5
// nouvelles géométries (d4, d6, d8, d10, d12), pas seulement l'icosaèdre
// (d20) déjà câblé sur un écran — ces 5 géométries ne sont exercées qu'ici
// (et par les tests d'orientation du domaine), jamais par un écran réel
// avant la PR 2/2.

import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personnages/features/characters/domain/dice3d/dice_flight_simulator.dart';
import 'package:personnages/features/characters/domain/dice3d/die_geometries.dart';
import 'package:personnages/features/characters/domain/dice3d/dodecahedron.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_flight.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_flight_runner.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_painter.dart';
import 'package:personnages/features/characters/presentation/widgets/dice/die_skin.dart';

DieFlightRunner _runner(DieKind kind, int value) {
  final layout = DiceFlightLayout.compute(
    const Size(390, 844),
    paddingTop: 0,
    paddingBottom: 0,
    count: 1,
  );
  final target = kind.orientationForValue(value);
  final track = DiceFlightSimulator.simulate(
    layout.arena([target], DiceFlightLayout.durationFor(1)),
    Random(1),
  );
  return DieFlightRunner.track(
    track: track!,
    die: 0,
    rest: layout.rests.first,
    target: target,
    diameter: layout.diameter,
    skip: DieSkipState(),
  );
}

void main() {
  group('DieSurfacePainter : les 5 géométries ajoutées', () {
    for (final kind in DieKind.values) {
      test('$kind : dessin direct à toutes les phases, sans exception', () {
        for (final skin in [DieSkin.tavernOak, DieSkin.brassSeal]) {
          for (final value in {1, (kind.sides / 2).round(), kind.sides}) {
            for (final t in [0.0, 0.3, 0.7, 1.0]) {
              final runner = _runner(kind, value);
              final p = DieSurfacePainter(
                progress: AlwaysStoppedAnimation(t),
                runner: runner,
                value: value,
                skin: skin,
                geometry: kind.geometry,
              );
              final recorder = ui.PictureRecorder();
              p.paint(Canvas(recorder), const Size(220, 220));
              recorder.endRecording().dispose();
              expect(p.failed, isFalse, reason: '$kind $skin $value $t');
              expect(p.level, DieRenderLevel.vertexColors);
              p.dispose();
            }
          }
        }
      });
    }

    test('shouldRepaint distingue deux géométries à valeur égale', () {
      final runner = _runner(DieKind.d6, 3);
      DieSurfacePainter make(DieKind kind) => DieSurfacePainter(
        progress: const AlwaysStoppedAnimation(1),
        runner: runner,
        value: 3,
        skin: DieSkin.tavernOak,
        geometry: kind.geometry,
      );
      expect(make(DieKind.d6).shouldRepaint(make(DieKind.d8)), isTrue);
      expect(make(DieKind.d6).shouldRepaint(make(DieKind.d6)), isFalse);
    });
  });

  test('d12 : 12 faces pentagonales -> 36 triangles en éventail (3 par face), '
      'ordre de grandeur attendu par la spec (pas de régression de '
      'performance perçue)', () {
    var triangles = 0;
    for (final face in Dodecahedron.faces) {
      triangles += face.length - 2;
    }
    expect(triangles, 36);
  });
}
