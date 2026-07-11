import 'package:flutter/material.dart';

void main() {
  runApp(const ScheduliApp());
}

class ScheduliApp extends StatelessWidget {
  const ScheduliApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Scheduli',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Arial',
        colorScheme: ColorScheme.fromSeed(
          seedColor: ScheduliColors.mainPurple,
          primary: ScheduliColors.mainPurple,
          secondary: ScheduliColors.mintPoint,
          surface: Colors.white,
        ),
        scaffoldBackgroundColor: ScheduliColors.background,
        textTheme: const TextTheme(
          headlineLarge: TextStyle(
            fontSize: 44,
            height: 1.08,
            fontWeight: FontWeight.w800,
            color: ScheduliColors.textDark,
          ),
          headlineMedium: TextStyle(
            fontSize: 30,
            height: 1.18,
            fontWeight: FontWeight.w800,
            color: ScheduliColors.textDark,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: ScheduliColors.textDark,
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            height: 1.5,
            color: ScheduliColors.textGray,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: ScheduliColors.textGray,
          ),
        ),
      ),
      home: const ScheduliHomePage(),
    );
  }
}

class ScheduliHomePage extends StatefulWidget {
  const ScheduliHomePage({super.key});

  @override
  State<ScheduliHomePage> createState() => _ScheduliHomePageState();
}

class _ScheduliHomePageState extends State<ScheduliHomePage> {
  late final List<Participant> participants;

  @override
  void initState() {
    super.initState();
    participants = seedParticipants
        .map(
          (participant) => Participant(
            name: participant.name,
            initials: participant.initials,
            color: participant.color,
            flexibility: participant.flexibility,
            availability: Map<String, bool>.from(participant.availability),
          ),
        )
        .toList();
  }

  List<Recommendation> get commonTimes {
    return timeSlots
        .where((slot) => participants.every((person) => person.isFree(slot.id)))
        .map(
          (slot) => Recommendation(
            slot: slot,
            type: RecommendationType.everyone,
            unavailable: const [],
            score: 100 + slot.weight,
          ),
        )
        .toList();
  }

  List<Recommendation> get planBTimes {
    final recommendations = <Recommendation>[];
    for (final slot in timeSlots) {
      final unavailable = participants
          .where((person) => !person.isFree(slot.id))
          .toList();
      if (unavailable.length == 1) {
        recommendations.add(
          Recommendation(
            slot: slot,
            type: RecommendationType.planB,
            unavailable: unavailable,
            score: 74 + slot.weight + unavailable.first.flexibility * 3,
          ),
        );
      }
    }
    recommendations.sort((a, b) => b.score.compareTo(a.score));
    return recommendations;
  }

  void toggleAvailability(int participantIndex, String slotId) {
    setState(() {
      final participant = participants[participantIndex];
      participant.availability[slotId] = !participant.isFree(slotId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final common = commonTimes;
    final planB = planBTimes;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 40),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const AppHeader(),
                  const SizedBox(height: 28),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final isWide = constraints.maxWidth >= 920;
                      final hero = HeroPanel(
                        commonCount: common.length,
                        planBCount: planB.length,
                      );
                      final preview = PhonePreview(
                        common: common,
                        planB: planB,
                        participants: participants,
                      );
                      if (!isWide) {
                        return Column(
                          children: [hero, const SizedBox(height: 20), preview],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 11, child: hero),
                          const SizedBox(width: 30),
                          Expanded(flex: 8, child: preview),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 28),
                  MeetingBuilder(
                    participants: participants,
                    onToggle: toggleAvailability,
                  ),
                  const SizedBox(height: 24),
                  RecommendationBoard(common: common, planB: planB),
                  const SizedBox(height: 24),
                  const WebReadyPanel(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AppHeader extends StatelessWidget {
  const AppHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      runSpacing: 12,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: ScheduliColors.mainPurple,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 26,
              ),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '스캐줄리',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.textDark,
                  ),
                ),
                Text(
                  'Scheduli',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: ScheduliColors.mainPurple,
                  ),
                ),
              ],
            ),
          ],
        ),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            StatusChip(icon: Icons.phone_iphone_rounded, label: 'Flutter app'),
            StatusChip(icon: Icons.public_rounded, label: 'Web ready'),
            StatusChip(icon: Icons.auto_awesome_rounded, label: 'Plan B'),
          ],
        ),
      ],
    );
  }
}

