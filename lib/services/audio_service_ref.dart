import 'package:audio_service/audio_service.dart';

/// Global reference to the audio handler, set after [AudioService.init] in main.
/// Use this from the UI instead of [AudioService.instance] (which does not exist).
AudioHandler get audioHandler => _audioHandler!;
AudioHandler? _audioHandler;

set audioHandler(AudioHandler? value) {
  _audioHandler = value;
}
