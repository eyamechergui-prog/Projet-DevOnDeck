import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/auth_colors.dart';
import '../config/register_options.dart';
import '../models/organization_profile.dart';
import '../models/selected_file.dart';
import '../providers/organization_profile_provider.dart';
import '../services/organization_profile_service.dart';
import '../utils/auth_validators.dart';
import '../utils/file_picking.dart';
import '../widgets/auth_dropdown_field.dart';
import '../widgets/auth_message_box.dart';
import '../widgets/auth_text_field.dart';

/// Onglets du profil organisation (OrganizationProfilePage.jsx : ?tab=settings).
enum OrganizationProfileTab { profile, settings }

/// Profil de l'organisation : même contenu, mêmes validations et même design
/// que OrganizationProfilePage.jsx / OrganizationProfilePage.module.css.
class OrganizationProfileScreen extends StatefulWidget {
  const OrganizationProfileScreen({
    required this.sessionEmail,
    required this.onRequestLogout,
    this.onOpenDirectory,
    this.onOpenOffers,
    this.onOpenMessages,
    this.initialTab = OrganizationProfileTab.profile,
    super.key,
  });

  final String sessionEmail;

  /// Déconnexion (l'écran parent affiche la confirmation puis ferme la session).
  final Future<void> Function() onRequestLogout;
  final VoidCallback? onOpenDirectory;
  final VoidCallback? onOpenOffers;
  final VoidCallback? onOpenMessages;
  final OrganizationProfileTab initialTab;

  @override
  State<OrganizationProfileScreen> createState() =>
      _OrganizationProfileScreenState();
}

class _OrganizationProfileScreenState extends State<OrganizationProfileScreen> {
  static const Color _dangerText = Color(0xFF8D3A2E);

