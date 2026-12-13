import 'package:flutter/material.dart';

import '../../core/theme/app_palette.dart';
import '../../core/theme/app_text.dart';
import '../../core/theme/app_tokens.dart';

/// Um destino da barra.
class BottomBarItem {
  const BottomBarItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

/// Barra inferior compacta: dois destinos, um vão central e dois destinos.
///
/// O vão central é fixo e só cabe o botão "+" ([RegisterFab], desenhado por
/// cima da barra pelo `AppShell`), então os destinos aproveitam o resto da
/// largura.
class AppBottomBar extends StatelessWidget {
  const AppBottomBar({
    super.key,
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
  }) : assert(items.length == 4, 'dois destinos de cada lado do vão');

  final List<BottomBarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Altura dos destinos (sem a borda e sem o recuo do sistema).
  static const double contentHeight = 60;

  /// Largura do vão do botão central (botão de 52dp + folga).
  static const double centerGap = 76;

  /// Altura total ocupada na tela: conteúdo, borda de 1px e recuo do sistema.
  static double heightOf(BuildContext context) =>
      contentHeight + 1 + MediaQuery.paddingOf(context).bottom;

  @override
  Widget build(BuildContext context) {
    final p = Theme.of(context).extension<AppPalette>()!;

    Widget item(int i) => Expanded(
          child: _BarItem(
            item: items[i],
            selected: selectedIndex == i,
            onTap: () => onSelected(i),
            palette: p,
          ),
        );

    // Material (e não só uma cor) para a ondulação do toque aparecer por cima
    // do fundo da barra.
    return Material(
      color: p.surface,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppPalette.line)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: contentHeight,
            child: Row(
              children: [
                item(0),
                item(1),
                const SizedBox(width: centerGap),
                item(2),
                item(3),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BarItem extends StatelessWidget {
  const _BarItem({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.palette,
  });

  final BottomBarItem item;
  final bool selected;
  final VoidCallback onTap;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    // Toda a coluna recebe o toque, mas a ondulação e o destaque de hover ficam
    // só no oval do ícone (como no NavigationBar do Material).
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 52,
              height: 28,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    decoration: BoxDecoration(
                      color: selected
                          ? palette.accent.withValues(alpha: 0.28)
                          : Colors.transparent,
                      borderRadius: Radii.full,
                    ),
                  ),
                  Positioned.fill(
                    child: Material(
                      type: MaterialType.transparency,
                      child: InkWell(
                        onTap: onTap,
                        customBorder: const StadiumBorder(),
                      ),
                    ),
                  ),
                  IgnorePointer(
                    child: Icon(
                      selected ? item.selectedIcon : item.icon,
                      size: 22,
                      color: selected ? palette.accent2 : AppPalette.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Text(
              item.label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppText.caption.copyWith(
                fontSize: 12,
                color: selected ? palette.accent2 : AppPalette.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
