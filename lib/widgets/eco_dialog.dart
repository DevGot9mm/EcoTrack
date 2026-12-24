import 'package:flutter/material.dart';

import '../core/theme.dart';

class EcoDialog extends StatelessWidget {
  const EcoDialog({
    super.key,
    required this.title,
    required this.content,
    required this.actions,
  });

  final Widget title;
  final Widget content;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final ThemeData dialogTheme = theme.copyWith(
      colorScheme: colors.copyWith(
        primary: Eco.heroMint,
        onPrimary: Eco.forestInk,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: Eco.heroMint),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Eco.heroMint,
          foregroundColor: Eco.forestInk,
        ),
      ),
    );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 560),
        decoration: BoxDecoration(
          gradient: colors.heroCardGradient,
          borderRadius: BorderRadius.circular(Eco.rCard),
          border: Border.all(color: Eco.heroBorder28),
          boxShadow: Eco.shadowDarkCard,
        ),
        child: Theme(
          data: dialogTheme,
          child: Padding(
            padding: const EdgeInsets.all(Eco.s24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                DefaultTextStyle(
                  style: theme.textTheme.titleLarge!.copyWith(
                    color: Eco.heroInk,
                    fontWeight: FontWeight.w800,
                  ),
                  child: title,
                ),
                const SizedBox(height: Eco.s12),
                DefaultTextStyle(
                  style: theme.textTheme.bodyLarge!.copyWith(
                    color: Eco.onHeroHigh,
                  ),
                  child: content,
                ),
                const SizedBox(height: Eco.s20),
                Align(
                  alignment: Alignment.centerRight,
                  child: Wrap(
                    alignment: WrapAlignment.end,
                    spacing: Eco.s8,
                    runSpacing: Eco.s8,
                    children: actions,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
