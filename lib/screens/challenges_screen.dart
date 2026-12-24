import 'package:flutter/material.dart';

import '../core/icons.dart';
import '../models/models.dart';
import '../state/store.dart';
import '../core/theme.dart';
import '../widgets/celebrations.dart';
import '../widgets/common.dart';
import '../widgets/sheets.dart';

class ChallengesScreen extends StatelessWidget {
  const ChallengesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final EcoStore store = EcoScope.of(context);
    final Challenge featured = store.challenges.firstWhere(
      (Challenge challenge) => challenge.featured,
      orElse: () => store.challenges.first,
    );
    final List<Challenge> weekly = store.challenges
        .where((Challenge challenge) => challenge.id != featured.id)
        .toList();
    final int completed = store.challenges
        .where(
            (Challenge challenge) => challenge.state != ChallengeState.active)
        .length;

    return EcoScreen(
      header: EcoTopBar(
        title: 'Challenges',
        right: _StreakPill(days: store.streak),
      ),
      padding: const EdgeInsets.fromLTRB(Eco.s20, 0, Eco.s20, 28),
      children: <Widget>[
        const SizedBox(height: Eco.s8),
        _FeaturedChallengeCard(challenge: featured, store: store),
        Padding(
          padding: const EdgeInsets.only(top: 10),
          child: Text(
            'Five challenges rotate each week. Multi-day goals need one '
            'check-in per day; missing a day restarts that challenge streak.',
            style: F.role(context.type.labelSmall!,
                color: Theme.of(context).colorScheme.muted, height: 1.4),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(top: Eco.s24, bottom: Eco.s12),
          child: SectionHead(
            title: 'This week',
            action: Text(
              '$completed of ${store.challenges.length} complete',
              style: F.role(context.type.labelSmall!,
                  wght: 800, color: Theme.of(context).colorScheme.muted),
            ),
          ),
        ),
        for (int i = 0; i < weekly.length; i++) ...<Widget>[
          if (i > 0) const SizedBox(height: Eco.s12),
          _ChallengeCard(challenge: weekly[i], store: store),
        ],
      ],
    );
  }
}

class _StreakPill extends StatelessWidget {
  const _StreakPill({required this.days});

  final int days;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return StreakPulse(
      days: days,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: cs.amberTint,
          borderRadius: BorderRadius.circular(Eco.rPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            EcoIcon('flame', size: 15, color: cs.amberInk),
            const SizedBox(width: 5),
            Text('$days days',
                style: F.role(context.type.labelSmall!,
                    wght: 800, color: cs.amberInk)),
          ],
        ),
      ),
    );
  }
}

class _FeaturedChallengeCard extends StatelessWidget {
  const _FeaturedChallengeCard({required this.challenge, required this.store});

