import 'package:dynamic_color/dynamic_color.dart';
import 'package:flutter/material.dart';

/// Harmoniza o [ColorScheme] dinâmico do sistema e preenche os níveis tonais
/// de superfície Material 3 (`surface`, `surfaceDim`, `surfaceBright` e
/// `surfaceContainerLowest..Highest`).
///
/// O pacote `dynamic_color` 1.8.x usa o construtor legado de [ColorScheme],
/// deixando todos os papéis `surfaceContainer*` iguais a `surface`. Isso faz
/// com que cards e trilhos de barras de progresso fiquem invisíveis contra o
/// fundo quando cores dinâmicas estão ativas (em especial no modo escuro, onde
/// o `surface` legado já ocupa o tom 10 de `surfaceContainerLow`).
ColorScheme resolveDynamicColorScheme(ColorScheme dynamicScheme) {
  final harmonized = dynamicScheme.harmonized();
  final hasMissingSurfaceRoles =
      harmonized.surfaceContainerLow == harmonized.surface ||
      harmonized.surfaceContainerHighest == harmonized.surface;

  if (!hasMissingSurfaceRoles) {
    return harmonized;
  }

  final derived = ColorScheme.fromSeed(
    seedColor: harmonized.primary,
    brightness: harmonized.brightness,
  );

  return harmonized.copyWith(
    surface: derived.surface,
    surfaceDim: derived.surfaceDim,
    surfaceBright: derived.surfaceBright,
    surfaceContainerLowest: derived.surfaceContainerLowest,
    surfaceContainerLow: derived.surfaceContainerLow,
    surfaceContainer: derived.surfaceContainer,
    surfaceContainerHigh: derived.surfaceContainerHigh,
    surfaceContainerHighest: derived.surfaceContainerHighest,
  );
}
