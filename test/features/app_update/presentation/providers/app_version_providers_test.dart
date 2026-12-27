// Tests de `appVersionCheckProvider` — résolution du statut à partir de la
// version installée (mockée via `PackageInfo.setMockInitialValues`, même
// convention que `test/features/profile/presentation/profile_screen_test.dart`)
// et d'un `AppVersionRepository` factice (`appVersionRepositoryProvider`
// surchargé, jamais `Supabase.instance.client`).

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:personnages/core/network/connectivity_providers.dart';
import 'package:personnages/features/app_update/data/app_version_repository.dart';
import 'package:personnages/features/app_update/domain/app_version_status.dart';
import 'package:personnages/features/app_update/presentation/providers/app_version_providers.dart';

import '../../../../support/fake_connectivity_checker.dart';

class _FakeAppVersionRepository implements AppVersionRepository {
  _FakeAppVersionRepository.returning(this._row) : _errorToThrow = null;
  _FakeAppVersionRepository.throwing(Object error)
    : _row = null,
      _errorToThrow = error;

  final AppVersionRow? _row;
  final Object? _errorToThrow;

  @override
  Future<AppVersionRow> fetchCurrentPlatformVersion() async {
    if (_errorToThrow != null) throw _errorToThrow;
    return _row!;
  }
}

void main() {
  setUpAll(() {
    PackageInfo.setMockInitialValues(
      appName: 'Nexus JDR — Personnages',
      packageName: 'com.nexusjdr.personnages',
      version: '0.1.0',
      buildNumber: '1',
      buildSignature: '',
    );
  });

  ProviderContainer buildContainer(AppVersionRepository repository) {
    // Réseau factice : en cas de repli, la vérification surveille le retour du
    // réseau (relance en arrière-plan), ce qui exige un canal natif absent d'un
    // test unitaire.
    final connectivity = FakeConnectivityChecker();
    addTearDown(connectivity.close);
    final container = ProviderContainer(
      overrides: [
        appVersionRepositoryProvider.overrideWithValue(repository),
        connectivityCheckerProvider.overrideWithValue(connectivity),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test(
    'version installée < minimum requis -> AppVersionStatus.updateRequired',
    () async {
      final container = buildContainer(
        _FakeAppVersionRepository.returning(
          const AppVersionRow(
            minimumSupportedVersion: '0.3.0',
            latestVersion: '0.5.0',
          ),
        ),
      );

      final result = await container.read(appVersionCheckProvider.future);

      expect(result.status, AppVersionStatus.updateRequired);
      expect(result.installedVersion, '0.1.0');
      expect(result.minimumVersion, '0.3.0');
      expect(result.latestVersion, '0.5.0');
    },
  );

  test('version installée >= minimum mais < latest -> '
      'AppVersionStatus.updateSuggested', () async {
    final container = buildContainer(
      _FakeAppVersionRepository.returning(
        const AppVersionRow(
          minimumSupportedVersion: '0.1.0',
          latestVersion: '0.5.0',
        ),
      ),
    );

    final result = await container.read(appVersionCheckProvider.future);

    expect(result.status, AppVersionStatus.updateSuggested);
  });

  test('version installée >= latest -> AppVersionStatus.upToDate', () async {
    final container = buildContainer(
      _FakeAppVersionRepository.returning(
        const AppVersionRow(
          minimumSupportedVersion: '0.1.0',
          latestVersion: '0.1.0',
        ),
      ),
    );

    final result = await container.read(appVersionCheckProvider.future);

    expect(result.status, AppVersionStatus.upToDate);
  });

  test(
    'version installée strictement supérieure à latest (ex. build interne) '
    '-> AppVersionStatus.upToDate, jamais un statut négatif inattendu',
    () async {
      final container = buildContainer(
        _FakeAppVersionRepository.returning(
          const AppVersionRow(
            minimumSupportedVersion: '0.0.1',
            latestVersion: '0.0.9',
          ),
        ),
      );

      final result = await container.read(appVersionCheckProvider.future);

      expect(result.status, AppVersionStatus.upToDate);
    },
  );

  group('version installée avec suffixe de flavor (ticket #409)', () {
    setUp(() {
      PackageInfo.setMockInitialValues(
        appName: 'Nexus JDR — Personnages',
        packageName: 'com.nexusjdr.personnages.dev',
        version: '1.0.12-dev',
        buildNumber: '1',
        buildSignature: '',
      );
    });

    tearDown(() {
      PackageInfo.setMockInitialValues(
        appName: 'Nexus JDR — Personnages',
        packageName: 'com.nexusjdr.personnages',
        version: '0.1.0',
        buildNumber: '1',
        buildSignature: '',
      );
    });

    test('"1.0.12-dev" avec minimum 1.0.10 -> jamais updateRequired', () async {
      final container = buildContainer(
        _FakeAppVersionRepository.returning(
          const AppVersionRow(
            minimumSupportedVersion: '1.0.10',
            latestVersion: '1.0.12',
          ),
        ),
      );

      final result = await container.read(appVersionCheckProvider.future);

      expect(result.installedVersion, '1.0.12-dev');
      expect(result.status, isNot(AppVersionStatus.updateRequired));
      expect(result.status, AppVersionStatus.upToDate);
    });

    test('"1.0.12-dev" avec latest 1.0.13 -> updateSuggested (la bannière '
        'facultative reste proposée)', () async {
      final container = buildContainer(
        _FakeAppVersionRepository.returning(
          const AppVersionRow(
            minimumSupportedVersion: '1.0.10',
            latestVersion: '1.0.13',
          ),
        ),
      );

      final result = await container.read(appVersionCheckProvider.future);

      expect(result.status, AppVersionStatus.updateSuggested);
    });

    test('"1.0.12-dev" avec minimum 1.0.13 -> updateRequired (le suffixe '
        "n'exempte pas un build réellement trop ancien)", () async {
      final container = buildContainer(
        _FakeAppVersionRepository.returning(
          const AppVersionRow(
            minimumSupportedVersion: '1.0.13',
            latestVersion: '1.0.13',
          ),
        ),
      );

      final result = await container.read(appVersionCheckProvider.future);

      expect(result.status, AppVersionStatus.updateRequired);
    });
  });

  group('échec de la vérification réseau (spec : ne bloque jamais '
      'l\'utilisateur)', () {
    test(
      'le dépôt lève une exception -> AppVersionStatus.upToDate, version '
      'installée recopiée dans les 3 champs, jamais d\'exception propagée',
      () async {
        final container = buildContainer(
          _FakeAppVersionRepository.throwing(Exception('pas de réseau')),
        );

        final result = await container.read(appVersionCheckProvider.future);

        expect(result.status, AppVersionStatus.upToDate);
        expect(result.installedVersion, '0.1.0');
        expect(result.minimumVersion, '0.1.0');
        expect(result.latestVersion, '0.1.0');
      },
    );
  });
}
