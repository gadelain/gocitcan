import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/feedback/feedback_service.dart';
import '../../core/settings/settings_provider.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/beaver_mascot.dart';
import '../../core/widgets/beaver_porthole.dart';
import '../../l10n/app_localizations.dart';
import 'practice_quiz_screen.dart';

/// Retourne vrai lorsque la série de bonnes réponses atteint un palier de
/// célébration (`3`, `5`, `10`, `15`, `20`…) déclenchant `dab()`.
bool isPracticeDabMilestone(int streak) {
  return streak == 3 || (streak >= 5 && streak % 5 == 0);
}

/// Retourne vrai lorsque l'utilisateur est « en série » : 3 bonnes réponses
/// d'affilée ou plus. Seuil commun à la pastille `×N`, à la barre de
/// progression et à la bulle du castor, qui passent alors au doré.
bool isPracticeStreakActive(int streak) => streak >= 3;

/// Constructeur compatible [PracticeMascotBuilder] pour brancher [PracticeBeaver]
/// dans le routeur de l'application.
Widget buildPracticeBeaver(
  BuildContext context,
  int streak,
  Stream<PracticeAnswerEvent> events,
) {
  return PracticeBeaver(streak: streak, events: events);
}

/// Castor narrateur placé au-dessus de l'énoncé dans [PracticeQuizScreen] :
/// un hublot non interactif suivi d'une bulle dont le message suit la série
/// (bonne réponse, palier, erreur, série perdue, erreurs répétées).
///
/// Écoute le flux [PracticeAnswerEvent] pour déclencher `jump()`, `dab()`,
/// `point()`, ainsi que les minuteurs d'inactivité (`think()` après ~10 s puis
/// `wait()` après ~10 s supplémentaires). Reste statique sans minuteur lorsque
/// les animations sont désactivées.
class PracticeBeaver extends ConsumerStatefulWidget {
  const PracticeBeaver({
    super.key,
    required this.streak,
    required this.events,
    this.size,
    this.semanticLabel,
    @visibleForTesting this.controller,
  });

  final int streak;
  final Stream<PracticeAnswerEvent> events;

  /// Diamètre du hublot. Par défaut : 44 px sur les petits écrans (< 360 px)
  /// et 50 px sinon.
  final double? size;

  final String? semanticLabel;

  @visibleForTesting
  final BeaverController? controller;

  /// Délai d'inactivité avant `think()`.
  static const Duration thinkDelay = Duration(seconds: 10);

  /// Délai supplémentaire après `think()` avant `wait()`.
  static const Duration waitDelay = Duration(seconds: 10);

  @override
  ConsumerState<PracticeBeaver> createState() => _PracticeBeaverState();
}

class _PracticeBeaverState extends ConsumerState<PracticeBeaver> {
  static final Expando<_PracticeBeaverState> _activeControllerOwner =
      Expando<_PracticeBeaverState>('PracticeBeaverOwner');

  BeaverController? _ownedController;
  StreamSubscription<PracticeAnswerEvent>? _subscription;
  Timer? _thinkTimer;
  Timer? _waitTimer;

  late int _currentStreak;
  bool _streakSyncedFromWidget = false;
  bool _isIdle = true;
  bool _effectiveAnimate = false;
  bool _initialized = false;

  _BeaverMood _mood = _BeaverMood.idle;
  int _moodStreak = 0;
  int _consecutiveWrong = 0;

  BeaverController get _controller =>
      widget.controller ??
      (_ownedController ??= BeaverController(initialStreak: _currentStreak));

  bool get _isCurrentOwner =>
      widget.controller == null ||
      _activeControllerOwner[widget.controller!] == this;

  @override
  void initState() {
    super.initState();
    _currentStreak = widget.streak < 0 ? 0 : widget.streak;
    if (widget.controller != null) {
      _activeControllerOwner[widget.controller!] = this;
      widget.controller!.setStreak(_currentStreak);
    } else {
      _ownedController = BeaverController(initialStreak: _currentStreak);
    }
    _subscription = widget.events.listen(_handleEvent);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final animationsSetting = ref.read(settingsProvider).animationsEnabled;
    final active = animationsActive(context, settingEnabled: animationsSetting);
    _syncAnimationsActive(active, forceInit: !_initialized);
    _initialized = true;
  }

