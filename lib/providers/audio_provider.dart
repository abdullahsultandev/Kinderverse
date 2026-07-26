import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:audioplayers/audioplayers.dart';

class AudioProvider extends ChangeNotifier {
  static final AudioProvider _instance = AudioProvider._internal();
  factory AudioProvider() => _instance;
  AudioProvider._internal() {
    _completeSubscription = _player.onPlayerComplete.listen((_) {
      _isPlaying = false;
      notifyListeners();
    });
  }

  final AudioPlayer _player = AudioPlayer();
  late final StreamSubscription<void> _completeSubscription;
  bool _isPlaying = false;

  bool get isPlaying => _isPlaying;

  Future<void> playSound(String assetPath) async {
    try {
      await _player.stop();
      await _player.play(AssetSource(assetPath));
      _isPlaying = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  Future<void> stopSound() async {
    await _player.stop();
    _isPlaying = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _completeSubscription.cancel();
    _player.dispose();
    super.dispose();
  }
}
