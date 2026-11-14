import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/crew_provider.dart';
import '../widgets/create_crew_sheet.dart';
import '../widgets/join_crew_sheet.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(crewProvider.notifier).loadCrews();
    });
  }

  void _showRotateConfirm(String groupId, String crewName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Rotate Invite Code?', style: TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Existing invite codes for "$crewName" will stop working immediately. A new code will be generated.',
          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.coralColor),
            onPressed: () async {
              Navigator.pop(ctx);
              final newCode = await ref.read(crewProvider.notifier).rotateInviteCode(groupId);
              if (newCode != null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('New invite code: $newCode'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: const Text('Rotate', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crewState = ref.watch(crewProvider);
    final currentUser = ref.watch(authProvider).user;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: RefreshIndicator(
        color: AppTheme.primaryColor,
        backgroundColor: AppTheme.cardColor,
        onRefresh: () => ref.read(crewProvider.notifier).loadCrews(),
        child: crewState.isLoading && crewState.crews.isEmpty
            ? const Center(
                child: CircularProgressIndicator(color: AppTheme.primaryColor),
              )
            : crewState.crews.isEmpty
                ? _buildEmptyState()
                : _buildCrewsList(crewState, currentUser?.id),
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 48.0),
      children: [
        Center(
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppTheme.cardColor,
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.borderColor),
            ),
            child: const Icon(
              Icons.group_outlined,
              size: 64,
              color: AppTheme.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'No Crews Yet',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppTheme.textPrimary,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Daily Crew works best with your close circle of friends. Create a new crew or join one with an invite code!',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: AppTheme.textSecondary,
          ),
        ),
        const SizedBox(height: 36),
        ElevatedButton.icon(
          icon: const Icon(Icons.add_rounded),
          label: const Text('Create a Crew'),
          onPressed: () => CreateCrewSheet.show(context),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          icon: const Icon(Icons.vpn_key_outlined),
          label: const Text('Join with Code'),
          onPressed: () => JoinCrewSheet.show(context),
        ),
      ],
    );
  }

  Widget _buildCrewsList(CrewState crewState, String? currentUserId) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: crewState.crews.length,
      itemBuilder: (context, index) {
        final crew = crewState.crews[index];
        final isSelected = crewState.selectedCrew?.id == crew.id;
        final isOwner = crew.ownerId == currentUserId;

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: BorderSide(
              color: isSelected ? AppTheme.primaryColor : AppTheme.borderColor,
              width: isSelected ? 1.5 : 1,
            ),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () {
              ref.read(crewProvider.notifier).selectCrew(crew);
              context.push('/crews/${crew.id}');
            },
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.groups_rounded,
                          color: AppTheme.primaryColor,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              crew.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${crew.membersCount}/${crew.maxMembers} members',
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (isOwner)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryColor.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'OWNER',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(color: AppTheme.borderColor, height: 1),
                  const SizedBox(height: 12),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.vpn_key_outlined, size: 16, color: AppTheme.textSecondary),
                          const SizedBox(width: 6),
                          Text(
                            'Code: ${crew.inviteCode ?? '••••••••'}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppTheme.textSecondary,
                            ),
                          ),
                          if (crew.inviteCode != null)
                            IconButton(
                              icon: const Icon(Icons.copy_rounded, size: 16, color: AppTheme.primaryColor),
                              padding: const EdgeInsets.all(4),
                              constraints: const BoxConstraints(),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: crew.inviteCode!));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Invite code copied!')),
                                );
                              },
                            ),
                        ],
                      ),
                      if (isOwner)
                        TextButton.icon(
                          onPressed: () => _showRotateConfirm(crew.id, crew.name),
                          icon: const Icon(Icons.refresh_rounded, size: 14, color: AppTheme.coralColor),
                          label: const Text(
                            'Rotate Code',
                            style: TextStyle(fontSize: 12, color: AppTheme.coralColor),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
