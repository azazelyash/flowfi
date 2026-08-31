import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants/app_assets.dart';
import '../data/datasources/hive_service.dart';

class AudioState {
  final bool isSoundEnabled;

  const AudioState({this.isSoundEnabled = true});

  bool get isEnabled => isSoundEnabled;

  AudioState copyWith({bool? isSoundEnabled}) {
    return AudioState(
      isSoundEnabled: isSoundEnabled ?? this.isSoundEnabled,
    );
  }
}

class AudioController extends StateNotifier<AudioState> {
  final AudioPlayer _audioPlayer = AudioPlayer();

  AudioController() : super(const AudioState()) {
    initSettings();
  }

  void initSettings() {
    final enabled = HiveService.settingsBox.get('sound_enabled', defaultValue: true) as bool;
    state = AudioState(isSoundEnabled: enabled);
  }

  Future<void> toggleSound(bool enabled) async {
    await HiveService.settingsBox.put('sound_enabled', enabled);
    state = state.copyWith(isSoundEnabled: enabled);
  }

  Future<void> toggleAudio(bool enabled) async {
    await toggleSound(enabled);
  }

  Future<void> playExpenseAddedChime() async {
    if (!state.isSoundEnabled) return;
    try {
      await _audioPlayer.stop();
      await _audioPlayer.setVolume(0.70);
      await _audioPlayer.play(AssetSource(AppAssets.expenseAddedAudio.replaceFirst('assets/', '')));
    } catch (_) {
      // Swallowed silently if audio device is unavailable
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }
}

final audioControllerProvider =
    StateNotifierProvider<AudioController, AudioState>((ref) {
  return AudioController();
});
