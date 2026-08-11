import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../services/tts/tts_service.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

/// Global TTS service provider
final ttsServiceProvider = ChangeNotifierProvider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(service.dispose);
  return service;
});

/// Compact play/pause button for NoteCard header row
class TtsPlayButton extends ConsumerWidget {
  final String text;
  final Color? color;

  const TtsPlayButton({super.key, required this.text, this.color});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tts = ref.watch(ttsServiceProvider);
    final isThisPlaying = tts.isPlaying && tts.currentText == text;
    final isThisPaused  = tts.isPaused  && tts.currentText == text;
    final accentColor   = color ?? AppTheme.primary;
    final btnSize       = R.sp(context, 30);
    final iconSize      = R.iconSize(context, 15);

    return GestureDetector(
      onTap: () => tts.speak(text),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: btnSize,
        height: btnSize,
        decoration: BoxDecoration(
          color: isThisPlaying
              ? accentColor.withOpacity(0.18)
              : AppTheme.surfaceAlt,
          borderRadius: BorderRadius.circular(R.sp(context, 8)),
          border: Border.all(
            color: isThisPlaying
                ? accentColor.withOpacity(0.5)
                : AppTheme.borderColor,
          ),
        ),
        child: Icon(
          isThisPlaying
              ? Icons.pause_rounded
              : isThisPaused
                  ? Icons.play_arrow_rounded
                  : Icons.volume_up_rounded,
          size: iconSize,
          color: isThisPlaying ? accentColor : AppTheme.textSecondary,
        ),
      ),
    );
  }
}

/// Full TTS Player for NoteDetailScreen
class TtsPlayerWidget extends ConsumerStatefulWidget {
  final String summaryText;
  final String fullText;

  const TtsPlayerWidget({
    super.key,
    required this.summaryText,
    required this.fullText,
  });

  @override
  ConsumerState<TtsPlayerWidget> createState() => _TtsPlayerWidgetState();
}

class _TtsPlayerWidgetState extends ConsumerState<TtsPlayerWidget> {
  bool _readFullText = false;

  String get _textToRead =>
      _readFullText ? widget.fullText : widget.summaryText;

