import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class GlobalAudioService extends ChangeNotifier {
  GlobalAudioService._internal();
  static final GlobalAudioService instance = GlobalAudioService._internal();

  final AudioPlayer _player = AudioPlayer();
  String? _currentSoundId;
  String? _currentSoundLabel;
  double _volume = 0.7;

  String? get currentSoundId => _currentSoundId;
  String? get currentSoundLabel => _currentSoundLabel;
  double get volume => _volume;
  bool get isPlaying => _currentSoundId != null;

  Future<void> init() async {
    await _player.setReleaseMode(ReleaseMode.loop);
  }

  Future<void> play(String soundId, String label, String assetPath) async {
    await _player.stop();
    await _player.play(AssetSource(assetPath), volume: _volume);
    _currentSoundId = soundId;
    _currentSoundLabel = label;
    notifyListeners();
  }

  Future<void> stop() async {
    await _player.stop();
    _currentSoundId = null;
    _currentSoundLabel = null;
    notifyListeners();
  }

  Future<void> setVolume(double value) async {
    _volume = value;
    await _player.setVolume(value);
    notifyListeners();
  }
}