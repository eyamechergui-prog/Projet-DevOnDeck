import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/profile_colors.dart';
import '../providers/message_provider.dart';
import '../widgets/message_card.dart';
import '../widgets/profile_status_message.dart';

/// Messagerie (US-35). Développeur : messages reçus. Organisation : messages
/// envoyés. Ouvert depuis la barre du haut de HomeShell.
class MessagesScreen extends StatefulWidget {
  const MessagesScreen({required this.isDeveloper, super.key});

  final bool isDeveloper;

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  // US-35 : les nouveaux messages arrivent sans quitter l'écran.
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    _refreshTimer = Timer.periodic(const Duration(seconds: 15), (_) {
      if (!mounted) return;
      final provider = context.read<MessageProvider>();
      if (widget.isDeveloper) {
        provider.refreshInbox();
      } else {
        provider.refreshSent();
      }
    });
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() {
    final provider = context.read<MessageProvider>();
    return widget.isDeveloper ? provider.loadInbox() : provider.loadSent();
  }

  Future<void> _markAsRead(MessageProvider provider, int id) async {
    final error = await provider.markAsRead(id);
    if (error != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.isDeveloper ? 'Mes messages' : 'Messages envoyés';

    return Scaffold(
      backgroundColor: ProfileColors.pageBackground,
      appBar: AppBar(
        backgroundColor: ProfileColors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: ProfileColors.green),
        shape: const Border(bottom: BorderSide(color: ProfileColors.cardBorder)),
        title: Text(
          title,
          style: const TextStyle(
            color: ProfileColors.heading,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: Consumer<MessageProvider>(
          builder: (context, provider, _) {
            final messages = provider.messages;

            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: RefreshIndicator(
                  color: ProfileColors.green,
                  onRefresh: _load,
                  child: ListView(
                    // permet le "tirer pour actualiser" même si la liste est vide
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      if (provider.isLoading)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 28),
                          child: Center(
                            child: Text(
                              'Chargement des messages...',
                              style: TextStyle(color: ProfileColors.muted),
                            ),
                          ),
                        )
                      else if (provider.errorMessage != null) ...[
                        ProfileStatusMessage(
                          message: provider.errorMessage!,
                          isSuccess: false,
                        ),
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: OutlinedButton(
                            onPressed: _load,
                            child: const Text('Réessayer'),
                          ),
                        ),
                      ] else if (messages.isEmpty)
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: ProfileColors.white,
                            border: Border.all(color: ProfileColors.cardBorder),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Text(
                            widget.isDeveloper
                                ? "Vous n'avez reçu aucun message pour le moment."
                                : "Vous n'avez envoyé aucun message. Ouvrez la liste des développeurs pour contacter un candidat.",
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: ProfileColors.muted),
                          ),
                        )
                      else
                        ...messages.map(
                          (message) => Padding(
                            padding: const EdgeInsets.only(bottom: 14),
                            child: MessageCard(
                              message: message,
                              isInbox: widget.isDeveloper,
                              onMarkAsRead: () =>
                                  _markAsRead(provider, message.id),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
