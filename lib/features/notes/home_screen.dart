import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../../database/note_entity.dart';
import '../assistant/assistant_provider.dart';
import 'note_card.dart';
import 'notes_provider.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _isSearching = false;

  static const List<String> _categories = [
    'सभी', 'Technology', 'Finance', 'Health',
    'Education', 'News', 'Legal', 'General',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(notesStreamProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);
    final assistantState = ref.watch(assistantProvider);

    // Responsive values
    final appBarExpandedH = context.rh(0.17).clamp(110.0, 160.0);
    final searchBarH = context.screenW < 360 ? 50.0 : 56.0;

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // ── App Bar ───────────────────────────────────────────
            SliverAppBar(
              expandedHeight: appBarExpandedH,
              floating: true,
              pinned: true,
              backgroundColor: AppTheme.background,
              flexibleSpace: LayoutBuilder(
                builder: (ctx, constraints) {
                  return FlexibleSpaceBar(
                    background: _AppBarBackground(
                      notesAsync: notesAsync,
                      onSettings: () =>
                          Navigator.pushNamed(context, '/settings'),
                    ),
                  );
                },
              ),
              bottom: PreferredSize(
                preferredSize: Size.fromHeight(searchBarH),
                child: _SearchBar(
                  controller: _searchCtrl,
                  isSearching: _isSearching,
                  onChanged: (q) {
                    setState(() => _isSearching = q.isNotEmpty);
                    ref.read(searchQueryProvider.notifier).state = q;
                  },
                  onClear: () {
                    _searchCtrl.clear();
                    setState(() => _isSearching = false);
                    ref.read(searchQueryProvider.notifier).state = '';
                  },
                ),
              ),
            ),

            // ── Status Banners ────────────────────────────────────
            if (assistantState.isProcessing)
              SliverToBoxAdapter(
                  child: _ProcessingBanner(state: assistantState)),
            if (assistantState.step == ProcessingStep.error)
              SliverToBoxAdapter(
                child: _StatusBanner(
                  message: assistantState.errorMessage ?? '',
                  isError: true,
                  onDismiss: () =>
                      ref.read(assistantProvider.notifier).reset(),
                ),
              ),
            if (assistantState.step == ProcessingStep.completed &&
                assistantState.lastCreatedNote != null)
              SliverToBoxAdapter(
                child: _StatusBanner(
                  message:
                      'नोट सेव हुआ: ${assistantState.lastCreatedNote!.title}',
                  isError: false,
                  onDismiss: () =>
                      ref.read(assistantProvider.notifier).reset(),
                ),
              ),

            // ── Category Chips ────────────────────────────────────
            SliverToBoxAdapter(
              child: _CategoryChips(
                categories: _categories,
                selected: selectedCategory,
                onSelect: (cat) => ref
                    .read(selectedCategoryProvider.notifier)
                    .state = cat == 'सभी' ? null : cat,
              ),
            ),

            // ── Notes / Search Results ────────────────────────────
            if (_isSearching)
              _SearchResultsSliver(query: ref.watch(searchQueryProvider))
            else
              _NotesListSliver(
                  notesAsync: notesAsync, category: selectedCategory),

            SliverToBoxAdapter(
              child: SizedBox(height: context.rh(0.12)),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.pushNamed(context, '/onboarding'),
        icon: Icon(Icons.tips_and_updates_rounded,
            size: R.iconSize(context, 18)),
        label: const Text('Setup',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// ── App Bar Background ──────────────────────────────────────────────
class _AppBarBackground extends StatelessWidget {
  final AsyncValue<List<Note>> notesAsync;
  final VoidCallback onSettings;

  const _AppBarBackground(
      {required this.notesAsync, required this.onSettings});

  @override
  Widget build(BuildContext context) {
    final count = notesAsync.maybeWhen(
        data: (n) => '${n.length}', orElse: () => '0');

    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF0D1420), AppTheme.background],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        context.rw(0.05),
        MediaQuery.paddingOf(context).top + context.rh(0.01),
        context.rw(0.04),
        0,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Logo
          Container(
            width: R.sp(context, 40),
            height: R.sp(context, 40),
            decoration: BoxDecoration(
              gradient: AppTheme.primaryGradient,
              borderRadius: BorderRadius.circular(R.sp(context, 12)),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primary.withOpacity(0.4),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.circle_outlined,
              color: Colors.white,
              size: R.iconSize(context, 20),
            ),
          ),
          SizedBox(width: R.sp(context, 12)),
          // Title + count
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'CircleNote AI',
                    style: TextStyle(
                      fontSize: R.sp(context, 19),
                      fontWeight: FontWeight.w800,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                ),
                Text(
                  '$count नोट्स',
                  style: TextStyle(
                    fontSize: R.sp(context, 11.5),
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: onSettings,
            icon: Icon(
              Icons.settings_outlined,
              color: AppTheme.textSecondary,
              size: R.iconSize(context, 22),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Search Bar ─────────────────────────────────────────────────────
class _SearchBar extends StatelessWidget {
  final TextEditingController controller;
  final bool isSearching;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const _SearchBar({
    required this.controller,
    required this.isSearching,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.background,
      padding: EdgeInsets.fromLTRB(
        context.rw(0.04),
        0,
        context.rw(0.04),
        context.rh(0.015),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: TextStyle(
            color: AppTheme.textPrimary, fontSize: R.sp(context, 13.5)),
        decoration: InputDecoration(
          hintText: 'नोट्स खोजें...',
          contentPadding: EdgeInsets.symmetric(
            horizontal: context.rw(0.04),
            vertical: R.sp(context, 12),
          ),
          prefixIcon: Icon(
            Icons.search_rounded,
            color: AppTheme.textMuted,
            size: R.iconSize(context, 19),
          ),
          suffixIcon: isSearching
              ? IconButton(
                  icon: Icon(Icons.close_rounded,
                      color: AppTheme.textMuted,
                      size: R.iconSize(context, 17)),
                  onPressed: onClear,
                )
              : null,
        ),
      ),
    );
  }
}

// ── Category Chips ─────────────────────────────────────────────────
class _CategoryChips extends StatelessWidget {
  final List<String> categories;
  final String? selected;
  final ValueChanged<String> onSelect;

  const _CategoryChips({
    required this.categories,
    required this.selected,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: R.sp(context, 44),
      child: ListView.separated(
        padding: EdgeInsets.symmetric(horizontal: context.rw(0.04)),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, __) => SizedBox(width: R.sp(context, 8)),
        itemBuilder: (_, i) {
          final cat = categories[i];
          final isSelected =
              (cat == 'सभी' && selected == null) || cat == selected;
          return GestureDetector(
            onTap: () => onSelect(cat),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: EdgeInsets.symmetric(
                horizontal: R.sp(context, 14),
                vertical: R.sp(context, 8),
              ),
              decoration: BoxDecoration(
                gradient: isSelected ? AppTheme.primaryGradient : null,
                color: isSelected ? null : AppTheme.cardBg,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isSelected
                      ? Colors.transparent
                      : AppTheme.borderColor,
                ),
              ),
              child: Text(
                cat,
                style: TextStyle(
                  fontSize: R.sp(context, 11.5),
                  fontWeight: FontWeight.w600,
                  color: isSelected
                      ? Colors.white
                      : AppTheme.textSecondary,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ── Notes List Sliver ──────────────────────────────────────────────
class _NotesListSliver extends StatelessWidget {
  final AsyncValue<List<Note>> notesAsync;
  final String? category;

  const _NotesListSliver({required this.notesAsync, required this.category});

  @override
  Widget build(BuildContext context) {
    return notesAsync.when(
      loading: () => const SliverFillRemaining(
        child: Center(
            child: CircularProgressIndicator(color: AppTheme.primary)),
      ),
      error: (e, _) => SliverFillRemaining(
        child: Center(
          child: Text('Error: $e',
              style: const TextStyle(color: AppTheme.error)),
        ),
      ),
      data: (notes) {
        final filtered = category == null
            ? notes
            : notes.where((n) => n.category == category).toList();
        if (filtered.isEmpty) {
          return SliverFillRemaining(child: _EmptyState());
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => NoteCard(note: filtered[i], index: i),
            childCount: filtered.length,
          ),
        );
      },
    );
  }
}

// ── Search Results Sliver ──────────────────────────────────────────
class _SearchResultsSliver extends ConsumerWidget {
  final String query;
  const _SearchResultsSliver({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final resultsAsync = ref.watch(searchResultsProvider(query));
    return resultsAsync.when(
      loading: () => const SliverFillRemaining(
        child: Center(
            child: CircularProgressIndicator(color: AppTheme.primary)),
      ),
      error: (_, __) => const SliverToBoxAdapter(child: SizedBox.shrink()),
      data: (notes) {
        if (notes.isEmpty) {
          return SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.search_off_rounded,
                      color: AppTheme.textMuted,
                      size: R.iconSize(context, 46)),
                  SizedBox(height: R.sp(context, 12)),
                  Text(
                    '"$query" नहीं मिला',
                    style: TextStyle(
                        color: AppTheme.textSecondary,
                        fontSize: R.sp(context, 14)),
                  ),
                ],
              ),
            ),
          );
        }
        return SliverList(
          delegate: SliverChildBuilderDelegate(
            (_, i) => NoteCard(note: notes[i], index: i),
            childCount: notes.length,
          ),
        );
      },
    );
  }
}

// ── Empty State ────────────────────────────────────────────────────
class _EmptyState extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.rw(0.1)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: R.sp(context, 76),
              height: R.sp(context, 76),
              decoration: BoxDecoration(
                gradient: AppTheme.primaryGradient,
                borderRadius: BorderRadius.circular(R.sp(context, 22)),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primary.withOpacity(0.3),
                    blurRadius: 24,
                  ),
                ],
              ),
              child: Icon(Icons.circle_outlined,
                  color: Colors.white, size: R.iconSize(context, 34)),
            ),
            SizedBox(height: R.sp(context, 22)),
            Text(
              'कोई नोट नहीं',
              style: TextStyle(
                fontSize: R.sp(context, 19),
                fontWeight: FontWeight.w700,
                color: AppTheme.textPrimary,
              ),
            ),
            SizedBox(height: R.sp(context, 8)),
            Text(
              'Quick Settings में CircleNote टाइल दबाएं\nकिसी भी screen को circle करें',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: R.sp(context, 13),
                color: AppTheme.textSecondary,
                height: 1.6,
              ),
            ),
            SizedBox(height: R.sp(context, 22)),
            OutlinedButton.icon(
              onPressed: () =>
                  Navigator.pushNamed(context, '/onboarding'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.primary,
                side: const BorderSide(color: AppTheme.primary),
                padding: EdgeInsets.symmetric(
                  horizontal: R.sp(context, 20),
                  vertical: R.sp(context, 10),
                ),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: Icon(Icons.help_outline_rounded,
                  size: R.iconSize(context, 15)),
              label: Text('Setup Guide',
                  style: TextStyle(fontSize: R.sp(context, 13))),
            ),
          ],
        ),
      ),
    ).animate().fadeIn(duration: 450.ms).scale(
          begin: const Offset(0.92, 0.92),
          curve: Curves.easeOut,
        );
  }
}

