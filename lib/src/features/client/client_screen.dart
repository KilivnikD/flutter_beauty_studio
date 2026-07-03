import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/localization/app_strings.dart';
import '../../core/models/app_models.dart';
import '../auth/auth_controller.dart';
import '../camera/camera_screens.dart';
import '../shared/widgets.dart';
import 'client_controller.dart';

class ClientScreen extends ConsumerStatefulWidget {
  const ClientScreen({super.key});

  @override
  ConsumerState<ClientScreen> createState() => _ClientScreenState();
}

class _ClientScreenState extends ConsumerState<ClientScreen>
    with SingleTickerProviderStateMixin {
  late final TabController tabController;
  final dateController = TextEditingController();

  @override
  void initState() {
    super.initState();
    tabController = TabController(length: 3, vsync: this);
    Future.microtask(
      () => ref.read(clientControllerProvider.notifier).refreshAll(),
    );
  }

  @override
  void dispose() {
    tabController.dispose();
    dateController.dispose();
    super.dispose();
  }

  Future<void> _openPortfolioGallery(int initialIndex) async {
    final images = ref.read(clientControllerProvider).selectedMasterPortfolio;
    if (images.isEmpty) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => _PortfolioGalleryScreen(
          images: images,
          initialIndex: initialIndex,
        ),
      ),
    );
  }

  Future<void> _pickDate() async {
    final notifier = ref.read(clientControllerProvider.notifier);
    final locale = Localizations.localeOf(context);
    final initialDate =
        DateTime.tryParse(dateController.text) ?? DateTime.now();
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: locale,
    );
    if (pickedDate == null) return;
    final formattedDate = formatDateForApi(pickedDate);
    setState(() {
      dateController.text = formattedDate;
    });
    notifier.updateDate(formattedDate);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final notifier = ref.read(clientControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.clientOffice),
        actions: [
          IconButton(
            tooltip: strings.cameraFilters,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => const CameraFilterChoiceScreen(),
              ),
            ),
            icon: const Icon(Icons.camera_alt_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 10),
            child: TextButton.icon(
              onPressed: () =>
                  ref.read(authControllerProvider.notifier).logout(),
              icon: const Icon(Icons.logout_rounded),
              label: Text(strings.logout),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7EFE7), Color(0xFFF4E3D5), Color(0xFFF8F4EE)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: Consumer(
                  builder: (context, ref, _) {
                    final messages = ref.watch(
                      clientControllerProvider
                          .select((state) => (state.errorMessage, state.infoMessage)),
                    );
                    return MessageBanner(
                      error: messages.$1,
                      info: messages.$2,
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.72),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Theme.of(context)
                          .colorScheme
                          .primary
                          .withValues(alpha: 0.08),
                    ),
                  ),
                  child: TabBar(
                    controller: tabController,
                    tabs: [
                      Tab(text: strings.servicesTab),
                      Tab(text: strings.bookingTab),
                      Tab(text: strings.myAppointmentsTab),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: TabBarView(
                  controller: tabController,
                  children: [
                    _ServicesTab(
                      onSelectCategory: (id) async {
                        await notifier.selectServiceCategory(id);
                        tabController.animateTo(1);
                      },
                    ),
                    _BookingTab(
                      dateController: dateController,
                      onPickDate: _pickDate,
                      onSelectMaster: notifier.selectMaster,
                      onSelectService: notifier.selectMasterService,
                      onLoadSlots: notifier.loadAvailableSlots,
                      onSelectSlot: notifier.selectSlot,
                      onCreateAppointment: () async {
                        await notifier.createAppointment();
                        if (mounted &&
                            ref.read(clientControllerProvider).errorMessage ==
                                null) {
                          tabController.animateTo(2);
                        }
                      },
                      onOpenPortfolio: _openPortfolioGallery,
                    ),
                    _AppointmentsTab(
                      onRefresh: notifier.loadMyAppointments,
                      onCancel: notifier.cancelAppointment,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ServicesTab extends StatelessWidget {
  const _ServicesTab({
    required this.onSelectCategory,
  });

  final Future<void> Function(int id) onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final strings = context.strings;
        final data = ref.watch(
          clientControllerProvider.select(
            (state) => (state.isLoadingServices, state.serviceCategories),
          ),
        );
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        SectionCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.serviceCategoriesTitle,
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(strings.serviceCategoriesSubtitle),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              const Icon(Icons.auto_awesome_outlined),
            ],
          ),
        ),
        const SizedBox(height: 14),
        if (data.$1)
          const LoadingBox()
        else
          ...data.$2.map(
            (category) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: InkWell(
                borderRadius: BorderRadius.circular(28),
                onTap: () => onSelectCategory(category.id),
                child: AccentPanel(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              category.name,
                              style: Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 8),
                            Text(category.description ?? strings.noDescription),
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.76),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(strings.goToMasterSelection),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2B1B16),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: const Icon(
                          Icons.arrow_forward_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
      },
    );
  }
}

