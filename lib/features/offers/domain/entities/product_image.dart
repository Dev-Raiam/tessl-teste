/// Foto de uma oferta. Uma imagem sem [id] ainda não foi gravada: [filePath]
/// aponta para o arquivo escolhido pelo produtor.
class ProductImage {
  const ProductImage({this.id, this.offerId, required this.filePath, this.position = 0});

  final int? id;
  final int? offerId;
  final String filePath;
  final int position;

  bool get isStored => id != null;
}
