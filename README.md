# SojaVitrine

Aplicativo Flutter de vitrine digital de ofertas de soja. Produtores cadastram suas
ofertas e compradores exploram um catálogo compartilhado com preços, volumes, fotos,
origem e informações de qualidade. Um único app atende os dois perfis.

Esta versão é um MVP local: os dados ficam em SQLite no próprio aparelho e as fotos
na pasta de documentos do app. Não há carrinho, pagamento, frete nem sincronização
entre aparelhos.

## Como rodar

```bash
flutter pub get
flutter run            # Android ou iOS
flutter analyze
flutter test
```

Na primeira execução o app grava dados de exemplo. Contas de demonstração (senha `soja123`):

| Perfil    | E-mail                      |
|-----------|-----------------------------|
| Produtor  | `produtor@sojavitrine.app`  |
| Comprador | `comprador@sojavitrine.app` |

## Funcionalidades

- **Comprador:** página inicial com ofertas recentes e melhores preços, catálogo com busca,
  filtros (UF, município, faixa de preço, volume mínimo, classificação, transgênica ou
  convencional, somente disponíveis) e ordenação, detalhes da oferta com galeria de fotos,
  qualidade, origem e produção, perfil do produtor com contato e favoritos.
- **Produtor:** conta de produtor, perfil da propriedade (obrigatório no primeiro acesso),
  cadastro de ofertas com até 8 fotos (galeria ou câmera), preço e unidade, volume,
  qualidade, safra e produção, edição, exclusão, alteração de disponibilidade e lista das
  próprias ofertas. Ofertas indisponíveis aparecem com o selo "Indisponível".

## Arquitetura

Feature-First Clean Architecture, com estado em `ChangeNotifier` e `ValueNotifier` e
injeção de dependências manual (`lib/app/dependencies.dart`).

```
lib/
  app/        App, tema, navegação por perfil, dependências e dados de exemplo
  core/       banco (schema e migrações), armazenamento de imagens, Result/Failure,
              validadores, formatadores e widgets reutilizáveis (logo, estados, selos e o
              wizard passo a passo usado em todos os cadastros)
  features/
    auth/       cadastro, login, sessão e conta
    producer/   perfil do produtor e da propriedade
    offers/     ofertas do produtor: regras, CRUD, fotos e disponibilidade
    catalog/    início, catálogo, filtros, detalhes e perfil público do produtor
    favorites/  favoritos do comprador
```

Cada feature tem `ui/` (telas, widgets e controllers), `domain/` (entidades, contratos
de repositório e casos de uso) e `data/` (modelos, fontes de dados SQLite e
implementações dos repositórios). Os repositórios devolvem `Result<T>` com uma `Failure`
tipada (`ValidationFailure`, `PermissionFailure`, `NotFoundFailure`, `AuthFailure`,
`StorageFailure`). As permissões ficam nos casos de uso: só produtores criam ofertas,
e cada produtor só altera as próprias; só compradores salvam favoritos.

### Persistência

- Banco `sojavitrine.db` (versão 1) com as tabelas `users`, `producers`, `soy_offers`,
  `product_images` e `favorites`, chaves estrangeiras com `ON DELETE CASCADE`.
  Novas versões entram em `DatabaseSchema._migrations`.
- Preços em centavos (inteiro). Senhas com hash SHA-256 e sal aleatório.
- Fotos copiadas para `<documentos do app>/offer_images/<id da oferta>/`, comprimidas
  pelo `image_picker` (qualidade 80, até 1600 px); o banco guarda só o caminho.

## Identidade visual

Paleta: Verde Floresta `#245C3A`, Verde Folha `#70A85A`, Branco Natural `#F5F5EB`,
Dourado Colheita `#D5A85A`, Verde Grafite `#333D32`, Verde Névoa `#E8EDE5`.

Logos em `assets/brand/`: principal e horizontal para fundo claro e escuro, símbolo e
ícone quadrado do app (SVG e PNG 1024 px). No app, a logo é desenhada por
`lib/core/widgets/soja_logo.dart`. Os ícones Android e iOS são gerados com
`flutter test tool/render_app_icons.dart`.

Ofertas sem foto mostram uma arte neutra com o símbolo da marca. Os dados de exemplo
não trazem fotografias porque não há fotos licenciadas no projeto.
