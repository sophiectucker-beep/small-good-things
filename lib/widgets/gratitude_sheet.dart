import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/world_type.dart';
import '../theme/app_tokens.dart';

class GratitudeSheet extends StatefulWidget {
  const GratitudeSheet({
    super.key,
    required this.canAddMore,
    required this.remaining,
    required this.onSubmit,
    required this.worldType,
  });

  final bool canAddMore;
  final int remaining;
  final ValueChanged<String> onSubmit;
  final WorldType worldType;

  @override
  State<GratitudeSheet> createState() => _GratitudeSheetState();
}

class _GratitudeSheetState extends State<GratitudeSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg + bottomInset,
      ),
        child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Center(
            child: Container(
              width: 52,
              height: 5,
              decoration: BoxDecoration(
                color: AppColors.moss.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(999),
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          Text(
            'TODAY',
            style: theme.textTheme.labelMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            widget.canAddMore ? 'Add today\'s gratitude' : 'You have reached today\'s limit',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontFamily: GoogleFonts.cormorantGaramond().fontFamily,
              fontStyle: FontStyle.italic,
              color: AppColors.deepLeaf,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.cream.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  widget.canAddMore
                      ? '${widget.remaining} little note${widget.remaining == 1 ? '' : 's'} left today'
                      : 'Three little notes is the maximum for one day',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: AppColors.deepLeaf,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  widget.canAddMore
                      ? widget.worldType == WorldType.water
                          ? 'One gratitude keeps your little ocean life cared for. Three gives it a soft glowing aura.'
                          : 'One gratitude keeps your little garden life cared for. Three gives it a soft glowing aura.'
                      : widget.worldType == WorldType.water
                          ? 'Come back tomorrow to keep your little ocean life thriving.'
                          : 'Come back tomorrow to keep your garden gently thriving.',
                  style: theme.textTheme.bodyLarge,
                ),
              ],
            ),
          ),
          if (widget.canAddMore) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Container(
              decoration: BoxDecoration(
                color: AppColors.paper,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: AppColors.deepLeaf.withValues(alpha: 0.08),
                ),
              ),
              child: TextField(
                controller: _controller,
                maxLines: 4,
                style: theme.textTheme.bodyLarge,
                decoration: InputDecoration(
                  fillColor: Colors.transparent,
                  hintText: widget.remaining == 1
                      ? 'What are you grateful for? One last little note for today.'
                      : 'What felt lovely, comforting, or worth holding onto today?',
                  hintStyle: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.ink.withValues(alpha: 0.5),
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.cream,
                  foregroundColor: AppColors.deepLeaf,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: AppColors.deepLeaf.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                onPressed: () {
                  if (_controller.text.trim().isEmpty) {
                    return;
                  }
                  widget.onSubmit(_controller.text);
                  Navigator.of(context).pop();
                },
                child: const Text('Keep it'),
              ),
            ),
          ] else ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.cream,
                  foregroundColor: AppColors.deepLeaf,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                    side: BorderSide(
                      color: AppColors.deepLeaf.withValues(alpha: 0.12),
                    ),
                  ),
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Close for now'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
