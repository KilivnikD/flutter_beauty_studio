import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_strings.dart';
import '../../core/models/app_models.dart';
import '../auth/auth_controller.dart';
import 'admin_controller.dart';
import '../shared/widgets.dart';

class AdminScreen extends ConsumerStatefulWidget {
  const AdminScreen({super.key});

  @override
  ConsumerState<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends ConsumerState<AdminScreen> {
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    Future.microtask(
        () => ref.read(adminControllerProvider.notifier).loadUsers());
  }

  @override
  void dispose() {
    categoryController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final state = ref.watch(adminControllerProvider);
    final notifier = ref.read(adminControllerProvider.notifier);
    final masters =
        state.users.where((u) => u.role == UserRole.master).toList();
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.userManagement),
        actions: [
          TextButton(
            onPressed: () => ref.read(authControllerProvider.notifier).logout(),
            child: Text(strings.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          MessageBanner(error: state.errorMessage, info: state.infoMessage),
          SectionCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(strings.newServiceCategory,
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                TextField(
                    controller: categoryController,
                    decoration: InputDecoration(labelText: strings.nameLabel)),
                const SizedBox(height: 12),
                TextField(
                    controller: descriptionController,
                    decoration:
                        InputDecoration(labelText: strings.descriptionLabel)),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: state.isCreatingCategory
                      ? null
                      : () async {
                          await notifier.createServiceCategory(
                              categoryController.text,
                              descriptionController.text);
                          if (mounted &&
                              ref.read(adminControllerProvider).errorMessage ==
                                  null) {
                            categoryController.clear();
                            descriptionController.clear();
                          }
                        },
                  child: Text(state.isCreatingCategory
                      ? strings.creating
                      : strings.createCategory),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            child: _AdminMasterScheduleSection(
              isLoadingUsers: state.isLoading,
              masters: masters,
              selectedMasterId: state.selectedMasterId,
              isLoadingMasterSchedule: state.isLoadingMasterSchedule,
              masterSchedule: state.masterSchedule,
              onLoadMasterSchedule: notifier.loadMasterSchedule,
            ),
          ),
          const SizedBox(height: 12),
          if (state.isLoading)
            const LoadingBox()
          else
            ...state.users.map(
              (user) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName ?? user.name ?? strings.userFallback,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 6),
                      Text('${strings.emailValueLabel}: ${user.email}'),
                      Text('${strings.phoneValueLabel}: ${user.phone ?? strings.noPhone}'),
                      Text('${strings.roleValueLabel}: ${strings.roleLabel(user.role)}'),
                      if (user.role != UserRole.admin) ...[
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: state.updatingUserId == user.id
                              ? null
                              : () => notifier.changeRole(user.id, user.role),
                          child: Text(state.updatingUserId == user.id
                              ? strings.saving
                              : user.role == UserRole.client
                                  ? strings.makeMaster
                                  : strings.makeClient),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _AdminMasterScheduleSection extends StatelessWidget {
  const _AdminMasterScheduleSection({
    required this.isLoadingUsers,
    required this.masters,
    required this.selectedMasterId,
    required this.isLoadingMasterSchedule,
    required this.masterSchedule,
    required this.onLoadMasterSchedule,
  });

  final bool isLoadingUsers;
  final List<UserAdminDto> masters;
  final int? selectedMasterId;
  final bool isLoadingMasterSchedule;
  final List<MasterScheduleIntervalDto> masterSchedule;
  final Future<void> Function(int masterId) onLoadMasterSchedule;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final sortedMasters = [...masters]..sort((a, b) => a.id.compareTo(b.id));
    final sortedSchedule = [...masterSchedule]..sort((a, b) {
        final byDate = a.workDate.compareTo(b.workDate);
        if (byDate != 0) return byDate;
        return a.startTime.compareTo(b.startTime);
      });

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          strings.mastersSchedule,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        if (isLoadingUsers)
          const LoadingBox()
        else if (sortedMasters.isEmpty)
          Text(strings.noMastersFound)
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: sortedMasters.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final master = sortedMasters[index];
              final isSelected = selectedMasterId == master.id;
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(master.fullName ?? master.name ?? strings.userFallback),
                subtitle: Text('ID ${master.id}'),
                trailing: OutlinedButton(
                  onPressed: isLoadingMasterSchedule
                      ? null
                      : () => onLoadMasterSchedule(master.id),
                  child: Text(
                    isSelected && isLoadingMasterSchedule
                        ? strings.uploading
                        : strings.show,
                  ),
                ),
              );
            },
          ),
        if (selectedMasterId != null) ...[
          const SizedBox(height: 12),
          const Divider(),
          const SizedBox(height: 12),
          Text(
            strings.masterIntervalsTitle(selectedMasterId!),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          if (isLoadingMasterSchedule)
            const LoadingBox()
          else if (sortedSchedule.isEmpty)
            Text(strings.noSelectedMasterIntervals)
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: sortedSchedule.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final interval = sortedSchedule[index];
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${interval.workDate}  ${interval.startTime}-${interval.endTime}',
                  ),
                );
              },
            ),
        ],
      ],
    );
  }
}
