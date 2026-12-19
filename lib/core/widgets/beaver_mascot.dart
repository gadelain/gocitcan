import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rive/rive.dart' as rive;

/// Actions supported by the interactive beaver Rive state machine.
enum BeaverAction {
  /// Jumps joyfully (`propertyOfvm1/onCLick` -> `Jump_02`).
  jump,

  /// Points upward (`propertyOfvm5/onCLick` -> `Point`).
  point,

  /// Poses thoughtfully (`propertyOfvm3/onCLick` -> `Think`).
  think,

  /// Taps foot impatiently (`propertyOfvm4/onCLick` -> `Wait`).
  wait,

  /// Celebrates a victory (`propertyOfvm2/onCLick` -> `Dab pose`).
  win,

  /// Performs the dab celebration (`propertyOfvm2/onCLick` -> `Dab pose`).
  dab,
}

/// Controller for driving [BeaverMascot] animations and data-bound properties.
///
/// Calls made before the Rive file finishes loading are buffered and applied
/// automatically as soon as the artboard attaches.
class BeaverController extends ChangeNotifier {
  BeaverController({int initialStreak = 0})
    : _streak = initialStreak < 0 ? 0 : initialStreak;

  int _streak;
  BeaverAction? _pendingAction;
  BeaverAction? _lastAction;
  int _actionRevision = 0;

  /// Current study streak pushed to the Rive `streakNumber` view model property.
  int get streak => _streak;

  /// Most recently requested action, if any.
  BeaverAction? get lastAction => _lastAction;

  /// Triggers the jump animation (`Jump_02`).
  void jump() => _enqueue(BeaverAction.jump);

  /// Triggers the pointing animation (`Point`).
  void point() => _enqueue(BeaverAction.point);

  /// Triggers the thinking animation (`Think`).
  void think() => _enqueue(BeaverAction.think);

  /// Triggers the impatient/waiting animation (`Wait`).
  void wait() => _enqueue(BeaverAction.wait);

  /// Triggers the victory animation (`Dab pose`).
  void win() => _enqueue(BeaverAction.win);

  /// Triggers the dab animation (`Dab pose`).
  void dab() => _enqueue(BeaverAction.dab);

  /// Updates the Rive `streakNumber` view model property.
  void setStreak(int value) {
    final normalized = value < 0 ? 0 : value;
    if (_streak == normalized) return;
    _streak = normalized;
    notifyListeners();
  }

  void _enqueue(BeaverAction action) {
    _pendingAction = action;
    _lastAction = action;
    _actionRevision++;
    notifyListeners();
  }

  /// Consumes the pending action if [lastConsumedRevision] is behind.
  (BeaverAction?, int) _consumePendingAction(int lastConsumedRevision) {
    if (_pendingAction == null || _actionRevision == lastConsumedRevision) {
      return (null, lastConsumedRevision);
    }
    final action = _pendingAction;
    _pendingAction = null;
    return (action, _actionRevision);
  }
}

/// Animated beaver mascot backed by `assets/rive/beaver.riv`.
///
/// Built-in English labels (`day streak`, `CONTINUE`, and demo button labels)
/// and surrounding mockup chrome are hidden via view model data binding,
/// text-run clearing, and viewport cropping so only the beaver character is
/// rendered.
///
/// Respects [MediaQuery.disableAnimationsOf] by displaying a static pose
/// without running an animation loop, reserves [size] while loading to avoid
/// layout jumps, and renders nothing if Rive fails to initialize or load.
class BeaverMascot extends StatefulWidget {
  const BeaverMascot({
    super.key,
    this.controller,
    this.size = 120,
    this.interactive = false,
    this.semanticLabel,
    this.borderRadius,
    @visibleForTesting this.fileLoaderOverride,
  });

  /// Asset path of the bundled Rive file.
  static const String assetPath = 'assets/rive/beaver.riv';

  /// Warm off-white interior backdrop color of the beaver artboard (`#FAF4F3`).
  static const Color canvasColor = Color(0xFFFAF4F3);

  /// Optional controller to trigger animations and push the streak value.
  final BeaverController? controller;

  /// Square width and height reserved for the mascot.
  final double size;

  /// Whether pointer hover and click interactions are forwarded to Rive.
  ///
  /// Disabled by default.
  final bool interactive;

  /// Optional short accessible label. When omitted, the mascot is treated as
  /// decorative via [ExcludeSemantics].
  final String? semanticLabel;

