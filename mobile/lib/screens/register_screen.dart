import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';
import '../models/auth_session.dart';
import '../models/selected_file.dart';
import '../services/auth_service.dart';
import '../widgets/auth_message_box.dart';
import '../widgets/developer_register_form.dart';
import '../widgets/devondeck_brand.dart';
import '../widgets/organization_register_form.dart';

/// Écran d'inscription (US-20 et US-21) : un sélecteur "Développeur /
/// Organisation" et le formulaire correspondant, comme Register.jsx.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  String _accountType = UserRole.developer;
  bool _isLoading = false;
  String? _successMessage;

  void _switchType(String newType) {
    if (_isLoading || newType == _accountType) return;
    setState(() {
      _accountType = newType;
      _successMessage = null;
    });
  }

  /// Envoie l'inscription. Les erreurs (AuthApiException) sont relancées
  /// pour que le formulaire les affiche.
  Future<void> _register(
    Future<String> Function(AuthService service) send,
    String email,
  ) async {
    // Empêche le double envoi.
    if (_isLoading) return;
    setState(() => _isLoading = true);

    try {
      final message = await send(context.read<AuthService>());
      if (!mounted) return;
      setState(
        () => _successMessage = '$message Redirection vers la connexion...',
      );

      await Future<void>.delayed(const Duration(milliseconds: 1500));
      if (mounted) Navigator.of(context).pop(email);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _registerDeveloper(
    Map<String, String> fields,
    SelectedFile? avatar,
    SelectedFile? resume,
  ) {
    return _register(
      (service) => service.registerDeveloper(
        fields: fields,
        avatar: avatar,
        resume: resume,
      ),
      fields['email'] ?? '',
    );
  }

  Future<void> _registerOrganization(
    Map<String, String> fields,
    SelectedFile? logo,
  ) {
    return _register(
      (service) => service.registerOrganization(fields: fields, logo: logo),
      fields['email'] ?? '',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDeveloper = _accountType == UserRole.developer;

    return Scaffold(
      backgroundColor: AuthColors.registerBackground,
      appBar: AppBar(
        backgroundColor: AuthColors.registerBackground,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: AuthColors.registerGreen),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
              children: [
                const DevOnDeckBrand(fontSize: 32),
                const SizedBox(height: 20),
                _buildSwitcher(),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.fromLTRB(18, 24, 18, 24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: ProfileColors.cardBorder),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.07),
                        blurRadius: 30,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isDeveloper
                            ? 'Créer un compte Développeur'
                            : 'Créer un compte Organisation',
                        style: const TextStyle(
                          color: Color(0xFF222222),
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        isDeveloper
                            ? 'Valorisez vos compétences et postulez aux meilleures offres tech.'
                            : 'Publiez vos offres tech et trouvez les meilleurs profils.',
                        style: const TextStyle(
                          color: AuthColors.registerMuted,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 24),
                      if (_successMessage != null)
                        AuthMessageBox(
                          message: _successMessage!,
                          isError: false,
                        )
                      else if (isDeveloper)
                        DeveloperRegisterForm(
                          key: const ValueKey('developer-form'),
                          isLoading: _isLoading,
                          onSubmit: _registerDeveloper,
                        )
                      else
                        OrganizationRegisterForm(
                          key: const ValueKey('organization-form'),
                          isLoading: _isLoading,
                          onSubmit: _registerOrganization,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Wrap(
                  alignment: WrapAlignment.center,
                  children: [
                    const Text(
                      'Vous avez déjà un compte ? ',
                      style: TextStyle(color: Color(0xFF666666)),
                    ),
                    GestureDetector(
                      onTap: _isLoading
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: const Text(
                        'Se connecter',
                        style: TextStyle(
                          color: AuthColors.registerGreen,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Les deux onglets "Développeur" / "Organisation".
  Widget _buildSwitcher() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: ProfileColors.cardBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _SwitcherTab(
              title: 'Développeur',
              subtitle: 'Un emploi / Opportunités tech',
              isActive: _accountType == UserRole.developer,
              onTap: () => _switchType(UserRole.developer),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _SwitcherTab(
              title: 'Organisation',
              subtitle: 'Publier des annonces / Recruter',
              isActive: _accountType == UserRole.organization,
              onTap: () => _switchType(UserRole.organization),
            ),
          ),
        ],
      ),
    );
  }
}

class _SwitcherTab extends StatelessWidget {
  const _SwitcherTab({
    required this.title,
    required this.subtitle,
    required this.isActive,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
        decoration: BoxDecoration(
          color: isActive ? AuthColors.chipBackground : Colors.transparent,
          border: Border.all(
            color: isActive ? AuthColors.registerGreen : Colors.transparent,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: isActive
                    ? AuthColors.registerGreen
                    : ProfileColors.heading,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Color(0xFF5F7368), fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}