class _BookingTab extends StatelessWidget {
  const _BookingTab({
    required this.dateController,
    required this.onPickDate,
    required this.onSelectMaster,
    required this.onSelectService,
    required this.onLoadSlots,
    required this.onSelectSlot,
    required this.onCreateAppointment,
    required this.onOpenPortfolio,
  });

  final TextEditingController dateController;
  final Future<void> Function() onPickDate;
  final Future<void> Function(int id) onSelectMaster;
  final void Function(int id) onSelectService;
  final VoidCallback onLoadSlots;
  final void Function(String value) onSelectSlot;
  final Future<void> Function() onCreateAppointment;
  final Future<void> Function(int index) onOpenPortfolio;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final strings = context.strings;
        final state = ref.watch(clientControllerProvider);
        ClientMasterServiceDto? selectedService;
        for (final service in state.masterServices) {
          if (service.id == state.selectedMasterServiceId) {
            selectedService = service;
            break;
          }
        }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        _StepCard(
          step: '01',
          title: strings.chooseMasterTitle,
          subtitle: strings.chooseMasterSubtitle,
          child: state.isLoadingMasters
              ? const LoadingBox()
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: state.masters
                      .map(
                        (master) => ChoiceChip(
                          avatar: const Icon(Icons.person_outline, size: 18),
                          label: Text(master.fullName),
                          selected: state.selectedMasterId == master.id,
                          onSelected: (_) => onSelectMaster(master.id),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 14),
        _StepCard(
          step: '02',
          title: strings.chooseMasterServiceTitle,
          subtitle: strings.chooseMasterServiceSubtitle,
          child: state.isLoadingMasterServices
              ? const LoadingBox()
              : Column(
                  children: state.masterServices
                      .map(
                        (service) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(22),
                            onTap: () => onSelectService(service.id),
                            child: Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color:
                                    state.selectedMasterServiceId == service.id
                                        ? const Color(0xFFFFE7D8)
                                        : Colors.white,
                                borderRadius: BorderRadius.circular(22),
                                border: Border.all(
                                  color: state.selectedMasterServiceId ==
                                          service.id
                                      ? Theme.of(context).colorScheme.primary
                                      : Theme.of(context)
                                          .colorScheme
                                          .primary
                                          .withValues(alpha: 0.10),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          service.name,
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleLarge,
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          '${service.price} • ${service.durationMinutes} ${strings.minutesShort}',
                                        ),
                                      ],
                                    ),
                                  ),
                                  Icon(
                                    state.selectedMasterServiceId == service.id
                                        ? Icons.check_circle
                                        : Icons.circle_outlined,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
        ),
        const SizedBox(height: 14),
        if (state.selectedMasterId != null)
          _StepCard(
            step: '03',
            title: strings.masterPortfolioTitle,
            subtitle: strings.masterPortfolioSubtitle,
            child: state.isLoadingMasterPortfolio
                ? const LoadingBox()
                : state.selectedMasterPortfolio.isEmpty
                    ? Text(strings.masterHasNoPhotos)
                    : SizedBox(
                        height: 176,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemBuilder: (_, index) {
                            final image = state.selectedMasterPortfolio[index];
                            return InkWell(
                              onTap: () => onOpenPortfolio(index),
                              borderRadius: BorderRadius.circular(22),
                              child: Stack(
                                children: [
                                  PortfolioThumbnail(
                                    imageUrl: image.fileUrl,
                                    width: 204,
                                    height: 176,
                                    borderRadius: const BorderRadius.all(
                                      Radius.circular(22),
                                    ),
                                  ),
                                  Positioned(
                                    right: 12,
                                    bottom: 12,
                                    child: Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(
                                          alpha: 0.42,
                                        ),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: const Icon(
                                        Icons.open_in_full_rounded,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemCount: state.selectedMasterPortfolio.length,
                        ),
                      ),
          ),
        if (state.selectedMasterId != null) const SizedBox(height: 14),
        _StepCard(
          step: '04',
          title: strings.chooseDateAndSlotTitle,
          subtitle: selectedService == null
              ? strings.chooseServiceFirstSubtitle
              : strings.serviceDurationSubtitle(selectedService.durationMinutes),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: dateController,
                readOnly: true,
                onTap: onPickDate,
                decoration: InputDecoration(
                  labelText: strings.visitDateLabel,
                  suffixIcon: const Icon(Icons.calendar_month_outlined),
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
                onPressed: onLoadSlots,
                icon: const Icon(Icons.schedule_outlined),
                label: Text(strings.showAvailableSlots),
              ),
              const SizedBox(height: 14),
              if (state.isLoadingSlots)
                const LoadingBox()
              else if (state.availableSlots.isEmpty)
                Text(strings.slotsAppearHere)
              else
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: state.availableSlots
                      .map(
                        (slot) => ChoiceChip(
                          label: Text(formatDateTimeReadable(slot.start)),
                          selected: state.selectedSlotStart == slot.start,
                          onSelected: (_) => onSelectSlot(slot.start),
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed:
                    state.isCreatingAppointment ? null : onCreateAppointment,
                child: Text(
                  state.isCreatingAppointment
                      ? strings.creatingAppointment
                      : strings.createAppointment,
                ),
              ),
            ],
          ),
        ),
      ],
    );
      },
    );
  }
}

class _AppointmentsTab extends StatelessWidget {
  const _AppointmentsTab({
    required this.onRefresh,
    required this.onCancel,
  });

