import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:levelup/app/router.dart';
import 'package:levelup/domain/reminder_plan.dart';
import 'package:levelup/l10n/app_localizations.dart';
import 'package:levelup/notifications/notification_gateway.dart';
import 'package:levelup/state/reminder_providers.dart';
import 'package:levelup/ui/l10n/l10n.dart';
import 'package:levelup/ui/l10n/reminder_labels.dart';

/// Keeps the scheduled reminders in line with the plan and the language of the
/// app, at launch, on resume and at every change. It sits under the
/// localisations, so it can write the texts.
class ReminderSyncer extends ConsumerStatefulWidget {
  const ReminderSyncer({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<ReminderSyncer> createState() => _ReminderSyncerState();
}

class _ReminderSyncerState extends ConsumerState<ReminderSyncer> {
  late final AppLifecycleListener _lifecycle;
  late final StreamSubscription<void> _taps;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: _onResume);
    // Reminders tapped at a cold start need nothing: the app opens on the Home.
    _taps = ref
        .read(notificationGatewayProvider)
        .taps
        .listen((_) => openHome(ref.read(routerProvider)));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    unawaited(_taps.cancel());
    super.dispose();
  }

  /// The user may have changed the permission in the system settings.
  void _onResume() {
    unawaited(ref.read(notificationPermissionProvider.notifier).refresh());
    ref.invalidate(reminderPlanProvider);
    // Sync even if the plan comes out the same: what failed is tried again.
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    // Read at launch, also with the reminders off. It never asks.
    ref.watch(notificationPermissionProvider);
    final plan = ref.watch(reminderPlanProvider);
    if (plan != null) {
      // The scheduler does nothing when nothing changed.
      unawaited(
        ref
            .read(reminderSchedulerProvider)
            .sync(
              _notifications(plan.reminders, context.l10n),
              active: plan.active,
            ),
      );
    }
    return widget.child;
  }

  List<ReminderNotification> _notifications(
    List<Reminder> plan,
    AppLocalizations l10n,
  ) => [
    for (final reminder in plan)
      ReminderNotification(
        id: reminder.id,
        at: reminder.at,
        title: reminder.slot.title(l10n),
        body: reminder.slot.body(l10n),
        channelName: l10n.reminderChannelName,
      ),
  ];
}
