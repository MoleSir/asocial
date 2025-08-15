import 'dart:typed_data';
import 'package:flutter/widgets.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart' as gfd;
import 'package:tflite_flutter/tflite_flutter.dart' as tfl;
import 'package:image/image.dart' as img;
import 'package:camera/camera.dart';

class FaceRecognizer {
  FaceRecognizer._internal();
  static final FaceRecognizer _instance = FaceRecognizer._internal();
  factory FaceRecognizer() => _instance;

  late gfd.FaceDetector _faceDetector;
  late tfl.Interpreter _interpreter;

  Future<void> init() async {
    final options = gfd.FaceDetectorOptions(
      enableLandmarks: true,
      enableContours: true,
      enableClassification: true,
      enableTracking: true,
    );
    _faceDetector = gfd.FaceDetector(options: options);
    
    _interpreter = await tfl.Interpreter.fromAsset('assets/models/mobilefacenet.tflite');
  } 

  Future<List<FaceEmbedding>> processImage(XFile picture) async {
    final bytes = await picture.readAsBytes();
    final img.Image image = img.decodeImage(bytes)!;
    final inputImage = gfd.InputImage.fromFilePath(picture.path);

    final List<gfd.Face> faces = await _faceDetector.processImage(inputImage);
    final results = <FaceEmbedding>[];

    for (gfd.Face face in faces) {
      double x = face.boundingBox.left - 10;
      double y = face.boundingBox.top - 10;
      double w = face.boundingBox.width + 10;
      double h = face.boundingBox.height + 10;

      img.Image croppedImage = img.copyCrop(
        image,
        x: x.round(),
        y: y.round(),
        width: w.round(),
        height: h.round(),
      );
      croppedImage = img.copyResizeCropSquare(croppedImage, size: 112);

      List<double> embedding = _extractEmbedding(croppedImage);
      results.add(FaceEmbedding(
        boundingBox: face.boundingBox,
        face: croppedImage,
        embedding: embedding,
      ));
    }

    return results;
  }

  List<double> _extractEmbedding(img.Image img) {
    List input = imageToByteListFloat32(img, 112, 128, 128);
    input = input.reshape([1, 112, 112, 3]);
    List<List<double>> output = List.generate(1, (_) => List.filled(192, 0));
    _interpreter.run(input, output);
    return output[0];
  }

  Future<void> close() async {
    await _faceDetector.close();
    _interpreter.close();
  }
}

class FaceEmbedding {
  final Rect boundingBox;
  final img.Image face;
  final List<double> embedding;

  FaceEmbedding({
    required this.boundingBox,
    required this.face,
    required this.embedding,
  });
}

Float32List imageToByteListFloat32(img.Image image, int inputSize, double mean, double std) {
  var convertedBytes = Float32List(1 * inputSize * inputSize * 3);
  var buffer = Float32List.view(convertedBytes.buffer);
  int pixelIndex = 0;
  for (var i = 0; i < inputSize; i++) {
    for (var j = 0; j < inputSize; j++) {
      var pixel = image.getPixel(j, i);
      buffer[pixelIndex++] = (pixel.r - mean) / std;
      buffer[pixelIndex++] = (pixel.g - mean) / std;
      buffer[pixelIndex++] = (pixel.b - mean) / std;
    }
  }
  return convertedBytes.buffer.asFloat32List();
}