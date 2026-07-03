import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../core/localization/app_strings.dart';
import '../../core/models/app_models.dart';
import '../auth/auth_controller.dart';
import '../shared/widgets.dart';
import 'master_controller.dart';

class MasterScreen extends ConsumerStatefulWidget {
  const MasterScreen({super.key});

  @override
  ConsumerState<MasterScreen> createState() => _MasterScreenState();
}

class _MasterScreenState extends ConsumerState<MasterScreen>
    with SingleTickerProviderStateMixin {
  late final TabController tabController;
  int selectedTabIndex = 0;
  int? selectedCategoryId;
  final serviceNameController = TextEditingController();
  final serviceDescriptionController = TextEditingController();
  final priceController = TextEditingController();
  final durationController = TextEditingController();
  final workDateController = TextEditingController();
  final startTimeController = TextEditingController();
  final endTimeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 4, vsync: this);
    tabController.addListener(_handleTabChange);
    Future.microtask(
        () => ref.read(masterControllerProvider.notifier).refreshAll());
  }

  void _handleTabChange() {
    if (selectedTabIndex == tabController.index) return;
    setState(() {
      selectedTabIndex = tabController.index;
    });
    if (tabController.index == 2) {
      ref.read(masterControllerProvider.notifier).loadSchedule();
    }
  }

  @override
  void dispose() {
    tabController.removeListener(_handleTabChange);
    tabController.dispose();
    serviceNameController.dispose();
    serviceDescriptionController.dispose();
    priceController.dispose();
    durationController.dispose();
    workDateController.dispose();
    startTimeController.dispose();
    endTimeController.dispose();
    super.dispose();
  }

  Future<void> _pickWorkDate() async {
    final locale = Localizations.localeOf(context);
    final initialDate =
        DateTime.tryParse(workDateController.text) ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
      locale: locale,
    );
    if (pickedDate == null) return;
    setState(() {
      workDateController.text = formatDateForApi(pickedDate);
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final notifier = ref.read(masterControllerProvider.notifier);
    final auth = ref.watch(authControllerProvider);
    final masterId = auth.userId ?? 0;
    late final Widget activeTabChild;
    switch (selectedTabIndex) {
      case 0:
        activeTabChild = _MasterAppointmentsTab(
          onRefresh: notifier.loadAppointments,
          onUpdateStatus: notifier.updateAppointmentStatus,
        );
        break;
      case 1:
        activeTabChild = _MasterServicesTab(
          selectedCategoryId: selectedCategoryId,
          onSelectCategory: (value) {
            setState(() {
              selectedCategoryId = value;
            });
          },
          serviceNameController: serviceNameController,
          serviceDescriptionController: serviceDescriptionController,
          priceController: priceController,
          durationController: durationController,
          onCreateService: notifier.createService,
          onDeleteService: notifier.deleteService,
        );
        break;
      case 2:
        activeTabChild = _MasterScheduleTab(
          key: const PageStorageKey('master-schedule-tab'),
          workDateController: workDateController,
          startTimeController: startTimeController,
          endTimeController: endTimeController,
          onPickWorkDate: _pickWorkDate,
          onRefreshSchedule: notifier.loadSchedule,
          onCreateInterval: () async {
            await notifier.createScheduleInterval(
              masterId: masterId,
              workDate: workDateController.text,
              startTime: startTimeController.text,
              endTime: endTimeController.text,
            );
            if (!mounted) return;
            if (ref.read(masterControllerProvider).errorMessage == null) {
              workDateController.clear();
              startTimeController.clear();
              endTimeController.clear();
            }
          },
          onDeleteInterval: notifier.deleteScheduleInterval,
        );
        break;
      default:
        activeTabChild = _MasterPortfolioTab(
          onUploadImage: () async {
            final picker = ImagePicker();
            final file = await picker.pickImage(source: ImageSource.gallery);
            if (file != null) {
              await notifier.uploadPortfolioImage(file);
            }
          },
          onDeleteImage: notifier.deletePortfolioImage,
        );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.masterOffice),
        bottom: TabBar(
          controller: tabController,
          onTap: (index) {
            if (selectedTabIndex != index) {
              setState(() {
                selectedTabIndex = index;
              });
            }
            if (index == 2) {
              notifier.loadSchedule();
            }
          },
          tabs: [
            Tab(text: strings.appointmentsTab),
            Tab(text: strings.servicesTab),
            Tab(text: strings.scheduleTab),
            Tab(text: strings.portfolioTab),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
              child: Text(strings.logout)),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Consumer(
              builder: (context, ref, _) {
                final messages = ref.watch(
                  masterControllerProvider
                      .select((state) => (state.errorMessage, state.infoMessage)),
                );
                return MessageBanner(
                  error: messages.$1,
                  info: messages.$2,
                );
              },
            ),
          ),
          Expanded(
            child: activeTabChild,
          ),
        ],
      ),
    );
  }
}