  final VoidCallback onRefresh;
  final Future<void> Function(int id) onCancel;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final strings = context.strings;
        final state = ref.watch(
          clientControllerProvider.select(
            (state) => (
              state.isLoadingAppointments,
              state.myAppointments,
              state.masterNamesById,
              state.serviceNamesById,
            ),
          ),
        );
        final appointments = [...state.$2]
          ..sort((a, b) => b.startDatetime.compareTo(a.startDatetime));
        final showLoadingRow = state.$1;
        final showEmptyRow = !state.$1 && appointments.isEmpty;
        final masterNamesById = state.$3;
        final serviceNamesById = state.$4;
    final itemCount = 1 +
        (showLoadingRow ? 1 : 0) +
        (showEmptyRow ? 1 : 0) +
        (!showLoadingRow && !showEmptyRow ? appointments.length : 0);

    return RefreshIndicator(
      onRefresh: () async => onRefresh(),
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: itemCount,
        separatorBuilder: (_, index) => index == 0
            ? const SizedBox(height: 14)
            : const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == 0) {
            return SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.yourAppointments,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(strings.yourAppointmentsSubtitle),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: onRefresh,
                      icon: const Icon(Icons.refresh),
                      label: Text(strings.refresh),
                    ),
                  ),
                ],
              ),
            );
          }

          if (showLoadingRow) {
            return const Padding(
              padding: EdgeInsets.only(top: 8),
              child: LoadingBox(),
            );
          }

          if (showEmptyRow) {
            return SectionCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.noAppointmentsYet),
                  const SizedBox(height: 6),
                  Text(strings.startByChoosingService),
                ],
              ),
            );
          }

          final appointment = appointments[index - 1];
          final canCancel = appointment.status == AppointmentStatus.created ||
              appointment.status == AppointmentStatus.confirmed;

          return _AppointmentCard(
            key: ValueKey(appointment.id),
            appointment: appointment,
            masterName: masterNamesById[appointment.masterId] ??
                strings.masterWithId(appointment.masterId),
            serviceName: serviceNamesById[appointment.masterServiceId] ??
                strings.serviceWithId(appointment.masterServiceId),
            onCancel: canCancel ? () => onCancel(appointment.id) : null,
          );
        },
      ),
    );
      },
    );
  }
}

