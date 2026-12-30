import 'package:audioplayers/audioplayers.dart';

class GameAudio {
  GameAudio._();
  static final GameAudio instance = GameAudio._();

  final AudioPlayer _sfx = AudioPlayer();
  final AudioPlayer _music = AudioPlayer();
  bool _musicReady = false;
  bool _musicEnabled = true;
  bool soundEnabled = true;

  Future<void> configure({required bool sound, required bool music}) async {
    soundEnabled = sound;
    _musicEnabled = music;
    try {
      await _sfx.setReleaseMode(ReleaseMode.stop);
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(0.28);
      _musicReady = true;
      if (music) {
        await playMusic();
      } else {
        await stopMusic();
      }
    } catch (_) {
      _musicReady = false;
    }
  }

  Future<void> playMove({required bool merged}) async {
    if (!soundEnabled) return;
    try {
      await _sfx.stop();
      await _sfx
          .play(AssetSource(merged ? 'audio/merge.wav' : 'audio/move.wav'));
    } catch (_) {}
  }

  Future<void> playWin() async {
    if (!soundEnabled) return;
    try {
      await _sfx.stop();
      await _sfx.play(AssetSource('audio/win.wav'));
    } catch (_) {}
  }

  Future<void> playLose() async {
    if (!soundEnabled) return;
    try {
      await _sfx.stop();
      await _sfx.play(AssetSource('audio/lose.wav'));
    } catch (_) {}
  }

  Future<void> playMusic() async {
    _musicEnabled = true;
    if (!_musicReady) return;
    try {
      await _music.stop();
      await _music.play(AssetSource('audio/music.wav'));
    } catch (_) {}
  }

  Future<void> stopMusic() async {
    _musicEnabled = false;
    try {
      await _music.stop();
    } catch (_) {}
  }

  Future<void> setSoundEnabled(bool enabled) async {
    soundEnabled = enabled;
  }

  Future<void> setMusicEnabled(bool enabled) async {
    if (enabled) {
      await playMusic();
    } else {
      await stopMusic();
    }
  }

  bool get musicEnabled => _musicEnabled;
}
