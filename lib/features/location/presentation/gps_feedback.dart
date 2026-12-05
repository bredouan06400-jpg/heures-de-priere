import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/l10n_extensions.dart';
import '../application/location_controller.dart';
import '../data/gps_service.dart';

/// Lance la localisation GPS et explique clairement un éventuel échec.
/// Renvoie vrai si un lieu a été trouvé.
Future<bool> locateWithFeedback(BuildContext context, WidgetRef ref) async {
  GpsResult result;
  try {
    result = await ref
        .read(locationControllerProvider.notifier)
        .locateWithGps();
  } on Object {
    // Filet de sécurité : un échec inattendu doit toujours être expliqué.
    result = const GpsFailure(GpsFailureReason.error);
  }
  if (result is GpsSuccess) return true;
  if (!context.mounted) return false;
  await showGpsFailure(context, ref, (result as GpsFailure).reason);
  return false;
}

/// Explique un échec de localisation, avec un accès aux réglages si utile.
Future<void> showGpsFailure(
  BuildContext context,
  WidgetRef ref,
  GpsFailureReason reason,
) async {
  final l = context.l10n;
  final message = switch (reason) {
    GpsFailureReason.serviceDisabled => l.gpsServiceDisabled,
    GpsFailureReason.denied ||
    GpsFailureReason.deniedForever when kIsWeb => l.gpsDeniedBrowser,
    GpsFailureReason.denied => l.gpsDenied,
    GpsFailureReason.deniedForever => l.gpsDeniedForever,
    GpsFailureReason.timeout => l.gpsTimeout,
    GpsFailureReason.error => l.gpsError,
  };
  final gps = ref.read(gpsServiceProvider);
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      icon: const Icon(Icons.location_off_outlined),
      content: Text(message),
      actions: [
        // Un site web ne peut pas ouvrir les réglages du téléphone.
        if (!kIsWeb &&
            (reason == GpsFailureReason.deniedForever ||
                reason == GpsFailureReason.serviceDisabled))
          TextButton(
            onPressed: () {
              Navigator.of(ctx).pop();
              if (reason == GpsFailureReason.serviceDisabled) {
                gps.openLocationSettings();
              } else {
                gps.openAppSettings();
              }
            },
            child: Text(l.openSettings),
          ),
        FilledButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: Text(MaterialLocalizations.of(ctx).okButtonLabel),
        ),
      ],
    ),
  );
}