class HeroPanel extends StatelessWidget {
  const HeroPanel({
    required this.commonCount,
    required this.planBCount,
    super.key,
  });

  final int commonCount;
  final int planBCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionEyebrow(label: 'LINK · CALENDAR · CONFIRM'),
        const SizedBox(height: 14),
        Text(
          '언제 볼래?\n묻지 말고 링크 하나만.',
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: Text(
            '팀플, 동아리, 밥약까지. 단톡방 핑퐁 없이 모두 가능한 시간과 한 명만 조율하면 되는 플랜 B를 바로 추천합니다.',
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.link_rounded),
              label: const Text('모임 링크 만들기'),
              style: FilledButton.styleFrom(
                backgroundColor: ScheduliColors.mainPurple,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
            OutlinedButton.icon(
              onPressed: () {},
              icon: const Icon(Icons.calendar_month_rounded),
              label: const Text('캘린더 연결 보기'),
              style: OutlinedButton.styleFrom(
                foregroundColor: ScheduliColors.deepPurple,
                side: const BorderSide(color: ScheduliColors.lavender),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 16,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            MetricTile(
              value: '$commonCount',
              label: '모두 가능한 시간',
              icon: Icons.group_rounded,
            ),
            MetricTile(
              value: '$planBCount',
              label: '플랜 B 후보',
              icon: Icons.tune_rounded,
            ),
            const MetricTile(
              value: '3초',
              label: '추천 계산',
              icon: Icons.bolt_rounded,
            ),
          ],
        ),
      ],
    );
  }
}

class PhonePreview extends StatelessWidget {
  const PhonePreview({
    required this.common,
    required this.planB,
    required this.participants,
    super.key,
  });

  final List<Recommendation> common;
  final List<Recommendation> planB;
  final List<Participant> participants;

  @override
  Widget build(BuildContext context) {
    final bestCommon = common.isNotEmpty ? common.first : null;
    final bestPlanB = planB.isNotEmpty ? planB.first : null;

    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 390),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: ScheduliColors.deepPurple,
          borderRadius: BorderRadius.circular(34),
          boxShadow: const [
            BoxShadow(
              color: Color(0x332E1065),
              offset: Offset(0, 24),
              blurRadius: 42,
            ),
          ],
        ),
        child: Container(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(26),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '팀플 회의',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: ScheduliColors.textDark,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        '4명 · 1시간 약속',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: ScheduliColors.textGray,
                        ),
                      ),
                    ],
                  ),
                  ParticipantStack(participants: participants),
                ],
              ),
              const SizedBox(height: 18),
              if (bestCommon != null)
                RecommendationCard(recommendation: bestCommon, compact: true)
              else
                const EmptyPreviewCard(
                  icon: Icons.search_off_rounded,
                  title: '모두 가능한 시간이 없어요',
                  subtitle: '아래 플랜 B 후보를 확인해보세요.',
                ),
              const SizedBox(height: 12),
              if (bestPlanB != null)
                RecommendationCard(recommendation: bestPlanB, compact: true),
              const SizedBox(height: 18),
              const MiniCalendar(),
            ],
          ),
        ),
      ),
    );
  }
}

class MeetingBuilder extends StatelessWidget {
  const MeetingBuilder({
    required this.participants,
    required this.onToggle,
    super.key,
  });

