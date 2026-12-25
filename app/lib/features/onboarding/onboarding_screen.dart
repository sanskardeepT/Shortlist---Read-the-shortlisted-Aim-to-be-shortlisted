import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/notifications.dart';
import '../../core/preferences.dart';
import '../../data/api_client.dart';
import '../../l10n/app_localizations.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _inviteCtrl = TextEditingController(text: 'SHORTLIST2026');
  final _districtCtrl = TextEditingController();
  final _degreeCtrl = TextEditingController();
  final _hobbyCtrl = TextEditingController();

  String _exam = 'UPSC';
  String _lang = 'en';
  String _newsState = 'Maharashtra';
  bool _submitting = false;
  String? _error;

  @override
  void dispose() {
    _inviteCtrl.dispose();
    _districtCtrl.dispose();
    _degreeCtrl.dispose();
    _hobbyCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final code = _inviteCtrl.text.trim();
    if (code.isEmpty) {
      setState(() => _error = 'Enter your invite code');
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final valid = await ref.read(apiClientProvider).verifyInviteCode(code);
      if (!valid) {
        setState(() {
          _submitting = false;
          _error = 'Invalid or expired invite code';
        });
        return;
      }
    } catch (_) {
      setState(() {
        _submitting = false;
        _error = 'Could not verify invite code. Check internet connection.';
      });
      return;
    }

    await ref.read(userProfileProvider.notifier).saveOnboarding(
          inviteCode: code,
          exam: _exam,
          lang: _lang,
          newsState: _newsState,
          homeDistrict: _districtCtrl.text,
          degree: _degreeCtrl.text,
          hobby: _hobbyCtrl.text,
        );

    if (!mounted) return;
    await showNotificationPermissionDialog(context, ref);
    if (!mounted) return;
    context.go('/feed');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.appTitle, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(l10n.tagline, style: theme.textTheme.bodySmall),
              const SizedBox(height: 24),
              Text(l10n.onboardingTitle, style: theme.textTheme.titleLarge),
              const SizedBox(height: 16),
              TextField(
                controller: _inviteCtrl,
                textCapitalization: TextCapitalization.characters,
                decoration: InputDecoration(
                  labelText: l10n.inviteCodeLabel,
                  hintText: l10n.inviteCodeHint,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              Text(l10n.priorityExamLabel, style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'UPSC', label: Text('UPSC')),
                  ButtonSegment(value: 'MPSC', label: Text('MPSC')),
                ],
                selected: {_exam},
                onSelectionChanged: (s) => setState(() => _exam = s.first),
              ),
              const SizedBox(height: 16),
              Text(l10n.languageLabel, style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'en', label: Text('English')),
                  ButtonSegment(value: 'hi', label: Text('हिन्दी')),
                  ButtonSegment(value: 'mr', label: Text('मराठी')),
                ],
                selected: {_lang},
                onSelectionChanged: (s) {
                  setState(() => _lang = s.first);
                  ref.read(userProfileProvider.notifier).setLanguage(s.first);
                },
              ),
              const SizedBox(height: 16),
              Text('News state priority', style: theme.textTheme.labelMedium),
              const SizedBox(height: 8),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'Maharashtra', label: Text('Maharashtra')),
                  ButtonSegment(value: 'All India', label: Text('All India')),
                ],
                selected: {_newsState},
                onSelectionChanged: (s) => setState(() => _newsState = s.first),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _districtCtrl,
                decoration: InputDecoration(
                  labelText: l10n.homeDistrictLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _degreeCtrl,
                decoration: InputDecoration(
                  labelText: l10n.degreeLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _hobbyCtrl,
                decoration: InputDecoration(
                  labelText: l10n.hobbyLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style: TextStyle(color: theme.colorScheme.primary),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _submitting ? null : _submit,
                  child: _submitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.verifyAndContinue),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
