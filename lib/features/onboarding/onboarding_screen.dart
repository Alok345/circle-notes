import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageCtrl = PageController();
  int _currentPage = 0;

  static final List<_OnboardingStep> _steps = [
    _OnboardingStep(
      emoji: '⚙️',
      title: 'Settings में API Key डालें',
      description:
          'Google AI Studio (aistudio.google.com) से मुफ़्त Gemini API key लें।\n\nSettings → Gemini API Key → Save करें।',
      color: AppTheme.primary,
      actionLabel: 'Settings खोलें',
      route: '/settings',
    ),
    _OnboardingStep(
      emoji: '📱',
      title: 'Quick Settings Tile जोड़ें',
      description:
          'Notification shade को नीचे खींचें → ✏️ (Edit) पर tap करें → "CircleNote" tile को ऊपर drag करें।',
      color: const Color(0xFF3B82F6),
      actionLabel: null,
    ),
    _OnboardingStep(
      emoji: '⭕',
      title: 'किसी भी Screen पर Circle करें',
      description:
          'Quick Settings tile tap करें → screen पर आपकी उंगली से circle बनाएं → हो गया!',
      color: AppTheme.accent,
      actionLabel: null,
    ),
    _OnboardingStep(
      emoji: '🤖',
      title: 'AI Hindi Summary मिलेगी',
      description:
          'Circle में text OCR से निकलेगा, Gemini AI उसका Hindi में सारांश बनाएगा और note save होगा।\n\nआवाज़ में भी सुन सकते हैं! 🔊',
      color: AppTheme.success,
      actionLabel: 'शुरू करें',
      route: '/home',
    ),
  ];

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button ───────────────────────────────────────
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: () => Navigator.pushReplacementNamed(context, '/home'),
                child: Text(
                  'छोड़ें',
                  style: TextStyle(
                    fontSize: R.sp(context, 13),
                    color: AppTheme.textSecondary,
                  ),
                ),
              ),
            ),

            // ── Pages ────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _pageCtrl,
                itemCount: _steps.length,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => _OnboardingPage(step: _steps[i]),
              ),
            ),

            // ── Dots + Navigation ────────────────────────────────
            Padding(
              padding: EdgeInsets.fromLTRB(
                context.rw(0.05),
                R.sp(context, 12),
                context.rw(0.05),
                context.rh(0.03),
              ),
              child: Row(
                children: [
                  // Dot indicators
                  Row(
                    children: List.generate(
                      _steps.length,
                      (i) => AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        width: i == _currentPage
                            ? R.sp(context, 20)
                            : R.sp(context, 7),
                        height: R.sp(context, 7),
                        margin: EdgeInsets.only(right: R.sp(context, 5)),
                        decoration: BoxDecoration(
                          color: i == _currentPage
                              ? _steps[i].color
                              : AppTheme.borderColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  // Next / Action button
                  ElevatedButton(
                    onPressed: () {
                      final step = _steps[_currentPage];
                      if (step.route != null) {
                        Navigator.pushReplacementNamed(context, step.route!);
                      } else if (_currentPage < _steps.length - 1) {
                        _pageCtrl.nextPage(
                          duration: const Duration(milliseconds: 350),
                          curve: Curves.easeInOut,
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _steps[_currentPage].color,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(
                        horizontal: R.sp(context, 22),
                        vertical: R.sp(context, 12),
                      ),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12)),
                      elevation: 0,
                    ),
                    child: Text(
                      _steps[_currentPage].actionLabel ??
                          (_currentPage < _steps.length - 1
                              ? 'अगला →'
                              : 'शुरू करें'),
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: R.sp(context, 13.5),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStep {
  final String emoji;
  final String title;
  final String description;
  final Color color;
  final String? actionLabel;
  final String? route;

  const _OnboardingStep({
    required this.emoji,
    required this.title,
    required this.description,
    required this.color,
    required this.actionLabel,
    this.route,
  });
}

class _OnboardingPage extends StatelessWidget {
  final _OnboardingStep step;
  const _OnboardingPage({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: context.rw(0.07)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Emoji icon in glowing circle
          Container(
            width: context.rw(0.28).clamp(100.0, 140.0),
            height: context.rw(0.28).clamp(100.0, 140.0),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: step.color.withOpacity(0.1),
              border: Border.all(color: step.color.withOpacity(0.3), width: 2),
              boxShadow: [
                BoxShadow(
                  color: step.color.withOpacity(0.2),
                  blurRadius: 32,
                  spreadRadius: 4,
                ),
              ],
            ),
            child: Center(
              child: Text(
                step.emoji,
                style: TextStyle(fontSize: R.sp(context, 48)),
              ),
            ),
          )
              .animate()
              .scale(
                  begin: const Offset(0.8, 0.8),
                  curve: Curves.elasticOut,
                  duration: 700.ms)
              .fadeIn(),

          SizedBox(height: context.rh(0.045)),

          // Title
          Text(
            step.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: R.sp(context, 21),
              fontWeight: FontWeight.w800,
              color: AppTheme.textPrimary,
              height: 1.3,
            ),
          ).animate().fadeIn(delay: 150.ms).slideY(begin: 0.1),

          SizedBox(height: context.rh(0.02)),

          // Description
          Text(
            step.description,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: R.sp(context, 13.5),
              color: AppTheme.textSecondary,
              height: 1.7,
            ),
          ).animate().fadeIn(delay: 250.ms).slideY(begin: 0.08),
        ],
      ),
    );
  }
}
