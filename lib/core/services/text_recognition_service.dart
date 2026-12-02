import 'package:camera/camera.dart' as camera;

abstract interface class TextRecognitionService {
  Future<String> recognizeText(camera.XFile image, {bool mirrored = true});
}
