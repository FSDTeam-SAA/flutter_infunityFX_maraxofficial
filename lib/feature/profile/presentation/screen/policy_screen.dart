import 'package:flutter/material.dart';
import 'package:get/get_connect/http/src/utils/utils.dart';
import 'package:google_fonts/google_fonts.dart';

class PolicyScreen extends StatelessWidget {
  final String title;
  final List<String> paragraphs;

  const PolicyScreen({
    super.key,
    required this.title,
    required this.paragraphs,
  });

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clampDouble(size.width * 0.06, 18, 26);
    final double bottomInset = MediaQuery.of(context).padding.bottom;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0b2c58), Color(0xFF071b38)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              10,
              horizontalPadding,
              24 + bottomInset,
            ),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ScreenHeader(title: title),
                    const SizedBox(height: 18),
                    for (int i = 0; i < paragraphs.length; i++) ...[
                      Text(
                        paragraphs[i],
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 16,
                          height: 1.6,
                        ),
                        overflow: TextOverflow.visible,
                      ),
                      if (i != paragraphs.length - 1)
                        const SizedBox(height: 22),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ScreenHeader extends StatelessWidget {
  final String title;

  const _ScreenHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(
          onPressed: () => Navigator.of(context).maybePop(),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
        Expanded(
          child: Center(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 48),
      ],
    );
  }
}

double _clampDouble(double value, double min, double max) {
  return value.clamp(min, max).toDouble();
}

const List<String> faqCopy = [
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
];

const List<String> legalCopy = [
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
  'Lorem Ipsum is simply dummy text of the printing and typesetting industry. '
      'Lorem Ipsum has been the industry\'s standard dummy text ever since the '
      '1500s, when an unknown printer took a galley of type and scrambled it '
      'to make a type specimen book.',
];
