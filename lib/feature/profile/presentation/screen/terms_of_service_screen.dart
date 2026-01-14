import 'package:flutter/material.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/policy_screen.dart';

class TermsOfServiceScreen extends StatelessWidget {
  const TermsOfServiceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PolicyScreen(
      title: 'Terms & Conditions',
      paragraphs: legalCopy,
    );
  }
}