class _MasterAppointmentsTab extends ConsumerWidget {
  const _MasterAppointmentsTab({
    required this.onRefresh,
    required this.onUpdateStatus,
  });

  final VoidCallback onRefresh;
  final Future<void> Function(int id, AppointmentStatus status) onUpdateStatus;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final data = ref.watch(
      masterControllerProvider.select(
        (state) => (
          state.isLoadingAppointments,
          state.appointments,
          state.clientNamesById,
        ),
      ),
    );
    final isLoading = data.$1;
    final appointments = data.$2;
    final clientNamesById = data.$3;
    return ListView(
      key: const PageStorageKey('master-appointments-tab'),
      padding: const EdgeInsets.all(16),
      children: [
        OutlinedButton(onPressed: onRefresh, child: Text(strings.refreshAppointments)),
        const SizedBox(height: 12),
        if (isLoading)
          const LoadingBox()
        else
          ...appointments.map((appointment) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SectionCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.clientLabel(
                        strings.localizeMessage(
                          clientNamesById[appointment.userId] ??
                            strings.clientWithId(appointment.userId),
                        ),
                      ),
                    ),
                    Text('${strings.serviceIdLabel}: ${appointment.masterServiceId}'),
                    Text(
                      '${strings.startsAt}: ${formatDateTimeReadable(appointment.startDatetime)}',
                    ),
                    Text(
                      '${strings.endsAt}: ${formatDateTimeReadable(appointment.endDatetime)}',
                    ),
                    Text(
                      '${strings.statusLabel}: ${strings.appointmentStatusLabel(appointment.status)}',
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppointmentStatus.values
                          .where((s) => s != AppointmentStatus.created)
                          .map(
                            (status) => OutlinedButton(
                              onPressed: appointment.status == status
                                  ? null
                                  : () => onUpdateStatus(appointment.id, status),
                              child: Text(strings.appointmentStatusLabel(status)),
                            ),
                          )
                          .toList(),
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}

class _MasterServicesTab extends ConsumerWidget {
  const _MasterServicesTab({
    required this.selectedCategoryId,
    required this.onSelectCategory,
    required this.serviceNameController,
    required this.serviceDescriptionController,
    required this.priceController,
    required this.durationController,
    required this.onCreateService,
    required this.onDeleteService,
  });

  final int? selectedCategoryId;
  final ValueChanged<int?> onSelectCategory;
  final TextEditingController serviceNameController;
  final TextEditingController serviceDescriptionController;
  final TextEditingController priceController;
  final TextEditingController durationController;
  final Future<void> Function({
    required String categoryId,
    required String name,
    required String description,
    required String price,
    required String durationMinutes,
  }) onCreateService;
  final Future<void> Function(int id) onDeleteService;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final data = ref.watch(
      masterControllerProvider.select(
        (state) => (
          state.isLoadingServiceCategories,
          state.serviceCategories,
          state.services,
        ),
      ),
    );
    final categoryOptions =
        data.$2.where((category) => category.isActive).toList();
    final hasSelectedCategory = selectedCategoryId != null &&
        categoryOptions.any((category) => category.id == selectedCategoryId);
    final dropdownValue = hasSelectedCategory ? selectedCategoryId : null;
    return ListView(
      key: const PageStorageKey('master-services-tab'),
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            children: [
              if (data.$1)
                const LoadingBox()
              else
                DropdownButtonFormField<int>(
                  initialValue: dropdownValue,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: strings.categoryLabel),
                  items: categoryOptions
                      .map(
                        (category) => DropdownMenuItem<int>(
                          value: category.id,
                          child: Text(category.name),
                        ),
                      )
                      .toList(),
                  onChanged: categoryOptions.isEmpty ? null : onSelectCategory,
                ),
              const SizedBox(height: 12),
              TextField(
                controller: serviceNameController,
                decoration: InputDecoration(labelText: strings.serviceNameLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: serviceDescriptionController,
                decoration: InputDecoration(labelText: strings.descriptionLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: priceController,
                decoration: InputDecoration(labelText: strings.priceLabel),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationController,
                decoration: InputDecoration(labelText: strings.durationMinutesLabel),
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: categoryOptions.isEmpty || selectedCategoryId == null
                    ? null
                    : () => onCreateService(
                          categoryId: selectedCategoryId.toString(),
                          name: serviceNameController.text,
                          description: serviceDescriptionController.text,
                          price: priceController.text,
                          durationMinutes: durationController.text,
                        ),
                child: Text(strings.addService),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        ...data.$3.map(
          (service) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.name, style: Theme.of(context).textTheme.titleLarge),
                  Text(service.category.name),
                  Text(strings.priceValue(service.price)),
                  Text(strings.durationValue(service.durationMinutes)),
                  const SizedBox(height: 8),
                  OutlinedButton(
                    onPressed: () => onDeleteService(service.id),
                    child: Text(strings.delete),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _MasterPortfolioTab extends ConsumerWidget {
  const _MasterPortfolioTab({
    required this.onUploadImage,
    required this.onDeleteImage,
  });

  final Future<void> Function() onUploadImage;
  final Future<void> Function(int id) onDeleteImage;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final data = ref.watch(
      masterControllerProvider.select(
        (state) => (
          state.isUploadingPortfolio,
          state.isLoadingPortfolio,
          state.portfolio,
        ),
      ),
    );
    return ListView(
      key: const PageStorageKey('master-portfolio-tab'),
      padding: const EdgeInsets.all(16),
      children: [
        FilledButton(
          onPressed: data.$1 ? null : onUploadImage,
          child: Text(data.$1 ? strings.uploading : strings.addPhoto),
        ),
        const SizedBox(height: 12),
        if (data.$2)
          const LoadingBox()
        else if (data.$3.isEmpty)
          SectionCard(child: Text(strings.emptyPortfolio))
        else
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: data.$3
                .map(
                  (image) => SizedBox(
                    width: 180,
                    child: SectionCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          PortfolioThumbnail(
                            imageUrl: image.fileUrl,
                            width: double.infinity,
                          ),
                          const SizedBox(height: 8),
                          Text(image.createdAt),
                          const SizedBox(height: 8),
                          OutlinedButton(
                            onPressed: () => onDeleteImage(image.id),
                            child: Text(strings.delete),
                          ),
                        ],
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
      ],
    );
  }
}

class _MasterScheduleTab extends ConsumerWidget {
  const _MasterScheduleTab({
    super.key,
    required this.workDateController,
    required this.startTimeController,
    required this.endTimeController,
    required this.onPickWorkDate,
    required this.onRefreshSchedule,
    required this.onCreateInterval,
    required this.onDeleteInterval,
  });

  final TextEditingController workDateController;
  final TextEditingController startTimeController;
  final TextEditingController endTimeController;
  final Future<void> Function() onPickWorkDate;
  final VoidCallback onRefreshSchedule;
  final VoidCallback onCreateInterval;
  final Future<void> Function(int id) onDeleteInterval;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.strings;
    final data = ref.watch(
      masterControllerProvider.select(
        (state) => (state.isLoadingSchedule, state.schedule),
      ),
    );
    final isLoadingSchedule = data.$1;
    final intervals = [...data.$2]..sort((a, b) {
        final byDate = a.workDate.compareTo(b.workDate);
        if (byDate != 0) return byDate;
        return a.startTime.compareTo(b.startTime);
      });
    return ListView(
      key: const PageStorageKey('master-schedule-screen'),
      padding: const EdgeInsets.all(16),
      children: [
        SectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                strings.workIntervals,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(strings.workIntervalsSubtitle),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: onRefreshSchedule,
                  icon: const Icon(Icons.refresh),
                  label: Text(strings.refreshSchedule),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: workDateController,
                readOnly: true,
                onTap: onPickWorkDate,
                decoration: InputDecoration(
                  labelText: strings.dateLabel,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: startTimeController,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: strings.startTimeLabel,
                  hintText: strings.startTimeHint,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: endTimeController,
                keyboardType: TextInputType.datetime,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: strings.endTimeLabel,
                  hintText: strings.endTimeHint,
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: FilledButton(
                  onPressed: onCreateInterval,
                  child: Text(strings.addInterval),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          strings.scheduleListTitle(intervals.length),
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        if (isLoadingSchedule)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          ),
        if (intervals.isEmpty)
          SectionCard(child: Text(strings.noScheduleIntervals))
        else
          ...intervals.map(
            (interval) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.12),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      interval.workDate,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 6),
                    Text('${interval.startTime} - ${interval.endTime}'),
                    const SizedBox(height: 6),
                    Text('ID ${interval.id}'),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: () => onDeleteInterval(interval.id),
                      child: Text(strings.delete),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
