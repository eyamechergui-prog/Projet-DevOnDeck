import 'package:flutter/material.dart';

import '../models/organization_profile.dart';
import '../services/organization_profile_service.dart';

/// Actions du menu compte organisation, identiques au menu de AppHeader.jsx.
enum OrganizationAccountMenuAction {
  profile,
  organization,
  offers,
  candidatures,
  messages,
  developers,
  search,
  settings,
  logout,
}

/// Menu compte de l'espace organisation (avatar + menu déroulant).
/// Reprend le comportement et la charte de AppHeader.jsx /
/// AppLayout.module.css : en-tête avec logo, nom et rôle, liens de
/// navigation, paramètres puis déconnexion.
class OrganizationAccountMenu extends StatelessWidget {
  const OrganizationAccountMenu({
    required this.email,
    required this.profile,
    required this.activeTabIndex,
    required this.profileTab,
    required this.onOpened,
    required this.onSelected,
    super.key,
  });

  final String email;
  final OrganizationProfile? profile;
  final int activeTabIndex;

  /// Onglet actif dans la page profil (profil ou paramètres).
  final bool profileTab;
  final VoidCallback onOpened;
  final ValueChanged<OrganizationAccountMenuAction> onSelected;

  static const Color _beige = Color(0xFFF3F0E7);
  static const Color _brown = Color(0xFF594936);
  static const Color _text = Color(0xFF242424);
  static const Color _muted = Color(0xFF737373);
  static const Color _border = Color(0xFFE2DED6);

  String get _displayName {
    final organizationName = profile?.organizationName ?? '';
    if (organizationName.isNotEmpty) return organizationName;
    final contactName = profile?.contactFullName ?? '';
    if (contactName.isNotEmpty) return contactName;
    return email;
  }

  String get _subtitle {
    final role = profile?.contactRole ?? '';
    return role.isNotEmpty ? role : 'Organisation';
  }

  String? get _avatarUrl => OrganizationProfileService.assetUrl(profile?.logoUrl);

  static String _initialsOf(String value) {
    final text = value.trim();
    if (text.isEmpty) return 'DD';
    return text
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final menuWidth = (310.0 < screenWidth - 32)
        ? 310.0
        : screenWidth - 32;

    return PopupMenuButton<OrganizationAccountMenuAction>(
      tooltip: 'Menu du compte',
      onOpened: onOpened,
      onSelected: onSelected,
      offset: const Offset(0, 8),
      color: Colors.white,
      surfaceTintColor: Colors.transparent,
      elevation: 12,
      shadowColor: Colors.black.withValues(alpha: 0.16),
      constraints: BoxConstraints(
        minWidth: menuWidth,
        maxWidth: menuWidth,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: const BorderSide(color: _border),
      ),
      itemBuilder: (context) => [
        PopupMenuItem<OrganizationAccountMenuAction>(
          enabled: false,
          height: 68,
          padding: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                _AccountAvatar(
                  initials: _initialsOf(_displayName),
                  imageUrl: _avatarUrl,
                  size: 42,
                  fontSize: 14,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _text,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _muted,
                          fontSize: 12.5,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const PopupMenuDivider(
          height: 9,
          thickness: 1,
          indent: 12,
          endIndent: 12,
          color: _border,
        ),
        _item(
          OrganizationAccountMenuAction.profile,
          'Mon profil',
          Icons.person_outline,
          active: activeTabIndex == 3 && profileTab,
        ),
        _item(
          OrganizationAccountMenuAction.organization,
          'Espace organisation',
          Icons.home_outlined,
        ),
        _item(
          OrganizationAccountMenuAction.offers,
          'Mes offres',
          Icons.work_outline,
          active: activeTabIndex == 2,
        ),
        _item(
          OrganizationAccountMenuAction.candidatures,
          'Candidatures reçues',
          Icons.inbox_outlined,
        ),
        _item(
          OrganizationAccountMenuAction.messages,
          'Messages',
          Icons.mail_outline,
        ),
        _item(
          OrganizationAccountMenuAction.developers,
          'Développeurs',
          Icons.groups_outlined,
          active: activeTabIndex == 0,
        ),
        _item(
          OrganizationAccountMenuAction.search,
          'Recherche',
          Icons.search,
          active: activeTabIndex == 1,
        ),
        const PopupMenuDivider(
          height: 9,
          thickness: 1,
          indent: 12,
          endIndent: 12,
          color: _border,
        ),
        _item(
          OrganizationAccountMenuAction.settings,
          'Paramètres',
          Icons.settings_outlined,
          active: activeTabIndex == 3 && !profileTab,
        ),
        const PopupMenuDivider(
          height: 9,
          thickness: 1,
          indent: 12,
          endIndent: 12,
          color: _border,
        ),
        _item(
          OrganizationAccountMenuAction.logout,
          'Se déconnecter',
          Icons.logout,
        ),
      ],
      child: Container(
        width: 44,
        height: 44,
        margin: const EdgeInsets.symmetric(horizontal: 4),
        decoration: BoxDecoration(
          color: _beige,
          shape: BoxShape.circle,
          border: Border.all(color: _border),
        ),
        child: _AccountAvatar(
          initials: _initialsOf(_displayName),
          imageUrl: _avatarUrl,
          size: 42,
          fontSize: 13,
          borderWidth: 0,
        ),
      ),
    );
  }

  PopupMenuItem<OrganizationAccountMenuAction> _item(
    OrganizationAccountMenuAction action,
    String label,
    IconData icon, {
    bool active = false,
  }) {
    return PopupMenuItem<OrganizationAccountMenuAction>(
      value: action,
      height: 42,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        height: 38,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: active ? _beige : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: active ? _brown : _muted,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: active ? _brown : _text,
                  fontSize: 14.5,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountAvatar extends StatelessWidget {
  const _AccountAvatar({
    required this.initials,
    required this.imageUrl,
    required this.size,
    required this.fontSize,
    this.borderWidth = 1,
  });

  final String initials;
  final String? imageUrl;
  final double size;
  final double fontSize;
  final double borderWidth;

  @override
  Widget build(BuildContext context) {
    final fallback = Center(
      child: Text(
        initials,
        style: TextStyle(
          color: OrganizationAccountMenu._brown,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.3,
        ),
      ),
    );

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: OrganizationAccountMenu._beige,
        shape: BoxShape.circle,
        border: borderWidth > 0
            ? Border.all(
                color: OrganizationAccountMenu._border,
                width: borderWidth,
              )
            : null,
      ),
      child: ClipOval(
        child: imageUrl == null
            ? fallback
            : Image.network(
                imageUrl!,
                fit: BoxFit.cover,
                width: size,
                height: size,
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );
  }
}
