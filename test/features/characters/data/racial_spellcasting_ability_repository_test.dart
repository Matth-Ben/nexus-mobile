import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:personnages/core/network/connectivity_checker.dart';
import 'package:personnages/features/characters/data/racial_spellcasting_ability_repository.dart';
import 'package:personnages/features/characters/domain/character_failure.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Écriture de `characters.racial_spellcasting_ability` depuis la fiche
/// (ticket Nexus #384) : filtrée par id et owner_id, hors ligne refusée,
/// colonne absente tolérée, refus RLS (zéro ligne) en échec.
void main() {
  const ownerId = 'owner-1';

  Future<SupabaseClient> client({
    required List<http.Request> requests,
    int status = 200,
    Object body = const [
      {'id': 'char-1'},
    ],
  }) async {
    final client = SupabaseClient(
      'https://fake.supabase.test',
      'fake-anon-key',
      httpClient: MockClient((request) async {
        requests.add(request);
        return http.Response(
          jsonEncode(body),
          status,
          request: request,
          headers: {'content-type': 'application/json'},
        );
      }),
      postgrestOptions: const PostgrestClientOptions(retryEnabled: false),
      authOptions: const AuthClientOptions(authFlowType: AuthFlowType.implicit),
    );
    await client.auth.recoverSession(
      jsonEncode({
        'access_token': 'fake-access-token',
        'token_type': 'bearer',
        'user': {'id': ownerId},
      }),
    );
    return client;
  }

  test('en ligne : PATCH characters filtré par id et owner_id', () async {
    final requests = <http.Request>[];
    final result = await SupabaseRacialSpellcastingAbilityRepository(
      await client(requests: requests),
      const _Connectivity(connected: true),
    ).setAbility(characterId: 'char-1', abilityKey: 'wis');

    expect(result, RacialSpellcastingAbilityWriteResult.saved);
    final request = requests.single;
    expect(request.method, 'PATCH');
    expect(request.url.pathSegments.last, 'characters');
    expect(jsonDecode(request.body), {'racial_spellcasting_ability': 'wis'});
    expect(request.url.queryParameters['id'], 'eq.char-1');
    expect(request.url.queryParameters['owner_id'], 'eq.$ownerId');
  });

  test('hors ligne : aucune requête, offline', () async {
    final requests = <http.Request>[];
    final result = await SupabaseRacialSpellcastingAbilityRepository(
      await client(requests: requests),
      const _Connectivity(connected: false),
    ).setAbility(characterId: 'char-1', abilityKey: 'cha');

    expect(result, RacialSpellcastingAbilityWriteResult.offline);
    expect(requests, isEmpty);
  });

  test('colonne absente (PGRST204) : unavailable, sans erreur', () async {
    final result = await SupabaseRacialSpellcastingAbilityRepository(
      await client(
        requests: [],
        status: 400,
        body: const {'message': 'column not found', 'code': 'PGRST204'},
      ),
      const _Connectivity(connected: true),
    ).setAbility(characterId: 'char-1', abilityKey: 'int');

    expect(result, RacialSpellcastingAbilityWriteResult.unavailable);
  });

  test('zéro ligne affectée (RLS) : CharacterFailure', () async {
    expect(
      SupabaseRacialSpellcastingAbilityRepository(
        await client(requests: [], body: const <Object>[]),
        const _Connectivity(connected: true),
      ).setAbility(characterId: 'char-1', abilityKey: 'int'),
      throwsA(isA<CharacterFailure>()),
    );
  });

  test('clé hors int/wis/cha : refusée avant toute requête', () async {
    final requests = <http.Request>[];
    expect(
      SupabaseRacialSpellcastingAbilityRepository(
        await client(requests: requests),
        const _Connectivity(connected: true),
      ).setAbility(characterId: 'char-1', abilityKey: 'con'),
      throwsArgumentError,
    );
    expect(requests, isEmpty);
  });
}

class _Connectivity implements ConnectivityChecker {
  const _Connectivity({required this.connected});

  final bool connected;

  @override
  Future<bool> hasConnection() async => connected;

  @override
  Stream<bool> get onConnectivityRestored => const Stream.empty();

  @override
  Stream<bool> get onConnectivityChanged => const Stream.empty();
}
