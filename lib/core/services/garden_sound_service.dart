import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

import 'garden_music_service.dart';

enum GardenSoundEffect {
  plantSeed('sounds/plant_seed.wav'),
  waterPlant('sounds/water_plant.wav'),
  plantGrow('sounds/plant_grow.wav'),
  plantBloom('sounds/plant_bloom.wav'),
  fertilizePlant('sounds/fertilize_plant.wav'),
  harvestPlant('sounds/harvest_plant.wav'),
  changePot('sounds/change_pot.wav'),
  placeDecor('sounds/place_decor.wav');

  const GardenSoundEffect(this.assetPath);

  /// Path relative to Flutter's `assets/` root for [AssetSource].
  final String assetPath;
}

typedef GardenSoundPlayerCallback =
    Future<void> Function(GardenSoundEffect effect);

/// Plays short, cozy sound effects for virtual garden interactions.
class GardenSoundService {
  GardenSoundService({GardenSoundPlayerCallback? customPlayer})
    : _customPlayer = customPlayer;

  static final GardenSoundService instance = GardenSoundService();

  final GardenSoundPlayerCallback? _customPlayer;
  final Map<GardenSoundEffect, AudioPlayer> _players = {};
  bool _enabled = true;
  bool _pluginUnavailable = false;

  bool get isEnabled => _enabled;

  void setEnabled(bool value) {
    _enabled = value;
    // Musik latar kebun ikut hidup/mati bersama efek suara.
    GardenMusicService.instance.setEnabled(value);
  }

  Future<void> play(GardenSoundEffect effect) async {
    if (!_enabled || _pluginUnavailable) return;

    if (_customPlayer != null) {
      await _customPlayer(effect);
      return;
    }

    await runZonedGuarded(
      () async {
        try {
          final player = _players.putIfAbsent(effect, () {
            final p = AudioPlayer();
            p.setReleaseMode(ReleaseMode.stop);
            return p;
          });
          await player.stop();
          await player.play(AssetSource(effect.assetPath));
        } catch (e) {
          if (e.toString().contains('MissingPluginException')) {
            _pluginUnavailable = true;
          }
          debugPrint('GardenSoundService play(${effect.name}) skipped: $e');
        }
      },
      (error, _) {
        if (error.toString().contains('MissingPluginException')) {
          _pluginUnavailable = true;
        }
        debugPrint('GardenSoundService play(${effect.name}) skipped: $error');
      },
    );
  }

  Future<void> dispose() async {
    final players = _players.values.toList();
    _players.clear();
    for (final player in players) {
      try {
        await player.dispose();
      } catch (_) {}
    }
  }
}
