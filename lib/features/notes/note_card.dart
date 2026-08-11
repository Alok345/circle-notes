import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../database/note_entity.dart';
import '../../models/summary_result.dart';
import '../tts/tts_widgets.dart';
import 'note_detail_screen.dart';

class NoteCard extends ConsumerWidget {
  final Note note;
  final int index;

  const NoteCard({super.key, required this.note, required this.index});

  Color _categoryColor(String category) {
    return switch (category.toLowerCase()) {
      'technology' => const Color(0xFF6C63FF),
      'finance'    => const Color(0xFF43D98E),
      'health'     => const Color(0xFFFF5C72),
      'education'  => const Color(0xFF3B82F6),
      'news'       => const Color(0xFFFFBD44),
      'legal'      => const Color(0xFFFF7043),
      _            => const Color(0xFF8892AA),
    };
  }

  IconData _categoryIcon(String category) {
    return switch (category.toLowerCase()) {
      'technology' => Icons.computer_rounded,
      'finance'    => Icons.account_balance_rounded,
      'health'     => Icons.favorite_rounded,
      'education'  => Icons.school_rounded,
      'news'       => Icons.newspaper_rounded,
      'legal'      => Icons.gavel_rounded,
      _            => Icons.notes_rounded,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final color = _categoryColor(note.category);
    final keyPoints = SummaryResult.decodeJsonList(note.keyPointsJson);
    final dateStr = DateFormat('d MMM, hh:mm a').format(note.createdAt.toLocal());

    // Responsive values from screen size
    final h = R.sp(context, 1.0);       // scale multiplier
    final hPad = R.rw(context, 0.04);   // 4% screen width
    final cardRadius = context.isSmallScreen ? 14.0 : 18.0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => NoteDetailScreen(note: note)),
      ),
      child: Container(
        margin: EdgeInsets.symmetric(
          horizontal: hPad,
          vertical: R.sp(context, 6),
        ),
        decoration: BoxDecoration(
          color: AppTheme.cardBg,
          borderRadius: BorderRadius.circular(cardRadius),
          border: Border.all(color: AppTheme.borderColor),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── Accent bar ───────────────────────────────────────
            Container(
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(cardRadius),
                  topRight: Radius.circular(cardRadius),
                ),
              ),
            ),

            Padding(
              padding: EdgeInsets.all(R.sp(context, 14)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ── Header row ──────────────────────────────────
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Icon box — fixed intrinsic size
                      Container(
                        padding: EdgeInsets.all(R.sp(context, 7)),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(R.sp(context, 10)),
                        ),
                        child: Icon(
                          _categoryIcon(note.category),
                          color: color,
                          size: R.iconSize(context, 17),
                        ),
                      ),
                      SizedBox(width: R.sp(context, 10)),
                      // Title — flexible so it never overflows
                      Expanded(
                        child: Text(
                          note.title,
                          style: TextStyle(
                            fontSize: R.sp(context, 14.5),
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textPrimary,
                            height: 1.35,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(width: R.sp(context, 8)),
                      // TTS play button
                      TtsPlayButton(text: note.summary, color: color),
                    ],
                  ),

                  SizedBox(height: R.sp(context, 10)),

                  // ── Summary preview ─────────────────────────────
                  Text(
                    note.summary,
                    style: TextStyle(
                      fontSize: R.sp(context, 12.5),
                      color: AppTheme.textSecondary,
                      height: 1.55,
                    ),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),

                  // ── Key points (max 2) ──────────────────────────
                  if (keyPoints.isNotEmpty) ...[
                    SizedBox(height: R.sp(context, 10)),
                    ...keyPoints.take(2).map(
                      (point) => Padding(
                        padding: EdgeInsets.only(bottom: R.sp(context, 4)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: EdgeInsets.only(
                                top: R.sp(context, 5),
                                right: R.sp(context, 7),
                              ),
                              child: Container(
                                width: R.sp(context, 5),
                                height: R.sp(context, 5),
                                decoration: BoxDecoration(
                                  color: color,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            ),
                            Expanded(
                              child: Text(
                                point,
                                style: TextStyle(
                                  fontSize: R.sp(context, 11.5),
                                  color: AppTheme.textSecondary
                                      .withOpacity(0.85),
                                  height: 1.45,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],

                  SizedBox(height: R.sp(context, 12)),

                  // ── Footer ─────────────────────────────────────
                  Row(
                    children: [
                      // Category chip — flexible so it doesn't overflow
                      ConstrainedBox(
                        constraints: BoxConstraints(
                            maxWidth: context.rw(0.35)),
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: R.sp(context, 8),
                            vertical: R.sp(context, 4),
                          ),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                                color: color.withOpacity(0.3), width: 1),
                          ),
                          child: Text(
                            note.category,
                            style: TextStyle(
                              fontSize: R.sp(context, 10.5),
                              color: color,
                              fontWeight: FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      const Spacer(),
                      Icon(
                        Icons.access_time_rounded,
                        size: R.iconSize(context, 11),
                        color: AppTheme.textMuted,
                      ),
                      SizedBox(width: R.sp(context, 4)),
                      Flexible(
                        child: Text(
                          dateStr,
                          style: TextStyle(
                            fontSize: R.sp(context, 10.5),
                            color: AppTheme.textMuted,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    )
        .animate(delay: Duration(milliseconds: index * 55))
        .fadeIn(duration: 320.ms, curve: Curves.easeOut)
        .slideY(begin: 0.06, end: 0, duration: 320.ms, curve: Curves.easeOut);
  }
}
