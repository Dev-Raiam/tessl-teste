import 'package:material_ui/material_ui.dart';

import '../../../../app/app_scope.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/info_widgets.dart';
import '../../../../core/widgets/soja_logo.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final session = AppScope.of(context).session;
    final user = session.user!;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Conta')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Row(children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: theme.colorScheme.primary,
              child: Text(user.name.characters.first.toUpperCase(), style: const TextStyle(color: Colors.white, fontSize: 24)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(user.name, style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Tag(user.role.label),
              ]),
            ),
          ]),
          const SizedBox(height: 24),
          SectionCard(title: 'Dados da conta', icon: Icons.badge_outlined, children: [
            InfoRow('E-mail', user.email),
            InfoRow('Perfil', user.role.label),
            InfoRow('Membro desde', formatDate(user.createdAt)),
          ]),
          const SizedBox(height: 16),
          const SectionCard(title: 'Sobre', icon: Icons.info_outline, children: [
            Text('Os dados ficam salvos apenas neste aparelho. Não há compra, pagamento ou entrega pelo app: '
                'o contato com o produtor é feito pelos canais informados no perfil dele.'),
          ]),
          const SizedBox(height: 24),
          OutlinedButton.icon(onPressed: session.signOut, icon: const Icon(Icons.logout), label: const Text('Sair')),
          const SizedBox(height: 32),
          const Center(child: SojaLogo(size: 24)),
        ],
      ),
    );
  }
}