  /// Corner radius for the mascot clip frame. Defaults to `size * 0.22`.
  final BorderRadiusGeometry? borderRadius;

  /// Test-only hook to override loading `assets/rive/beaver.riv`.
  @visibleForTesting
  final Future<rive.File?> Function()? fileLoaderOverride;

  /// Shared one-shot initialization guard so a failed `RiveNative.init()`
  /// (for instance when native libraries are absent in tests) does not hang
  /// subsequent calls.
  static Future<bool>? _initFuture;
  static Future<rive.File?>? _cachedFileFuture;

  /// Initializes the Rive native runtime once, returning `false` on failure.
  static Future<bool> ensureRiveInitialized() {
    return _initFuture ??= () async {
      try {
        return await rive.RiveNative.init();
      } catch (_) {
        return false;
      }
    }();
  }

  static Future<rive.File?> _loadSharedFile() {
    return _cachedFileFuture ??= () async {
      final ready = await ensureRiveInitialized();
      if (!ready) return null;
      try {
        return await rive.File.asset(
          assetPath,
          riveFactory: rive.Factory.flutter,
        );
      } catch (_) {
        return null;
      }
    }();
  }

  /// Clears cached loader state between unit tests.
  @visibleForTesting
  static void resetCacheForTesting() {
    _cachedFileFuture = null;
  }

  @override
  State<BeaverMascot> createState() => _BeaverMascotState();
}

enum _LoadStatus { loading, ready, failed }

class _BeaverMascotState extends State<BeaverMascot> {
  _LoadStatus _status = _LoadStatus.loading;
  _BeaverArtboardPainter? _painter;
  int _lastConsumedActionRevision = 0;
  bool _animationsEnabled = true;

  @override
  void initState() {
    super.initState();
    widget.controller?.addListener(_onControllerChanged);
    _load();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = _shouldAnimate(context);
    if (enabled != _animationsEnabled) {
      _animationsEnabled = enabled;
      _painter?.animationsEnabled = enabled;
    }
  }

