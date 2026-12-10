import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Guarda as fotos das ofertas no armazenamento local do aparelho.
abstract interface class ImageStorage {
  /// Copia a imagem em [sourcePath] para a pasta da oferta e devolve o novo caminho.
  Future<String> save(String sourcePath, int offerId);

  Future<void> delete(String path);

  /// Remove todas as imagens da oferta.
  Future<void> deleteAllFor(int offerId);
}

/// Prefixo usado pelas imagens que vêm empacotadas como assets (dados de exemplo).
const assetImagePrefix = 'asset:';

class LocalImageStorage implements ImageStorage {
  LocalImageStorage({Future<Directory> Function()? baseDirectory})
      : _baseDirectory = baseDirectory ?? getApplicationDocumentsDirectory;

  final Future<Directory> Function() _baseDirectory;

  Future<Directory> _offerDir(int offerId) async {
    final base = await _baseDirectory();
    return Directory(p.join(base.path, 'offer_images', '$offerId'));
  }

  @override
  Future<String> save(String sourcePath, int offerId) async {
    final dir = await _offerDir(offerId);
    await dir.create(recursive: true);
    final extension = p.extension(sourcePath).isEmpty ? '.jpg' : p.extension(sourcePath);
    final name = '${DateTime.now().microsecondsSinceEpoch}$extension';
    final copy = await File(sourcePath).copy(p.join(dir.path, name));
    return copy.path;
  }

  @override
  Future<void> delete(String path) async {
    if (path.startsWith(assetImagePrefix)) return;
    final file = File(path);
    if (await file.exists()) await file.delete();
  }

  @override
  Future<void> deleteAllFor(int offerId) async {
    final dir = await _offerDir(offerId);
    if (await dir.exists()) await dir.delete(recursive: true);
  }
}
