import 'package:camera/camera.dart' as camera;
import 'package:image_picker/image_picker.dart';

abstract interface class ImagePickerService {
  Future<camera.XFile?> pickImage();
}

class ImagePickerServiceImpl implements ImagePickerService {
  ImagePickerServiceImpl({ImagePicker? picker})
    : _picker = picker ?? ImagePicker();

  final ImagePicker _picker;

  @override
  Future<camera.XFile?> pickImage() {
    return _picker.pickImage(source: ImageSource.gallery);
  }
}
