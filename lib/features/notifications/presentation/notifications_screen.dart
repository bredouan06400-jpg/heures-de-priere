import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/generated/app_localizations.dart';
import '../../../shared/l10n_extensions.dart';
import '../../prayer_times/domain/prayer_settings.dart';
import '../application/notification_controller.dart';
import '../data/in_app_alert_gateway.dart';
import '../data/notification_gateway.dart';
import '../data/push_client.dart';
import '../domain/notification_settings.dart';

extension AlertSoundL10n on AlertSound {
  String label(AppLocalizations l) => switch (id) {
    'adhan' => l.soundAdhan,
    'adhan_makkah' => l.soundAdhanMakkah,
    'adhan_madinah' => l.soundAdhanMadinah,
    'adhan_fajr' => l.soundAdhanFajr,
    'beep' => l.soundBeep,
    'silent' => l.soundSilent,
    _ => l.soundSystem,
  };
}

/// Réglages des notifications : activation par prière, son, rappel,
/// et état des autorisations système.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  NotificationPermissions? _permissions;

  /// Version web : état des notifications « application fermée ».
  PushStatus? _push;
  bool _enablingPush = false;
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // Au retour des réglages système, on relit les autorisations.
    _lifecycle = AppLifecycleListener(onResume: _refreshPermissions);
    _refreshPermissions();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  NotificationGateway get _gateway => ref.read(notificationGatewayProvider);

  Future<void> _refreshPermissions() async {
    try {
      final p = await _gateway.permissions();
      final gateway = _gateway;
      final push = gateway is InAppAlertGateway
          ? await gateway.pushStatus()
          : null;
      if (mounted) {
        setState(() {
          _permissions = p;
          _push = push;
        });
      }
    } on Object {
      // Plateforme sans notifications (tests, bureau) : rien à afficher.
    }
  }

  Future<void> _setMaster(bool value) async {
    final ctrl = ref.read(notificationSettingsProvider.notifier);
    if (value) {
      // L'autorisation n'est demandée qu'à ce moment, avec son contexte.
      await _gateway.requestNotifications();
      final p = await _gateway.permissions();
      if (!p.exactAlarms) await _gateway.requestExactAlarms();
    }
    await ctrl.update((s) => s.copyWith(masterEnabled: value));
    await _refreshPermissions();
  }

  /// Bouton « Activer » des notifications application fermée.
  Future<void> _enablePush() async {
    final gateway = _gateway;
    if (gateway is! InAppAlertGateway) return;
    setState(() => _enablingPush = true);
    final status = await gateway.enablePush();
    if (mounted) {
      setState(() {
        _push = status;
        _enablingPush = false;
      });
    }
  }

  Future<void> _testSound(PrayerName prayer) async {
    final l = context.l10n;
    final settings = ref.read(notificationSettingsProvider);
    await _gateway.requestNotifications();
    await _gateway.showNow(
      AlertRequest(
        id: notificationTestId,
        title: prayer.label(l),
        body: l.testNotificationBody(prayer.label(l)),
        sound: settings.soundFor(prayer),
        isReminder: false,
        bypassDnd: settings.bypassDnd,
      ),
    );
  }

  Future<void> _pickSound(PrayerName prayer) async {
    final l = context.l10n;
    final current = ref.read(notificationSettingsProvider).soundFor(prayer);
    final chosen = await showDialog<AlertSound>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: Text('${l.notificationSound} · ${prayer.label(l)}'),
        children: [
          for (final s in AlertSounds.available)
            ListTile(
              leading: Icon(
                s.id == current.id
                    ? Icons.radio_button_checked
                    : Icons.radio_button_off,
                color: Theme.of(ctx).colorScheme.primary,
              ),
              title: Text(s.label(l)),
              onTap: () => Navigator.of(ctx).pop(s),
            ),
        ],
      ),
    );
    if (chosen != null) {
      await ref
          .read(notificationSettingsProvider.notifier)
          .setSound(prayer, chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final settings = ref.watch(notificationSettingsProvider);
    final ctrl = ref.read(notificationSettingsProvider.notifier);
    // Aperçu web : pas de réglages système Android (alarmes, batterie…).
    final isAndroid =
        !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    final perms = _permissions;
    final hasAdhan = AlertSounds.available.any((s) => s.isAdhan);

    return Scaffold(
      appBar: AppBar(title: Text(l.notificationsTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.notifications_active_outlined),
            title: Text(l.notificationsEnable),
            subtitle: Text(
              kIsWeb
                  ? l.notificationsEnableSubtitleWeb
                  : l.notificationsEnableSubtitle,
            ),
            value: settings.masterEnabled,
            onChanged: _setMaster,
          ),

          // Autorisations manquantes : chaque problème est expliqué, avec
          // un bouton qui ouvre le bon réglage système.
          if (settings.masterEnabled && perms != null) ...[
            if (!perms.notifications)
              _PermissionCard(
                text: l.permissionNotificationsMissing,
                onAllow: () async {
                  await _gateway.requestNotifications();
                  await _refreshPermissions();
                },
              ),
            if (isAndroid && !perms.exactAlarms)
              _PermissionCard(
                text: l.permissionExactMissing,
                onAllow: _gateway.requestExactAlarms,
              ),
            if (isAndroid && !perms.batteryUnrestricted)
              _PermissionCard(
                text: l.permissionBatteryMissing,
                onAllow: () async {
                  await _gateway.requestBatteryUnrestricted();
                  await _refreshPermissions();
                },
              ),
            if (isAndroid && settings.bypassDnd && !perms.dndAccess)
              _PermissionCard(
                text: l.permissionDndMissing,
                onAllow: _gateway.requestDndAccess,
              ),
          ],

          if (settings.masterEnabled && _push != null)
            _PushTile(
              status: _push!,
              busy: _enablingPush,
              onEnable: _enablePush,
            ),

          if (settings.masterEnabled) ...[
            if (!hasAdhan)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: Text(
                  l.adhanNotBundled,
                  style: theme.textTheme.bodySmall,
                ),
              ),
            _SectionTitle(l.notificationsPerPrayer),
            for (final p in PrayerName.values)
              _PrayerNotificationTile(
                prayer: p,
                enabled: settings.enabled[p] ?? false,
                sound: settings.soundFor(p),
                onToggle: (v) => ctrl.setPrayerEnabled(p, v),
                onPickSound: () => _pickSound(p),
                onTest: () => _testSound(p),
              ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.alarm),
              title: Text(l.reminderBefore),
              trailing: DropdownButton<int>(
                value: settings.reminderMinutes,
                items: [
                  for (final m in NotificationSettings.reminderChoices)
                    DropdownMenuItem(
                      value: m,
                      child: Text(
                        m == 0
                            ? l.reminderNone
                            : l.minutesValue(
                                Formats.number(m, context.languageCode),
                              ),
                      ),
                    ),
                ],
                onChanged: (v) =>
                    ctrl.update((s) => s.copyWith(reminderMinutes: v)),
              ),
            ),
            if (isAndroid)
              SwitchListTile(
                secondary: const Icon(Icons.do_not_disturb_off_outlined),
                title: Text(l.bypassDnd),
                subtitle: Text(l.bypassDndSubtitle),
                value: settings.bypassDnd,
                onChanged: (v) async {
                  if (v) await _gateway.requestDndAccess();
                  await ctrl.update((s) => s.copyWith(bypassDnd: v));
                  await _refreshPermissions();
                },
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              child: Text(
                [
                  if (kIsWeb)
                    l.notificationsWebInfo
                  else ...[
                    l.notificationsScheduledInfo,
                    if (!isAndroid) l.iosSoundLimit,
                  ],
                  l.adhanCredit,
                ].join('\n'),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PrayerNotificationTile extends StatelessWidget {
  const _PrayerNotificationTile({
    required this.prayer,
    required this.enabled,
    required this.sound,
    required this.onToggle,
    required this.onPickSound,
    required this.onTest,
  });

  final PrayerName prayer;
  final bool enabled;
  final AlertSound sound;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickSound;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        SwitchListTile(
          title: Text(prayer.label(l)),
          value: enabled,
          onChanged: onToggle,
        ),
        if (enabled)
          Padding(
            padding: const EdgeInsetsDirectional.only(start: 16, end: 8),
            child: Row(
              children: [
                Expanded(
                  child: TextButton.icon(
                    style: TextButton.styleFrom(
                      alignment: AlignmentDirectional.centerStart,
                    ),
                    onPressed: onPickSound,
                    icon: Icon(
                      sound.id == AlertSounds.silent.id
                          ? Icons.volume_off_outlined
                          : Icons.music_note_outlined,
                    ),
                    label: Text(
                      '${l.notificationSound} : ${sound.label(l)}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: l.testNotification,
                  icon: const Icon(Icons.play_circle_outline),
                  onPressed: onTest,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Notifications « application fermée » (version web, via le serveur).
class _PushTile extends StatelessWidget {
  const _PushTile({
    required this.status,
    required this.busy,
    required this.onEnable,
  });

  final PushStatus status;
  final bool busy;
  final Future<void> Function() onEnable;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final (icon, text, color) = switch (status) {
      PushStatus.active => (
        Icons.notifications_active,
        l.pushActive,
        scheme.primary,
      ),
      PushStatus.inactive => (
        Icons.notifications_off_outlined,
        l.pushInactive,
        scheme.onSurfaceVariant,
      ),
      PushStatus.needsHomeScreen => (
        Icons.add_to_home_screen,
        l.pushNeedsHomeScreen,
        scheme.tertiary,
      ),
      PushStatus.denied => (
        Icons.block,
        l.pushDenied,
        scheme.error,
      ),
      PushStatus.unsupported => (
        Icons.info_outline,
        l.pushUnsupported,
        scheme.onSurfaceVariant,
      ),
      PushStatus.notConfigured => (
        Icons.info_outline,
        l.pushNotConfigured,
        scheme.onSurfaceVariant,
      ),
      PushStatus.error => (
        Icons.cloud_off,
        l.pushError,
        scheme.error,
      ),
    };
    final canEnable =
        status == PushStatus.inactive || status == PushStatus.error;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(l.pushTitle),
      subtitle: Text(text),
      isThreeLine: true,
      trailing: canEnable
          ? (busy
                ? const SizedBox.square(
                    dimension: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : FilledButton(
                    onPressed: onEnable,
                    child: Text(
                      status == PushStatus.error ? l.pushRetry : l.pushEnable,
                    ),
                  ))
          : null,
    );
  }
}

class _PermissionCard extends StatelessWidget {
  const _PermissionCard({required this.text, required this.onAllow});

  final String text;
  final Future<void> Function() onAllow;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      color: scheme.errorContainer,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(text, style: TextStyle(color: scheme.onErrorContainer)),
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: TextButton(onPressed: onAllow, child: Text(l.allow)),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    ),
  );
}
