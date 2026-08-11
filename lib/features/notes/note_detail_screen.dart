import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../database/note_entity.dart';
import '../../models/summary_result.dart';
import '../assistant/assistant_provider.dart';
import '../tts/tts_widgets.dart';

class NoteDetailScreen extends ConsumerWidget {
  final Note note;
  const NoteDetailScreen({super.key, required this.note});

  Color _catColor(String cat) => switch (cat.toLowerCase()) {
        'technology' => const Color(0xFF6C63FF),
        'finance'    => const Color(0xFF43D98E),
        'health'     => const Color(0xFFFF5C72),
        'education'  => const Color(0xFF3B82F6),
        'news'       => const Color(0xFFFFBD44),
        'legal'      => const Color(0xFFFF7043),
        _            => const Color(0xFF8892AA),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final keyPoints      = SummaryResult.decodeJsonList(note.keyPointsJson);
    final importantTerms = SummaryResult.decodeJsonList(note.importantTermsJson);
    final catColor       = _catColor(note.category);
    final dateStr        = DateFormat('d MMMM yyyy, hh:mm a')
        .format(note.createdAt.toLocal());

    // Responsive expanded height (fraction of screen, clamped)
    final expandedH = context.rh(0.22).clamp(160.0, 220.0);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // ── App Bar ────────────────────────────────────────────
            SliverAppBar(
              expandedHeight: expandedH,
              pinned: true,
              backgroundColor: AppTheme.background,
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_rounded,
                    color: AppTheme.textPrimary,
                    size: R.iconSize(context, 19)),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: Icon(Icons.share_outlined,
                      color: AppTheme.textSecondary,
                      size: R.iconSize(context, 19)),
                  onPressed: () => _shareNote(),
                ),
                IconButton(
                  icon: Icon(Icons.copy_rounded,
                      color: AppTheme.textSecondary,
                      size: R.iconSize(context, 19)),
                  onPressed: () => _copyNote(context),
                ),
                IconButton(
                  icon: Icon(Icons.delete_outline_rounded,
                      color: AppTheme.error,
                      size: R.iconSize(context, 19)),
                  onPressed: () => _confirmDelete(context, ref),
                ),
              ],
              flexibleSpace: FlexibleSpaceBar(
                background: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [catColor.withOpacity(0.15), AppTheme.background],
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                    ),
                  ),
                  padding: EdgeInsets.fromLTRB(
                    context.rw(0.05),
                    // push content below status bar + leading
                    MediaQuery.paddingOf(context).top + kToolbarHeight * 0.6,
                    context.rw(0.05),
                    context.rh(0.02),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Category chip
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: R.sp(context, 10),
                          vertical: R.sp(context, 4),
                        ),
                        decoration: BoxDecoration(
                          color: catColor.withOpacity(0.14),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: catColor.withOpacity(0.4), width: 1),
                        ),
                        child: Text(
                          note.category,
                          style: TextStyle(
                            fontSize: R.sp(context, 11),
                            color: catColor,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      SizedBox(height: R.sp(context, 8)),
                      // Title
                      Text(
                        note.title,
                        style: TextStyle(
                          fontSize: R.sp(context, 20),
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                          height: 1.3,
                        ),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: R.sp(context, 5)),
                      // Date
                      Text(
                        dateStr,
                        style: TextStyle(
                          fontSize: R.sp(context, 11),
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // ── Body content ───────────────────────────────────────
            SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 🔊 TTS Player
                  TtsPlayerWidget(
                    summaryText: note.summary,
                    fullText: note.originalText,
                  ).animate().fadeIn(delay: 80.ms).slideY(begin: 0.08),

                  SizedBox(height: R.sp(context, 6)),

                  // Summary
                  _SectionCard(
                    title: '📝 सारांश',
                    color: catColor,
                    child: Text(
                      note.summary,
                      style: TextStyle(
                        fontSize: R.sp(context, 14),
                        color: AppTheme.textPrimary,
                        height: 1.75,
                      ),
                    ),
                  ).animate().fadeIn(delay: 130.ms).slideY(begin: 0.07),

                  // Key Points
                  if (keyPoints.isNotEmpty)
                    _SectionCard(
                      title: '🎯 मुख्य बातें',
                      color: catColor,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: keyPoints
                            .asMap()
                            .entries
                            .map((e) => _KeyPointTile(
                                  number: e.key + 1,
                                  text: e.value,
                                  color: catColor,
                                ))
                            .toList(),
                      ),
                    ).animate().fadeIn(delay: 180.ms).slideY(begin: 0.07),

                  // Important Terms
                  if (importantTerms.isNotEmpty)
                    _SectionCard(
                      title: '🔑 महत्वपूर्ण शब्द',
                      color: catColor,
                      child: Wrap(
                        spacing: R.sp(context, 8),
                        runSpacing: R.sp(context, 8),
                        children: importantTerms
                            .map((t) => _TermChip(term: t, color: catColor))
                            .toList(),
                      ),
                    ).animate().fadeIn(delay: 230.ms).slideY(begin: 0.07),

                  // Original Text (collapsible)
                  _SectionCard(
                    title: '📄 मूल पाठ (OCR)',
                    color: AppTheme.textMuted,
                    isCollapsible: true,
                    child: SelectableText(
                      note.originalText,
                      style: TextStyle(
                        fontSize: R.sp(context, 12.5),
                        color: AppTheme.textSecondary,
                        height: 1.65,
                      ),
                    ),
                  ).animate().fadeIn(delay: 280.ms).slideY(begin: 0.07),

                  SizedBox(height: context.rh(0.08)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareNote() {
    final keyPoints = SummaryResult.decodeJsonList(note.keyPointsJson);
    final text = '${note.title}\n\n📝 सारांश:\n${note.summary}'
        '\n\n🎯 मुख्य बातें:\n${keyPoints.map((p) => '• $p').join('\n')}'
        '\n\n— CircleNote AI';
    Share.share(text, subject: note.title);
  }

  void _copyNote(BuildContext context) {
    Clipboard.setData(
        ClipboardData(text: '${note.title}\n\n${note.summary}'));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('📋 नोट कॉपी हो गया')),
    );
  }

  void _confirmDelete(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('नोट हटाएं?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('यह नोट हमेशा के लिए हट जाएगा।',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('रद्द करें',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              await ref.read(noteDaoProvider).deleteNote(note.id);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('हटाएं',
                style: TextStyle(
                    color: AppTheme.error,
                    fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}

// ── Section Card ────────────────────────────────────────────────────
class _SectionCard extends StatefulWidget {
  final String title;
  final Color color;
  final Widget child;
  final bool isCollapsible;

  const _SectionCard({
    required this.title,
    required this.color,
    required this.child,
    this.isCollapsible = false,
  });

  @override
  State<_SectionCard> createState() => _SectionCardState();
}

class _SectionCardState extends State<_SectionCard> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        context.rw(0.04), 0, context.rw(0.04), R.sp(context, 10)),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          InkWell(
            onTap: widget.isCollapsible
                ? () => setState(() => _expanded = !_expanded)
                : null,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: context.rw(0.04),
                vertical: R.sp(context, 12),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: R.sp(context, 13.5),
                        fontWeight: FontWeight.w700,
                        color: AppTheme.textPrimary,
                      ),
                    ),
                  ),
                  if (widget.isCollapsible)
                    Icon(
                      _expanded
                          ? Icons.keyboard_arrow_up_rounded
                          : Icons.keyboard_arrow_down_rounded,
                      color: AppTheme.textMuted,
                      size: R.iconSize(context, 20),
                    ),
                ],
              ),
            ),
          ),
          const Divider(height: 1, color: AppTheme.borderColor),
          if (!widget.isCollapsible || _expanded)
            Padding(
              padding: EdgeInsets.all(context.rw(0.04)),
              child: widget.child,
            ),
        ],
      ),
    );
  }
}

// ── Key Point Tile ──────────────────────────────────────────────────
class _KeyPointTile extends StatelessWidget {
  final int number;
  final String text;
  final Color color;

  const _KeyPointTile(
      {required this.number, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: R.sp(context, 10)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: R.sp(context, 23),
            height: R.sp(context, 23),
            decoration: BoxDecoration(
              color: color.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                '$number',
                style: TextStyle(
                    fontSize: R.sp(context, 11),
                    color: color,
                    fontWeight: FontWeight.w700),
              ),
            ),
          ),
          SizedBox(width: R.sp(context, 10)),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: R.sp(context, 13.5),
                color: AppTheme.textPrimary,
                height: 1.6,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Term Chip ──────────────────────────────────────────────────────
class _TermChip extends StatelessWidget {
  final String term;
  final Color color;

  const _TermChip({required this.term, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: R.sp(context, 11),
        vertical: R.sp(context, 5),
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        term,
        style: TextStyle(
          fontSize: R.sp(context, 12),
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
