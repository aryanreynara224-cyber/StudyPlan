import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Empat versi lagu instrumen cozy untuk kebun, sesuai waktu.
enum GardenMusicMode {
  pagi('music/kebun_pagi.wav', 'Kebun Pagi'),
  siang('music/kebun_siang.wav', 'Kebun Siang'),
  sore('music/kebun_sore.wav', 'Kebun Sore'),
  malam('music/kebun_malam.wav', 'Kebun Malam');

  const GardenMusicMode(this.assetPath, this.title);

  /// Path relatif terhadap folder `assets/` untuk [AssetSource].
  final String assetPath;
  final String title;

  /// Pagi 05.00-09.59, siang 10.00-14.59, sore 15.00-17.59, selain itu malam.
  static GardenMusicMode fromTime(DateTime time) {
    final h = time.hour;
    if (h >= 5 && h < 10) return GardenMusicMode.pagi;
    if (h >= 10 && h < 15) return GardenMusicMode.siang;
    if (h >= 15 && h < 18) return GardenMusicMode.sore;
    return GardenMusicMode.malam;
  }
}

/// Memutar musik latar kebun (loop) dan otomatis memilih versi sesuai jam.
///
/// Alur pemakaian:
/// - [start] dipanggil saat tab Garden terlihat, [pause] saat tab ditinggalkan
///   atau aplikasi masuk background.
/// - [setEnabled] mengikuti saklar "Efek Suara Kebun" di pengaturan.
class GardenMusicService {
  GardenMusicService();

  static final GardenMusicService instance = GardenMusicService();

  static const double _musicVolume = 0.35;

  AudioPlayer? _player;
  GardenMusicMode? _currentMode;
  GardenMusicMode? _forcedMode;
  Timer? _clockTimer;
  bool _enabled = true;
  bool _wanted = false;
  bool _contextReady = false;
  double _volume = 0;
  Future<void> _queue = Future<void>.value();

  GardenMusicMode? get currentMode => _currentMode;
  bool get isEnabled => _enabled;

  /// Mode yang akan dipakai sekarang (manual jika diatur, jika tidak otomatis).
  GardenMusicMode get activeMode =>
      _forcedMode ?? GardenMusicMode.fromTime(DateTime.now());

  void setEnabled(bool value) {
    _enabled = value;
    unawaited(_sync());
  }

  /// Paksa satu versi lagu (mis. untuk pratinjau). Kirim `null` untuk kembali
  /// otomatis berdasarkan jam.
  Future<void> setForcedMode(GardenMusicMode? mode) async {
    _forcedMode = mode;
    await _sync();
  }

  Future<void> start() async {
    _wanted = true;
    await _sync();
  }

  Future<void> pause() async {
    _wanted = false;
    await _sync();
  }

  Future<void> _ensureAudioContext() async {
    if (_contextReady) return;
    _contextReady = true;
    try {
      // Tanpa audio focus agar efek suara kebun tidak menghentikan musik.
      await AudioPlayer.global.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
          ),
          iOS: AudioContextIOS(
            category: AVAudioSessionCategory.ambient,
            options: const {},
          ),
        ),
      );
    } catch (e) {
      debugPrint('GardenMusicService audio context skipped: $e');
    }
  }

  Future<void> _fadeTo(AudioPlayer player, double target) async {
    const steps = 6;
    final from = _volume;
    for (var i = 1; i <= steps; i++) {
      _volume = from + (target - from) * i / steps;
      await player.setVolume(_volume);
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
  }

  Future<void> _sync() {
    // Antre agar start/pause/timer tidak berjalan bersamaan.
    _queue = _queue.then((_) => _doSync());
    return _queue;
  }

  Future<void> _doSync() async {
    final shouldPlay = _wanted && _enabled;

    if (!shouldPlay) {
      _clockTimer?.cancel();
      _clockTimer = null;
      final player = _player;
      if (player != null && player.state == PlayerState.playing) {
        try {
          await _fadeTo(player, 0);
          await player.pause();
        } catch (e) {
          debugPrint('GardenMusicService pause skipped: $e');
        }
      }
      return;
    }

    try {
      await _ensureAudioContext();
      final mode = activeMode;
      var player = _player;

      if (player == null) {
        player = AudioPlayer();
        await player.setReleaseMode(ReleaseMode.loop);
        _player = player;
      }

      if (_currentMode != mode) {
        await player.stop();
        _volume = 0;
        await player.setVolume(0);
        await player.play(AssetSource(mode.assetPath));
        _currentMode = mode;
      } else if (player.state != PlayerState.playing) {
        _volume = 0;
        await player.setVolume(0);
        await player.resume();
      }
      await _fadeTo(player, _musicVolume);

      // Cek tiap menit: jika jam berganti (mis. siang -> sore), ganti lagunya.
      _clockTimer ??= Timer.periodic(
        const Duration(minutes: 1),
        (_) => unawaited(_sync()),
      );
    } catch (e) {
      debugPrint('GardenMusicService start skipped: $e');
    }
  }

  Future<void> dispose() async {
    _clockTimer?.cancel();
    _clockTimer = null;
    _wanted = false;
    final player = _player;
    _player = null;
    _currentMode = null;
    _volume = 0;
    try {
      await player?.dispose();
    } catch (_) {}
  }
}
