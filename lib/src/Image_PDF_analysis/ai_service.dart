import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class AIService {
  late Interpreter _interpreter;
  late List<String> _labels;

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/model/mobilenet_v2_1.0_224.tflite',
    );

    final labelsData = await rootBundle.loadString('assets/model/labels.txt');
    _labels = labelsData.split('\n');
  }

  Future<Map<String, dynamic>> classifyImage(File imageFile) async {
    // Decode image
    img.Image? original = img.decodeImage(await imageFile.readAsBytes());

    if (original == null) {
      throw Exception("Image decoding failed");
    }

    // Resize to 224x224
    img.Image resized = img.copyResize(original, width: 224, height: 224);

    // Create input tensor [1,224,224,3]
    var input = List.generate(
      1,
      (index) => List.generate(
        224,
        (y) => List.generate(224, (x) {
          final pixel = resized.getPixel(x, y);

          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    );

    // Output tensor [1,1001]
    var output = List.generate(1, (_) => List.filled(_labels.length, 0.0));

    // Run inference
    _interpreter.run(input, output);

    // Find highest confidence
    int maxIndex = 0;
    double maxScore = 0;

    for (int i = 0; i < output[0].length; i++) {
      if (output[0][i] > maxScore) {
        maxScore = output[0][i];
        maxIndex = i;
      }
    }

    return {"label": _labels[maxIndex], "confidence": maxScore};
  }

  void dispose() {
    _interpreter.close();
  }
}
