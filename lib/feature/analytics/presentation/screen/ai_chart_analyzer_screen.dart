import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class AiChartAnalyzerScreen extends StatefulWidget {
  const AiChartAnalyzerScreen({super.key});

  @override
  State<AiChartAnalyzerScreen> createState() => _AiChartAnalyzerScreenState();
}

class _AiChartAnalyzerScreenState extends State<AiChartAnalyzerScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<_AnalysisResult> _history = [
    _AnalysisResult(
      asset: 'EURUSD',
      timeframe: '1H',
      signal: _Signal.sell,
      confidence: 0.92,
      stopLoss: 1.0845,
      takeProfit: 1.0742,
      riskLevel: 'High',
      rr: 1 / 2.5,
      timestamp: DateTime(2024, 1, 15),
    ),
    _AnalysisResult(
      asset: 'XAUUSD',
      timeframe: '1H',
      signal: _Signal.buy,
      confidence: 0.85,
      stopLoss: 2038.50,
      takeProfit: 2052.30,
      riskLevel: 'Medium',
      rr: 1 / 2.5,
      timestamp: DateTime(2024, 1, 15),
    ),
    _AnalysisResult(
      asset: 'BTCUSDT',
      timeframe: '4H',
      signal: _Signal.buy,
      confidence: 0.78,
      stopLoss: 41650,
      takeProfit: 44500,
      riskLevel: 'Medium',
      rr: 1 / 2.1,
      timestamp: DateTime(2024, 1, 15),
    ),
  ];

  XFile? _pickedImage;
  _AnalysisResult? _activeResult;
  bool _isAnalyzing = false;
  _NormalizedRect _selection = const _NormalizedRect(
    left: 0.16,
    top: 0.16,
    width: 0.64,
    height: 0.48,
  );

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clamp(size.width * 0.05, 18, 26);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF0b2343), Color(0xFF07162f)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              horizontalPadding,
              18,
              horizontalPadding,
              20,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 18),
                Text(
                  'AI Chart Analyzer',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: _primaryAction(
                        label: 'Take Photo',
                        icon: Icons.camera_alt_outlined,
                        onTap: () => _pick(ImageSource.camera),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _primaryAction(
                        label: 'From Gallery',
                        icon: Icons.image_outlined,
                        onTap: () => _pick(ImageSource.gallery),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _chartZone(),
                const SizedBox(height: 12),
                _analyzeButton(),
                const SizedBox(height: 18),
                _buildResultCard(),
                const SizedBox(height: 18),
                Text(
                  'Analysis History',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ..._history.map(_historyTile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            gradient: const LinearGradient(
              colors: [Color(0xFF1c73c9), Color(0xFF0e4585)],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 14,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(Icons.all_inclusive, color: Colors.white),
        ),
        const SizedBox(width: 10),
        Text(
          'IfinityFX',
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: const Color(0xFFDDFDFF),
            shadows: const [
              Shadow(
                color: Color(0x807FE6FF),
                blurRadius: 14,
                offset: Offset(0, 4),
              ),
            ],
          ),
        ),
        const Spacer(),
        _proBadge(),
      ],
    );
  }

  Widget _primaryAction({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          gradient: const LinearGradient(
            colors: [Color(0xFF10345d), Color(0xFF0c1f40)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: const Color(0xFF4a7ec5)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.22),
              blurRadius: 16,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFF7fb3ff), size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chartZone() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0f2b52), Color(0xFF0d2243)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFF1e6ac3), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          LayoutBuilder(
            builder: (context, constraints) {
              final double height = _clamp(
                constraints.maxWidth * 0.7,
                220,
                340,
              );
              final bool hasImage = _pickedImage != null;
              final Rect selectionRect = _selection.toRect(
                constraints.maxWidth,
                height,
              );

              return SizedBox(
                height: height,
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        color: const Color(0xFF0b1c34),
                        child: hasImage
                            ? InteractiveViewer(
                                minScale: 0.8,
                                maxScale: 4,
                                child: Image.file(
                                  File(_pickedImage!.path),
                                  width: constraints.maxWidth,
                                  height: height,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.upload_rounded,
                                      color: Colors.white.withValues(
                                        alpha: 0.7,
                                      ),
                                      size: 42,
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Drop a chart or import to begin',
                                      style: GoogleFonts.poppins(
                                        color: Colors.white.withValues(
                                          alpha: 0.75,
                                        ),
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    if (hasImage)
                      Positioned.fromRect(
                        rect: selectionRect,
                        child: GestureDetector(
                          onPanUpdate: (details) => _moveSelection(
                            details.delta,
                            constraints,
                            height,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.65),
                                width: 1.6,
                              ),
                              borderRadius: BorderRadius.circular(12),
                              color: Colors.white.withValues(alpha: 0.05),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -14,
                                  bottom: -14,
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.translucent,
                                    onPanUpdate: (details) => _resizeSelection(
                                      details.delta,
                                      constraints,
                                      height,
                                    ),
                                    child: _grip(),
                                  ),
                                ),
                                Positioned(
                                  left: 6,
                                  top: 6,
                                  child: _grip(isCorner: true),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 10),
          Text(
            'Drag the frame and resize grip to focus the chart area',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.75),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _analyzeButton() {
    return GestureDetector(
      onTap: _isAnalyzing ? null : _analyze,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1b4a97), Color(0xFF0f2e63)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF1e6ac3)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.24),
              blurRadius: 16,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: Center(
          child: _isAnalyzing
              ? Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Analyzing…',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.auto_graph, color: Colors.white),
                    const SizedBox(width: 10),
                    Text(
                      'Analyze Chart',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildResultCard() {
    final _AnalysisResult result =
        _activeResult ??
        _AnalysisResult(
          asset: 'XAUUSD',
          timeframe: '1H',
          signal: _Signal.buy,
          confidence: 0.87,
          stopLoss: 2038.50,
          takeProfit: 2052.30,
          riskLevel: 'Medium',
          rr: 1 / 2.5,
          timestamp: DateTime.now(),
        );

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0f2b52), Color(0xFF0d2243)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.23),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Analysis Result',
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              _pill(
                '${(result.confidence * 100).toStringAsFixed(0)}% Confidence',
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _metaTile('Asset', result.asset),
              const SizedBox(width: 18),
              _metaTile('Timeframe', result.timeframe),
            ],
          ),
          const SizedBox(height: 12),
          _signalCard(result),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _valueRow(
                'Stop Loss',
                _formatPrice(result.stopLoss),
                color: Colors.redAccent.shade200,
              ),
              _valueRow(
                'Take Profit',
                _formatPrice(result.takeProfit),
                color: const Color(0xFF6add7e),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              _valueRow(
                'Risk:Ratio',
                '1:${(1 / result.rr).toStringAsFixed(1)}',
              ),
              const Spacer(),
              _valueRow(
                'Risk Level',
                result.riskLevel,
                color: Colors.amber.shade300,
              ),
            ],
          ),
          const SizedBox(height: 12),
          _usageCard(),
        ],
      ),
    );
  }

  Widget _signalCard(_AnalysisResult result) {
    final bool isBuy = result.signal == _Signal.buy;
    final Color start = isBuy
        ? const Color(0xFF1f9d50)
        : const Color(0xFFb5333e);
    final Color end = isBuy ? const Color(0xFF0e7b3b) : const Color(0xFF7c1a2e);
    final String label = isBuy ? 'BUY SIGNAL' : 'SELL SIGNAL';

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [start, end],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Icon(
            isBuy ? Icons.trending_up : Icons.trending_down,
            color: Colors.white,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  'Short term',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _usageCard() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF2b3a5f), Color(0xFF1a2a4b)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Standard Plan: 1/1 analysis used this week',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Upgrade to Premium 🔒',
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyTile(_AnalysisResult result) {
    final bool isBuy = result.signal == _Signal.buy;
    final Color pillColor = isBuy
        ? const Color(0xFF59d186)
        : const Color(0xFFd15656);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF123e78), Color(0xFF0c2b58)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                result.asset,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _formatDate(result.timestamp),
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.75),
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const Spacer(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: pillColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: pillColor.withValues(alpha: 0.4)),
                ),
                child: Text(
                  isBuy ? 'Buy' : 'Sell',
                  style: GoogleFonts.poppins(
                    color: pillColor,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                '${(result.confidence * 100).toStringAsFixed(0)}%',
                style: GoogleFonts.poppins(
                  color: Colors.white.withValues(alpha: 0.85),
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pill(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF1ac0ff),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          color: Colors.white,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _metaTile(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.78),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _valueRow(String label, String value, {Color? color}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.75),
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: GoogleFonts.poppins(
            color: color ?? Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _grip({bool isCorner = false}) {
    return Container(
      width: isCorner ? 10 : 24,
      height: isCorner ? 10 : 24,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.black.withValues(alpha: 0.08)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: isCorner
          ? null
          : const Icon(Icons.drag_indicator, size: 14, color: Colors.black87),
    );
  }

  Widget _proBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1ac0ff), Color(0xFF0586d8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.star, color: Colors.pinkAccent.shade100, size: 18),
          const SizedBox(width: 6),
          Text(
            'PRO',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(ImageSource source) async {
    final XFile? file = await _picker.pickImage(source: source);
    if (file == null) return;
    setState(() {
      _pickedImage = file;
      _activeResult = null;
      _selection = const _NormalizedRect(
        left: 0.16,
        top: 0.16,
        width: 0.64,
        height: 0.48,
      );
    });
  }

  Future<void> _analyze() async {
    if (_pickedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Add a chart first to analyze',
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
      );
      return;
    }
    setState(() => _isAnalyzing = true);
    await Future<void>.delayed(const Duration(milliseconds: 900));

    final _AnalysisResult result = _generateResult();
    setState(() {
      _isAnalyzing = false;
      _activeResult = result;
      _history.insert(0, result);
      if (_history.length > 12) {
        _history.removeLast();
      }
    });
  }

  _AnalysisResult _generateResult() {
    final bool buy = DateTime.now().millisecond.isEven;
    final double confidence =
        0.78 + (Random().nextDouble() * 0.15); // 78% - 93%
    final double stop = buy ? 2038.50 : 2048.10;
    final double tp = buy ? 2052.30 : 2028.30;

    return _AnalysisResult(
      asset: 'XAUUSD',
      timeframe: '1H',
      signal: buy ? _Signal.buy : _Signal.sell,
      confidence: confidence.clamp(0, 0.98),
      stopLoss: stop,
      takeProfit: tp,
      riskLevel: buy ? 'Medium' : 'High',
      rr: 1 / 2.5,
      timestamp: DateTime.now(),
    );
  }

  void _moveSelection(Offset delta, BoxConstraints constraints, double height) {
    final double dx = delta.dx / constraints.maxWidth;
    final double dy = delta.dy / height;
    setState(() {
      _selection = _selection.translate(dx, dy).clamp();
    });
  }

  void _resizeSelection(
    Offset delta,
    BoxConstraints constraints,
    double height,
  ) {
    final double dw = delta.dx / constraints.maxWidth;
    final double dh = delta.dy / height;
    setState(() {
      _selection = _selection.resize(dw, dh).clamp();
    });
  }

  double _clamp(double value, double min, double max) {
    return value.clamp(min, max).toDouble();
  }

  String _formatPrice(double value) {
    if (value > 999) {
      return value.toStringAsFixed(2);
    }
    return value.toStringAsFixed(4);
  }

  String _formatDate(DateTime date) {
    return '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class _NormalizedRect {
  final double left;
  final double top;
  final double width;
  final double height;

  const _NormalizedRect({
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  Rect toRect(double maxWidth, double maxHeight) {
    return Rect.fromLTWH(
      left * maxWidth,
      top * maxHeight,
      width * maxWidth,
      height * maxHeight,
    );
  }

  _NormalizedRect translate(double dx, double dy) {
    return _NormalizedRect(
      left: left + dx,
      top: top + dy,
      width: width,
      height: height,
    );
  }

  _NormalizedRect resize(double dw, double dh) {
    return _NormalizedRect(
      left: left,
      top: top,
      width: width + dw,
      height: height + dh,
    );
  }

  _NormalizedRect clamp() {
    const double minSize = 0.2;
    final double newWidth = width.clamp(minSize, 0.95);
    final double newHeight = height.clamp(minSize, 0.95);
    final double newLeft = left.clamp(0, 1 - newWidth);
    final double newTop = top.clamp(0, 1 - newHeight);
    return _NormalizedRect(
      left: newLeft,
      top: newTop,
      width: newWidth,
      height: newHeight,
    );
  }
}

class _AnalysisResult {
  final String asset;
  final String timeframe;
  final _Signal signal;
  final double confidence;
  final double stopLoss;
  final double takeProfit;
  final String riskLevel;
  final double rr;
  final DateTime timestamp;

  _AnalysisResult({
    required this.asset,
    required this.timeframe,
    required this.signal,
    required this.confidence,
    required this.stopLoss,
    required this.takeProfit,
    required this.riskLevel,
    required this.rr,
    required this.timestamp,
  });
}

enum _Signal { buy, sell }
