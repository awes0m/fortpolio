import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../providers/article_providers.dart';
import '../../admin/components/secret_login_dialog.dart';

class SideMenu extends ConsumerWidget {
  const SideMenu({super.key});

  static const List<String> navItems = [
    "All Advisories",
    "Threat Intel",
    "Zero-Day Research",
    "Cloud Security",
    "Vulnerabilities",
    "Incident Response",
    "Admin Clearance Portal",
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return Drawer(
      child: Container(
        color: kDarkBlackColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: Color(0xFF090D16)),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: kPrimaryColor.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.shield, color: kPrimaryColor, size: 36),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    "CYBERSEC DISPATCH",
                    style: TextStyle(
                      color: Colors.white,
                      fontFamily: "Raleway",
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    "Global Threat Intelligence",
                    style: TextStyle(color: kMutedTextColor, fontSize: 11),
                  ),
                ],
              ),
            ),
            ...navItems.map((item) {
              final isAdmin = item == "Admin Clearance Portal";
              final categoryName = item == "All Advisories" ? "All" : item;
              final isActive = !isAdmin && selectedCategory == categoryName;

              return ListTile(
                leading: Icon(
                  isAdmin
                      ? Icons.key
                      : (isActive ? Icons.label_important : Icons.label_outline),
                  color: isAdmin ? kPrimaryColor : (isActive ? kPrimaryCyan : kMutedTextColor),
                  size: 18,
                ),
                title: Text(
                  item,
                  style: TextStyle(
                    color: isAdmin ? kPrimaryColor : (isActive ? Colors.white : Colors.white70),
                    fontWeight: (isActive || isAdmin) ? FontWeight.bold : FontWeight.normal,
                    fontSize: 14,
                  ),
                ),
                tileColor: isActive ? kPrimaryColor.withValues(alpha: 0.15) : null,
                onTap: () {
                  Navigator.of(context).pop(); // close drawer
                  if (isAdmin) {
                    SecretLoginDialog.show(context);
                  } else {
                    ref.read(selectedCategoryProvider.notifier).state = categoryName;
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}
