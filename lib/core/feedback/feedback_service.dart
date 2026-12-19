import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../settings/app_settings.dart';
import '../settings/settings_provider.dart';

/// Retourne vrai si les animations doivent être jouées (réglage utilisateur
/// activé ET préférence système `disableAnimations` désactivée).
bool animationsActive(BuildContext context, {bool settingEnabled = true}) {
  if (!settingEnabled) return false;
  return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
}

/// Effets sonores et haptiques gérés par [FeedbackService].
enum FeedbackCue {
  tap('tap'),
  correct('correct'),
  wrong('wrong'),
  success('success');

  const FeedbackCue(this.fileStem);

  final String fileStem;

  /// Chemin complet dans le bundle Flutter (pour vérifier la présence).
  String get assetKey => 'assets/sounds/$fileStem.wav';

  /// Chemin relatif au préfixe `assets/` utilisé par `audioplayers`.
  String get sourcePath => 'sounds/$fileStem.wav';
}

/// Abstraction légère permettant d'injecter un lecteur de test sans plugin natif.
abstract class FeedbackSoundBackend {
  Future<bool> preload(FeedbackCue cue);
  Future<void> play(FeedbackCue cue);
  Future<void> dispose();
}

class _AudioPlayersBackend implements FeedbackSoundBackend {
  _AudioPlayersBackend({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final Map<FeedbackCue, AudioPlayer> _players = {};
  final Set<FeedbackCue> _unavailable = {};
  bool _disposed = false;

  @override
  Future<bool> preload(FeedbackCue cue) async {
    if (_disposed || _unavailable.contains(cue)) return false;
    if (_players.containsKey(cue)) return true;

    // Vérifie la présence réelle de l'asset avant d'instancier un AudioPlayer :
    // si le fichier n'est pas encore présent, on l'ignore silencieusement sans
    // aucune erreur ni log bruyant.
    try {
      await _bundle.load(cue.assetKey);
    } catch (_) {
      _unavailable.add(cue);
      return false;
    }

    if (_disposed) return false;

    AudioPlayer? player;
    try {
      player = AudioPlayer(playerId: 'erable_feedback_${cue.fileStem}');
      // setReleaseMode attend l'initialisation du lecteur natif : toute erreur
      // (ex. MissingPluginException en test) est ainsi capturée ici.
      await player.setReleaseMode(ReleaseMode.stop);
      try {
        await player.setPlayerMode(PlayerMode.lowLatency);
      } catch (_) {
        // Certains environnements (ex. web) ne supportent pas lowLatency :
        // on conserve silencieusement le mode par défaut.
      }
      await player.setSource(AssetSource(cue.sourcePath));
      if (_disposed) {
        await _safeDispose(player);
        return false;
      }
      _players[cue] = player;
      return true;
    } catch (_) {
      _unavailable.add(cue);
      if (player != null) {
        await _safeDispose(player);
      }
      return false;
    }
  }

  @override
  Future<void> play(FeedbackCue cue) async {
    if (_disposed || _unavailable.contains(cue)) return;
    if (!_players.containsKey(cue)) {
      final ready = await preload(cue);
      if (!ready || _disposed) return;
    }
    final player = _players[cue];
    if (player == null) return;
    try {
      await player.stop();
      await player.resume();
    } catch (_) {
      // Ignore silencieusement les erreurs ponctuelles de lecture.
    }
  }

  @override
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    final players = _players.values.toList(growable: false);
    _players.clear();
    for (final player in players) {
      await _safeDispose(player);
    }
  }

  Future<void> _safeDispose(AudioPlayer player) async {
    try {
      await player.dispose();
    } catch (_) {}
  }
}

/// Service centralisant les retours sonores et haptiques selon [AppSettings].
///
/// Précharge les effets sonores présents dans `assets/sounds/` et réutilise un
/// lecteur dédié par son pour minimiser la latence et éviter les fuites.
class FeedbackService {
  FeedbackService({
    required this.readSettings,
    FeedbackSoundBackend? soundBackend,
    Future<void> Function(FeedbackCue cue)? hapticRunner,
    @visibleForTesting AssetBundle? assetBundle,
  }) : _soundBackend =
           soundBackend ?? _AudioPlayersBackend(bundle: assetBundle),
       _hapticRunner = hapticRunner ?? _defaultHaptic;

  final AppSettings Function() readSettings;
  final FeedbackSoundBackend _soundBackend;
  final Future<void> Function(FeedbackCue cue) _hapticRunner;

  Future<void>? _preloadFuture;
  bool _disposed = false;

  static Future<void> _defaultHaptic(FeedbackCue cue) async {
    try {
      switch (cue) {
        case FeedbackCue.tap:
          await HapticFeedback.selectionClick();
        case FeedbackCue.correct:
          await HapticFeedback.lightImpact();
        case FeedbackCue.wrong:
          await HapticFeedback.mediumImpact();
        case FeedbackCue.success:
          await HapticFeedback.mediumImpact();
      }
    } catch (_) {
      // Ignore silencieusement sur les plateformes sans vibreur.
    }
  }

  /// Précharge en arrière-plan tous les sons disponibles dans `assets/sounds/`.
  Future<void> preload() {
    if (_disposed) return Future<void>.value();
    return _preloadFuture ??= _preloadAll();
  }

  Future<void> _preloadAll() async {
    for (final cue in FeedbackCue.values) {
      if (_disposed) break;
      await _soundBackend.preload(cue);
    }
  }

  /// Retour léger au toucher d'une réponse ou d'un bouton.
  Future<void> tap() => _trigger(FeedbackCue.tap);

  /// Retour positif lors d'une bonne réponse.
  Future<void> correct() => _trigger(FeedbackCue.correct);

  /// Retour d'erreur lors d'une mauvaise réponse.
  Future<void> wrong() => _trigger(FeedbackCue.wrong);

  /// Retour de célébration en fin de série réussie (>= 75 %).
  Future<void> success() => _trigger(FeedbackCue.success);

  Future<void> _trigger(FeedbackCue cue) async {
    if (_disposed) return;
    final settings = readSettings();

    if (settings.hapticsEnabled) {
      unawaited(_safeHaptic(cue));
    }

    if (settings.soundsEnabled) {
      try {
        await preload();
        if (!_disposed) {
          await _soundBackend.play(cue);
        }
      } catch (_) {}
    }
  }

  Future<void> _safeHaptic(FeedbackCue cue) async {
    try {
      await _hapticRunner(cue);
    } catch (_) {}
  }

  /// Libère les lecteurs audio préchargés.
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    await _soundBackend.dispose();
  }
}

/// Provider Riverpod exposant [FeedbackService] avec préchargement et nettoyage
/// automatique des lecteurs audio à la destruction du scope.
final feedbackServiceProvider = Provider<FeedbackService>((ref) {
  final service = FeedbackService(
    readSettings: () => ref.read(settingsProvider),
  );
  unawaited(service.preload());
  ref.onDispose(() {
    unawaited(service.dispose());
  });
  return service;
});
