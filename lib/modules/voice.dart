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
    const int inputLength = 32000;

    List<double> inputData;
    if (pcm.length > inputLength) {
      inputData = pcm.sublist(0, inputLength);
    } else if (pcm.length < inputLength) {
      inputData = List<double>.from(pcm);
      inputData.addAll(List.filled(inputLength - pcm.length, 0.0));
    } else {
      inputData = pcm;
    }

    var output = List.filled(512, 0.0).reshape([1, 512]);
    _interpreter.run([inputData], output);
    return output[0];
  } 
}