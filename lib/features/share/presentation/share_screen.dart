import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/app_links.dart';
import '../../../shared/l10n_extensions.dart';

/// Onglet « Partager » : QR code de l'application web à faire scanner, lien
/// à copier ou à envoyer. Le QR code est généré sur l'appareil.
class ShareScreen extends StatelessWidget {
  const ShareScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.shareTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 32),
        children: [
          Text(
            l.shareSubtitle,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          Center(
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                // Fond blanc : indispensable à la lecture du code, même en
                // thème sombre.
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Semantics(
                label: webAppUrl,
                image: true,
                child: QrImageView(
                  data: webAppUrl,
                  size: 240,
                  backgroundColor: Colors.white,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SelectableText(
            webAppUrl,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: () => SharePlus.instance.share(
                  ShareParams(text: l.shareMessage(webAppUrl)),
                ),
                icon: const Icon(Icons.share),
                label: Text(l.shareButton),
              ),
              OutlinedButton.icon(
                onPressed: () async {
                  await Clipboard.setData(const ClipboardData(text: webAppUrl));
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(SnackBar(content: Text(l.shareCopied)));
                },
                icon: const Icon(Icons.copy),
                label: Text(l.shareCopy),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.install_mobile_outlined),
                  const SizedBox(width: 12),
                  Expanded(child: Text(l.shareInstallHint)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
