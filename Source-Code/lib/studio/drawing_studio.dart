import 'dart:convert';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';

import '../data/models.dart';
import '../data/store_scope.dart';
import '../theme/app_theme.dart';
import 'drawing_canvas.dart';

class DrawingStudio extends StatefulWidget {
  const DrawingStudio({super.key});

  @override
  State<DrawingStudio> createState() => _DrawingStudioState();
}

class _DrawingStudioState extends State<DrawingStudio> {
  static const _brushSizes = <({String label, double size})>[
    (label: 'Fine', size: 3),
    (label: 'Comfort', size: 7),
    (label: 'Bold', size: 14),
    (label: 'Marker', size: 26),
  ];

  final _boundaryKey = GlobalKey();
  final _undoStack = <List<DrawStroke>>[];
  final _redoStack = <List<DrawStroke>>[];

  List<DrawStroke> _strokes = [];
  DrawStroke? _current;
  int _revision = 0;
  int _colorIndex = 0;
  Color _customColor = const Color(0xFF2E9E8B);
  int _brushIndex = 1;
  bool _eraser = false;
  bool _showDots = true;
  bool _focusMode = false;
  late int _paperTone;

  Color get _paperColor => StudioPalette.papers[_paperTone].color;
  Color get _activeColor => _colorIndex == -1
      ? _customColor
      : StudioPalette.swatches[_colorIndex];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _paperTone = HobbyHuntScope.of(context).paperToneIndex % StudioPalette.papers.length;
  }

  void _setStateSafe(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  void _startStroke(Offset point) {
    final color = _eraser ? _paperColor : _activeColor;
    final size = _brushSizes[_brushIndex].size;
    _current = DrawStroke(
      points: [point],
      color: color,
      width: _eraser ? size * 2.4 : size,
      eraser: _eraser,
    );
    _revision++;
    _setStateSafe(() {});
  }

  void _updateStroke(Offset point) {
    _current?.points.add(point);
    _revision++;
    _setStateSafe(() {});
  }

  void _endStroke() {
    final stroke = _current;
    if (stroke == null) return;
    _pushUndo();
    _strokes = [..._strokes, stroke];
    _current = null;
    _revision++;
    _setStateSafe(() {});
  }

  void _pushUndo() {
    _undoStack.add(List.unmodifiable(_strokes));
    if (_undoStack.length > 60) _undoStack.removeAt(0);
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.isEmpty) return;
    _redoStack.add(List.unmodifiable(_strokes));
    _strokes = List.of(_undoStack.removeLast());
    _current = null;
    _revision++;
    _setStateSafe(() {});
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    _undoStack.add(List.unmodifiable(_strokes));
    _strokes = List.of(_redoStack.removeLast());
    _current = null;
    _revision++;
    _setStateSafe(() {});
  }

  Future<void> _clearPage() async {
    if (_strokes.isEmpty) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Start a fresh page?'),
        content: const Text('Your current doodle will be cleared. You can still press Undo once.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep drawing')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    _pushUndo();
    _strokes = [];
    _current = null;
    _revision++;
    _setStateSafe(() {});
  }

  Future<void> _save() async {
    final store = HobbyHuntScope.of(context);
    final boundary = _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    try {
      final image = await boundary.toImage(pixelRatio: 1.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return;
      final encoded = base64Encode(byteData.buffer.asUint8List());
      final now = DateTime.now();
      await store.addCreation(SavedCreation(
            id: '${now.microsecondsSinceEpoch}',
            hobbyId: 'drawing',
            pngBase64: encoded,
            createdAt: now,
          ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to My creations ✨')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save this drawing. Please try again.')),
        );
      }
    }
  }

  void _cyclePaper() {
    final store = HobbyHuntScope.of(context);
    store.setPaperTone((_paperTone + 1) % StudioPalette.papers.length);
    _setStateSafe(() => _paperTone = store.paperToneIndex);
  }

  Future<void> _pickCustomColor() async {
    int r = (_activeColor.r * 255).round();
    int g = (_activeColor.g * 255).round();
    int b = (_activeColor.b * 255).round();
    final picked = await showDialog<Color>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Pick your own color'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                height: 64,
                decoration: BoxDecoration(
                  color: Color.fromRGBO(r, g, b, 1),
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              _colorSlider('Red', r, (v) => setDialogState(() => r = v.round())),
              _colorSlider('Green', g, (v) => setDialogState(() => g = v.round())),
              _colorSlider('Blue', b, (v) => setDialogState(() => b = v.round())),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, Color.fromRGBO(r, g, b, 1)),
              child: const Text('Use color'),
            ),
          ],
        ),
      ),
    );
    if (picked != null) {
      _setStateSafe(() {
        _customColor = picked;
        _colorIndex = -1;
        _eraser = false;
      });
    }
  }

  Widget _colorSlider(String label, int value, ValueChanged<double> onChanged) => Row(
        children: [
          SizedBox(width: 52, child: Text(label)),
          Expanded(child: Slider(value: value.toDouble(), min: 0, max: 255, onChanged: onChanged)),
        ],
      );

  void _showGallery() {
    final store = HobbyHuntScope.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => AnimatedBuilder(
        animation: store,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('My creations', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text('Saved on this device • latest first',
                  style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
              const SizedBox(height: 16),
              if (store.creations.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(child: Text('Nothing saved yet — draw something and tap Save 🎨')),
                )
              else
                SizedBox(
                  height: 260,
                  child: GridView.builder(
                    itemCount: store.creations.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                    ),
                    itemBuilder: (context, index) {
                      final creation = store.creations[index];
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(base64Decode(creation.pngBase64), fit: BoxFit.cover),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: CircleAvatar(
                                radius: 14,
                                backgroundColor: Colors.black54,
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  icon: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                                  onPressed: () => store.deleteCreation(creation.id),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Focus(
      autofocus: true,
      child: CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true): _undo,
          const SingleActivator(LogicalKeyboardKey.keyY, control: true): _redo,
          const SingleActivator(LogicalKeyboardKey.keyZ, control: true, shift: true): _redo,
          const SingleActivator(LogicalKeyboardKey.keyE): () => _setStateSafe(() => _eraser = true),
          const SingleActivator(LogicalKeyboardKey.keyB): () => _setStateSafe(() => _eraser = false),
        },
        child: Scaffold(
          body: SafeArea(
            bottom: false,
            child: Column(
              children: [
                _buildTopBar(scheme),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final wide = constraints.maxWidth >= 860 && !_focusMode;
                      return Padding(
                        padding: EdgeInsets.fromLTRB(wide ? 20 : 12, 4, wide ? 20 : 12, 14),
                        child: wide
                            ? Row(
                                children: [
                                  Expanded(child: _canvasArea(isDark)),
                                  const SizedBox(width: 14),
                                  _toolDock(vertical: true, scheme: scheme),
                                ],
                              )
                            : Column(
                                children: [
                                  Expanded(child: _canvasArea(isDark)),
                                  const SizedBox(height: 10),
                                  _toolDock(vertical: false, scheme: scheme),
                                ],
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar(ColorScheme scheme) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final narrow = constraints.maxWidth < 680;
        return Padding(
          padding: const EdgeInsets.fromLTRB(18, 16, 16, 8),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(13),
                ),
                alignment: Alignment.center,
                child: const Text('✏️', style: TextStyle(fontSize: 21)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Drawing Studio',
                        style: TextStyle(fontSize: narrow ? 17 : 20, fontWeight: FontWeight.w800)),
                    if (!narrow && !_focusMode)
                      Text('Draw freely with your mouse — no rules, just play ✨',
                          style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              _iconAction(Icons.undo_rounded, 'Undo (Ctrl+Z)', _undo, enabled: _undoStack.isNotEmpty),
              _iconAction(Icons.redo_rounded, 'Redo (Ctrl+Y)', _redo, enabled: _redoStack.isNotEmpty),
              _iconAction(Icons.auto_awesome_outlined, 'Clear page', _clearPage, enabled: _strokes.isNotEmpty),
              if (!narrow) ...[
                _iconAction(Icons.grid_3x3_rounded, 'Toggle dot grid',
                    () => _setStateSafe(() => _showDots = !_showDots),
                    enabled: true, selected: _showDots),
                _iconAction(Icons.contrast_rounded, 'Paper tone: ${StudioPalette.papers[_paperTone].name}',
                    _cyclePaper),
                _iconAction(Icons.photo_library_outlined, 'My creations', _showGallery),
                _iconAction(_focusMode ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
                    _focusMode ? 'Exit focus mode' : 'Focus mode',
                    () => _setStateSafe(() => _focusMode = !_focusMode)),
              ] else
                _iconAction(Icons.photo_library_outlined, 'My creations', _showGallery),
              const SizedBox(width: 6),
              FilledButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save_rounded, size: 18),
                label: const Text('Save'),
                style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10)),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _iconAction(IconData icon, String tooltip, VoidCallback onPressed,
      {bool enabled = true, bool selected = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: IconButton(
        tooltip: tooltip,
        visualDensity: VisualDensity.compact,
        onPressed: enabled ? onPressed : null,
        icon: Icon(icon, size: 20),
        color: selected ? Theme.of(context).colorScheme.primary : null,
      ),
    );
  }

  Widget _canvasArea(bool isDark) {
    final scheme = Theme.of(context).colorScheme;
    return RepaintBoundary(
      key: _boundaryKey,
      child: Container(
        decoration: BoxDecoration(
          color: _paperColor,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: isDark ? Colors.white12 : const Color(0xFFE4DDD1), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.06),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Positioned.fill(
              child: DrawingCanvas(
                strokes: _strokes,
                current: _current,
                revision: _revision,
                paperColor: _paperColor,
                showDots: _showDots,
                onStart: _startStroke,
                onUpdate: _updateStroke,
                onEnd: _endStroke,
              ),
            ),
            if (_strokes.isEmpty && _current == null)
              Positioned(
                left: 0,
                right: 0,
                bottom: 22,
                child: IgnorePointer(
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                      decoration: BoxDecoration(
                        color: scheme.surface.withValues(alpha: 0.9),
                        borderRadius: BorderRadius.circular(100),
                        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
                      ),
                      child: Text('Click and drag to draw anything ✏️',
                          style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _toolDock({required bool vertical, required ColorScheme scheme}) {
    final swatches = <Widget>[
      for (int i = 0; i < StudioPalette.swatches.length; i++)
        _swatchButton(StudioPalette.swatches[i], i == _colorIndex && !_eraser,
            () => _setStateSafe(() {
              _colorIndex = i;
              _eraser = false;
            })),
      _swatchButton(_customColor, _colorIndex == -1 && !_eraser, _pickCustomColor,
          custom: true),
    ];

    final brushes = <Widget>[
      for (int i = 0; i < _brushSizes.length; i++)
        _brushButton(_brushSizes[i].size, i == _brushIndex,
            () => _setStateSafe(() => _brushIndex = i),
            label: _brushSizes[i].label),
    ];

    final extras = <Widget>[
      _toolChip(
        icon: Icons.blur_off_rounded,
        label: 'Erase',
        selected: _eraser,
        onTap: () => _setStateSafe(() => _eraser = !_eraser),
      ),
      if (!vertical) ...[
        _toolChip(
          icon: Icons.grid_3x3_rounded,
          label: 'Dots',
          selected: _showDots,
          onTap: () => _setStateSafe(() => _showDots = !_showDots),
        ),
        _toolChip(
          icon: Icons.contrast_rounded,
          label: StudioPalette.papers[_paperTone].name,
          selected: false,
          onTap: _cyclePaper,
        ),
        _toolChip(
          icon: _focusMode ? Icons.fullscreen_exit_rounded : Icons.fullscreen_rounded,
          label: 'Focus',
          selected: _focusMode,
          onTap: () => _setStateSafe(() => _focusMode = !_focusMode),
        ),
      ],
    ];

    final content = <Widget>[
      if (vertical) ...[
        Text('COLORS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1, color: scheme.onSurfaceVariant)),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: swatches),
        const SizedBox(height: 16),
        const Divider(height: 1),
        const SizedBox(height: 14),
        Text('BRUSH', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 1, color: scheme.onSurfaceVariant)),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 8, children: brushes),
        const SizedBox(height: 16),
        const Divider(height: 1),
        const SizedBox(height: 14),
        ...extras,
      ] else ...[
        Expanded(
          child: SizedBox(
            height: 40,
            child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              ...swatches.map((w) => Padding(padding: const EdgeInsets.only(right: 8), child: w)),
              const VerticalDivider(width: 20),
              ...brushes.map((w) => Padding(padding: const EdgeInsets.only(right: 8), child: w)),
              const VerticalDivider(width: 20),
              ...extras.map((w) => Padding(padding: const EdgeInsets.only(right: 8), child: w)),
            ],
            ),
          ),
        ),
      ],
    ];

    return Container(
      width: vertical ? 112 : null,
      padding: EdgeInsets.symmetric(vertical: vertical ? 14 : 10, horizontal: vertical ? 12 : 12),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: vertical
          ? Column(mainAxisSize: MainAxisSize.min, children: content)
          : Row(children: content),
    );
  }

  Widget _swatchButton(Color color, bool selected, VoidCallback onTap, {bool custom = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Theme.of(context).colorScheme.primary : Colors.white24,
            width: selected ? 3 : 1.5,
          ),
          boxShadow: selected
              ? [BoxShadow(color: color.withValues(alpha: 0.4), blurRadius: 8)]
              : null,
        ),
        child: custom
            ? Icon(Icons.colorize_rounded, size: 16, color: color.computeLuminance() > 0.5 ? Colors.black54 : Colors.white)
            : null,
      ),
    );
  }

  Widget _brushButton(double size, bool selected, VoidCallback onTap, {required String label}) {
    final scheme = Theme.of(context).colorScheme;
    final dot = (size * 1.15).clamp(5.0, 20.0);
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: selected ? scheme.primary.withValues(alpha: 0.14) : Colors.transparent,
            borderRadius: BorderRadius.circular(11),
            border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant.withValues(alpha: 0.6)),
          ),
          alignment: Alignment.center,
          child: Container(
            width: dot,
            height: dot,
            decoration: BoxDecoration(color: scheme.onSurface, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }

  Widget _toolChip({
    required IconData icon,
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? scheme.primary.withValues(alpha: 0.14) : scheme.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? scheme.primary : Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 17, color: selected ? scheme.primary : scheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700,
                color: selected ? scheme.primary : scheme.onSurface)),
          ],
        ),
      ),
    );
  }
}
