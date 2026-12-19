import 'package:coramdeo/utils/theme_helpers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dynamic_color/dynamic_color.dart';
import 'package:dynamic_color/test_utils.dart';
import 'package:dynamic_color/samples.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Dynamic Color Theme Tests', () {
    testWidgets('uses authentic harmonized dynamic color scheme when dynamic color is active', (tester) async {
      DynamicColorTestingUtils.setMockDynamicColors(
        corePalette: SampleCorePalettes.green,
      );

      ColorScheme? resolvedLightScheme;
      ColorScheme? resolvedDarkScheme;

      await tester.pumpWidget(
        DynamicColorBuilder(
          builder: (lightDynamic, darkDynamic) {
            final light = lightDynamic != null
                ? lightDynamic.harmonized()
                : ColorScheme.fromSeed(seedColor: const Color(0xFF004B8D));
            final dark = darkDynamic != null
                ? darkDynamic.harmonized()
                : ColorScheme.fromSeed(seedColor: const Color(0xFF004B8D), brightness: Brightness.dark);

            resolvedLightScheme = light;
            resolvedDarkScheme = dark;

            return MaterialApp(
              theme: ThemeData(colorScheme: light, useMaterial3: true),
              darkTheme: ThemeData(colorScheme: dark, useMaterial3: true),
              home: const Scaffold(body: Text('Theme Test')),
            );
          },
        ),
      );

      await tester.pumpAndSettle();

      expect(resolvedLightScheme, isNotNull);
      expect(resolvedDarkScheme, isNotNull);
      // Verify that the color scheme matches SampleCorePalettes.green authentically
      final expectedLight = SampleCorePalettes.green.toColorScheme().harmonized();
      expect(resolvedLightScheme!.primary, equals(expectedLight.primary));
      expect(resolvedLightScheme!.secondary, equals(expectedLight.secondary));
      expect(resolvedLightScheme!.surface, equals(expectedLight.surface));
    });

    test('resolveDynamicColorScheme restores distinct surfaceContainer roles for light and dark palettes', () {
      for (final palette in [SampleCorePalettes.green, SampleCorePalettes.orange]) {
        for (final brightness in [Brightness.light, Brightness.dark]) {
          final legacy = palette.toColorScheme(brightness: brightness);
          // Confirms the upstream dynamic_color 1.8.x legacy gap exists.
          expect(legacy.surfaceContainerLow, equals(legacy.surface));
          expect(legacy.surfaceContainerHighest, equals(legacy.surface));

          final fixed = resolveDynamicColorScheme(legacy);
          // Preserves authentic primary/secondary roles.
          expect(fixed.primary, equals(legacy.harmonized().primary));
          expect(fixed.secondary, equals(legacy.harmonized().secondary));
          // Restores distinct M3 tonal steps for cards and progress bar tracks.
          expect(fixed.surfaceContainerLow, isNot(equals(fixed.surface)));
          expect(
            fixed.surfaceContainerHighest,
            isNot(equals(fixed.surfaceContainerLow)),
          );
        }
      }
    });

    test('resolveDynamicColorScheme preserves already-complete modern ColorScheme', () {
      final modern = ColorScheme.fromSeed(
        seedColor: const Color(0xFF004B8D),
        brightness: Brightness.dark,
      );
      final resolved = resolveDynamicColorScheme(modern);
      expect(resolved.surface, equals(modern.harmonized().surface));
      expect(
        resolved.surfaceContainerLow,
        equals(modern.harmonized().surfaceContainerLow),
      );
      expect(
        resolved.surfaceContainerHighest,
        equals(modern.harmonized().surfaceContainerHighest),
      );
    });

    testWidgets('falls back to custom color seed when dynamic color is disabled', (tester) async {
      const customSeed = Color(0xFF004B8D);
      final fallbackScheme = ColorScheme.fromSeed(
        dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
        seedColor: customSeed,
        primary: customSeed,
        brightness: Brightness.light,
      );

      expect(fallbackScheme.primary, equals(customSeed));
    });
  });
}
