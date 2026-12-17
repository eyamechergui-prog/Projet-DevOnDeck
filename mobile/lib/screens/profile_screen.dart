import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/profile_colors.dart';
import '../models/developer_profile.dart';
import '../providers/profile_provider.dart';
import '../utils/profile_validators.dart';
import '../widgets/profile_action_buttons.dart';
import '../widgets/profile_card.dart';
import '../widgets/profile_form_field.dart';
import '../widgets/profile_status_message.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _titleController = TextEditingController();
  final _locationController = TextEditingController();
  final _bioController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<ProfileProvider>();
      await provider.loadProfile();
      if (mounted && provider.hasLoaded) {
        _syncControllers(provider.profile);
      }
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _titleController.dispose();
    _locationController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _syncControllers(DeveloperProfile profile) {
    _setControllerText(_firstNameController, profile.firstName);
    _setControllerText(_lastNameController, profile.lastName);
    _setControllerText(_titleController, profile.title);
    _setControllerText(_locationController, profile.location);
    _setControllerText(_bioController, profile.bio);
  }

  void _setControllerText(TextEditingController controller, String value) {
    controller.value = TextEditingValue(
      text: value,
      selection: TextSelection.collapsed(offset: value.length),
    );
  }

  Future<void> _save(ProfileProvider provider) async {
    await provider.saveProfile();
    if (mounted && provider.messageIsSuccess == true) {
      _syncControllers(provider.profile);
    }
  }

  void _cancel(ProfileProvider provider) {
    provider.cancelChanges();
    _syncControllers(provider.profile);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.pageBackground,
      body: SafeArea(
        child: Consumer<ProfileProvider>(
          builder: (context, provider, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth < 860
                    ? constraints.maxWidth
                    : 860.0;
                final isWide = contentWidth >= 640;
                final cardPadding = EdgeInsets.all(isWide ? 32 : 20);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: SizedBox(
                      width: contentWidth,
                      child: ListView(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWide ? 24 : 16,
                          vertical: isWide ? 40 : 24,
                        ),
                        children: [
                          _buildHeader(cardPadding),
                          const SizedBox(height: 24),
                          if (provider.isLoading)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 20),
                              child: Center(
                                child: Text(
                                  'Chargement du profil...',
                                  style: TextStyle(color: ProfileColors.muted),
                                ),
                              ),
                            )
                          else if (provider.loadError != null)
                            ProfileStatusMessage(
                              message: provider.loadError!,
                              isSuccess: false,
                            )
                          else
                            _buildForm(provider, isWide, cardPadding),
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

  Widget _buildHeader(EdgeInsetsGeometry padding) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: ProfileColors.white,
        border: Border.all(color: ProfileColors.cardBorder),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF134A33).withValues(alpha: 0.08),
            blurRadius: 35,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'DevOnDeck',
            style: TextStyle(
              color: ProfileColors.green,
              fontWeight: FontWeight.w800,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mon profil développeur',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: ProfileColors.heading,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Mettez à jour vos informations et votre expertise.',
            textAlign: TextAlign.center,
            style: TextStyle(color: ProfileColors.muted, height: 1.6),
          ),
        ],
      ),
    );
  }

  Widget _buildForm(
    ProfileProvider provider,
    bool isWide,
    EdgeInsetsGeometry cardPadding,
  ) {
    return Column(
      children: [
        ProfileCard(
          title: 'Informations personnelles',
          padding: cardPadding,
          child: Column(
            children: [
              _buildFieldRow(
                isWide,
                _field(
                  'Prénom',
                  'firstName',
                  _firstNameController,
                  firstNameMaxLength,
                  provider,
                ),
                _field(
                  'Nom',
                  'lastName',
                  _lastNameController,
                  lastNameMaxLength,
                  provider,
                ),
              ),
              const SizedBox(height: 18),
              _buildFieldRow(
                isWide,
                _field(
                  'Titre professionnel',
                  'title',
                  _titleController,
                  titleMaxLength,
                  provider,
                ),
                _field(
                  'Localisation',
                  'location',
                  _locationController,
                  locationMaxLength,
                  provider,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ProfileCard(
          title: 'Biographie',
          padding: cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ProfileFormField(
                label: 'Bio',
                controller: _bioController,
                maxLength: bioMaxLength,
                multiline: true,
                error: provider.errors['bio'],
                onChanged: (value) => provider.updateField('bio', value),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  '${_bioController.text.length} / $bioMaxLength',
                  style: const TextStyle(color: ProfileColors.muted),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        ProfileActionButtons(
          isWide: isWide,
          canSave: provider.isDirty,
          isSaving: provider.isSaving,
          onSave: () => _save(provider),
          onCancel: () => _cancel(provider),
        ),
        if (provider.message case final message?)
          ProfileStatusMessage(
            message: message,
            isSuccess: provider.messageIsSuccess == true,
          ),
      ],
    );
  }

  Widget _field(
    String label,
    String name,
    TextEditingController controller,
    int maxLength,
    ProfileProvider provider,
  ) {
    return ProfileFormField(
      label: label,
      controller: controller,
      maxLength: maxLength,
      error: provider.errors[name],
      onChanged: (value) => provider.updateField(name, value),
    );
  }

  Widget _buildFieldRow(bool isWide, Widget first, Widget second) {
    if (!isWide) {
      return Column(children: [first, const SizedBox(height: 18), second]);
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: first),
        const SizedBox(width: 18),
        Expanded(child: second),
      ],
    );
  }
}
