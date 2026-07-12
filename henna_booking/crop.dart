import 'dart:io';
import 'package:image/image.dart' as img;

void main() {
  final file = File('lib/assets/icon/hennaicon.jpeg');
  if (!file.existsSync()) {
    print('File not found');
    return;
  }
  final bytes = file.readAsBytesSync();
  final image = img.decodeImage(bytes);
  if (image == null) return;
  
  // Determine padded size (1.5x)
  final paddedSize = (image.width * 1.5).toInt();
  final dst = img.Image(width: paddedSize, height: paddedSize, numChannels: 4);
  
  // Make destination transparent
  img.fill(dst, color: img.ColorRgba8(0, 0, 0, 0));
  
  final radius = image.width ~/ 2;
  final cx = image.width ~/ 2;
  final cy = image.height ~/ 2;
  
  final offX = (paddedSize - image.width) ~/ 2;
  final offY = (paddedSize - image.height) ~/ 2;
  
  // Copy pixels inside the circle
  for (int y = 0; y < image.height; y++) {
    for (int x = 0; x < image.width; x++) {
      final dx = x - cx;
      final dy = y - cy;
      if (dx * dx + dy * dy <= radius * radius) {
        final pixel = image.getPixel(x, y);
        // Replace with PNG format colors (RGBA)
        dst.setPixelRgba(x + offX, y + offY, pixel.r, pixel.g, pixel.b, 255);
      }
    }
  }
  
  File('lib/assets/icon/hennaicon_splash.png').writeAsBytesSync(img.encodePng(dst));
  print('Done!');
}