  final List<Participant> participants;
  final void Function(int participantIndex, String slotId) onToggle;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(
            eyebrow: 'MVP INPUT',
            title: '가능한 시간을 눌러보면 추천이 바로 바뀝니다',
            subtitle:
                '초기 버전은 캘린더 API 없이 수동 입력으로 검증하고, 이후 Google/Apple Calendar 연동을 붙일 수 있게 분리합니다.',
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth >= 760;
              final schedule = AvailabilityMatrix(
                participants: participants,
                onToggle: onToggle,
              );
              final brief = const MeetingBrief();
              if (!isWide) {
                return Column(
                  children: [brief, const SizedBox(height: 16), schedule],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 280, child: brief),
                  const SizedBox(width: 18),
                  Expanded(child: schedule),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class MeetingBrief extends StatelessWidget {
  const MeetingBrief({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: const [
        InfoRow(
          icon: Icons.edit_calendar_rounded,
          title: '약속 이름',
          value: '팀플 회의',
        ),
        SizedBox(height: 10),
        InfoRow(icon: Icons.timer_rounded, title: '필요 시간', value: '1시간'),
        SizedBox(height: 10),
        InfoRow(icon: Icons.ios_share_rounded, title: '공유 방식', value: '링크 하나'),
      ],
    );
  }
}

class AvailabilityMatrix extends StatelessWidget {
  const AvailabilityMatrix({
    required this.participants,
    required this.onToggle,
    super.key,
  });

  final List<Participant> participants;
  final void Function(int participantIndex, String slotId) onToggle;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var index = 0; index < participants.length; index++) ...[
          ParticipantAvailabilityRow(
            participant: participants[index],
            participantIndex: index,
            onToggle: onToggle,
          ),
          if (index != participants.length - 1) const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class ParticipantAvailabilityRow extends StatelessWidget {
  const ParticipantAvailabilityRow({
    required this.participant,
    required this.participantIndex,
    required this.onToggle,
    super.key,
  });

  final Participant participant;
  final int participantIndex;
  final void Function(int participantIndex, String slotId) onToggle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(18),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 620;
          final avatar = Row(
            children: [
              ParticipantAvatar(participant: participant),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: ScheduliColors.textDark,
                      ),
                    ),
                    Text(
                      '조율 가능성 ${participant.flexibility}/5',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: ScheduliColors.textGray,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
          final chips = Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final slot in timeSlots)
                FilterChip(
                  label: Text('${slot.day} ${slot.time}'),
                  selected: participant.isFree(slot.id),
                  onSelected: (_) => onToggle(participantIndex, slot.id),
                  selectedColor: ScheduliColors.lavender,
                  checkmarkColor: ScheduliColors.mainPurple,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: participant.isFree(slot.id)
                        ? ScheduliColors.deepPurple
                        : ScheduliColors.textGray,
                  ),
                  side: BorderSide(
                    color: participant.isFree(slot.id)
                        ? ScheduliColors.mainPurple.withValues(alpha: 0.22)
                        : Colors.transparent,
                  ),
                ),
            ],
          );

          if (compact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [avatar, const SizedBox(height: 10), chips],
            );
          }

          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(width: 142, child: avatar),
              Expanded(child: chips),
            ],
          );
        },
      ),
    );
  }
}

class RecommendationBoard extends StatelessWidget {
  const RecommendationBoard({
    required this.common,
    required this.planB,
    super.key,
  });

  final List<Recommendation> common;
  final List<Recommendation> planB;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 880;
        final commonPanel = RecommendationColumn(
          eyebrow: 'BEST',
          title: '모두 가능한 시간',
          emptyTitle: '아직 모두 가능한 시간이 없어요',
          emptySubtitle: '참가자 가능 시간을 조정하면 자동으로 다시 계산됩니다.',
          recommendations: common,
        );
        final planBPanel = RecommendationColumn(
          eyebrow: 'PLAN B',
          title: '한 명만 조율하면 가능',
          emptyTitle: '플랜 B 후보가 없어요',
          emptySubtitle: '두 명 이상이 겹치는 시간은 MVP에서 낮은 순위로 둡니다.',
          recommendations: planB,
        );

