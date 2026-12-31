// FixMyStreet — Ticket Confirmed View
// ponytail: success screen after report submit; WhatsApp only if configured.

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:fixmycity/core/config.dart';
import 'package:fixmycity/core/l10n/app_localizations.dart';
import 'package:fixmycity/widgets/primary_button.dart';
import 'package:fixmycity/widgets/outline_button.dart';
import 'package:fixmycity/viewmodels/issue_detail_viewmodel.dart';
import 'package:fixmycity/core/di.dart';
import 'package:fixmycity/core/theme/theme_extension.dart';

class TicketConfirmedView extends StatelessWidget {
  const TicketConfirmedView({super.key, required this.ticketId});
  final String ticketId;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.fixTheme;
    final hasWa = whatsappNumber.isNotEmpty;
    return Scaffold(
      backgroundColor: theme.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.chevron_left),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Icon(Icons.check_circle, size: 72, color: theme.severityLow),
            const SizedBox(height: 20),
            Text(
              l10n.s('ticket_confirmed_title'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            Text(
              l10n.s('ticket_confirmed_body'),
              textAlign: TextAlign.center,
              style: TextStyle(color: theme.onSurfaceVariant),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: theme.surfaceContainerHigh),
              ),
              child: Column(
                children: [
                  Text(
                    l10n.s('ticket_id'),
                    style: TextStyle(
                      color: theme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ticketId,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            PrimaryButton(
              label: l10n.s('track_report'),
              onPressed: () => context.push('/issue/$ticketId'),
            ),
            const SizedBox(height: 12),
            if (hasWa)
              OutlineButton(
                label: l10n.s('send_whatsapp'),
                onPressed: () async {
                  final vm = IssueDetailViewModel(
                    AppDI.instance.issueRepository,
                    ticketId,
                    AppDI.instance.authRepository,
                  );
                  await vm.load();
                  await vm.shareWhatsApp();
                },
              )
            else
              Text(
                l10n.s('whatsapp_unavailable'),
                textAlign: TextAlign.center,
                style: TextStyle(color: theme.onSurfaceVariant, fontSize: 13),
              ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => context.go('/'),
              child: Text(l10n.s('back_home')),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
