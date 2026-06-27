import 'package:camera/camera.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Persists a captured photo to the app's documents directory with a unique
/// timestamped filename, and returns the absolute path so it can be stored in
/// the sqflite `photos` table.
Future<String> saveCapturedPhoto(XFile file) async {
  final dir = await getApplicationDocumentsDirectory();
  final name = 'photo_${DateTime.now().millisecondsSinceEpoch}.jpg';
  final dest = p.join(dir.path, name);
  await file.saveTo(dest);
  return dest;
}