// ── Processing Banner ──────────────────────────────────────────────
class _ProcessingBanner extends StatelessWidget {
  final AssistantState state;
  const _ProcessingBanner({required this.state});

  @override
  Widget build(BuildContext context) {
    final text = switch (state.step) {
      ProcessingStep.aiSummarizing => '🤖 AI सारांश बना रहा है...',
      ProcessingStep.saving        => '💾 नोट सेव हो रहा है...',
      ProcessingStep.ocrProcessing => '🔍 पाठ पहचान रहा है...',
      _                            => '⏳ प्रोसेस हो रहा है...',
    };
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: context.rw(0.04),
        vertical: R.sp(context, 6),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.rw(0.04),
        vertical: R.sp(context, 11),
      ),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          SizedBox(
            width: R.sp(context, 15),
            height: R.sp(context, 15),
            child: const CircularProgressIndicator(
                strokeWidth: 2, color: Colors.white),
          ),
          SizedBox(width: R.sp(context, 12)),
          Flexible(
            child: Text(text,
                style: TextStyle(
                    color: Colors.white,
                    fontSize: R.sp(context, 13),
                    fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.15);
  }
}

// ── Status Banner (error / success) ────────────────────────────────
class _StatusBanner extends StatelessWidget {
  final String message;
  final bool isError;
  final VoidCallback onDismiss;

  const _StatusBanner({
    required this.message,
    required this.isError,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    final color = isError ? AppTheme.error : AppTheme.success;
    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: context.rw(0.04),
        vertical: R.sp(context, 6),
      ),
      padding: EdgeInsets.symmetric(
        horizontal: context.rw(0.04),
        vertical: R.sp(context, 11),
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.4)),
      ),
      child: Row(
        children: [
          Icon(
            isError
                ? Icons.error_outline_rounded
                : Icons.check_circle_outline_rounded,
            color: color,
            size: R.iconSize(context, 17),
          ),
          SizedBox(width: R.sp(context, 10)),
          Expanded(
            child: Text(message,
                style: TextStyle(
                    color: color, fontSize: R.sp(context, 12.5)),
                maxLines: 2,
                overflow: TextOverflow.ellipsis),
          ),
          GestureDetector(
            onTap: onDismiss,
            child: Icon(Icons.close_rounded,
                color: color, size: R.iconSize(context, 16)),
          ),
        ],
      ),
    ).animate().fadeIn().slideY(begin: -0.15);
  }
}