  @override
  void didUpdateWidget(covariant PracticeBeaver oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.controller != widget.controller) {
      if (oldWidget.controller != null &&
          _activeControllerOwner[oldWidget.controller!] == this) {
        _activeControllerOwner[oldWidget.controller!] = null;
      }
      if (widget.controller != null) {
        _ownedController?.dispose();
        _ownedController = null;
        _activeControllerOwner[widget.controller!] = this;
        widget.controller!.setStreak(_currentStreak);
      } else {
        _ownedController ??= BeaverController(initialStreak: _currentStreak);
      }
    }

    if (oldWidget.events != widget.events) {
      _subscription?.cancel();
      _subscription = widget.events.listen(_handleEvent);
    }

    if (widget.streak != oldWidget.streak && _isCurrentOwner) {
      final normalized = widget.streak < 0 ? 0 : widget.streak;
      if (normalized != _currentStreak) {
        _currentStreak = normalized;
        _streakSyncedFromWidget = true;
        _controller.setStreak(_currentStreak);
      }
    }
  }

  void _syncAnimationsActive(bool active, {bool forceInit = false}) {
    if (!forceInit && active == _effectiveAnimate) return;
    _effectiveAnimate = active;
    if (!_effectiveAnimate) {
      _cancelTimers();
    } else if (_isIdle && _isCurrentOwner) {
      _startIdleTimers();
    }
  }

  void _handleEvent(PracticeAnswerEvent event) {
    if (!_isCurrentOwner) {
      _cancelTimers();
      return;
    }

    // Annule systématiquement les minuteurs d'inactivité à chaque événement.
    _cancelTimers();

    switch (event) {
      case PracticeAnswerEvent.idle:
        _isIdle = true;
        _setMood(_BeaverMood.idle, _moodStreak);
        if (_effectiveAnimate) {
          _startIdleTimers();
        }
      case PracticeAnswerEvent.tap:
        _isIdle = false;
      case PracticeAnswerEvent.correct:
        _isIdle = false;
        if (_streakSyncedFromWidget) {
          _streakSyncedFromWidget = false;
        } else {
          _currentStreak += 1;
        }
        _controller.setStreak(_currentStreak);
        _consecutiveWrong = 0;
        _setMood(
          isPracticeDabMilestone(_currentStreak)
              ? _BeaverMood.milestone
              : _BeaverMood.correct,
          _currentStreak,
        );
        if (_effectiveAnimate) {
          if (isPracticeDabMilestone(_currentStreak)) {
            _controller.dab();
          } else {
            _controller.jump();
          }
        }
      case PracticeAnswerEvent.wrong:
        _isIdle = false;
        _streakSyncedFromWidget = false;
        final lostStreak = _currentStreak;
        _consecutiveWrong += 1;
        _setMood(
          lostStreak >= 3
              ? _BeaverMood.streakLost
              : _consecutiveWrong >= 2
              ? _BeaverMood.wrongAgain
              : _BeaverMood.wrong,
          lostStreak,
        );
        _currentStreak = 0;
        _controller.setStreak(0);
        if (_effectiveAnimate) {
          _controller.point();
        }
    }
  }

  void _setMood(_BeaverMood mood, int streak) {
    if (!mounted || (mood == _mood && streak == _moodStreak)) return;
    setState(() {
      _mood = mood;
      _moodStreak = streak;
    });
  }

  ({_BubbleTone tone, String? title, String body}) _message(
    AppLocalizations l10n,
    PracticeNarration? narration,
  ) {
    final number = narration?.questionNumber ?? 0;
    switch (_mood) {
      case _BeaverMood.idle:
        // Pendant une série (3 bonnes réponses d'affilée ou plus), la bulle
        // d'attente reste dorée jusqu'à la prochaine erreur.
        final idleTone = isPracticeStreakActive(_currentStreak)
            ? _BubbleTone.milestone
            : _BubbleTone.neutral;
        if (narration == null) {
          return (tone: idleTone, title: null, body: l10n.practiceBeaverIdle2);
        }
        if (narration.isFirst) {
          return (
            tone: idleTone,
            title: null,
            body: l10n.practiceBeaverStart(narration.totalQuestions),
          );
        }
        if (narration.isLast) {
          return (tone: idleTone, title: null, body: l10n.practiceBeaverLast);
        }
        return (
          tone: idleTone,
          title: null,
          body: number.isEven
              ? l10n.practiceBeaverIdle1(number, narration.totalQuestions)
              : l10n.practiceBeaverIdle2,
        );
      case _BeaverMood.correct:
        final titles = [
          l10n.practiceFeedbackGreat1,
          l10n.practiceFeedbackGreat2,
          l10n.practiceFeedbackGreat3,
          l10n.practiceFeedbackGreat4,
          l10n.practiceFeedbackGreat5,
        ];
        return (
          tone: _BubbleTone.success,
          title: titles[number % titles.length],
          body: _moodStreak >= 2
              ? l10n.practiceBeaverStreakBody(_moodStreak)
              : '',
        );
      case _BeaverMood.milestone:
        return (
          tone: _BubbleTone.milestone,
          title: l10n.practiceBeaverMilestoneTitle(_moodStreak),
          body: l10n.practiceBeaverMilestoneBody,
        );
      case _BeaverMood.wrong:
        return (
          tone: _BubbleTone.error,
          title: l10n.practiceBeaverWrongTitle,
          body: l10n.practiceBeaverWrongBody,
        );
      case _BeaverMood.streakLost:
        return (
          tone: _BubbleTone.error,
          title: l10n.practiceBeaverStreakLostTitle(_moodStreak),
          body: l10n.practiceBeaverStreakLostBody,
        );
      case _BeaverMood.wrongAgain:
        return (
          tone: _BubbleTone.error,
          title: l10n.practiceBeaverWrongAgainTitle,
          body: l10n.practiceBeaverWrongAgainBody,
        );
    }
  }

  void _startIdleTimers() {
    _cancelTimers();
    if (!_effectiveAnimate || !_isCurrentOwner) return;

    _thinkTimer = Timer(PracticeBeaver.thinkDelay, () {
      if (!mounted || !_effectiveAnimate || !_isIdle || !_isCurrentOwner) {
        return;
      }
      _controller.think();
      _waitTimer = Timer(PracticeBeaver.waitDelay, () {
        if (!mounted || !_effectiveAnimate || !_isIdle || !_isCurrentOwner) {
          return;
        }
        _controller.wait();
      });
    });
  }

  void _cancelTimers() {
    _thinkTimer?.cancel();
    _thinkTimer = null;
    _waitTimer?.cancel();
    _waitTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    _subscription?.cancel();
    _subscription = null;
    if (widget.controller != null &&
        _activeControllerOwner[widget.controller!] == this) {
      _activeControllerOwner[widget.controller!] = null;
    }
    _ownedController?.dispose();
    _ownedController = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final animationsSetting = ref.watch(
      settingsProvider.select((s) => s.animationsEnabled),
    );
    final active = animationsActive(context, settingEnabled: animationsSetting);
    _syncAnimationsActive(active);

    final screenWidth = MediaQuery.sizeOf(context).width;
    final dimension = widget.size ?? (screenWidth < 360 ? 44.0 : 50.0);
    final mediaQuery = MediaQuery.of(context);
    final l10n = AppLocalizations.of(context)!;
    final message = _message(l10n, PracticeNarrationScope.maybeOf(context));

    return MediaQuery(
      data: mediaQuery.copyWith(disableAnimations: !active),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          BeaverPorthole(
            key: const Key('practice_quiz_beaver'),
            controller: _controller,
            size: dimension,
            semanticLabel: widget.semanticLabel ?? l10n.homeMascotSemantics,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: _SpeechBubble(
              tone: message.tone,
              title: message.title,
              body: message.body,
              animate: active,
            ),
          ),
        ],
      ),
    );
  }
}