        if (!isWide) {
          return Column(
            children: [commonPanel, const SizedBox(height: 18), planBPanel],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: commonPanel),
            const SizedBox(width: 18),
            Expanded(child: planBPanel),
          ],
        );
      },
    );
  }
}

class RecommendationColumn extends StatelessWidget {
  const RecommendationColumn({
    required this.eyebrow,
    required this.title,
    required this.emptyTitle,
    required this.emptySubtitle,
    required this.recommendations,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String emptyTitle;
  final String emptySubtitle;
  final List<Recommendation> recommendations;

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            eyebrow: eyebrow,
            title: title,
            subtitle: '스캐줄리가 입력된 가능 시간을 교집합으로 계산합니다.',
          ),
          const SizedBox(height: 16),
          if (recommendations.isEmpty)
            EmptyStateCard(title: emptyTitle, subtitle: emptySubtitle)
          else
            for (var index = 0; index < recommendations.take(3).length; index++)
              Padding(
                padding: EdgeInsets.only(top: index == 0 ? 0 : 12),
                child: RecommendationCard(
                  recommendation: recommendations[index],
                ),
              ),
        ],
      ),
    );
  }
}

class RecommendationCard extends StatelessWidget {
  const RecommendationCard({
    required this.recommendation,
    this.compact = false,
    super.key,
  });

  final Recommendation recommendation;
  final bool compact;

  bool get isPlanB => recommendation.type == RecommendationType.planB;

