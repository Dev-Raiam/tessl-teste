import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/offer_image.dart';

/// Carrossel das fotos da oferta com indicador de página.
class ImageGallery extends StatefulWidget {
  const ImageGallery({super.key, required this.paths});

  final List<String> paths;

  @override
  State<ImageGallery> createState() => _ImageGalleryState();
}

class _ImageGalleryState extends State<ImageGallery> {
  var _page = 0;

  @override
  Widget build(BuildContext context) {
    final paths = widget.paths.isEmpty ? const <String?>[null] : widget.paths;
    return AspectRatio(
      aspectRatio: 4 / 3,
      child: Stack(children: [
        PageView.builder(
          itemCount: paths.length,
          onPageChanged: (i) => setState(() => _page = i),
          itemBuilder: (_, i) => OfferImage(path: paths[i]),
        ),
        if (paths.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              for (var i = 0; i < paths.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: i == _page ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: i == _page ? Colors.white : Colors.white70,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
            ]),
          ),
      ]),
    );
  }
}
