import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import 'xnice_bottom_sheet_scaffold.dart';
import 'xnice_chip.dart';

Future<String?> showXNiceCitySheet(
  BuildContext context, {
  required String currentCity,
}) {
  final options = ['Hà Nội', 'TP. Hồ Chí Minh', 'Đà Nẵng', 'Gần tôi'];
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.35),
    builder: (context) {
      return XNiceBottomSheetScaffold(
        title: 'Chọn Tỉnh/Thành phố',
        child: ListView(
          shrinkWrap: true,
          children: [
            const _SearchInput(placeholder: 'Tìm Tỉnh/Thành phố'),
            const SizedBox(height: 14),
            const _Kicker(label: 'Phổ biến'),
            const SizedBox(height: 8),
            for (final city in options)
              _CityRow(
                city: city,
                selected: city == currentCity,
                onTap: () {
                  FocusManager.instance.primaryFocus?.unfocus();
                  Navigator.of(context).pop(city);
                },
              ),
          ],
        ),
      );
    },
  ).whenComplete(() => FocusManager.instance.primaryFocus?.unfocus());
}

Future<String?> showXNiceSearchSheet(
  BuildContext context, {
  String initialQuery = '',
  bool requestKeyboard = false,
  List<String>? quickKeywords,
}) {
  final controller = TextEditingController(text: initialQuery);
  final quick =
      quickKeywords ??
      ['Massage', 'Gội dưỡng sinh', 'Làm móng', 'Nối mi', 'Tóc & da đầu'];
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.ink.withValues(alpha: 0.35),
    builder: (context) {
      return StatefulBuilder(
        builder: (context, setState) {
          return XNiceBottomSheetScaffold(
            title: 'Tìm trên xNice',
            child: ListView(
              shrinkWrap: true,
              children: [
                _SearchInput(
                  controller: controller,
                  placeholder: 'Dịch vụ, Chuyên viên hoặc Địa điểm',
                  autofocus: requestKeyboard,
                ),
                const SizedBox(height: 14),
                const _Kicker(label: 'Tìm nhanh'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final label in quick)
                      XNiceChip(
                        label: label,
                        selected: false,
                        compact: true,
                        onTap: () {
                          controller.text = label;
                          FocusManager.instance.primaryFocus?.unfocus();
                          setState(() {});
                        },
                      ),
                  ],
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () {
                    FocusManager.instance.primaryFocus?.unfocus();
                    Navigator.of(context).pop(controller.text.trim());
                  },
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text('Tìm kết quả'),
                ),
              ],
            ),
          );
        },
      );
    },
  ).whenComplete(() {
    FocusManager.instance.primaryFocus?.unfocus();
    controller.dispose();
  });
}

Future<bool> showXNiceFilterSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        barrierColor: AppColors.ink.withValues(alpha: 0.35),
        builder: (context) {
          final state = <String, Set<String>>{
            'time': {'Hôm nay'},
            'priority': {'Có thể đặt ngay'},
            'price': <String>{},
          };
          return StatefulBuilder(
            builder: (context, setState) {
              void toggle(String group, String label) {
                final current = state[group]!;
                if (current.contains(label)) {
                  current.remove(label);
                } else {
                  current.add(label);
                }
                setState(() {});
              }

              Widget chip(String group, String label) {
                return XNiceChip(
                  label: label,
                  selected: state[group]!.contains(label),
                  compact: true,
                  onTap: () => toggle(group, label),
                );
              }

              return XNiceBottomSheetScaffold(
                title: 'Bộ lọc',
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    const _Kicker(label: 'Thời gian'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        chip('time', 'Hôm nay'),
                        chip('time', 'Sau 18:00'),
                        chip('time', 'Ngày khác'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _Kicker(label: 'Ưu tiên'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        chip('priority', 'Gần tôi'),
                        chip('priority', 'Chọn Chuyên viên'),
                        chip('priority', 'Có thể đặt ngay'),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const _Kicker(label: 'Mức giá'),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        chip('price', 'Dưới 300.000đ'),
                        chip('price', '300-600.000đ'),
                        chip('price', 'Trên 600.000đ'),
                      ],
                    ),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        FocusManager.instance.primaryFocus?.unfocus();
                        Navigator.of(context).pop(true);
                      },
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(50),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Xem Dịch vụ phù hợp'),
                    ),
                  ],
                ),
              );
            },
          );
        },
      )
      .whenComplete(() => FocusManager.instance.primaryFocus?.unfocus())
      .then((value) => value == true);
}

class _SearchInput extends StatelessWidget {
  const _SearchInput({
    this.placeholder = '',
    this.autofocus = false,
    this.controller,
  });

  final String placeholder;
  final bool autofocus;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) {
    return TextField(
      autofocus: autofocus,
      controller: controller,
      style: const TextStyle(
        fontSize: 16,
        color: AppColors.ink,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        hintText: placeholder,
        hintStyle: const TextStyle(
          color: AppColors.muted,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: const Icon(Icons.search, size: 20),
        filled: true,
        fillColor: AppColors.soft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.transparent),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: AppColors.brand),
        ),
      ),
    );
  }
}

class _Kicker extends StatelessWidget {
  const _Kicker({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label.toUpperCase(),
      style: const TextStyle(
        color: AppColors.muted,
        fontSize: 11,
        fontWeight: FontWeight.w800,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _CityRow extends StatelessWidget {
  const _CityRow({
    required this.city,
    required this.selected,
    required this.onTap,
  });

  final String city;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: selected ? AppColors.brandSoft : AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: selected ? AppColors.brand : AppColors.line,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    city,
                    style: TextStyle(
                      color: selected ? AppColors.brandDark : AppColors.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  selected ? 'Đang hiển thị' : 'Chọn khu vực',
                  style: const TextStyle(
                    color: AppColors.muted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