enum _BeaverMood { idle, correct, milestone, wrong, streakLost, wrongAgain }

enum _BubbleTone { neutral, success, milestone, error }

/// Bulle de dialogue du castor, avec une pointe tournée vers le hublot. Le
/// bord reprend la couleur du bandeau de réponse (vert, rouge, doré). Les
/// couleurs sont interpolées lorsque le ton change ; le texte, lui, est
/// remplacé par un fondu.
class _SpeechBubble extends StatelessWidget {
  const _SpeechBubble({
    required this.tone,
    required this.title,
    required this.body,
    required this.animate,
  });

  final _BubbleTone tone;
  final String? title;
  final String body;
  final bool animate;

  static const Duration _colorDuration = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final palette = ErablePalette.of(context);
    final surface = theme.colorScheme.surface;

    final accent = switch (tone) {
      _BubbleTone.neutral => palette.tileBorder,
      _BubbleTone.success => palette.success,
      _BubbleTone.milestone => kStreakGold,
      _BubbleTone.error => palette.red,
    };
    final fill = tone == _BubbleTone.neutral
        ? surface
        : Color.alphaBlend(accent.withValues(alpha: 0.12), surface);
    final colorDuration = animate ? _colorDuration : Duration.zero;

    final text = Text.rich(
      TextSpan(
        children: [
          if (title != null)
            TextSpan(
              text: body.isEmpty ? title : '$title ',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          TextSpan(text: body),
        ],
      ),
      key: ValueKey<String>('$title|$body'),
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: theme.colorScheme.onSurface,
        height: 1.3,
      ),
    );

