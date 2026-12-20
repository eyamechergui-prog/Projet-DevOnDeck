// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../config/profile_colors.dart';
import '../providers/developer_directory_provider.dart';
import '../providers/message_provider.dart';
import '../widgets/contact_developer_sheet.dart';
import '../widgets/available_developer_card.dart';
import '../widgets/profile_status_message.dart';

class DeveloperDirectoryScreen extends StatefulWidget {
  const DeveloperDirectoryScreen({this.onOpenSearch, super.key});

  final VoidCallback? onOpenSearch;

  @override
  State<DeveloperDirectoryScreen> createState() =>
      _DeveloperDirectoryScreenState();
}

class _DeveloperDirectoryScreenState extends State<DeveloperDirectoryScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeveloperDirectoryProvider>().loadDevelopers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ProfileColors.pageBackground,
      body: SafeArea(
        child: Consumer<DeveloperDirectoryProvider>(
          builder: (context, provider, _) {
            return LayoutBuilder(
              builder: (context, constraints) {
                final contentWidth = constraints.maxWidth < 860
                    ? constraints.maxWidth
                    : 860.0;
                final isWide = contentWidth >= 640;
                final cardPadding = EdgeInsets.all(isWide ? 28 : 20);

                return Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 860),
                    child: SizedBox(
                      width: contentWidth,
                      child: RefreshIndicator(
                        color: ProfileColors.green,
                        onRefresh: provider.loadDevelopers,
                        child: ListView(
                          padding: EdgeInsets.symmetric(
                            horizontal: isWide ? 24 : 16,
                            vertical: isWide ? 32 : 20,
                          ),
                          children: [
                            _buildHeader(provider, cardPadding, isWide),
                            const SizedBox(height: 20),
                            if (provider.isLoading)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 28),
                                child: Center(
                                  child: Text(
                                    'Chargement des développeurs disponibles...',
                                    style: TextStyle(
                                      color: ProfileColors.muted,
                                    ),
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
                                  onPressed: provider.loadDevelopers,
                                  child: const Text('Réessayer'),
                                ),
                              ),
                            ] else if (provider.developers.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: ProfileColors.white,
                                  border: Border.all(
                                    color: ProfileColors.cardBorder,
                                  ),
                                  borderRadius: BorderRadius.circular(18),
                                ),
                                child: const Text(
                                  'Aucun développeur disponible pour le moment.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: ProfileColors.muted),
                                ),
                              )
                            else
                              ...provider.developers.map(
                                (developer) => Padding(
                                  padding: const EdgeInsets.only(bottom: 16),
                                  child: AvailableDeveloperCard(
                                    developer: developer,
                                    onContact: () => showContactDeveloperSheet(
                                      context,
                                      provider: context.read<MessageProvider>(),
                                      developerId: developer.developerId,
                                      developerName: developer.fullName,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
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

  Widget _buildHeader(
    DeveloperDirectoryProvider provider,
    EdgeInsetsGeometry padding,
    bool isWide,
  ) {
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'DevOnDeck',
                style: TextStyle(
                  color: ProfileColors.green,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              if (widget.onOpenSearch != null)
                TextButton(
                  onPressed: widget.onOpenSearch,
                  child: const Text(
                    'Filtrer par compétences →',
                    style: TextStyle(
                      color: ProfileColors.green,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Développeurs disponibles',
                      style: TextStyle(
                        color: ProfileColors.heading,
                        fontSize: isWide ? 28 : 24,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Consultez les profils disponibles afin d\'identifier des candidats potentiels.',
                      style: TextStyle(color: ProfileColors.muted, height: 1.5),
                    ),
                  ],
                ),
              ),
              if (!provider.isLoading && provider.errorMessage == null) ...[
                const SizedBox(width: 14),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEDF7F1),
                    border: Border.all(color: const Color(0xFFB9DEC8)),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '${provider.developers.length}',
                        style: const TextStyle(
                          color: ProfileColors.green,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Text(
                        'disponible(s)',
                        style: TextStyle(
                          color: ProfileColors.heading,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
