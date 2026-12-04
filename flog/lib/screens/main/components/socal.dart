import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../constants.dart';
import '../../../responsive.dart';
import '../../admin/components/secret_login_dialog.dart';

class Socal extends StatelessWidget {
  const Socal({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (Responsive.isDesktop(context)) ...[
          SvgPicture.asset("assets/icons/feather_twitter.svg", width: 16, height: 16),
          const SizedBox(width: 12),
          SvgPicture.asset("assets/icons/feather_dribbble.svg", width: 16, height: 16),
          const SizedBox(width: 12),
        ],
        ElevatedButton.icon(
          onPressed: () => SecretLoginDialog.show(context),
          style: ElevatedButton.styleFrom(
            backgroundColor: kPrimaryColor,
            foregroundColor: Colors.white,
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.isDesktop(context) ? 14 : 10,
              vertical: Responsive.isDesktop(context) ? 12 : 8,
            ),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
          ),
          icon: const Icon(Icons.shield, size: 14),
          label: Text(
            Responsive.isDesktop(context) ? "Admin Clearance" : "Portal",
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
      ],
    );
  }
}
