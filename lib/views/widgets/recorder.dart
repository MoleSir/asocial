import 'dart:async';
import 'dart:typed_data';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:permission_handler/permission_handler.dart';

typedef PCMDataCallback = void Function(List<double> pcm);

class AudioRecorderService {
  final FlutterSoundRecorder _recorder = FlutterSoundRecorder();
  bool _initialized = false;
  StreamSubscription? _audioStreamSubscription;
  final List<double> _pcmData = [];

  PCMDataCallback? onRecordingComplete;

  Future<void> init() async {
    final status = await Permission.microphone.request();
    if (status != PermissionStatus.granted) {
      throw Exception('Microphone permission not granted');
    }
    await _recorder.openRecorder();
    _initialized = true;
  }

  bool get isInitialized => _initialized;

  Future<void> startRecording() async {
    if (!_initialized) return;

    _pcmData.clear();
    final audioStreamController = StreamController<Uint8List>();

    _audioStreamSubscription =
        audioStreamController.stream.listen((pcmBytes) {
      _processPCMData(pcmBytes);
    });

    await _recorder.startRecorder(
      toStream: audioStreamController.sink,
      codec: Codec.pcm16,
      sampleRate: 16000,
      numChannels: 1,
    );
  }

  Future<void> stopRecording() async {
    if (!_initialized) return;
    await _recorder.stopRecorder();
    await _audioStreamSubscription?.cancel();
    _audioStreamSubscription = null;

    if (onRecordingComplete != null) {
      onRecordingComplete!(_pcmData);
    }
  }

  void _processPCMData(Uint8List data) {
    final byteData = ByteData.sublistView(data);
    for (int i = 0; i < data.length; i += 2) {
      final sample = byteData.getInt16(i, Endian.little);
      _pcmData.add(sample / 32768.0);
    }
  }

  Future<void> dispose() async {
    await _audioStreamSubscription?.cancel();
    await _recorder.closeRecorder();
  }
}
