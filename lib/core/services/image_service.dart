// FixMyStreet — Image pipeline: compress + strip EXIF before upload.
// Re-encodes JPEG at max-width 1600/q80 which drops all EXIF segments
// (device model, timestamps). GPS is kept only as the user-confirmed
// coordinates stored on the IssueReport (never read back from EXIF).

import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageService {
  const ImageService({
    this.maxWidth = 1600,
    this.quality = 80,
    this.outputDirOverride,
  });

  final int maxWidth;
  final int quality;

  /// Test seam: bypass path_provider.
  final String? outputDirOverride;

  /// Returns a temp file with a cleaned JPEG, or null if input unreadable.
  /// Bundled asset paths (assets/...) pass through unchanged.
  Future<File?> compressAndStripExif(String sourcePath) async {
    if (sourcePath.startsWith('assets/')) return null;
    final input = File(sourcePath);
    if (!await input.exists()) return null;

    final bytes = await input.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Unrecognized image');

    final resized = decoded.width > maxWidth
        ? img.copyResize(decoded, width: maxWidth)
        : decoded;
    // encodeJpg writes no EXIF segment.
    final Uint8List encoded = img.encodeJpg(resized, quality: quality);

    final dirPath = outputDirOverride ?? (await getTemporaryDirectory()).path;
    final out = File(
      p.join(dirPath, 'fixmycity_${DateTime.now().millisecondsSinceEpoch}.jpg'),
    );
    await out.writeAsBytes(encoded, flush: true);
    return out;
  }
}
