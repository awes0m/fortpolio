import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../constants.dart';
import '../../../providers/article_providers.dart';
import '../../../responsive.dart';
import '../../admin/components/secret_login_dialog.dart';
import 'socal.dart';
import 'web_menu.dart';

class Header extends ConsumerWidget {
  final VoidCallback onOpenDrawer;

  const Header({super.key, required this.onOpenDrawer});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      width: double.infinity,
      color: kDarkBlackColor,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              constraints: const BoxConstraints(maxWidth: kMaxWidth),
              padding: const EdgeInsets.all(kDefaultPadding),
              child: Column(
                children: [
                  // Top Navigation Bar
                  Row(
                    children: [
                      if (!Responsive.isDesktop(context)) ...[
                        IconButton(
                          icon: const Icon(Icons.menu, color: Colors.white),
                          onPressed: onOpenDrawer,
                        ),
                        const SizedBox(width: 4),
                      ],
                      // Logo & Brand
                      InkWell(
                        onTap: () {
                          ref.read(selectedCategoryProvider.notifier).state = 'All';
                          ref.read(searchQueryProvider.notifier).state = '';
                        },
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: kPrimaryColor.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: kPrimaryColor.withValues(alpha: 0.4)),
                              ),
                              child: const Icon(Icons.shield, color: kPrimaryColor, size: 24),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  Responsive.isMobile(context) ? "CYBERSEC" : "CYBERSEC DISPATCH",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: "Raleway",
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                    fontSize: Responsive.isMobile(context) ? 15 : 17,
                                  ),
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: const BoxDecoration(
                                        color: kPrimaryEmerald,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Text(
                                      "LIVE INTEL FEED",
                                      style: TextStyle(
                                        color: kPrimaryCyan,
                                        fontSize: 9.5,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: 'monospace',
                                        letterSpacing: 1,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      if (Responsive.isDesktop(context)) ...[
                        const WebMenu(),
                        const Spacer(),
                      ],
                      const Socal(),
                    ],
                  ),
                  const SizedBox(height: kDefaultPadding * 1.5),

                  // Hero Banner
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.bolt, color: kPrimaryCyan, size: 16),
                        SizedBox(width: 6),
                        Text(
                          "DEFCON 3 • CONTINUOUS THREAT MONITORING ACTIVE",
                          style: TextStyle(
                            color: Color(0xFFE2E8F0),
                            fontSize: 11,
                            fontFamily: 'monospace',
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    "Threat Intelligence & Vulnerability Advisories",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: Responsive.isDesktop(context) ? 36 : 24,
                      color: Colors.white,
                      fontFamily: "Raleway",
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: kDefaultPadding * 0.8),
                    child: Text(
                      "In-depth reverse engineering teardowns, zero-day research, cloud security posture audits, \nand aggregated external advisories from global security desks.",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF94A3B8),
                        fontFamily: 'Raleway',
                        height: 1.6,
                        fontSize: 15,
                      ),
                    ),
                  ),

                  // Action Buttons
                  Wrap(
                    spacing: 12,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () {
                          ref.read(selectedCategoryProvider.notifier).state = 'Threat Intel';
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimaryColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.radar, size: 18),
                        label: const Text(
                          "Browse Threat Intel",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () => SecretLoginDialog.show(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF475569)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.admin_panel_settings_outlined, size: 18, color: kPrimaryCyan),
                        label: const Text(
                          "Admin Portal (Secret Link)",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  if (Responsive.isDesktop(context))
                    const SizedBox(height: kDefaultPadding),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