  final _contactFullNameController = TextEditingController();
  final _contactRoleController = TextEditingController();
  final _emailController = TextEditingController();
  final _organizationNameController = TextEditingController();
  final _uniqueIdentifierController = TextEditingController();
  final _phoneController = TextEditingController();
  final _websiteController = TextEditingController();
  final _addressController = TextEditingController();
  final _cityTextController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late OrganizationProfileTab _tab;
  SelectedFile? _photoFile;
  String? _photoPreviewPath;

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
    _emailController.text = widget.sessionEmail;
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _contactFullNameController.dispose();
    _contactRoleController.dispose();
    _emailController.dispose();
    _organizationNameController.dispose();
    _uniqueIdentifierController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _addressController.dispose();
    _cityTextController.dispose();
    _descriptionController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final provider = context.read<OrganizationProfileProvider>();
    await provider.loadProfile();
    if (!mounted) return;
    _syncControllers(provider);
  }

  void _setText(TextEditingController controller, String value) {
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  void _syncControllers(OrganizationProfileProvider provider) {
    _setText(_contactFullNameController, provider.field('contactFullName'));
    _setText(_contactRoleController, provider.field('contactRole'));
    _setText(_emailController, _emailOf(provider));
    _setText(_organizationNameController, provider.field('organizationName'));
    _setText(_uniqueIdentifierController, provider.field('uniqueIdentifier'));
    _setText(_phoneController, provider.field('phone'));
    _setText(_websiteController, provider.field('website'));
    _setText(_addressController, provider.field('address'));
    _setText(_cityTextController, provider.field('city'));
    _setText(_descriptionController, provider.field('description'));
  }

  String _emailOf(OrganizationProfileProvider provider) {
    final profileEmail = provider.profile?.email ?? '';
    return profileEmail.isNotEmpty ? profileEmail : widget.sessionEmail;
  }

  void _selectTab(OrganizationProfileTab tab) {
    if (_tab == tab) return;
    FocusScope.of(context).unfocus();
    setState(() => _tab = tab);
    context.read<OrganizationProfileProvider>().clearProfileMessages();
  }

  void _onFieldChanged(String name, String value) {
    context.read<OrganizationProfileProvider>().updateField(name, value);
  }

  void _onCountryChanged(String value) {
    context.read<OrganizationProfileProvider>().updateField('country', value);
    _cityTextController.clear();
  }

  Future<void> _pickPhoto() async {
    final provider = context.read<OrganizationProfileProvider>();
    if (provider.isSaving) return;

    try {
      final file = await pickFile(allowedExtensions: imageExtensions);
      if (!mounted || file == null) return;

      if (!isValidImageFile(file)) {
        provider.setFieldError(
          'logo',
          'Image PNG, JPG ou WEBP uniquement (max 5 Mo).',
        );
        return;
      }

      setState(() {
        _photoFile = file;
        _photoPreviewPath = file.path;
      });
      provider.setFieldError('logo', null);
      provider.clearProfileMessages();
    } on FilePickingException catch (error) {
      if (!mounted) return;
      provider.setFieldError('logo', error.message);
    }
  }

  Future<void> _save() async {
    FocusScope.of(context).unfocus();
    final provider = context.read<OrganizationProfileProvider>();
    await provider.saveProfile(logo: _photoFile);
    if (!mounted) return;

    if (provider.messageIsSuccess == true) {
      setState(() {
        _photoFile = null;
        _photoPreviewPath = null;
      });
      _syncControllers(provider);
    }
  }

  void _reset() {
    FocusScope.of(context).unfocus();
    final provider = context.read<OrganizationProfileProvider>();
    provider.resetForm();
    setState(() {
      _photoFile = null;
      _photoPreviewPath = null;
    });
    _syncControllers(provider);
  }

  Future<void> _submitPassword() async {
    FocusScope.of(context).unfocus();
    final provider = context.read<OrganizationProfileProvider>();
    final success = await provider.changePassword(
      currentPassword: _currentPasswordController.text,
      newPassword: _newPasswordController.text,
      confirmPassword: _confirmPasswordController.text,
    );

    if (success && mounted) {
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmPasswordController.clear();
    }
  }

  String _initials(OrganizationProfileProvider provider) {
    final rawName = provider.field('organizationName').isNotEmpty
        ? provider.field('organizationName')
        : provider.field('contactFullName').isNotEmpty
        ? provider.field('contactFullName')
        : _emailOf(provider).isNotEmpty
        ? _emailOf(provider)
        : 'O';

    final parts = rawName
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    return parts.isEmpty ? 'O' : parts;
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AuthColors.bgWhite,
      child: SafeArea(
        top: false,
        child: Consumer<OrganizationProfileProvider>(
          builder: (context, provider, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 900;
                final pagePadding = EdgeInsets.symmetric(
                  horizontal: isWide ? 24 : 16,
                  vertical: isWide ? 36 : 24,
                );

                final sidebar = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildProfileCard(provider),
                    const SizedBox(height: 18),
                    _buildSideNav(),
                  ],
                );
                final main = Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildHeader(),
                    const SizedBox(height: 22),
                    if (provider.isLoading)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          'Chargement du profil...',
                          style: TextStyle(
                            color: AuthColors.textMuted,
                            fontSize: 14,
                          ),
                        ),
                      )
                    else if (_tab == OrganizationProfileTab.profile)
                      _buildProfileForm(provider)
                    else
                      _buildSettings(provider),
                  ],
                );

                return SingleChildScrollView(
                  padding: pagePadding,
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1200),
                      child: isWide
                          ? Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(width: 300, child: sidebar),
                                const SizedBox(width: 28),
                                Expanded(child: main),
                              ],
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                sidebar,
                                const SizedBox(height: 18),
                                main,
                              ],
                            ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration({Color? borderColor}) {
    return BoxDecoration(
      color: AuthColors.bgWhite,
      border: Border.all(color: borderColor ?? AuthColors.border),
      borderRadius: BorderRadius.circular(18),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF5C4A36).withValues(alpha: 0.08),
          blurRadius: 30,
          offset: const Offset(0, 12),
        ),
      ],
    );
  }

  Widget _buildProfileCard(OrganizationProfileProvider provider) {
    final profile = provider.profile;
    final logoError = provider.errors['logo'];
    final organizationName = provider.field('organizationName');
    final contactName = provider.field('contactFullName');
    final email = _emailOf(provider);

    return Container(
      padding: const EdgeInsets.fromLTRB(22, 28, 22, 24),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          _buildAvatar(profile, _initials(provider)),
          const SizedBox(height: 14),
          _ProfileSecondaryButton(
            label: 'Changer la photo',
            onPressed: provider.isSaving ? null : _pickPhoto,
            compact: true,
          ),
          const SizedBox(height: 8),
          const Text(
            'PNG, JPG ou WEBP — max 5 Mo',
            textAlign: TextAlign.center,
            style: TextStyle(color: AuthColors.textMuted, fontSize: 11.5),
          ),
          if (logoError != null && logoError.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                logoError,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AuthColors.error,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              organizationName.isNotEmpty ? organizationName : 'Mon organisation',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AuthColors.textMain,
                fontSize: 19,
                fontWeight: FontWeight.w700,
                height: 1.3,
              ),
            ),
          ),
          Text(
            contactName.isNotEmpty ? contactName : 'Responsable recruteur',
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AuthColors.textMuted,
              fontSize: 13.5,
            ),
          ),
          if (email.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                email,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AuthColors.textMuted,
                  fontSize: 12.5,
                ),
              ),
            ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AuthColors.bgBeige,
              border: Border.all(color: AuthColors.border),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'Espace Organisation',
              style: TextStyle(
                color: AuthColors.accent,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatar(OrganizationProfile? profile, String initials) {
    ImageProvider? image;
    if (_photoPreviewPath != null) {
      image = FileImage(File(_photoPreviewPath!));
    } else {
      final remoteUrl = OrganizationProfileService.assetUrl(profile?.logoUrl);
      if (remoteUrl != null) image = NetworkImage(remoteUrl);
    }

    final fallback = Center(
      child: Text(
        initials,
        style: const TextStyle(
          color: AuthColors.accent,
          fontSize: 32,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    return Container(
      width: 112,
      height: 112,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AuthColors.bgBeige,
        border: Border.all(color: AuthColors.bgBeige, width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C4A36).withValues(alpha: 0.12),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipOval(
        child: image == null
            ? fallback
            : Image(
                image: image,
                fit: BoxFit.cover,
                width: 112,
                height: 112,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }

  Widget _buildSideNav() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AuthColors.bgWhite,
        border: Border.all(color: AuthColors.border),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5C4A36).withValues(alpha: 0.06),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _NavItem(
            label: 'Mon profil',
            active: _tab == OrganizationProfileTab.profile,
            onTap: () => _selectTab(OrganizationProfileTab.profile),
          ),
          _NavItem(
            label: 'Paramètres',
            active: _tab == OrganizationProfileTab.settings,
            onTap: () => _selectTab(OrganizationProfileTab.settings),
          ),
          _NavItem(label: 'Espace organisation', onTap: widget.onOpenDirectory),
          _NavItem(label: 'Mes offres', onTap: widget.onOpenOffers),
          _NavItem(label: 'Messages', onTap: widget.onOpenMessages),
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: const BoxDecoration(
              border: Border(
                top: BorderSide(color: AuthColors.borderSubtle),
              ),
            ),
            child: _NavItem(
              label: 'Se déconnecter',
              color: _dangerText,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(10),
              ),
              onTap: () => widget.onRequestLogout(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final isProfile = _tab == OrganizationProfileTab.profile;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'DEVONDECK',
          style: TextStyle(
            color: AuthColors.accent,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          isProfile ? "Profil de l'organisation" : 'Paramètres du compte',
          style: const TextStyle(
            color: AuthColors.textMain,
            fontSize: 26,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.5,
            height: 1.25,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isProfile
              ? "Les informations saisies lors de l'inscription sont chargées "
                    'automatiquement et peuvent être modifiées ici.'
              : 'Gérez la sécurité de votre compte et les accès à votre espace.',
          style: const TextStyle(
            color: AuthColors.textMuted,
            fontSize: 14.5,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileForm(OrganizationProfileProvider provider) {
    final isPhone = MediaQuery.sizeOf(context).width <= 640;

    return Container(
      padding: EdgeInsets.all(isPhone ? 16 : 28),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (provider.message != null && provider.message!.isNotEmpty) ...[
            AuthMessageBox(
              message: provider.message!,
              isError: provider.messageIsSuccess != true,
            ),
            const SizedBox(height: 22),
          ],
          _buildRecruiterSection(provider),
          Container(
            height: 1,
            color: AuthColors.borderSubtle,
            margin: const EdgeInsets.symmetric(vertical: 22),
          ),
          _buildOrganizationSection(provider),
          const SizedBox(height: 22),
          _buildProfileActions(provider, isPhone),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title.toUpperCase(),
      style: const TextStyle(
        color: AuthColors.textMain,
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.6,
      ),
    );
  }

  Widget _buildRecruiterSection(OrganizationProfileProvider provider) {
    final errors = provider.errors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle('Responsable recruteur'),
        const SizedBox(height: 16),
        _responsiveGrid([
          AuthTextField(
            label: 'Nom et prénom du responsable',
            isRequired: true,
            controller: _contactFullNameController,
            error: errors['contactFullName'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('contactFullName', value),
          ),
          AuthTextField(
            label: 'Fonction / Poste du contact',
            controller: _contactRoleController,
            error: errors['contactRole'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('contactRole', value),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AuthTextField(
                label: 'Email professionnel',
                controller: _emailController,
                enabled: false,
                borderRadius: 8,
                keyboardType: TextInputType.emailAddress,
              ),
              const Padding(
                padding: EdgeInsets.only(top: 6),
                child: Text(
                  "L'email de connexion ne peut pas être modifié ici.",
                  style: TextStyle(color: AuthColors.textMuted, fontSize: 12),
                ),
              ),
            ],
          ),
        ]),
      ],
    );
  }

  Widget _buildOrganizationSection(OrganizationProfileProvider provider) {
    final errors = provider.errors;
    final isTunisia = provider.field('country') == 'Tunisie';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildSectionTitle("Informations sur l'organisation"),
        const SizedBox(height: 16),
        _responsiveGrid([
          AuthTextField(
            label: "Nom de l'organisation",
            isRequired: true,
            controller: _organizationNameController,
            error: errors['organizationName'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('organizationName', value),
          ),
          AuthTextField(
            label: 'Identifiant unique (RC / RNE / MF)',
            isRequired: true,
            controller: _uniqueIdentifierController,
            error: errors['uniqueIdentifier'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('uniqueIdentifier', value),
          ),
          AuthDropdownField(
            label: "Secteur d'activité",
            isRequired: true,
            options: sectors,
            value: provider.field('sector'),
            hint: 'Sélectionnez un secteur',
            error: errors['sector'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            onChanged: (value) => _onFieldChanged('sector', value),
          ),
          AuthDropdownField(
            label: "Taille de l'organisation",
            options: companySizes,
            value: provider.field('companySize'),
            hint: 'Sélectionnez une taille',
            error: errors['companySize'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            onChanged: (value) => _onFieldChanged('companySize', value),
          ),
          AuthTextField(
            label: 'Téléphone',
            isRequired: true,
            controller: _phoneController,
            error: errors['phone'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('phone', value),
          ),
          AuthTextField(
            label: 'Site web',
            hint: 'https://www.entreprise.com',
            controller: _websiteController,
            error: errors['website'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            keyboardType: TextInputType.url,
            textInputAction: TextInputAction.next,
            onChanged: (value) => _onFieldChanged('website', value),
          ),
          AuthDropdownField(
            label: 'Pays',
            isRequired: true,
            options: countries,
            value: provider.field('country'),
            hint: 'Sélectionnez un pays',
            error: errors['country'],
            enabled: !provider.isSaving,
            borderRadius: 8,
            onChanged: _onCountryChanged,
          ),
          if (isTunisia)
            AuthDropdownField(
              label: 'Ville / Gouvernorat',
              isRequired: true,
              options: tunisiaGovernorates,
              value: provider.field('city'),
              hint: 'Sélectionnez un gouvernorat',
              error: errors['city'],
              enabled: !provider.isSaving,
              borderRadius: 8,
              onChanged: (value) => _onFieldChanged('city', value),
            )
          else
            AuthTextField(
              label: 'Ville / Gouvernorat',
              isRequired: true,
              hint: 'Votre ville',
              controller: _cityTextController,
              error: errors['city'],
              enabled: !provider.isSaving,
              borderRadius: 8,
              textInputAction: TextInputAction.next,
              onChanged: (value) => _onFieldChanged('city', value),
            ),
        ]),
        const SizedBox(height: 16),
        AuthTextField(
          label: 'Emplacement (adresse)',
          isRequired: true,
          controller: _addressController,
          error: errors['address'],
          enabled: !provider.isSaving,
          borderRadius: 8,
          textInputAction: TextInputAction.next,
          onChanged: (value) => _onFieldChanged('address', value),
        ),
        const SizedBox(height: 16),
        AuthTextField(
          label: "Description de l'organisation",
          isRequired: true,
          controller: _descriptionController,
          error: errors['description'],
          enabled: !provider.isSaving,
          borderRadius: 8,
          multiline: true,
          textInputAction: TextInputAction.newline,
          onChanged: (value) => _onFieldChanged('description', value),
        ),
      ],
    );
  }

  Widget _buildProfileActions(
    OrganizationProfileProvider provider,
    bool isPhone,
  ) {
    final reset = _ProfileSecondaryButton(
      label: 'Réinitialiser',
      onPressed: provider.isSaving ? null : _reset,
      expand: isPhone,
    );
    final save = _ProfilePrimaryButton(
      label: 'Enregistrer les modifications',
      loadingLabel: 'Enregistrement...',
      isLoading: provider.isSaving,
      onPressed: _save,
      expand: isPhone,
    );

    if (isPhone) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [save, const SizedBox(height: 12), reset],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [reset, const SizedBox(width: 12), save],
    );
  }

  Widget _buildSettings(OrganizationProfileProvider provider) {
    final isPhone = MediaQuery.sizeOf(context).width <= 640;
    final cardPadding = EdgeInsets.all(isPhone ? 16 : 28);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: cardPadding,
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('Compte'),
              const SizedBox(height: 16),
              _buildAccountInfo(provider),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: cardPadding,
          decoration: _cardDecoration(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('Sécurité'),
              const SizedBox(height: 12),
              const Text(
                'Modifiez le mot de passe de votre compte organisation.',
                style: TextStyle(
                  color: AuthColors.textMuted,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              if (provider.passwordMessage != null &&
                  provider.passwordMessage!.isNotEmpty) ...[
                AuthMessageBox(
                  message: provider.passwordMessage!,
                  isError: provider.passwordMessageIsSuccess != true,
                ),
                const SizedBox(height: 16),
              ],
              AuthTextField(
                label: 'Mot de passe actuel',
                controller: _currentPasswordController,
                enabled: !provider.isChangingPassword,
                obscureText: true,
                borderRadius: 8,
                textInputAction: TextInputAction.next,
                onChanged: (_) => provider.clearPasswordMessages(),
              ),
              const SizedBox(height: 16),
              _responsiveGrid([
                AuthTextField(
                  label: 'Nouveau mot de passe',
                  controller: _newPasswordController,
                  enabled: !provider.isChangingPassword,
                  obscureText: true,
                  borderRadius: 8,
                  textInputAction: TextInputAction.next,
                  onChanged: (_) => provider.clearPasswordMessages(),
                ),
                AuthTextField(
                  label: 'Confirmer le mot de passe',
                  controller: _confirmPasswordController,
                  enabled: !provider.isChangingPassword,
                  obscureText: true,
                  borderRadius: 8,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => provider.clearPasswordMessages(),
                  onSubmitted: (_) => _submitPassword(),
                ),
              ]),
              const SizedBox(height: 22),
              Align(
                alignment: isPhone ? Alignment.center : Alignment.centerRight,
                child: _ProfilePrimaryButton(
                  label: 'Mettre à jour le mot de passe',
                  loadingLabel: 'Mise à jour...',
                  isLoading: provider.isChangingPassword,
                  onPressed: _submitPassword,
                  expand: isPhone,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: cardPadding,
          decoration: _cardDecoration(borderColor: AuthColors.errorBorder),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildSectionTitle('Session'),
              const SizedBox(height: 12),
              const Text(
                'Déconnectez-vous de votre espace organisation sur cet appareil.',
                style: TextStyle(
                  color: AuthColors.textMuted,
                  fontSize: 13.5,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: isPhone ? Alignment.center : Alignment.centerRight,
                child: _ProfileSecondaryButton(
                  label: 'Se déconnecter',
                  onPressed: widget.onRequestLogout,
                  expand: isPhone,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAccountInfo(OrganizationProfileProvider provider) {
    final profile = provider.profile;
    final email = _emailOf(provider);
    final role = (profile?.contactFullName ?? '').isNotEmpty
        ? profile!.contactFullName
        : 'ORGANISATION';

    final items = [
      _InfoItem(label: 'Email', value: email),
      _InfoItem(label: 'Rôle', value: role),
      const _InfoItem(label: 'Type de compte', value: 'Organisation'),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final threeColumns = constraints.maxWidth >= 560;
        if (!threeColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++) ...[
                items[i],
                if (i != items.length - 1) const SizedBox(height: gap),
              ],
            ],
          );
        }
        final width = (constraints.maxWidth - gap * 2) / 3;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < items.length; i++) ...[
              SizedBox(width: width, child: items[i]),
              if (i != items.length - 1) const SizedBox(width: gap),
            ],
          ],
        );
      },
    );
  }

  /// Grille responsive des champs : 2 colonnes comme le CSS web dès que la
  /// largeur le permet, 1 colonne sur téléphone.
  Widget _responsiveGrid(List<Widget> children) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 16.0;
        final twoColumns = constraints.maxWidth >= 560;
        if (!twoColumns) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                children[i],
                if (i != children.length - 1) const SizedBox(height: gap),
              ],
            ],
          );
        }
        final width = (constraints.maxWidth - gap) / 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.label,
    this.active = false,
    this.color,
    this.borderRadius,
    this.onTap,
  });

  final String label;
  final bool active;
  final Color? color;
  final BorderRadius? borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(10);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Ink(
          height: 42,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: active ? AuthColors.bgBeigeStrong : Colors.transparent,
            border: Border.all(
              color: active ? AuthColors.primaryBorder : Colors.transparent,
            ),
            borderRadius: radius,
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label,
              style: TextStyle(
                color: color ?? (active ? AuthColors.primaryText : AuthColors.textMain),
                fontSize: 14,
                fontWeight: active ? FontWeight.w600 : FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoItem extends StatelessWidget {
  const _InfoItem({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 4),
          child: Text(
            label,
            style: const TextStyle(
              color: AuthColors.textMuted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AuthColors.textMain,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _ProfilePrimaryButton extends StatelessWidget {
  const _ProfilePrimaryButton({
    required this.label,
    required this.loadingLabel,
    required this.isLoading,
    required this.onPressed,
    this.expand = false,
  });

  final String label;
  final String loadingLabel;
  final bool isLoading;
  final VoidCallback onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final content = Opacity(
      opacity: isLoading ? 0.6 : 1,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            decoration: BoxDecoration(
              color: AuthColors.bgBeigeStrong,
              border: Border.all(color: AuthColors.primaryBorder),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (isLoading) ...[
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: AuthColors.primaryText,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],
                  Flexible(
                    child: Text(
                      isLoading ? loadingLabel : label,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AuthColors.primaryText,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: content) : content;
  }
}

class _ProfileSecondaryButton extends StatelessWidget {
  const _ProfileSecondaryButton({
    required this.label,
    required this.onPressed,
    this.compact = false,
    this.expand = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool compact;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    final content = Opacity(
      opacity: enabled ? 1 : 0.6,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(8),
          child: Ink(
            height: compact ? 36 : 44,
            padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 18),
            decoration: BoxDecoration(
              color: compact ? AuthColors.bgBeigeStrong : AuthColors.bgWhite,
              border: Border.all(
                color: compact ? AuthColors.primaryBorder : AuthColors.border,
              ),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: compact
                      ? AuthColors.primaryText
                      : AuthColors.textMain,
                  fontSize: compact ? 13 : 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return expand ? SizedBox(width: double.infinity, child: content) : content;
  }
}
