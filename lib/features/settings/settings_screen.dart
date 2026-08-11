import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/responsive.dart';
import '../assistant/assistant_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyCtrl = TextEditingController();
  bool _obscure = true;
  bool _saving = false;
  String? _savedMsg;

  @override
  void initState() {
    super.initState();
    _loadKey();
  }

  Future<void> _loadKey() async {
    final storage = ref.read(secureStorageProvider);
    final key = await storage.read(key: 'gemini_api_key') ?? '';
    if (mounted) {
      _apiKeyCtrl.text = key;
    }
  }

  Future<void> _saveKey() async {
    setState(() { _saving = true; _savedMsg = null; });
    final storage = ref.read(secureStorageProvider);
    await storage.write(
        key: 'gemini_api_key', value: _apiKeyCtrl.text.trim());
    if (mounted) {
      setState(() {
        _saving = false;
        _savedMsg = '✅ API Key सेव हो गई!';
      });
    }
    // Refresh API key provider
    ref.invalidate(apiKeyProvider);
  }

  Future<void> _deleteAllNotes() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardBg,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16)),
        title: const Text('सभी नोट्स हटाएं?',
            style: TextStyle(color: AppTheme.textPrimary)),
        content: const Text('यह क्रिया पूर्ववत नहीं की जा सकती।',
            style: TextStyle(color: AppTheme.textSecondary)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('रद्द करें')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('हटाएं',
                style: TextStyle(
                    color: AppTheme.error, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(noteDaoProvider).deleteAllNotes();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('🗑️ सभी नोट्स हटा दिए गए')),
        );
      }
    }
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: const Text('सेटिंग्स'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_rounded,
              size: R.iconSize(context, 19)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: context.rw(0.04),
            vertical: R.sp(context, 16),
          ),
          children: [
            // ── AI Configuration ─────────────────────────────────
            _SectionHeader(title: '🤖 AI कॉन्फ़िगरेशन'),
            SizedBox(height: R.sp(context, 10)),

            _SettingsCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Gemini API Key',
                    style: TextStyle(
                      fontSize: R.sp(context, 13),
                      fontWeight: FontWeight.w600,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  SizedBox(height: R.sp(context, 4)),
                  Text(
                    'Google AI Studio से अपनी मुफ़्त API key लें',
                    style: TextStyle(
                      fontSize: R.sp(context, 11.5),
                      color: AppTheme.textSecondary,
                    ),
                  ),
                  SizedBox(height: R.sp(context, 12)),
                  TextField(
                    controller: _apiKeyCtrl,
                    obscureText: _obscure,
                    style: TextStyle(
                        fontSize: R.sp(context, 13),
                        color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'AIza...',
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: context.rw(0.04),
                        vertical: R.sp(context, 12),
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscure
                              ? Icons.visibility_off_outlined
                              : Icons.visibility_outlined,
                          size: R.iconSize(context, 18),
                          color: AppTheme.textMuted,
                        ),
                        onPressed: () =>
                            setState(() => _obscure = !_obscure),
                      ),
                    ),
                  ),
                  if (_savedMsg != null) ...[
                    SizedBox(height: R.sp(context, 8)),
                    Text(
                      _savedMsg!,
                      style: TextStyle(
                          fontSize: R.sp(context, 12),
                          color: AppTheme.success),
                    ),
                  ],
                  SizedBox(height: R.sp(context, 12)),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _saving ? null : _saveKey,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: EdgeInsets.symmetric(
                            vertical: R.sp(context, 12)),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                        elevation: 0,
                      ),
                      child: _saving
                          ? SizedBox(
                              width: R.sp(context, 18),
                              height: R.sp(context, 18),
                              child: const CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white),
                            )
                          : Text('Save करें',
                              style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: R.sp(context, 13.5))),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: R.sp(context, 20)),

            // ── Privacy ──────────────────────────────────────────
            _SectionHeader(title: '🔒 गोपनीयता'),
            SizedBox(height: R.sp(context, 10)),

            _SettingsCard(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _PrivacyRow(
                    icon: Icons.no_photography_outlined,
                    title: 'स्क्रीनशॉट सेव नहीं होता',
                    subtitle: 'OCR के बाद bitmap तुरंत delete हो जाता है',
                    color: AppTheme.success,
                  ),
                  Divider(height: R.sp(context, 20), color: AppTheme.borderColor),
                  _PrivacyRow(
                    icon: Icons.cloud_off_outlined,
                    title: 'इमेज cloud पर नहीं जाती',
                    subtitle: 'सिर्फ text AI को भेजा जाता है',
                    color: AppTheme.primary,
                  ),
                  Divider(height: R.sp(context, 20), color: AppTheme.borderColor),
                  _PrivacyRow(
                    icon: Icons.storage_outlined,
                    title: 'सब local database में',
                    subtitle: 'SQLite — आपके phone में',
                    color: AppTheme.accent,
                  ),
                ],
              ),
            ),

            SizedBox(height: R.sp(context, 20)),

            // ── Danger Zone ──────────────────────────────────────
            _SectionHeader(title: '⚠️ खतरनाक क्षेत्र'),
            SizedBox(height: R.sp(context, 10)),

            _SettingsCard(
              child: SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _deleteAllNotes,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.error,
                    side: const BorderSide(color: AppTheme.error),
                    padding: EdgeInsets.symmetric(
                        vertical: R.sp(context, 12)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: Icon(Icons.delete_forever_outlined,
                      size: R.iconSize(context, 18)),
                  label: Text('सभी नोट्स हटाएं',
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: R.sp(context, 13))),
                ),
              ),
            ),

            SizedBox(height: R.sp(context, 30)),

            // ── App Version ──────────────────────────────────────
            Center(
              child: Text(
                'CircleNote AI v1.0.0\nMade with ❤️ in Flutter + Kotlin',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: R.sp(context, 11),
                  color: AppTheme.textMuted,
                  height: 1.6,
                ),
              ),
            ),

            SizedBox(height: context.rh(0.04)),
          ],
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: TextStyle(
        fontSize: R.sp(context, 13),
        fontWeight: FontWeight.w700,
        color: AppTheme.textSecondary,
        letterSpacing: 0.4,
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  final Widget child;
  const _SettingsCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(R.sp(context, 16)),
      decoration: BoxDecoration(
        color: AppTheme.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: child,
    );
  }
}

class _PrivacyRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _PrivacyRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: EdgeInsets.all(R.sp(context, 7)),
          decoration: BoxDecoration(
            color: color.withOpacity(0.12),
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, color: color, size: R.iconSize(context, 17)),
        ),
        SizedBox(width: R.sp(context, 12)),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: R.sp(context, 13),
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                ),
              ),
              SizedBox(height: R.sp(context, 3)),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: R.sp(context, 11.5),
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
        Icon(Icons.check_circle_rounded,
            color: color, size: R.iconSize(context, 17)),
      ],
    );
  }
}
