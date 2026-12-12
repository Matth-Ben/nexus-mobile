import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstraction de vérification de connectivité réseau, au-dessus de
/// `package:connectivity_plus` — jamais utilisé directement ailleurs dans ce
/// dépôt, pour que les tests puissent injecter un double sans jamais toucher
/// au canal de plateforme réel (indisponible dans `flutter test` en dehors
/// d'un appareil/simulateur, voir [ConnectivityPlusChecker]).
///
/// Consommé par `SupabaseCharacterRepository.updateHp`/`addXp`
/// (`features/characters/data/character_repository.dart` — vérification
/// *avant* toute tentative réseau, voir leur documentation pour le rationale
/// de ce choix plutôt que de deviner depuis le type d'exception levée) et par
/// `features/characters/presentation/providers/character_write_sync_coordinator.dart`
/// (déclenche une tentative de synchro des écritures PV en attente à
/// chaque retour de connectivité).
abstract class ConnectivityChecker {
  /// `true` si au moins une interface réseau est actuellement considérée
  /// connectée (Wi-Fi, données mobiles, ethernet...). Ne garantit pas un
  /// accès Internet effectif de bout en bout (un portail captif, par
  /// exemple, resterait "connecté" ici) — suffisant pour ce dépôt : voir la
  /// documentation d'[updateHp]/[addXp] sur les cas distingués
  /// (connectivité absente, connectivité présente mais écriture réseau en
  /// échec "dur", connectivité présente mais requête qui expire). Seul le
  /// premier cas et le dernier (dette D12 — une requête qui n'aboutit jamais
  /// dans le délai global de `core/network/timeout_http_client.dart`, voir
  /// sa documentation) sont mis en file ; un échec "dur" (ex. erreur serveur
  /// confirmée) ne l'est volontairement jamais.
  Future<bool> hasConnection();

  /// Émet `true` à chaque fois que la connectivité passe d'un état déconnecté
  /// à un état connecté — jamais d'événement pour un passage connecté vers
  /// déconnecté, ni pour un changement d'interface connectée vers une autre
  /// interface elle aussi connectée.
  Stream<bool> get onConnectivityRestored;

  /// Émet l'état de connectivité (`true` = connecté) à **chaque** changement,
  /// perte comme retour (jamais deux fois la même valeur de suite) : alimente
  /// le bandeau de synchro (`core/sync/`), qui doit aussi savoir quand le
  /// réseau disparaît.
  Stream<bool> get onConnectivityChanged;
}

/// Implémentation réelle, au-dessus de [Connectivity]. [connectivity]
/// injectable pour les tests bas niveau de cette classe précise (aucun test
/// de ce genre n'existe encore dans ce dépôt : les consommateurs de
/// [ConnectivityChecker] injectent plutôt un double de l'abstraction
/// elle-même, jamais un [Connectivity] factice).
class ConnectivityPlusChecker implements ConnectivityChecker {
  ConnectivityPlusChecker([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> hasConnection() async {
    final results = await _connectivity.checkConnectivity();
    return _isConnected(results);
  }

  @override
  Stream<bool> get onConnectivityRestored => _connectivity.onConnectivityChanged
      .map(_isConnected)
      .where((connected) => connected);

  @override
  Stream<bool> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged.map(_isConnected).distinct();

  static bool _isConnected(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}
