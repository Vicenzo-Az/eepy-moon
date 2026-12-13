import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../configuracoes/configuracoes_screen.dart';
import '../historico/historico_screen.dart';
import '../home/home_screen.dart';
import '../mensal/mensal_screen.dart';
import '../registro/registro_screen.dart';
import 'app_bottom_bar.dart';
import 'register_fab.dart';

/// Navegação principal: Início, Histórico, Análises e Ajustes, com o botão de
/// registro no centro da barra. Cada aba mantém
/// seu estado (IndexedStack). A aba ativa mora em [shellTabProvider], para que
/// uma tela (a Home) possa levar o usuário a outra.
class AppShell extends ConsumerWidget {
  const AppShell({super.key});

  static const _tabs = [kTabHome, kTabHistory, kTabAnalysis, kTabSettings];

  static const _items = [
    BottomBarItem(
      icon: Icons.nightlight_outlined,
      selectedIcon: Icons.nightlight_round,
      label: 'Início',
    ),
    BottomBarItem(
      icon: Icons.calendar_month_outlined,
      selectedIcon: Icons.calendar_month,
      label: 'Histórico',
    ),
    BottomBarItem(
      icon: Icons.bar_chart_outlined,
      selectedIcon: Icons.bar_chart_rounded,
      label: 'Análises',
    ),
    BottomBarItem(
      icon: Icons.settings_outlined,
      selectedIcon: Icons.settings,
      label: 'Ajustes',
    ),
  ];

  int _barIndex(int tab) => _tabs.indexOf(tab);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final index = ref.watch(shellTabProvider);
    final barHeight = AppBottomBar.heightOf(context);
    return Scaffold(
      // Sem teclado nas abas; evita a barra subir junto com ele.
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // O conteúdo termina onde a barra começa.
          Positioned.fill(
            bottom: barHeight,
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: IndexedStack(
                index: index,
                children: const [
                  HomeScreen(),
                  HistoricoScreen(),
                  MensalScreen(),
                  ConfiguracoesScreen(),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: AppBottomBar(
              items: _items,
              selectedIndex: _barIndex(index),
              onSelected: (i) =>
                  ref.read(shellTabProvider.notifier).state = _tabs[i],
            ),
          ),
          // O "+" fica sempre no centro da barra; na Home o botão "Registrar"
          // nasce dele e se espalha acima da barra.
          Positioned.fill(
            child: RegisterFab(
              expanded: index == kTabHome,
              barHeight: barHeight,
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const RegistroScreen()),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
