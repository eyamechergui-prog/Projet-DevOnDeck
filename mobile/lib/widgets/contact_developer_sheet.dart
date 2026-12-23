import 'package:flutter/material.dart';

import '../config/auth_colors.dart';
import '../providers/message_provider.dart';
import 'auth_button.dart';
import 'auth_message_box.dart';

/// Ouvre la fenêtre d'écriture d'un message à un développeur (US-35).
///
/// Le [provider] est passé explicitement : la feuille est affichée dans la
/// route du Navigator, donc hors de portée des providers de HomeShell.
Future<void> showContactDeveloperSheet(
  BuildContext context, {
  required MessageProvider provider,
  required int developerId,
  required String developerName,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AuthColors.bgWhite,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (sheetContext) => Padding(
      // remonte la feuille au-dessus du clavier
      padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
      child: _ContactDeveloperSheet(
        provider: provider,
        developerId: developerId,
        developerName: developerName,
      ),
    ),
  );
}

class _ContactDeveloperSheet extends StatefulWidget {
  const _ContactDeveloperSheet({
    required this.provider,
    required this.developerId,
    required this.developerName,
  });

  final MessageProvider provider;
  final int developerId;
  final String developerName;

  @override
  State<_ContactDeveloperSheet> createState() => _ContactDeveloperSheetState();
}

class _ContactDeveloperSheetState extends State<_ContactDeveloperSheet> {
  final _controller = TextEditingController();
  String? _error;
  bool _isSending = false;
  bool _sent = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_isSending) return;
    FocusScope.of(context).unfocus();

    setState(() {
      _isSending = true;
      _error = null;
    });

    final error = await widget.provider.send(
      recipientId: widget.developerId,
      content: _controller.text,
    );

    if (!mounted) return;
    setState(() {
      _isSending = false;
      _error = error;
      _sent = error == null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(22, 22, 22, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'DevOnDeck',
              style: TextStyle(
                color: AuthColors.webHomeBrown,
                fontWeight: FontWeight.w800,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Contacter ${widget.developerName}',
              style: const TextStyle(
                color: AuthColors.webHomeInk,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 16),
            if (_sent) ...[
              AuthMessageBox(
                message:
                    'Message envoyé à ${widget.developerName}. Il le retrouvera dans sa messagerie.',
                isError: false,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AuthColors.webHomeInk,
                  side: const BorderSide(color: AuthColors.webHomeLine),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
                child: const Text('Fermer'),
              ),
            ] else ...[
              const Text(
                'Votre message',
                style: TextStyle(
                  color: AuthColors.webHomeInk,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _controller,
                enabled: !_isSending,
                autofocus: true,
                minLines: 5,
                maxLines: 8,
                maxLength: MessageProvider.maxContentLength,
                keyboardType: TextInputType.multiline,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText:
                      "Présentez votre organisation et le poste qui pourrait l'intéresser...",
                  hintStyle: const TextStyle(color: AuthColors.webHomeMuted),
                  filled: true,
                  fillColor: AuthColors.bgWhite,
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(color: AuthColors.webHomeLine),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: const BorderSide(
                      color: AuthColors.webHomeBrown,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 8),
                AuthMessageBox(message: _error!),
              ],
              const SizedBox(height: 12),
              AuthButton(
                label: 'Envoyer le message',
                loadingLabel: 'Envoi...',
                isLoading: _isSending,
                webStyle: true,
                onPressed: _submit,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