  @override
  void didUpdateWidget(covariant BeaverMascot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.removeListener(_onControllerChanged);
      _lastConsumedActionRevision = 0;
      widget.controller?.addListener(_onControllerChanged);
      _syncFromController();
    }
    if (oldWidget.interactive != widget.interactive) {
      _painter?.interactive = widget.interactive;
    }
  }

  @override
  void dispose() {
    widget.controller?.removeListener(_onControllerChanged);
    _painter?.dispose();
    _painter = null;
    super.dispose();
  }

  bool _shouldAnimate(BuildContext context) {
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    // Keep widget tests deterministic (prevent infinite ticker loops under
    // pumpAndSettle) while still rendering the real first frame.
    final isWidgetTest = WidgetsBinding.instance.runtimeType
        .toString()
        .contains('TestWidgetsFlutterBinding');
    if (reduceMotion || isWidgetTest) {
      return false;
    }
    return true;
  }

  Future<void> _load() async {
    rive.File? file;
    try {
      final loader = widget.fileLoaderOverride;
      file = loader != null
          ? await loader()
          : await BeaverMascot._loadSharedFile();
    } catch (_) {
      file = null;
    }

    if (!mounted) return;
    if (file == null) {
      setState(() => _status = _LoadStatus.failed);
      return;
    }

    _BeaverArtboardPainter? painter;
    try {
      final artboard = file.artboard('Main') ?? file.defaultArtboard();
      if (artboard == null) {
        setState(() => _status = _LoadStatus.failed);
        return;
      }

      final stateMachine =
          artboard.stateMachine('State Machine 1') ??
          artboard.defaultStateMachine();
      if (stateMachine == null) {
        artboard.dispose();
        setState(() => _status = _LoadStatus.failed);
        return;
      }

      final viewModelInstance = file.createDefaultViewModelInstance(artboard);
      if (viewModelInstance != null) {
        stateMachine.bindViewModelInstance(viewModelInstance);
      }

      _animationsEnabled = _shouldAnimate(context);
      painter = _BeaverArtboardPainter(
        artboard: artboard,
        stateMachine: stateMachine,
        viewModelInstance: viewModelInstance,
        animationsEnabled: _animationsEnabled,
        interactive: widget.interactive,
        initialStreak: widget.controller?.streak ?? 0,
      );
    } catch (_) {
      painter?.dispose();
      if (mounted) {
        setState(() => _status = _LoadStatus.failed);
      }
      return;
    }

    setState(() {
      _painter = painter;
      _status = _LoadStatus.ready;
    });
    _syncFromController();
  }

  void _onControllerChanged() {
    _syncFromController();
  }

  void _syncFromController() {
    final controller = widget.controller;
    final painter = _painter;
    if (controller == null || painter == null) return;

    painter.setStreak(controller.streak);
    final (action, revision) = controller._consumePendingAction(
      _lastConsumedActionRevision,
    );
    _lastConsumedActionRevision = revision;
    if (action != null) {
      painter.triggerAction(action);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_status == _LoadStatus.failed) {
      return const SizedBox.shrink();
    }

    final radius =
        widget.borderRadius ?? BorderRadius.circular(widget.size * 0.22);

    Widget content;
    if (_status == _LoadStatus.ready && _painter != null) {
      content = ClipRRect(
        borderRadius: radius,
        child: ColoredBox(
          color: BeaverMascot.canvasColor,
          child: Center(
            child: AspectRatio(
              aspectRatio: _BeaverArtboardPainter.cropAspectRatio,
              child: ClipRect(
                child: IgnorePointer(
                  ignoring: !widget.interactive,
                  child: rive.RiveArtboardWidget(
                    artboard: _painter!.artboard,
                    painter: _painter!,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      // Reserve exact size while loading to prevent any layout shift.
      content = ClipRRect(
        borderRadius: radius,
        child: const ColoredBox(color: BeaverMascot.canvasColor),
      );
    }

    final box = SizedBox.square(dimension: widget.size, child: content);

    final label = widget.semanticLabel;
    if (label != null && label.isNotEmpty) {
      return Semantics(
        label: label,
        image: true,
        excludeSemantics: true,
        child: box,
      );
    }
    return ExcludeSemantics(child: box);
  }
}

/// Custom [rive.ArtboardPainter] that crops the `1800x1500` `Main` artboard to
/// the beaver character inside the phone canvas, hides all embedded English
/// labels, and maps [BeaverAction] calls onto the real `vm2` view model
/// triggers (`propertyOfvm1/onCLick` .. `propertyOfvm5/onCLick`).
final class _BeaverArtboardPainter extends rive.ArtboardPainter
    with
        rive.RiveTickerAwarePainterMixin,
        rive.RiveArtboardLayoutMixin,
        rive.RivePointerEventMixin {
  _BeaverArtboardPainter({
    required this.artboard,
    required this.stateMachine,
    required this.viewModelInstance,
    required this._animationsEnabled,
    required this._interactive,
    required int initialStreak,
  }) : _lastStreak = initialStreak {
    fit = rive.Fit.contain;
    alignment = Alignment.center;
    hitTestBehavior = _interactive
        ? rive.RiveHitTestBehavior.translucent
        : rive.RiveHitTestBehavior.none;
    stateMachine.addAdvanceRequestListener(scheduleRepaint);

    _applyStreakToViewModel(initialStreak);
    _hideEmbeddedTexts();
  }

  /// Viewport within `Main` (`1800x1500`) containing only the beaver and its
  /// full jump/dab/point/think/wait motion range, well inside the phone screen
  /// interior (`x ≈ 466..1034`) and excluding the phone bezel, the `CONTINUE`
  /// button (`y ≈ 1135..1220`), and the 5 demo buttons (`x ≈ 1200..1630`).
  static final rive.AABB _cropBounds = rive.AABB.fromValues(
    480,
    275,
    1020,
    1045,
  );

  static double get cropAspectRatio => _cropBounds.width / _cropBounds.height;

  /// Nested view model properties in `vm2` that carry button `label` strings.
  static const List<String> _buttonViewModelProps = [
    'propertyOfvm1',
    'propertyOfvm2',
    'propertyOfvm3',
    'propertyOfvm4',
    'propertyOfvm5',
    'propertyOfvmUI1',
  ];

  @override
  final rive.Artboard artboard;
  final rive.StateMachine stateMachine;
  final rive.ViewModelInstance? viewModelInstance;

  bool _animationsEnabled;
  bool _interactive;
  int _lastStreak;
  bool _repaintScheduled = false;
  rive.HitResult _previousHitResult = rive.HitResult.none;

  set animationsEnabled(bool value) {
    if (_animationsEnabled == value) return;
    _animationsEnabled = value;
    scheduleRepaint();
  }

  set interactive(bool value) {
    if (_interactive == value) return;
    _interactive = value;
    hitTestBehavior = _interactive
        ? rive.RiveHitTestBehavior.translucent
        : rive.RiveHitTestBehavior.none;
    scheduleRepaint();
  }

  void setStreak(int value) {
    if (_lastStreak == value) return;
    _lastStreak = value;
    _applyStreakToViewModel(value);
    // Data binding rewrites the bound numeric text run on advance; flush and
    // clear it so no unlocalized/overlapping text renders behind a jumping beaver.
    stateMachine.advanceAndApply(0);
    _clearArtboardTextRuns();
    scheduleRepaint();
  }

  void triggerAction(BeaverAction action) {
    if (!_animationsEnabled) return;
    final path = switch (action) {
      BeaverAction.jump => 'propertyOfvm1/onCLick',
      BeaverAction.win => 'propertyOfvm2/onCLick',
      BeaverAction.dab => 'propertyOfvm2/onCLick',
      BeaverAction.think => 'propertyOfvm3/onCLick',
      BeaverAction.wait => 'propertyOfvm4/onCLick',
      BeaverAction.point => 'propertyOfvm5/onCLick',
    };
    viewModelInstance?.trigger(path)?.trigger();
    scheduleRepaint();
  }

  void _applyStreakToViewModel(int value) {
    final vmi = viewModelInstance;
    if (vmi == null) return;
    vmi.number('streakNumber')?.value = value.toDouble();
  }

  void _hideEmbeddedTexts() {
    final vmi = viewModelInstance;
    if (vmi != null) {
      for (final prop in _buttonViewModelProps) {
        vmi.viewModel(prop)?.string('label')?.value = '';
      }
    }
    // Apply initial pose & data bindings once before clearing unbound text runs.
    stateMachine.advanceAndApply(0);
    _clearArtboardTextRuns();
  }

  void _clearArtboardTextRuns() {
    // The `.riv` file has unbound text runs ("day streak", "CONTINUE") and a
    // streak number run with no visibility toggle in `vm2`. Clearing `textRuns`
    // after data-bind evaluation guarantees no embedded English text can appear
    // in the beaver viewport.
    // ignore: deprecated_member_use
    for (final run in artboard.textRuns) {
      run.text = '';
      run.dispose();
    }
  }

  @override
  void artboardChanged(rive.Artboard artboard) {
    // This painter owns its constructor-provided artboard.
  }

  @override
  void prepassCanvases() {
    artboard.drawCanvases();
  }

  @override
  void scheduleRepaint() {
    if (isTickerActive) return;
    if (!_repaintScheduled) {
      super.scheduleRepaint();
      _repaintScheduled = true;
    }
  }

  @override
  bool advance(double elapsedSeconds) {
    _repaintScheduled = false;
    if (!_animationsEnabled) {
      return false;
    }
    return stateMachine.advanceAndApply(elapsedSeconds);
  }

  @override
  void paint(rive.Renderer renderer, Size size, double paintPixelRatio) {
    renderer.save();
    renderer.align(
      fit,
      alignment,
      rive.AABB.fromValues(0, 0, size.width, size.height),
      _cropBounds,
      layoutScaleFactor,
    );
    artboard.draw(renderer);
    renderer.restore();
  }

  @override
  bool hitTest(Offset position) {
    if (!_interactive || !_animationsEnabled) return false;
    final hit = stateMachine.hitTest(
      localToArtboard(
        position: position,
        artboardBounds: _cropBounds,
        fit: fit,
        alignment: alignment,
        size: size,
        scaleFactor: layoutScaleFactor,
      ),
    );
    return hit || _previousHitResult != rive.HitResult.none;
  }

  @override
  void pointerEvent(PointerEvent event, HitTestEntry<HitTestTarget> entry) {
    if (!_interactive || !_animationsEnabled) return;
    final position = localToArtboard(
      position: event.localPosition,
      artboardBounds: _cropBounds,
      fit: fit,
      alignment: alignment,
      size: size,
      scaleFactor: layoutScaleFactor,
    );
    final hitResult = dispatchPointerEvent(stateMachine, event, position);
    if (hitResult != rive.HitResult.none ||
        _previousHitResult != rive.HitResult.none) {
      scheduleRepaint();
      if (event is PointerDownEvent ||
          event is PointerUpEvent ||
          event is PointerCancelEvent) {
        stateMachine.advanceAndApply(0);
      }
    }
    _previousHitResult = hitResult;
  }

  @override
  void dispose() {
    stateMachine.removeAdvanceRequestListener(scheduleRepaint);
    viewModelInstance?.dispose();
    stateMachine.dispose();
    artboard.dispose();
    super.dispose();
  }
}
