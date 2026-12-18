import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../config/profile_colors.dart';
import '../providers/auth_provider.dart';
import '../utils/auth_validators.dart';
import '../widgets/auth_button.dart';
import '../widgets/auth_message_box.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/devondeck_brand.dart';
import 'register_screen.dart';

/// Écran de connexion commun aux développeurs et aux organisations (US-22).
/// Mise en page inspirée de Login.jsx / Login.module.css.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  Map<String, String> _errors = {};
  String? _generalError;
  String? _successMessage;
  bool _showPassword = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Efface les messages dès que l'utilisateur modifie un champ.
  void _clearMessages(String field) {
    setState(() {
      _errors = {..._errors}..remove(field);
      _generalError = null;
      _successMessage = null;
    });
    context.read<AuthProvider>().clearInfoMessage();
  }

  Future<void> _submit() async {
    // Empêche le double envoi.
    if (_isLoading) return;
    FocusScope.of(context).unfocus();

    final errors = validateLogin(
      email: _emailController.text,
      password: _passwordController.text,
    );
    setState(() {
      _errors = errors;
      _generalError = null;
      _successMessage = null;
    });
    if (errors.isNotEmpty) return;

    setState(() => _isLoading = true);
    final auth = context.read<AuthProvider>();
    final error = await auth.login(
      _emailController.text.trim(),
      _passwordController.text,
    );

    // Si la connexion a réussi, AuthGate a déjà remplacé cet écran.
    if (!mounted) return;
    setState(() {
      _isLoading = false;
      _generalError = error;
    });
  }

  Future<void> _openRegister() async {
    // L'écran d'inscription renvoie l'email du compte créé.
    final createdEmail = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => const RegisterScreen()));

    if (!mounted || createdEmail == null) return;
    setState(() {
      _emailController.text = createdEmail;
      _passwordController.clear();
      _successMessage = 'Compte créé avec succès. Vous pouvez vous connecter.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final infoMessage = context.watch<AuthProvider>().infoMessage;

    return Scaffold(
      backgroundColor: AuthColors.loginBackground,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Container(
                padding: const EdgeInsets.fromLTRB(22, 32, 22, 28),
                decoration: BoxDecoration(
                  color: ProfileColors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: ProfileColors.cardBorder),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF134A33).withValues(alpha: 0.12),
                      blurRadius: 35,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const DevOnDeckBrand(),
                    const SizedBox(height: 28),
                    const Text(
                      'Connexion',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ProfileColors.heading,
                        fontSize: 30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Bienvenue sur votre plateforme de recrutement.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ProfileColors.muted,
                        fontSize: 16,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    if (infoMessage != null) ...[
                      AuthMessageBox(message: infoMessage),
                      const SizedBox(height: 18),
                    ],
                    if (_successMessage != null) ...[
                      AuthMessageBox(message: _successMessage!, isError: false),
                      const SizedBox(height: 18),
                    ],
                    AuthTextField(
                      label: 'Adresse email',
                      hint: 'Votre adresse email',
                      controller: _emailController,
                      error: _errors['email'],
                      enabled: !_isLoading,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      onChanged: (_) => _clearMessages('email'),
                    ),
                    const SizedBox(height: 20),
                    AuthTextField(
                      label: 'Mot de passe',
                      hint: 'Votre mot de passe',
                      controller: _passwordController,
                      error: _errors['password'],
                      enabled: !_isLoading,
                      obscureText: !_showPassword,
                      keyboardType: TextInputType.visiblePassword,
                      textInputAction: TextInputAction.done,
                      onChanged: (_) => _clearMessages('password'),
                      onSubmitted: (_) => _submit(),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: _isLoading
                            ? null
                            : () => setState(
                                () => _showPassword = !_showPassword,
                              ),
                        child: Text(
                          _showPassword
                              ? 'Masquer le mot de passe'
                              : 'Afficher le mot de passe',
                          style: const TextStyle(color: ProfileColors.green),
                        ),
                      ),
                    ),
                    if (_generalError != null) ...[
                      AuthMessageBox(message: _generalError!),
                      const SizedBox(height: 16),
                    ],
                    AuthButton(
                      label: 'Se connecter',
                      loadingLabel: 'Connexion en cours...',
                      isLoading: _isLoading,
                      onPressed: _submit,
                    ),
                    const SizedBox(height: 20),
                    Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          "Vous n'avez pas encore de compte ? ",
                          style: TextStyle(color: ProfileColors.muted),
                        ),
                        GestureDetector(
                          onTap: _isLoading ? null : _openRegister,
                          child: const Text(
                            'Créer un compte',
                            style: TextStyle(
                              color: ProfileColors.green,
                              fontWeight: FontWeight.w700,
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
        ),
      ),
    );
  }
}
