import 'dart:async';
import 'package:tflite_flutter/tflite_flutter.dart' as tfl;

class VoiceRecognizer {
  VoiceRecognizer._internal();
  static final VoiceRecognizer _instance = VoiceRecognizer._internal();
  factory VoiceRecognizer() => _instance;

  late tfl.Interpreter _interpreter;

  Future<void> init() async {
    _interpreter = await tfl.Interpreter.fromAsset('assets/models/deepspeaker.tflite');
  }

  List<double> processPCMs(List<double> pcm) {
    const int TARGET_LEN = 32000;

    if (pcm.length != TARGET_LEN) {
        throw Exception("bad lenght");
    }
    var input = [pcm];
    var output = List.filled(512, 0.0).reshape([1, 512]);
    _interpreter.run(input, output);
    return output[0];
  } 
}