import 'package:flutter/painting.dart';

/// Espaçamentos em dp. Tudo cabe numa grade de 4.
abstract final class Space {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;

  /// Abaixo da área de status, antes do título da tela.
  static const double s28 = 28;
}

/// Raios de borda.
abstract final class Radii {
  static const r8 = BorderRadius.all(Radius.circular(8));
  static const r12 = BorderRadius.all(Radius.circular(12));
  static const r16 = BorderRadius.all(Radius.circular(16));
  static const full = BorderRadius.all(Radius.circular(999));
}

/// Tamanhos mínimos de interação.
abstract final class Sizes {
  /// Alvo de toque mínimo (dp), mesmo quando o desenho do controle é menor.
  static const double minTap = 48;

  /// Rodapé da Home reservado ao botão "Registrar" flutuante: do topo da barra
  /// ao topo do botão (16 + 12 + 52) mais 12 de folga abaixo do conteúdo.
  static const double floatingActionReserve = 92;
}