class _AppointmentCard extends StatelessWidget {
  const _AppointmentCard({
    super.key,
    required this.appointment,
    required this.masterName,
    required this.serviceName,
    required this.onCancel,
  });

  final AppointmentDto appointment;
  final String masterName;
  final String serviceName;
  final Future<void> Function()? onCancel;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return AccentPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.localizeMessage(masterName),
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      strings.localizeMessage(serviceName),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              _StatusBadge(
                label: strings.appointmentStatusLabel(appointment.status),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _AppointmentInfoRow(
            icon: Icons.login_rounded,
            label: strings.startsAt,
            value: formatDateTimeReadable(appointment.startDatetime),
          ),
          const SizedBox(height: 10),
          _AppointmentInfoRow(
            icon: Icons.logout_rounded,
            label: strings.endsAt,
            value: formatDateTimeReadable(appointment.endDatetime),
          ),
          if (onCancel != null) ...[
            const SizedBox(height: 16),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: onCancel,
                icon: const Icon(Icons.cancel_outlined),
                label: Text(strings.cancelAppointment),
                style: OutlinedButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _AppointmentInfoRow extends StatelessWidget {
  const _AppointmentInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: Theme.of(context).textTheme.bodyMedium,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                TextSpan(text: value),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepCard extends StatelessWidget {
  const _StepCard({
    required this.step,
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String step;
  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withValues(
                        alpha: 0.12,
                      ),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: Text(
                    step,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(subtitle),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.80),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label),
    );
  }
}

class _PortfolioGalleryScreen extends StatefulWidget {
  const _PortfolioGalleryScreen({
    required this.images,
    required this.initialIndex,
  });

  final List<PortfolioImageDto> images;
  final int initialIndex;

  @override
  State<_PortfolioGalleryScreen> createState() =>
      _PortfolioGalleryScreenState();
}

class _PortfolioGalleryScreenState extends State<_PortfolioGalleryScreen> {
  late final PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _precacheAround(_currentIndex);
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _precacheAround(int index) async {
    final candidateIndexes = <int>{index, index - 1, index + 1};
    for (final candidateIndex in candidateIndexes) {
      if (candidateIndex < 0 || candidateIndex >= widget.images.length) {
        continue;
      }
      final imageUrl = resolveApiFileUrl(widget.images[candidateIndex].fileUrl);
      if (imageUrl == null || !mounted) continue;
      await precacheImage(NetworkImage(imageUrl), context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text('${_currentIndex + 1} / ${widget.images.length}'),
      ),
      body: PageView.builder(
        controller: _pageController,
        itemCount: widget.images.length,
        onPageChanged: (index) {
          setState(() {
            _currentIndex = index;
          });
          _precacheAround(index);
        },
        itemBuilder: (_, index) {
          final image = widget.images[index];
          final imageUrl = resolveApiFileUrl(image.fileUrl);
          final screenSize = MediaQuery.sizeOf(context);
          final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
          final cacheWidth =
              (screenSize.longestSide * devicePixelRatio * 2).round();
          return InteractiveViewer(
            minScale: 1,
            maxScale: 4,
            child: Center(
              child: imageUrl == null
                  ? const Icon(
                      Icons.image_not_supported_outlined,
                      color: Colors.white,
                      size: 64,
                    )
                  : Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      cacheWidth: cacheWidth,
                      filterQuality: FilterQuality.medium,
                      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                        if (wasSynchronouslyLoaded || frame != null) {
                          return child;
                        }
                        return const Center(
                          child: CircularProgressIndicator(color: Colors.white),
                        );
                      },
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white,
                        size: 64,
                      ),
                    ),
            ),
          );
        },
      ),
    );
  }
}