  final Challenge challenge;
  final EcoStore store;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return EcoCard(
      tone: EcoCardTone.dark,
      padding: const EdgeInsets.all(Eco.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              MascotCrop(
                challenge.mascot,
                size: 54,
                radius: 17,
                background: cs.leaf,
              ),
              const SizedBox(width: Eco.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      "TODAY'S CHALLENGE",
                      style: F.b(10, wght: 800, color: Eco.onHeroMedium),
                    ),
                    const SizedBox(height: Eco.s4),
                    Text(
                      challenge.title,
                      style: F.d(18, color: Colors.white),
                    ),
                    const SizedBox(height: Eco.s4),
                    Text(
                      challenge.why,
                      style: F.role(context.type.bodySmall!,
                          wght: 600, color: Eco.onHeroHigh),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: Eco.s16),
          ListenableBuilder(
            listenable: store,
            builder: (BuildContext context, Widget? child) {
              final bool isDone = challenge.state == ChallengeState.claimed;
              final bool isClaimable =
                  challenge.state == ChallengeState.claimable;
              final bool checkedInToday =
                  store.challengeCheckedInToday(challenge.id);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          '${challenge.progress.round()} of '
                          '${challenge.target.round()} daily check-ins',
                          style: F.role(context.type.labelSmall!,
                              wght: 800, color: Eco.onHeroHigh),
                        ),
                      ),
                      Text(
                        '+${challenge.reward} pts',
                        style: F.role(context.type.bodySmall!,
                            wght: 800, color: Colors.white),
                      ),
                    ],
                  ),
                  const SizedBox(height: Eco.s8),
                  EcoBar(
                    value: challenge.progress / challenge.target,
                    color: cs.leaf,
                    track: Eco.heroTrack26,
                    height: 6,
                  ),
                  const SizedBox(height: 14),
                  EcoButton(
                    label: isDone
                        ? 'Challenge complete'
                        : isClaimable
                            ? 'Claim ${challenge.reward} pts'
                            : checkedInToday
                                ? 'Checked in today'
                                : 'Check in today',
                    leading: isDone
                        ? 'check'
                        : isClaimable
                            ? 'sparkles'
                            : 'check',
                    tone: isDone ? EcoButtonTone.onDark : EcoButtonTone.amber,
                    block: true,
                    onPressed: isDone || (checkedInToday && !isClaimable)
                        ? null
                        : () {
                            if (isClaimable) {
                              store.claim(challenge.id);
                            } else {
                              store.challengeDone(challenge.id);
                            }
                          },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _ChallengeCard extends StatelessWidget {
  const _ChallengeCard({required this.challenge, required this.store});

  final Challenge challenge;
  final EcoStore store;

  String _stateLabel(ChallengeState state) {
    switch (state) {
      case ChallengeState.active:
        return 'Active';
      case ChallengeState.claimable:
        return 'Claimable';
      case ChallengeState.claimed:
        return 'Claimed';
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final Color stateColor;
    final Color stateForeground;
    switch (challenge.state) {
      case ChallengeState.active:
        stateColor = cs.leaf;
        stateForeground = cs.onPrimary;
      case ChallengeState.claimable:
        stateColor = cs.amber;
        stateForeground = cs.onSecondary;
      case ChallengeState.claimed:
        stateColor = cs.surface2;
        stateForeground = cs.muted;
    }
    final String stateLabel;
    switch (challenge.state) {
      case ChallengeState.active:
        stateLabel = 'Active';
      case ChallengeState.claimable:
        stateLabel = 'Claimable';
      case ChallengeState.claimed:
        stateLabel = 'Claimed';
    }

    return Pressable(
      onTap: () => _showDetail(context),
      scale: 0.99,
      child: Container(
        padding: const EdgeInsets.all(Eco.s16),
        decoration: BoxDecoration(
          color: challenge.state == ChallengeState.claimed
              ? cs.surface2
              : cs.surface,
          border: Border.all(
            color: challenge.state == ChallengeState.claimed
                ? cs.outline
                : stateColor.withValues(alpha: 0.3),
          ),
          borderRadius: BorderRadius.circular(Eco.rCard),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: Text(
                              challenge.title,
                              style: F.d(16.5),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: stateColor,
                              borderRadius: BorderRadius.circular(Eco.rPill),
                            ),
                            child: Text(
                              stateLabel,
                              style: F.b(
                                11,
                                wght: 800,
                                color: stateForeground,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        challenge.why,
                        style: F.role(context.type.bodySmall!,
                            color: cs.muted, height: 1.45),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Eco.s12),
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: catOf(challenge.cat)
                        .resolve(cs, color: store.categoryColor(challenge.cat))
                        .tint,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: EcoIcon(
                    challenge.featured ? 'sparkles' : 'flag',
                    size: 20,
                    color: catOf(challenge.cat)
                        .resolve(cs, color: store.categoryColor(challenge.cat))
                        .ink,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Eco.s12),
            Row(
              children: <Widget>[
                Expanded(
                  child: EcoBar(
                    value: challenge.progress / challenge.target,
                    color: stateColor,
                    height: 6,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${challenge.progress.round()} / ${challenge.target.round()}',
                  style: F.role(context.type.labelSmall!,
                      wght: 800, color: cs.muted),
                ),
              ],
            ),
            const SizedBox(height: Eco.s12),
            ListenableBuilder(
              listenable: store,
              builder: (BuildContext context, Widget? child) {
                return Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12,
                  runSpacing: 8,
                  children: <Widget>[
                    _StatePill(
                      label: '+${challenge.reward} pts',
                      background: cs.amberTint,
                      foreground: cs.amberInk,
                    ),
                    _actionButton(),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionButton() {
    if (challenge.state == ChallengeState.claimed) {
      return const SizedBox.shrink();
    }
    if (challenge.state == ChallengeState.active) {
      final bool checkedInToday = store.challengeCheckedInToday(challenge.id);
      return EcoButton(
        label: checkedInToday ? 'Checked in today' : 'Check in today',
        tone: checkedInToday ? EcoButtonTone.ghost : EcoButtonTone.primary,
        radius: Eco.rPill,
        minHeight: 38,
        onPressed:
            checkedInToday ? null : () => store.challengeDone(challenge.id),
      );
    }
    return EcoButton(
      label: 'Claim',
      tone: EcoButtonTone.amber,
      radius: Eco.rPill,
      minHeight: 38,
      onPressed: () => store.claim(challenge.id),
    );
  }

  void _showDetail(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    showEcoSheet(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Text(
            challenge.title,
            style: F.d(20),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Eco.s12),
          Text(
            challenge.why,
            style:
                F.role(context.type.bodyMedium!, color: cs.ink2, height: 1.5),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: Eco.s16),
          _StatePill(
            label: _stateLabel(challenge.state),
            background: challenge.state == ChallengeState.claimed
                ? cs.mint
                : cs.amberTint,
            foreground: challenge.state == ChallengeState.claimed
                ? cs.forestInk
                : cs.amberInk,
          ),
          const SizedBox(height: Eco.s16),
          EcoButton(
            label: challenge.state == ChallengeState.claimed
                ? 'Close'
                : challenge.state == ChallengeState.active
                    ? store.challengeCheckedInToday(challenge.id)
                        ? 'Checked in today'
                        : 'Check in today'
                    : 'Claim reward',
            tone: challenge.state == ChallengeState.claimed
                ? EcoButtonTone.ghost
                : challenge.state == ChallengeState.active
                    ? EcoButtonTone.primary
                    : EcoButtonTone.amber,
            block: true,
            onPressed: challenge.state == ChallengeState.active &&
                    store.challengeCheckedInToday(challenge.id)
                ? null
                : () {
                    Navigator.pop(context);
                    if (challenge.state == ChallengeState.active) {
                      store.challengeDone(challenge.id);
                    } else if (challenge.state == ChallengeState.claimable) {
                      store.claim(challenge.id);
                    }
                  },
          ),
        ],
      ),
    );
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Eco.s12, vertical: 6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(Eco.rPill),
      ),
      child: Text(
        label,
        style: F.role(context.type.bodySmall!, wght: 800, color: foreground),
      ),
    );
  }
}
