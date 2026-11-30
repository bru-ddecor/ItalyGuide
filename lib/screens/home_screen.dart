import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:italyguide/controllers/theme_controller.dart';

import '../controllers/session_controller.dart';
import 'explore_screen.dart';
import '../themes/app_theme.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final Color vinho = AppTheme.vinho;
  final Color vinhoClaro = AppTheme.vinhoClaro;

  // Abro o catálogo e passo a categoria quando entro por um dos cards.
  void _explore({String? category}) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => ExploreScreen(initialCategory: category),
      ),
    );
  }

  // Encerro a sessão para voltar à tela de entrada.
  Future<void> _logout() async {
    try {
      await context.read<SessionController>().logout();
    } on Exception {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível sair. Tente novamente.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      // APP BAR
      appBar: AppBar(
        backgroundColor: vinho,
        foregroundColor: Colors.white,
        centerTitle: true,

        title: const Text(
          "Guia Turístico da Itália",
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),

        // BOTÃO PARA ALTERAR TEMA
        actions: [
          IconButton(
            tooltip: 'Sair',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
          Consumer<ThemeController>(
            builder: (context, themeController, child) {
              return IconButton(
                tooltip: "Alterar tema",
                onPressed: () {
                  themeController.alternarTema();
                },
                icon: Icon(
                  themeController.iconeAtual,
                  color: Colors.white,
                ),
              );
            },
          ),
        ],
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // CARD PRINCIPAL
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        vinho,
                        vinhoClaro,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),

                    borderRadius: BorderRadius.circular(24),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.15),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),

                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,

                    children: [
                      Icon(
                        Icons.travel_explore,
                        color: Colors.white,
                        size: 55,
                      ),

                      SizedBox(height: 18),

                      Text(
                        "Benvenuto in Italia! 🇮🇹",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 27,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      SizedBox(height: 10),

                      Text(
                        "Descubra cidades históricas, gastronomia, cultura e os lugares mais incríveis da Itália.",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // TÍTULO
                Text(
                  "Explore a Itália",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  "O que você quer conhecer hoje?",
                  style: TextStyle(
                    fontSize: 15,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withValues(alpha: 0.7),
                  ),
                ),

                const SizedBox(height: 18),

                // CARDS DAS CATEGORIAS
                LayoutBuilder(
                  builder: (context, constraints) {

                    int colunas =
                        constraints.maxWidth < 600 ? 2 : 3;

                    return GridView.count(
                      crossAxisCount: colunas,
                      shrinkWrap: true,

                      physics:
                          const NeverScrollableScrollPhysics(),

                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.15,

                      children: [

                        _cardCategoria(
                          icon: Icons.account_balance,
                          titulo: "Pontos turísticos",
                          descricao: "História e arquitetura",
                        ),

                        _cardCategoria(
                          icon: Icons.restaurant,
                          titulo: "Gastronomia",
                          descricao: "Sabores italianos",
                        ),

                        _cardCategoria(
                          icon: Icons.museum,
                          titulo: "Cultura",
                          descricao: "Arte e tradição",
                        ),

                        _cardCategoria(
                          icon: Icons.local_cafe,
                          titulo: "Cafés",
                          descricao: "Experiências locais",
                        ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 30),

                // DESTINOS
                Text(
                  "Destinos em destaque",
                  style: TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                ),

                const SizedBox(height: 15),

                _cardDestino(
                  icon: Icons.account_balance,
                  cidade: "Roma",
                  descricao:
                      "Conheça o Coliseu, o Vaticano e séculos de história.",
                ),

                const SizedBox(height: 12),

                _cardDestino(
                  icon: Icons.water,
                  cidade: "Veneza",
                  descricao:
                      "Passeie pelos canais e descubra uma das cidades mais românticas do mundo.",
                ),

                const SizedBox(height: 12),

                _cardDestino(
                  icon: Icons.palette,
                  cidade: "Florença",
                  descricao:
                      "Arte, arquitetura renascentista e paisagens inesquecíveis.",
                ),

                const SizedBox(height: 12),

                _cardDestino(
                  icon: Icons.shopping_bag,
                  cidade: "Milão",
                  descricao:
                      "Moda, arquitetura e modernidade no coração da Itália.",
                ),

                const SizedBox(height: 30),

                // BOTÃO EXPLORAR
                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vinhoClaro,
                      foregroundColor: Colors.white,

                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),

                    onPressed: _explore,

                    icon: const Icon(Icons.explore),

                    label: const Text(
                      "Explorar Itália",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CARD DE CATEGORIA
  // ============================================================

  Widget _cardCategoria({
    required IconData icon,
    required String titulo,
    required String descricao,
  }) {

    // HOVER
    return HoverCard(
      onTap: () => _explore(category: titulo == 'Pontos turísticos' ? 'Points' : titulo),
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,

        // muda junto com o tema
        color: Theme.of(context).cardColor,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),

        child: Padding(
          padding: const EdgeInsets.all(14),

          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,

            children: [

              Icon(
                icon,
                size: 38,
                color: vinhoClaro,
              ),

              const SizedBox(height: 10),

              Text(
                titulo,
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color:
                      Theme.of(context).colorScheme.onSurface,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                descricao,
                textAlign: TextAlign.center,

                style: TextStyle(
                  fontSize: 12,

                  color: Theme.of(context)
                      .colorScheme
                      .onSurface
                      .withValues(alpha: 0.65),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CARD DE DESTINO
  // ============================================================

  Widget _cardDestino({
    required IconData icon,
    required String cidade,
    required String descricao,
  }) {

    // HOVER 
    return HoverCard(
      child: Card(
        margin: EdgeInsets.zero,
        elevation: 0,

        color: Theme.of(context).cardColor,

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
        ),

        child: Padding(
          padding: const EdgeInsets.all(18),

          child: Row(
            children: [

              Container(
                width: 55,
                height: 55,

                decoration: BoxDecoration(
                  color: vinhoClaro.withValues(alpha: 0.10),

                  borderRadius:
                      BorderRadius.circular(15),
                ),

                child: Icon(
                  icon,
                  color: vinhoClaro,
                  size: 30,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    Text(
                      cidade,

                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,

                        color: Theme.of(context)
                            .colorScheme
                            .onSurface,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      descricao,

                      style: TextStyle(
                        color: Theme.of(context)
                            .colorScheme
                            .onSurface
                            .withValues(alpha: 0.70),

                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: vinhoClaro,
              ),
            ],
          ),
        ),
      ),
    );
  }
}


// ============================================================
// ANIMAÇÃO DE HOVER DOS CARDS
// ============================================================

class HoverCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;

  const HoverCard({
    super.key,
    required this.child,
    this.onTap,
  });

  @override
  State<HoverCard> createState() => _HoverCardState();
}


class _HoverCardState extends State<HoverCard> {

  bool estaComMouse = false;

  @override
  Widget build(BuildContext context) {

    return MouseRegion(

      // cursor vira mãozinha
      cursor: SystemMouseCursors.click,

      // mouse entrou no card
      onEnter: (_) {
        setState(() {
          estaComMouse = true;
        });
      },

      // mouse saiu do card
      onExit: (_) {
        setState(() {
          estaComMouse = false;
        });
      },

      child: AnimatedScale(

        // aumenta levemente
        scale: estaComMouse ? 1.04 : 1.0,

        duration:
            const Duration(milliseconds: 180),

        curve: Curves.easeOut,

        child: AnimatedContainer(

          duration:
              const Duration(milliseconds: 180),

          curve: Curves.easeOut,

          // sobe o card alguns pixels
          transform:
              Matrix4.translationValues(
            0,
            estaComMouse ? -6 : 0,
            0,
          ),

          decoration: BoxDecoration(

            borderRadius:
                BorderRadius.circular(18),

            // sombra aumenta no hover
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: estaComMouse ? 0.22 : 0.08,
                ),

                blurRadius:
                    estaComMouse ? 18 : 6,

                offset: Offset(
                  0,
                  estaComMouse ? 8 : 3,
                ),
              ),
            ],
          ),

          child: Material(
            type: MaterialType.transparency,
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: widget.onTap,
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}