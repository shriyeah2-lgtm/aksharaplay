import 'package:flutter/material.dart';
import '../app/theme.dart';
import '../domain/models.dart';

class SyncStatusChip extends StatelessWidget {
  final String statusLabel;
  final int pendingCount;
  final VoidCallback? onTap;

  const SyncStatusChip({
    super.key,
    required this.statusLabel,
    required this.pendingCount,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final (label, color, bg, icon) = switch (statusLabel) {
      'syncing' => ('Syncing...', AksharaPalette.skyBlue, AksharaPalette.skySoft, Icons.sync),
      'saved_local' => ('Saved locally ($pendingCount)', AksharaPalette.amberAccent, AksharaPalette.amberSoft, Icons.cloud_off_rounded),
      'pending' => ('Pending sync ($pendingCount)', AksharaPalette.amberAccent, AksharaPalette.amberSoft, Icons.schedule_rounded),
      _ => ('Synced', AksharaPalette.lightGreen, AksharaPalette.greenSoft, Icons.cloud_done_rounded),
    };

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withValues(alpha: 0.4)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AksharaPalette.ink),
            ),
          ],
        ),
      ),
    );
  }
}

class NonMedicalBanner extends StatelessWidget {
  final String? text;
  const NonMedicalBanner({super.key, this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AksharaPalette.lavenderSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AksharaPalette.lavender.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.info_outline_rounded, color: AksharaPalette.lavender, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text ??
                  'Educational practice support only — NOT a medical diagnosis. '
                      'If reading or writing difficulties persist, please consult a qualified educator or specialist.',
              style: const TextStyle(fontSize: 12.5, color: AksharaPalette.ink, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

Future<void> showOutcomeDialog(
  BuildContext context, {
  required AttemptOutcome outcome,
  required VoidCallback onNext,
}) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
      backgroundColor: AksharaPalette.creamCard,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(outcome.isCorrect ? '🌟' : '💛', style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 8),
            Text(
              outcome.isCorrect ? 'Wonderful Job!' : 'Nice Try!',
              style: Theme.of(ctx).textTheme.headlineMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),
            Text(
              outcome.feedbackMessage,
              style: Theme.of(ctx).textTheme.bodyLarge,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 10,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                Chip(
                  backgroundColor: AksharaPalette.amberSoft,
                  label: Text('⭐ +${outcome.starsAwarded} Stars'),
                ),
                Chip(
                  backgroundColor: AksharaPalette.skySoft,
                  label: Text('+${outcome.pointsAwarded} pts'),
                ),
              ],
            ),
            if (outcome.newlyEarnedBadges.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AksharaPalette.greenSoft,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text('🏅 New Badge Earned!', style: TextStyle(fontWeight: FontWeight.w700)),
                    for (final b in outcome.newlyEarnedBadges)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Text('${b.title} — ${b.description}', textAlign: TextAlign.center),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              outcome.syncState == 'synced'
                  ? 'Synced securely ✓'
                  : 'Saved on device — will sync when online.',
              style: const TextStyle(fontSize: 12, color: AksharaPalette.inkMuted),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  onNext();
                },
                child: const Text('Keep Playing'),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
