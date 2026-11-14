import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../auth/providers/auth_provider.dart';
import '../../providers/crew_provider.dart';

class CrewSettingsScreen extends ConsumerStatefulWidget {
  final String groupId;

  const CrewSettingsScreen({super.key, required this.groupId});

  @override
  ConsumerState<CrewSettingsScreen> createState() => _CrewSettingsScreenState();
}

class _CrewSettingsScreenState extends ConsumerState<CrewSettingsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(crewProvider.notifier).loadCrewDetail(widget.groupId);
    });
  }

  void _showRenameDialog(String currentName) {
    final controller = TextEditingController(text: currentName);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('Rename Crew', style: TextStyle(color: AppTheme.textPrimary)),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(
            hintText: 'Enter new crew name',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: AppTheme.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isEmpty || newName == currentName) return;
              Navigator.pop(ctx);
              final success = await ref.read(crewProvider.notifier).updateCrewName(widget.groupId, newName);
              if (success && mounted) {
                ref.read(crewProvider.notifier).loadCrewDetail(widget.groupId);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Crew name updated successfully!'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showRotateConfirm(String crewName) {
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
              final newCode = await ref.read(crewProvider.notifier).rotateInviteCode(widget.groupId);
              if (newCode != null && mounted) {
                ref.read(crewProvider.notifier).loadCrewDetail(widget.groupId);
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

  void _showRemoveMemberConfirm(String memberName, String memberUserId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Remove $memberName?', style: const TextStyle(color: AppTheme.textPrimary)),
        content: Text(
          'Are you sure you want to remove $memberName from this crew? They will lose access to challenges and daily frames.',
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
              final success = await ref.read(crewProvider.notifier).removeMember(widget.groupId, memberUserId);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$memberName has been removed.'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
              }
            },
            child: const Text('Remove', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showDeleteCrewConfirm(String crewName) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppTheme.cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Disband Crew?', style: TextStyle(color: AppTheme.coralColor)),
        content: Text(
          'Are you sure you want to permanently disband "$crewName"?\n\nAll photos, daily challenges, and shared memories will be permanently deleted. This action cannot be undone.',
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
              final success = await ref.read(crewProvider.notifier).deleteCrew(widget.groupId);
              if (success && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Crew has been disbanded.'),
                    backgroundColor: AppTheme.successColor,
                  ),
                );
                context.go('/home');
              }
            },
            child: const Text('Permanently Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final crewState = ref.watch(crewProvider);
    final currentUser = ref.watch(authProvider).user;

    final crew = crewState.selectedCrew?.id == widget.groupId
        ? crewState.selectedCrew
        : crewState.crews.where((c) => c.id == widget.groupId).firstOrNull;

    if (crew == null) {
      return Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        appBar: AppBar(title: const Text('Crew Settings')),
        body: const Center(
          child: CircularProgressIndicator(color: AppTheme.primaryColor),
        ),
      );
    }

    final isOwner = crew.role == 'OWNER' || crew.ownerId == currentUser?.id;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Crew Management'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => ref.read(crewProvider.notifier).loadCrewDetail(widget.groupId),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppTheme.primaryColor.withOpacity(0.4)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(Icons.shield_outlined, color: AppTheme.primaryColor, size: 28),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          crew.name,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isOwner ? AppTheme.primaryColor : AppTheme.surfaceColor,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                isOwner ? 'OWNER' : 'MEMBER',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  color: isOwner ? Colors.black : AppTheme.textSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${crew.members.isNotEmpty ? crew.members.length : crew.membersCount}/${crew.maxMembers} members',
                              style: const TextStyle(fontSize: 13, color: AppTheme.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  if (isOwner)
                    IconButton(
                      icon: const Icon(Icons.edit_outlined, color: AppTheme.primaryColor),
                      tooltip: 'Rename Crew',
                      onPressed: () => _showRenameDialog(crew.name),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 1: Invite Code Card
            const Text(
              'INVITATION CODE',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.vpn_key_rounded, size: 20, color: AppTheme.primaryColor),
                          const SizedBox(width: 10),
                          Text(
                            crew.inviteCode ?? '••••••••',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.primaryColor,
                              letterSpacing: 2,
                            ),
                          ),
                        ],
                      ),
                      if (crew.inviteCode != null)
                        IconButton.filledTonal(
                          icon: const Icon(Icons.copy_rounded, size: 18),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: crew.inviteCode!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Invite code copied to clipboard!'),
                                backgroundColor: AppTheme.successColor,
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Share this code with friends to invite them to this crew.',
                    style: TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                  ),
                  if (isOwner) ...[
                    const SizedBox(height: 12),
                    const Divider(color: AppTheme.borderColor, height: 1),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(40),
                        side: const BorderSide(color: AppTheme.borderColor),
                      ),
                      icon: const Icon(Icons.refresh_rounded, size: 16, color: AppTheme.coralColor),
                      label: const Text(
                        'Rotate Invite Code (Revoke Old Code)',
                        style: TextStyle(color: AppTheme.coralColor, fontSize: 13),
                      ),
                      onPressed: () => _showRotateConfirm(crew.name),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Section 2: Members Management
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'CREW MEMBERS',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textSecondary,
                    letterSpacing: 0.8,
                  ),
                ),
                Text(
                  '${crew.members.isNotEmpty ? crew.members.length : crew.membersCount} total',
                  style: const TextStyle(fontSize: 12, color: AppTheme.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
              decoration: BoxDecoration(
                color: AppTheme.cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppTheme.borderColor),
              ),
              child: crew.members.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Center(
                        child: Text(
                          'No member details available.',
                          style: TextStyle(color: AppTheme.textSecondary),
                        ),
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: crew.members.length,
                      separatorBuilder: (_, __) => const Divider(color: AppTheme.borderColor, height: 1),
                      itemBuilder: (context, index) {
                        final member = crew.members[index];
                        final isMemberOwner = member.isOwner;
                        final isCurrentMember = member.userId == currentUser?.id;

                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                          leading: CircleAvatar(
                            backgroundColor: isMemberOwner
                                ? AppTheme.primaryColor.withOpacity(0.2)
                                : AppTheme.surfaceColor,
                            child: Text(
                              member.displayName.isNotEmpty
                                  ? member.displayName[0].toUpperCase()
                                  : 'U',
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: isMemberOwner ? AppTheme.primaryColor : AppTheme.textPrimary,
                              ),
                            ),
                          ),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(
                                  member.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: AppTheme.textPrimary,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isCurrentMember)
                                const Text(
                                  ' (You)',
                                  style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                ),
                            ],
                          ),
                          subtitle: member.email != null
                              ? Text(
                                  member.email!,
                                  style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                                )
                              : null,
                          trailing: isMemberOwner
                              ? Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: AppTheme.primaryColor.withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Text(
                                    'OWNER',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w800,
                                      color: AppTheme.primaryColor,
                                    ),
                                  ),
                                )
                              : isOwner
                                  ? IconButton(
                                      icon: const Icon(Icons.remove_circle_outline_rounded,
                                          color: AppTheme.coralColor, size: 22),
                                      tooltip: 'Remove from crew',
                                      onPressed: () => _showRemoveMemberConfirm(
                                        member.displayName,
                                        member.userId,
                                      ),
                                    )
                                  : null,
                        );
                      },
                    ),
            ),
            const SizedBox(height: 32),

            // Section 3: Danger Zone (Owner Only)
            if (isOwner) ...[
              const Text(
                'DANGER ZONE',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.coralColor,
                  letterSpacing: 0.8,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppTheme.coralColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppTheme.coralColor.withOpacity(0.3)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Disband This Crew',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.coralColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Once disbanded, all photos, daily frames, and challenge submissions belonging to this crew will be permanently deleted.',
                      style: TextStyle(fontSize: 13, color: AppTheme.textSecondary, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.coralColor,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(44),
                      ),
                      icon: const Icon(Icons.delete_forever_rounded),
                      label: const Text('Disband Crew'),
                      onPressed: () => _showDeleteCrewConfirm(crew.name),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ],
        ),
      ),
    );
  }
}
