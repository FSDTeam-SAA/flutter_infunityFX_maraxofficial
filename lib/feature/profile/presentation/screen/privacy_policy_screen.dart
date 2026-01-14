import 'package:flutter/material.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/policy_screen.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PolicyScreen(
      title: 'Privacy Policy',
      paragraphs: legalCopy,
    );
  }
}
