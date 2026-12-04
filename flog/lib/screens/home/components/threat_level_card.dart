import 'package:flutter/material.dart';
import '../../../constants.dart';
import '../../admin/components/secret_login_dialog.dart';
import 'sidebar_container.dart';

class ThreatLevelCard extends StatelessWidget {
  const ThreatLevelCard({super.key});

  @override
  Widget build(BuildContext context) {
    return SidebarContainer(
      title: "Global Threat Level",
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: kSeverityCritical,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'STATUS: ELEVATED (DEFCON 3)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                const Text(
                  'Active telemetry monitors zero-day campaigns targeting enterprise edge appliances.',
                  style: TextStyle(
                    color: Color(0xFF94A3B8),
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          // Secret Admin Link Button
          InkWell(
            onTap: () => SecretLoginDialog.show(context),
            borderRadius: BorderRadius.circular(8),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: kPrimaryColor.withValues(alpha: 0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.vpn_key_outlined, size: 16, color: kPrimaryColor),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Admin Clearance Portal',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Icon(Icons.chevron_right, size: 16, color: kMutedTextColor),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