    final switchedText = AnimatedSwitcher(
      duration: animate ? const Duration(milliseconds: 220) : Duration.zero,
      switchInCurve: Curves.easeOutBack,
      switchOutCurve: Curves.easeIn,
      layoutBuilder: (current, previous) => Stack(
        alignment: Alignment.centerLeft,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: ScaleTransition(
          alignment: Alignment.centerLeft,
          scale: Tween<double>(begin: 0.92, end: 1).animate(animation),
          child: child,
        ),
      ),
      child: text,
    );

    return Semantics(
      key: const Key('practice_beaver_bubble'),
      container: true,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: accent),
        duration: colorDuration,
        builder: (context, accentNow, _) => TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: fill),
          duration: colorDuration,
          builder: (context, fillNow, _) {
            final border = accentNow ?? accent;
            final background = fillNow ?? fill;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  key: const Key('practice_beaver_bubble_box'),
                  margin: const EdgeInsets.only(left: 7),
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 9),
                  decoration: BoxDecoration(
                    color: background,
                    border: Border.all(color: border, width: 2),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                      bottomLeft: Radius.circular(6),
                    ),
                  ),
                  child: switchedText,
                ),
                Positioned(
                  left: 0,
                  bottom: 8,
                  child: CustomPaint(
                    size: const Size(9, 14),
                    painter: _BubbleTailPainter(
                      border: border,
                      fill: background,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BubbleTailPainter extends CustomPainter {
  const _BubbleTailPainter({required this.border, required this.fill});

  final Color border;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final outer = Path()
      ..moveTo(size.width + 1, 0)
      ..lineTo(0, size.height / 2)
      ..lineTo(size.width + 1, size.height)
      ..close();
    canvas.drawPath(outer, Paint()..color = border);
    final inner = Path()
      ..moveTo(size.width + 1, 3)
      ..lineTo(3.4, size.height / 2)
      ..lineTo(size.width + 1, size.height - 3)
      ..close();
    canvas.drawPath(inner, Paint()..color = fill);
  }

  @override
  bool shouldRepaint(_BubbleTailPainter oldDelegate) =>
      oldDelegate.border != border || oldDelegate.fill != fill;
}
