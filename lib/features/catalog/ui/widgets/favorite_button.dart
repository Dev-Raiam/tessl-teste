import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/widgets/states.dart';

/// Coração de favorito. Só aparece para compradores.
class FavoriteButton extends StatelessWidget {
  const FavoriteButton({super.key, required this.offerId, this.compact = false});

  final int offerId;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final favorites = AppScope.of(context).favorites;
    if (favorites == null || !favorites.enabled) return const SizedBox.shrink();
    return ValueListenableBuilder(
      valueListenable: favorites,
      builder: (context, ids, _) {
        final selected = ids.contains(offerId);
        final button = IconButton(
          tooltip: selected ? 'Remover dos favoritos' : 'Adicionar aos favoritos',
          onPressed: () async {
            final failure = await favorites.toggle(offerId);
            if (failure != null && context.mounted) showMessage(context, failure.message);
          },
          icon: Icon(selected ? Icons.favorite : Icons.favorite_border, color: selected ? const Color(0xFFC0392B) : null),
        );
        return compact
            ? DecoratedBox(decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: button)
            : button;
      },
    );
  }
}
