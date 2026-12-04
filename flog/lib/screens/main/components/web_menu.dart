import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../providers/article_providers.dart';
import '../../admin/components/secret_login_dialog.dart';

class WebMenu extends ConsumerWidget {
  const WebMenu({super.key});

  static const List<String> navItems = [
    "All",
    "Threat Intel",
    "Zero-Day",
    "Cloud Security",
    "Vulnerabilities",
    "Admin Portal",
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Row(
      children: navItems.map((item) {
        final isAdmin = item == "Admin Portal";
        final isCategoryMatch = !isAdmin &&
            (item == "Zero-Day"
                ? selectedCategory == "Zero-Day Research"
                : selectedCategory == item);

        return WebMenuItem(
          text: isAdmin ? "Admin Portal 🔒" : item,
          isActive: isCategoryMatch,
          isSpecial: isAdmin,
          press: () {
            if (isAdmin) {
              SecretLoginDialog.show(context);
            } else {
              final cat = item == "Zero-Day" ? "Zero-Day Research" : item;
              ref.read(selectedCategoryProvider.notifier).state = cat;
            }
          },
        );
      }).toList(),
    );
  }
}

class WebMenuItem extends StatefulWidget {
  final bool isActive;
  final bool isSpecial;
  final String text;
  final VoidCallback press;

  const WebMenuItem({
    super.key,
    required this.isActive,
    this.isSpecial = false,
    required this.text,
    required this.press,
  });

  @override
  State<WebMenuItem> createState() => _WebMenuItemState();
}

class _WebMenuItemState extends State<WebMenuItem> {
  bool _isHover = false;

  @override
  Widget build(BuildContext context) {
    if (widget.isSpecial) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: InkWell(
          onTap: widget.press,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: kPrimaryColor.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: kPrimaryColor.withValues(alpha: 0.5)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.key, size: 14, color: kPrimaryColor),
                const SizedBox(width: 6),
                Text(
                  widget.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return InkWell(
      onTap: widget.press,
      onHover: (value) => setState(() => _isHover = value),
      child: AnimatedContainer(
        duration: kDefaultDuration,
        margin: const EdgeInsets.symmetric(horizontal: 14),
        padding: const EdgeInsets.symmetric(vertical: kDefaultPadding / 2),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: widget.isActive
                  ? kPrimaryColor
                  : (_isHover ? kPrimaryColor.withValues(alpha: 0.4) : Colors.transparent),
              width: 3,
            ),
          ),
        ),
        child: Text(
          widget.text,
          style: TextStyle(
            color: widget.isActive ? Colors.white : Colors.white70,
            fontWeight: widget.isActive ? FontWeight.bold : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
