import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../state/store.dart';

class TutorialOverlay extends StatelessWidget {
  const TutorialOverlay({required this.store, super.key});

  final EcoStore store;

  @override
  Widget build(BuildContext context) {
    final ColorScheme cs = Theme.of(context).colorScheme;
    return Positioned.fill(
      child: Stack(
        children: <Widget>[
          Positioned.fill(
            child: AbsorbPointer(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 2.5, sigmaY: 2.5),
                child: ColoredBox(
                  color: Colors.black.withValues(alpha: 0.24),
                ),
              ),
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.all(Eco.s16),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Material(
                  color: cs.surface,
                  elevation: 14,
                  shadowColor: Colors.black.withValues(alpha: 0.35),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(Eco.rCard),
                    side: BorderSide(color: cs.amber, width: 1.5),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(Eco.s16),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Text(
                                'EcoTrack quick tour',
                                style: F.d(17, color: cs.ink),
                              ),
                            ),
                            Text(
                              store.tutorialStepLabel,
                              style: F.b(12, wght: 800, color: cs.muted),
                            ),
                          ],
                        ),
                        const SizedBox(height: Eco.s8),
                        Text(
                          store.tutorialInstruction,
                          style: F.b(14, height: 1.4, color: cs.ink2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