  @override
  Widget build(BuildContext context) {
    final tts = ref.watch(ttsServiceProvider);
    final isThisPlaying = tts.isPlaying && tts.currentText == _textToRead;
    final isThisPaused  = tts.isPaused  && tts.currentText == _textToRead;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: context.rw(0.04),
        vertical: R.sp(context, 6),
      ),
      padding: EdgeInsets.all(R.sp(context, 14)),
      decoration: BoxDecoration(
        color: AppTheme.surfaceAlt,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isThisPlaying
              ? AppTheme.primary.withOpacity(0.4)
              : AppTheme.borderColor,
        ),
        boxShadow: isThisPlaying
            ? [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.12),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ]
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ────────────────────────────────────────────
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(R.sp(context, 7)),
                decoration: BoxDecoration(
                  gradient: isThisPlaying
                      ? AppTheme.primaryGradient
                      : const LinearGradient(
                          colors: [AppTheme.surfaceAlt, AppTheme.cardBg]),
                  borderRadius: BorderRadius.circular(R.sp(context, 9)),
                ),
                child: Icon(
                  Icons.record_voice_over_rounded,
                  color: isThisPlaying ? Colors.white : AppTheme.textSecondary,
                  size: R.iconSize(context, 17),
                ),
              ),
              SizedBox(width: R.sp(context, 10)),
              Expanded(
                child: Text(
                  'आवाज़ में सुनें',
                  style: TextStyle(
                    fontSize: R.sp(context, 13.5),
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimary,
                  ),
                ),
              ),
              // Stop button
              if (isThisPlaying || isThisPaused)
                GestureDetector(
                  onTap: tts.stop,
                  child: Container(
                    padding: EdgeInsets.all(R.sp(context, 6)),
                    decoration: BoxDecoration(
                      color: AppTheme.error.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.stop_rounded,
                        size: R.iconSize(context, 15),
                        color: AppTheme.error),
                  ),
                ),
            ],
          ),

          // ── Wave animation ─────────────────────────────────────
          if (isThisPlaying) ...[
            SizedBox(height: R.sp(context, 12)),
            const _NowPlayingWave(),
            SizedBox(height: R.sp(context, 4)),
          ],

          SizedBox(height: R.sp(context, 12)),

          // ── Mode chips ─────────────────────────────────────────
          Row(
            children: [
              _ModeChip(
                label: '📝 सारांश',
                selected: !_readFullText,
                onTap: () => setState(() => _readFullText = false),
              ),
              SizedBox(width: R.sp(context, 8)),
              _ModeChip(
                label: '📄 पूरा पाठ',
                selected: _readFullText,
                onTap: () => setState(() => _readFullText = true),
              ),
            ],
          ),

          SizedBox(height: R.sp(context, 12)),

          // ── Speed slider ───────────────────────────────────────
          Row(
            children: [
              Icon(Icons.speed_rounded,
                  size: R.iconSize(context, 13),
                  color: AppTheme.textMuted),
              SizedBox(width: R.sp(context, 5)),
              Text('गति:',
                  style: TextStyle(
                      fontSize: R.sp(context, 11.5),
                      color: AppTheme.textSecondary,
                      fontWeight: FontWeight.w500)),
              Expanded(
                child: Slider(
                  value: tts.speechRate,
                  min: 0.1,
                  max: 1.0,
                  divisions: 9,
                  onChanged: (v) => tts.setSpeechRate(v),
                ),
              ),
              Text(
                '${(tts.speechRate * 2).toStringAsFixed(1)}x',
                style: TextStyle(
                    fontSize: R.sp(context, 11.5),
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w600),
              ),
            ],
          ),

          SizedBox(height: R.sp(context, 4)),

          // ── Play/Pause Button ──────────────────────────────────
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => tts.speak(_textToRead),
              style: ElevatedButton.styleFrom(
                backgroundColor: isThisPlaying
                    ? AppTheme.warning.withOpacity(0.12)
                    : AppTheme.primary,
                foregroundColor:
                    isThisPlaying ? AppTheme.warning : Colors.white,
                padding: EdgeInsets.symmetric(vertical: R.sp(context, 11)),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                elevation: 0,
                side: isThisPlaying
                    ? const BorderSide(color: AppTheme.warning, width: 1)
                    : BorderSide.none,
              ),
              icon: Icon(
                isThisPlaying
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
                size: R.iconSize(context, 18),
              ),
              label: Text(
                isThisPlaying
                    ? 'रोकें (Pause)'
                    : isThisPaused
                        ? 'जारी रखें (Resume)'
                        : 'सुनना शुरू करें ▶',
                style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: R.sp(context, 13.5)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Animated wave bars — shown while TTS is playing
class _NowPlayingWave extends StatefulWidget {
  const _NowPlayingWave();

  @override
  State<_NowPlayingWave> createState() => _NowPlayingWaveState();
}

class _NowPlayingWaveState extends State<_NowPlayingWave>
    with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _anims;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(
      5,
      (i) => AnimationController(
        vsync: this,
        duration: Duration(milliseconds: 380 + i * 75),
      )..repeat(reverse: true),
    );
    _anims = _controllers
        .map((c) => Tween<double>(begin: 3, end: 20)
            .animate(CurvedAnimation(parent: c, curve: Curves.easeInOut)))
        .toList();
  }

  @override
  void dispose() {
    for (final c in _controllers) c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barW = R.sp(context, 3.5);
    return Center(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(5, (i) {
          return AnimatedBuilder(
            animation: _anims[i],
            builder: (_, __) => Container(
              width: barW,
              height: _anims[i].value,
              margin: EdgeInsets.symmetric(horizontal: R.sp(context, 3)),
              decoration: BoxDecoration(
                color: AppTheme.primary,
                borderRadius: BorderRadius.circular(barW),
              ),
            ),
          );
        }),
      ),
    );
  }
}

/// Mode toggle chip
class _ModeChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: EdgeInsets.symmetric(
          horizontal: R.sp(context, 12),
          vertical: R.sp(context, 6),
        ),
        decoration: BoxDecoration(
          color: selected ? AppTheme.primary : AppTheme.cardBg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? AppTheme.primary : AppTheme.borderColor,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: R.sp(context, 11.5),
            fontWeight: FontWeight.w600,
            color: selected ? Colors.white : AppTheme.textSecondary,
          ),
        ),
      ),
    );
  }
}
