import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/i18n/app_localizations.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/safe_screen_body.dart';
import '../../discovery/providers/discovery_providers.dart';
import '../../location/widgets/province_selector_sheet.dart';
import '../../search/search_schedule_date_storage.dart';
import '../../service/models/service_group_models.dart';
import '../providers/home_providers.dart';

class HomeHeroPicker extends ConsumerStatefulWidget {
  const HomeHeroPicker({super.key});

  @override
  ConsumerState<HomeHeroPicker> createState() => _HomeHeroPickerState();
}

class _HomeHeroPickerState extends ConsumerState<HomeHeroPicker> {
  ServiceGroupListItem? _selectedGroup;
  DateTime? _selectedDate;
  bool _dateLoaded = false;

  @override
  void initState() {
    super.initState();
    _loadStoredDate();
  }

  Future<void> _loadStoredDate() async {
    final storage = await SearchScheduleDateStorage.create();
    final stored = storage.read();
    if (!mounted) return;
    setState(() {
      _selectedDate = stored ?? DateTime.now();
      _dateLoaded = true;
    });
  }

  String _t(String key) {
    final i18n = AppLocalizations.maybeOf(context);
    return i18n?.t('home', 'heroPicker.$key') ?? key;
  }

  Future<void> _pickServiceGroup(List<ServiceGroupListItem> groups) async {
    final picked = await showModalBottomSheet<ServiceGroupListItem?>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(
                title: Text(_t('serviceAny')),
                onTap: () => Navigator.pop(context, null),
              ),
              for (final group in groups)
                ListTile(
                  title: Text(group.name),
                  selected: _selectedGroup?.id == group.id,
                  onTap: () => Navigator.pop(context, group),
                ),
            ],
          ),
        );
      },
    );
    if (!mounted) return;
    setState(() => _selectedGroup = picked);
  }

  Future<void> _pickProvince() async {
    showProvinceSelector(context);
  }

  Future<void> _pickDate() async {
    final initial = _selectedDate ?? DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked == null) return;
    setState(() => _selectedDate = picked);
    final storage = await SearchScheduleDateStorage.create();
    await storage.write(picked);
  }

  Future<void> _submit() async {
    final router = GoRouter.of(context);
    if (_selectedDate != null) {
      final storage = await SearchScheduleDateStorage.create();
      await storage.write(_selectedDate!);
    }

    if (_selectedGroup != null) {
      router.go('/service/${_selectedGroup!.slug}');
      return;
    }

    ref.read(heroServiceGroupFilterProvider.notifier).state = null;
    router.go('/shop');
  }

  @override
  Widget build(BuildContext context) {
    final groupsAsync = ref.watch(heroServiceGroupListProvider);
    final province = ref.watch(selectedProvinceProvider).valueOrNull;
    final dateLabel =
        !_dateLoaded
            ? _t('datePlaceholder')
            : _selectedDate == null
            ? _t('datePlaceholder')
            : DateFormat('dd/MM/yyyy').format(_selectedDate!);

    return Container(
      width: double.infinity,
      color: AppColors.bg,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          20,
          topSafeInset(context, extra: 14),
          20,
          18,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: _pickProvince,
                    child: Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          color: AppColors.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            province?.name ?? 'Chọn thành phố',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.labelLarge?.copyWith(
                              color: AppColors.ink,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppColors.textSecondary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _CircleIconButton(
                  icon: Icons.notifications_none_rounded,
                  onTap: () {},
                ),
              ],
            ),
            const SizedBox(height: 18),
            Text(
              'xNice',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Đặt lịch làm đẹp đúng giờ, gần bạn.',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => context.go('/search'),
                      child: Container(
                        height: 54,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.05),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.search_rounded,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Tìm salon, dịch vụ, chuyên viên',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(
                                  context,
                                ).textTheme.bodyMedium?.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _SquareIconButton(
                  icon: Icons.tune_rounded,
                  onTap: () => context.go('/search'),
                ),
              ],
            ),
            const SizedBox(height: 14),
            const Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _QuickChip(label: 'Hôm nay'),
                _QuickChip(label: 'Sau 18h'),
                _QuickChip(label: 'Gần tôi'),
                _QuickChip(label: 'Top đánh giá'),
              ],
            ),
            const SizedBox(height: 18),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppColors.line),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withValues(alpha: 0.08),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: 2.35,
                      mainAxisSpacing: 10,
                      crossAxisSpacing: 10,
                      children: [
                        groupsAsync.when(
                          loading:
                              () => _PickerTile(
                                icon: Icons.spa_outlined,
                                title: 'Dịch vụ',
                                value: _t('servicePlaceholder'),
                                onTap: () => context.go('/search'),
                              ),
                          error:
                              (_, __) => _PickerTile(
                                icon: Icons.spa_outlined,
                                title: 'Dịch vụ',
                                value:
                                    _selectedGroup?.name ??
                                    _t('servicePlaceholder'),
                                onTap: () => context.go('/search'),
                              ),
                          data:
                              (groups) => _PickerTile(
                                icon: Icons.spa_outlined,
                                title: 'Dịch vụ',
                                value:
                                    _selectedGroup?.name ??
                                    _t('servicePlaceholder'),
                                onTap: () => _pickServiceGroup(groups),
                              ),
                        ),
                        _PickerTile(
                          icon: Icons.calendar_today_outlined,
                          title: 'Ngày',
                          value: dateLabel,
                          onTap: _pickDate,
                        ),
                        _PickerTile(
                          icon: Icons.schedule_outlined,
                          title: 'Khung giờ',
                          value: '18:30 - 20:30',
                          onTap: _submit,
                        ),
                        _PickerTile(
                          icon: Icons.person_search_outlined,
                          title: 'Chuyên viên',
                          value: 'Bất kỳ',
                          onTap: _submit,
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          minimumSize: const Size.fromHeight(52),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(18),
                          ),
                        ),
                        onPressed: _submit,
                        child: const Text('Tìm lịch phù hợp'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CircleIconButton extends StatelessWidget {
  const _CircleIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(icon, color: AppColors.ink),
        ),
      ),
    );
  }
}

class _SquareIconButton extends StatelessWidget {
  const _SquareIconButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: SizedBox(
          width: 54,
          height: 54,
          child: Icon(icon, color: Colors.white),
        ),
      ),
    );
  }
}

class _QuickChip extends StatelessWidget {
  const _QuickChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.line),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.bg,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: AppColors.ink,
                        fontWeight: FontWeight.w800,
                      ),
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