  @override
  Widget build(BuildContext context) {
    final accent = isPlanB
        ? ScheduliColors.mainPurple
        : ScheduliColors.mintPoint;
    final title = isPlanB
        ? '${recommendation.unavailable.first.name}님만 조율하면 가능'
        : '모두 가능';
    final subtitle = isPlanB
        ? '성사 가능성 ${recommendation.score}% · ${recommendation.slot.note}'
        : '추천 점수 ${recommendation.score}% · 바로 확정 가능';

    return Container(
      padding: EdgeInsets.all(compact ? 14 : 16),
      decoration: BoxDecoration(
        color: isPlanB ? ScheduliColors.softPurple : const Color(0xFFEFFDF9),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: accent.withValues(alpha: 0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: compact ? 38 : 44,
            height: compact ? 38 : 44,
            decoration: BoxDecoration(
              color: accent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(
              isPlanB ? Icons.tune_rounded : Icons.check_rounded,
              color: Colors.white,
              size: compact ? 20 : 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: compact ? 14 : 16,
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${recommendation.slot.day} ${recommendation.slot.time} · ${recommendation.slot.period}',
                  style: TextStyle(
                    fontSize: compact ? 18 : 21,
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.deepPurple,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: compact ? 12 : 13,
                    height: 1.35,
                    fontWeight: FontWeight.w700,
                    color: ScheduliColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class WebReadyPanel extends StatelessWidget {
  const WebReadyPanel({super.key});

  @override
  Widget build(BuildContext context) {
    return SurfaceCard(
      background: ScheduliColors.deepPurple,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 760;
          final copy = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionEyebrow(
                label: 'FLUTTER WEB',
                foreground: Colors.white70,
              ),
              const SizedBox(height: 10),
              Text(
                '앱으로 만들고, 웹으로 바로 공유합니다.',
                style: Theme.of(
                  context,
                ).textTheme.headlineMedium?.copyWith(color: Colors.white),
              ),
              const SizedBox(height: 10),
              const Text(
                '모바일은 한 화면 한 작업, 웹은 좌우 패널로 확장합니다. 지금 MVP는 Flutter Web에서 먼저 검증하고 iOS/Android로 이어갈 수 있습니다.',
                style: TextStyle(
                  fontSize: 15,
                  height: 1.55,
                  color: Colors.white70,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          );
          final steps = const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              DarkStepChip(
                icon: Icons.phone_iphone_rounded,
                label: 'Mobile UI',
              ),
              DarkStepChip(icon: Icons.web_rounded, label: 'Flutter Web'),
              DarkStepChip(
                icon: Icons.calendar_month_rounded,
                label: 'Calendar API later',
              ),
              DarkStepChip(
                icon: Icons.rocket_launch_rounded,
                label: 'MVP first',
              ),
            ],
          );
          if (!isWide) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [copy, const SizedBox(height: 18), steps],
            );
          }
          return Row(
            children: [
              Expanded(child: copy),
              const SizedBox(width: 24),
              Expanded(child: steps),
            ],
          );
        },
      ),
    );
  }
}

class MiniCalendar extends StatelessWidget {
  const MiniCalendar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '이번 주 후보',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: ScheduliColors.textDark,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final slot in timeSlots)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Container(
                      height: 58,
                      decoration: BoxDecoration(
                        color: slot.id == 'mon-18'
                            ? ScheduliColors.mainPurple
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            slot.day,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                              color: slot.id == 'mon-18'
                                  ? Colors.white
                                  : ScheduliColors.textGray,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            slot.time.split(':').first,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                              color: slot.id == 'mon-18'
                                  ? Colors.white
                                  : ScheduliColors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class SurfaceCard extends StatelessWidget {
  const SurfaceCard({
    required this.child,
    this.background = Colors.white,
    super.key,
  });

  final Widget child;
  final Color background;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(24),
        border: background == Colors.white
            ? Border.all(color: ScheduliColors.lavender)
            : null,
        boxShadow: background == Colors.white
            ? const [
                BoxShadow(
                  color: Color(0x12000000),
                  offset: Offset(0, 16),
                  blurRadius: 38,
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

class SectionHeader extends StatelessWidget {
  const SectionHeader({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String eyebrow;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionEyebrow(label: eyebrow),
        const SizedBox(height: 8),
        Text(title, style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 6),
        Text(subtitle, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }
}

class SectionEyebrow extends StatelessWidget {
  const SectionEyebrow({
    required this.label,
    this.foreground = ScheduliColors.mainPurple,
    super.key,
  });

  final String label;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w900,
        letterSpacing: 0,
        color: foreground,
      ),
    );
  }
}

class StatusChip extends StatelessWidget {
  const StatusChip({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: ScheduliColors.mainPurple),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w900,
              color: ScheduliColors.deepPurple,
            ),
          ),
        ],
      ),
    );
  }
}

class DarkStepChip extends StatelessWidget {
  const DarkStepChip({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: ScheduliColors.mintPoint),
          const SizedBox(width: 7),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class MetricTile extends StatelessWidget {
  const MetricTile({
    required this.value,
    required this.label,
    required this.icon,
    super.key,
  });

  final String value;
  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 152,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: ScheduliColors.lavender),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: ScheduliColors.mainPurple, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w900,
              color: ScheduliColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              color: ScheduliColors.textGray,
            ),
          ),
        ],
      ),
    );
  }
}

class InfoRow extends StatelessWidget {
  const InfoRow({
    required this.icon,
    required this.title,
    required this.value,
    super.key,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: ScheduliColors.mainPurple),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: ScheduliColors.textGray,
                  ),
                ),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.textDark,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ParticipantStack extends StatelessWidget {
  const ParticipantStack({required this.participants, super.key});

  final List<Participant> participants;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 36,
      child: Stack(
        children: [
          for (var index = 0; index < participants.length; index++)
            Positioned(
              left: index * 20,
              child: ParticipantAvatar(participant: participants[index]),
            ),
        ],
      ),
    );
  }
}

class ParticipantAvatar extends StatelessWidget {
  const ParticipantAvatar({required this.participant, super.key});

  final Participant participant;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: participant.color,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white, width: 2),
      ),
      child: Text(
        participant.initials,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}

