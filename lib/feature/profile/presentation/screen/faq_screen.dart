import 'package:flutter/material.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/policy_screen.dart';

class FaqScreen extends StatelessWidget {
  const FaqScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PolicyScreen(
      title: 'FAQ',
      paragraphs: faqCopy,
    );
  }
}
