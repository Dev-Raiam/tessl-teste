import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/error/failures.dart';
import '../../../../core/error/result.dart';
import '../../../auth/domain/entities/user.dart';
import '../../domain/entities/product_image.dart';
import '../../domain/entities/soy_offer.dart';
import '../../domain/offer_rules.dart';
import '../../domain/usecases/offer_usecases.dart';

/// Estado do formulário de oferta: oferta em edição, fotos e gravação.
class OfferFormController extends ChangeNotifier {
  OfferFormController({
    required this.user,
    required this.offerId,
    required this.getOwnOffer,
    required this.createOffer,
    required this.updateOffer,
    ImagePicker? picker,
  }) : _picker = picker ?? ImagePicker();

  final User user;
  final int? offerId;
  final GetOwnOffer getOwnOffer;
  final CreateOffer createOffer;
  final UpdateOffer updateOffer;
  final ImagePicker _picker;

  SoyOffer? initial;
  String? loadError;
  bool loading = false;
  final images = ValueNotifier<List<ProductImage>>(const []);
  final saving = ValueNotifier(false);
  Map<String, String> fieldErrors = const {};

  bool get isEditing => offerId != null;
  int get remainingImages => OfferRules.maxImages - images.value.length;

  Future<void> load() async {
    if (offerId == null) return;
    loading = true;
    notifyListeners();
    final result = await getOwnOffer(user, offerId!);
    result.fold((offer) {
      initial = offer;
      images.value = offer.images;
    }, (failure) => loadError = failure.message);
    loading = false;
    notifyListeners();
  }

  Future<String?> pickImages({required bool camera}) async {
    if (remainingImages <= 0) return 'Uma oferta pode ter no máximo ${OfferRules.maxImages} fotos.';
    try {
      final picked = camera
          ? [?await _picker.pickImage(source: ImageSource.camera, imageQuality: 80, maxWidth: 1600)]
          : await _picker.pickMultiImage(imageQuality: 80, maxWidth: 1600, limit: remainingImages > 1 ? remainingImages : null);
      final added = picked.take(remainingImages).map((f) => ProductImage(filePath: f.path));
      images.value = [...images.value, ...added];
      return null;
    } catch (_) {
      return 'Não foi possível acessar as fotos. Verifique as permissões do aplicativo.';
    }
  }

  void removeImage(ProductImage image) => images.value = [...images.value]..remove(image);

  /// Torna a foto a capa da oferta.
  void makeCover(ProductImage image) => images.value = [image, ...images.value.where((i) => i != image)];

  /// Grava a oferta e devolve a falha, ou `null` quando deu certo.
  Future<Failure?> save(SoyOffer draft) async {
    saving.value = true;
    final offer = draft.copyWith(id: offerId, images: images.value, isAvailable: initial?.isAvailable ?? true);
    final Result<SoyOffer> result = isEditing ? await updateOffer(user, offer) : await createOffer(user, offer);
    saving.value = false;
    final failure = result.failureOrNull;
    fieldErrors = failure is ValidationFailure ? failure.fieldErrors : const {};
    notifyListeners();
    return failure;
  }

  @override
  void dispose() {
    images.dispose();
    saving.dispose();
    super.dispose();
  }
}