class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    required this.title,
    required this.subtitle,
    super.key,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: ScheduliColors.mainPurple,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.textDark,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 13,
                    color: ScheduliColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class EmptyPreviewCard extends StatelessWidget {
  const EmptyPreviewCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    super.key,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: ScheduliColors.softPurple,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Icon(icon, color: ScheduliColors.mainPurple),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    color: ScheduliColors.textDark,
                  ),
                ),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: ScheduliColors.textGray,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ScheduliColors {
  static const mainPurple = Color(0xFF7C3AED);
  static const deepPurple = Color(0xFF4C1D95);
  static const softPurple = Color(0xFFF5F3FF);
  static const lavender = Color(0xFFEDE9FE);
  static const mintPoint = Color(0xFF2DD4BF);
  static const textDark = Color(0xFF171717);
  static const textGray = Color(0xFF6B7280);
  static const background = Color(0xFFFBFAFF);
}

enum RecommendationType { everyone, planB }

class TimeSlot {
  const TimeSlot({
    required this.id,
    required this.day,
    required this.time,
    required this.period,
    required this.note,
    required this.weight,
  });

  final String id;
  final String day;
  final String time;
  final String period;
  final String note;
  final int weight;
}

class Participant {
  Participant({
    required this.name,
    required this.initials,
    required this.color,
    required this.availability,
    required this.flexibility,
  });

  final String name;
  final String initials;
  final Color color;
  final Map<String, bool> availability;
  final int flexibility;

  bool isFree(String slotId) => availability[slotId] ?? false;
}

class Recommendation {
  const Recommendation({
    required this.slot,
    required this.type,
    required this.unavailable,
    required this.score,
  });

  final TimeSlot slot;
  final RecommendationType type;
  final List<Participant> unavailable;
  final int score;
}

const timeSlots = [
  TimeSlot(
    id: 'mon-18',
    day: '월',
    time: '18:00',
    period: '저녁',
    note: '식사와 회의 모두 무난한 시간',
    weight: 7,
  ),
  TimeSlot(
    id: 'tue-17',
    day: '화',
    time: '17:00',
    period: '수업 직후',
    note: '캠퍼스 근처 이동이 쉬운 시간',
    weight: 4,
  ),
  TimeSlot(
    id: 'wed-20',
    day: '수',
    time: '20:00',
    period: '늦은 저녁',
    note: '스터디룸 예약과 잘 맞는 시간',
    weight: 5,
  ),
  TimeSlot(
    id: 'thu-19',
    day: '목',
    time: '19:00',
    period: '저녁',
    note: '밥약 전환 가능성이 높은 시간',
    weight: 6,
  ),
  TimeSlot(
    id: 'fri-16',
    day: '금',
    time: '16:00',
    period: '오후',
    note: '주말 전 가볍게 만나기 좋은 시간',
    weight: 3,
  ),
];

final seedParticipants = [
  Participant(
    name: '나',
    initials: '나',
    color: ScheduliColors.mainPurple,
    flexibility: 5,
    availability: {
      'mon-18': true,
      'tue-17': true,
      'wed-20': true,
      'thu-19': true,
      'fri-16': false,
    },
  ),
  Participant(
    name: '민지',
    initials: '민',
    color: const Color(0xFFDB2777),
    flexibility: 4,
    availability: {
      'mon-18': true,
      'tue-17': false,
      'wed-20': true,
      'thu-19': true,
      'fri-16': false,
    },
  ),
  Participant(
    name: '준호',
    initials: '준',
    color: const Color(0xFF2563EB),
    flexibility: 3,
    availability: {
      'mon-18': true,
      'tue-17': true,
      'wed-20': false,
      'thu-19': true,
      'fri-16': true,
    },
  ),
  Participant(
    name: '서연',
    initials: '서',
    color: const Color(0xFF0F766E),
    flexibility: 4,
    availability: {
      'mon-18': true,
      'tue-17': true,
      'wed-20': true,
      'thu-19': false,
      'fri-16': true,
    },
  ),
];
