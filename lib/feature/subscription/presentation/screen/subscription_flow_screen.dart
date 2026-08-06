import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/home/presentation/screen/main_tab_screen.dart';

Future<void> showSubscriptionRequiredDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => const _SubscriptionRequiredDialog(),
  );
}

class _SubscriptionRequiredDialog extends StatelessWidget {
  const _SubscriptionRequiredDialog();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 40),
      child: Container(
        width: _contentWidth(context, max: 340),
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF23b8f8), Color(0xFF3179df)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(7),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'You need an active subscription\nto continue.'.tr,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 18,
                height: 1.2,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: _PrimaryActionButton(
                    label: 'Continue'.tr,
                    onTap: () {
                      Navigator.of(context).pop();
                      Get.offAll(() => const SubscriptionBenefitsScreen());
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _OutlineActionButton(
                    label: 'Ignore'.tr,
                    onTap: () {
                      Navigator.of(context).pop();
                      Get.offAll(() => const BottomNavBarScreen());
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class SubscriptionRequiredScreen extends StatelessWidget {
  const SubscriptionRequiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF9b9b9b),
      body: SafeArea(
        child: Center(
          child: Container(
            width: _contentWidth(context, max: 340),
            padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF23b8f8), Color(0xFF3179df)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(7),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'You need an active subscription\nto continue.'.tr,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 18,
                    height: 1.2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: _PrimaryActionButton(
                        label: 'Continue'.tr,
                        onTap: () =>
                            Get.off(() => const SubscriptionBenefitsScreen()),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _OutlineActionButton(
                        label: 'Ignore'.tr,
                        onTap: () =>
                            Get.offAll(() => const BottomNavBarScreen()),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class SubscriptionBenefitsScreen extends StatelessWidget {
  const SubscriptionBenefitsScreen({super.key});

  static const _benefits = [
    ('✅', 'Complete trading training'),
    ('🤖', 'Automatic market analysis'),
    ('📷', 'Instant analysis of your charts'),
    ('🚀', 'Real-time trading signals'),
    ('📊', 'Direct connection to your MT4/MT5'),
    ('🗓️', 'Integrated economic calendar'),
    ('📈', 'Automatic risk and lot calculator'),
    ('💬', 'AI support & live assistance'),
    ('🎯', 'Performance dashboard and tracking'),
    ('🎓', 'Access to our Premium trading robots'),
    ('🎁', 'Referral program and exclusive bonuses'),
  ];

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.paddingOf(context).top;
    return _SubscriptionScaffold(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          20,
          topPadding + 34,
          20,
          28 + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            'What You Get'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 28),
          for (final benefit in _benefits) ...[
            _BenefitTile(icon: benefit.$1, label: benefit.$2.tr),
            const SizedBox(height: 11),
          ],
          const SizedBox(height: 28),
          _WideNextButton(
            label: 'Next'.tr,
            onTap: () => Get.to(() => const SubscriptionPlanPreviewScreen()),
          ),
        ],
      ),
    );
  }
}

class SubscriptionPlanPreviewScreen extends StatefulWidget {
  const SubscriptionPlanPreviewScreen({super.key});

  @override
  State<SubscriptionPlanPreviewScreen> createState() =>
      _SubscriptionPlanPreviewScreenState();
}

class _SubscriptionPlanPreviewScreenState
    extends State<SubscriptionPlanPreviewScreen> {
  late Future<List<SubscriptionPlan>> _plansFuture;

  @override
  void initState() {
    super.initState();
    _plansFuture = _loadPlans();
  }

  Future<List<SubscriptionPlan>> _loadPlans() async {
    final response = await Get.find<AppPigeon>().get(
      ApiEndpoints.subscriptionPlans,
    );
    return SubscriptionPlan.listFromPayload(response.data);
  }

  @override
  Widget build(BuildContext context) {
    return _SubscriptionScaffold(
      child: FutureBuilder<List<SubscriptionPlan>>(
        future: _plansFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(
              child: CircularProgressIndicator(color: Color(0xFF38a3ff)),
            );
          }

          final plans = snapshot.data ?? SubscriptionPlan.defaults;
          if (plans.isEmpty) {
            return _SubscriptionError(
              message: 'No subscription plans are available yet.'.tr,
              onRetry: () => setState(() => _plansFuture = _loadPlans()),
            );
          }

          return SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 36, 22, 24),
                  child: Text(
                    'You need an active subscription\nto continue.'.tr,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 25,
                      height: 1.18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: GridView.builder(
                      itemCount: plans.length.clamp(0, 4),
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 18,
                            childAspectRatio: 0.78,
                          ),
                      itemBuilder: (context, index) {
                        return _PlanPreviewCard(
                          plan: plans[index],
                          selected: index == 0,
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(
                    32,
                    16,
                    32,
                    28 + MediaQuery.paddingOf(context).bottom,
                  ),
                  child: _WideNextButton(
                    label: 'Next'.tr,
                    onTap: () => Get.to(
                      () => SubscriptionPlanListScreen(initialPlans: plans),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class SubscriptionPlanListScreen extends StatefulWidget {
  final List<SubscriptionPlan> initialPlans;

  const SubscriptionPlanListScreen({super.key, this.initialPlans = const []});

  @override
  State<SubscriptionPlanListScreen> createState() =>
      _SubscriptionPlanListScreenState();
}

class _SubscriptionPlanListScreenState
    extends State<SubscriptionPlanListScreen> {
  late Future<List<SubscriptionPlan>> _plansFuture;
  String? _loadingPlanId;

  @override
  void initState() {
    super.initState();
    _plansFuture = widget.initialPlans.isNotEmpty
        ? Future.value(widget.initialPlans)
        : _loadPlans();
  }

  Future<List<SubscriptionPlan>> _loadPlans() async {
    final response = await Get.find<AppPigeon>().get(
      ApiEndpoints.subscriptionPlans,
    );
    return SubscriptionPlan.listFromPayload(response.data);
  }

  Future<void> _subscribe(SubscriptionPlan plan) async {
    if (_loadingPlanId != null) return;
    setState(() => _loadingPlanId = plan.id);

    try {
      final authStatus = await Get.find<AppPigeon>().currentAuth();
      final userId = authStatus is Authenticated
          ? _readFirstString([
              authStatus.auth.data['_id'],
              authStatus.auth.data['id'],
              authStatus.auth.data['userId'],
            ])
          : '';

      final body = <String, dynamic>{
        if (userId.isNotEmpty) 'userId': userId,
        if (_isMongoObjectId(plan.id)) 'orderId': plan.id,
        'price': plan.price,
        'type': 'subscription',
      };

      await Get.find<AppPigeon>().post(ApiEndpoints.createPayment, data: body);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => const _SubscriptionSuccessDialog(),
      );
      if (!mounted) return;
      Get.offAll(() => const BottomNavBarScreen());
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _paymentErrorMessage(error),
            style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loadingPlanId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SubscriptionScaffold(
      child: SafeArea(
        child: FutureBuilder<List<SubscriptionPlan>>(
          future: _plansFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(
                child: CircularProgressIndicator(color: Color(0xFF38a3ff)),
              );
            }

            final plans = snapshot.data ?? SubscriptionPlan.defaults;
            if (plans.isEmpty) {
              return _SubscriptionError(
                message: 'No subscription plans are available yet.'.tr,
                onRetry: () => setState(() => _plansFuture = _loadPlans()),
              );
            }

            return ListView(
              padding: EdgeInsets.fromLTRB(
                12,
                22,
                12,
                28 + MediaQuery.paddingOf(context).bottom,
              ),
              children: [
                Text(
                  'Choose Your Subscription Plan'.tr,
                  textAlign: TextAlign.center,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                const _PlanFeatureStrip(),
                const SizedBox(height: 16),
                for (final plan in plans) ...[
                  _DetailedPlanCard(
                    plan: plan,
                    isLoading: _loadingPlanId == plan.id,
                    onSubscribe: () => _subscribe(plan),
                  ),
                  const SizedBox(height: 18),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class SubscriptionPlan {
  final String id;
  final String name;
  final double price;
  final String currency;
  final String billingCycle;
  final String description;
  final List<String> benefits;
  final String icon;

  const SubscriptionPlan({
    required this.id,
    required this.name,
    required this.price,
    required this.currency,
    required this.billingCycle,
    required this.description,
    required this.benefits,
    required this.icon,
  });

  String get priceLabel {
    return NumberFormat.currency(
      locale: Get.locale?.languageCode,
      symbol: '€',
      decimalDigits: price == price.roundToDouble() ? 0 : 2,
    ).format(price);
  }

  String get billingLabel => '/@cycle'.trParams({
    'cycle': (billingCycle.isEmpty ? 'month' : billingCycle).tr,
  });

  IconData get iconData {
    if (icon == 'zap') return Icons.electric_bolt_outlined;
    if (icon == 'crown') return Icons.workspace_premium_outlined;
    return Icons.auto_awesome_outlined;
  }

  Color get iconColor {
    if (icon == 'zap') return const Color(0xFFc84df5);
    if (icon == 'crown') return const Color(0xFFff6b55);
    return const Color(0xFF3f7cff);
  }

  factory SubscriptionPlan.fromJson(Map<String, dynamic> json) {
    return SubscriptionPlan(
      id: _readFirstString([json['_id'], json['id']]),
      name: _readFirstString([json['name']], fallback: 'Subscription Plan'),
      price: _readDouble(json['price']) ?? 0,
      currency: _readFirstString([json['currency']], fallback: 'EUR'),
      billingCycle: _readFirstString([json['billingCycle']], fallback: 'month'),
      description: _readFirstString([
        json['description'],
      ], fallback: 'Better for large team or company'),
      benefits: _readStringList(json['benefits']),
      icon: _readFirstString([json['icon']], fallback: 'sparkle'),
    );
  }

  static List<SubscriptionPlan> listFromPayload(dynamic payload) {
    final value = payload is Map ? payload['data'] : payload;
    final list = value is List ? value : const <dynamic>[];
    final parsed = list
        .whereType<Map>()
        .map(
          (item) => SubscriptionPlan.fromJson(Map<String, dynamic>.from(item)),
        )
        .toList();
    return parsed.isEmpty ? defaults : parsed;
  }

  static const defaults = [
    SubscriptionPlan(
      id: 'standard-pack',
      name: 'Standard Pack',
      price: 29.99,
      currency: 'EUR',
      billingCycle: 'month',
      description: 'Better for large team or company',
      benefits: [
        'Training Access',
        'Community Chat',
        'Trading Signals',
        'Email Support',
      ],
      icon: 'sparkle',
    ),
    SubscriptionPlan(
      id: 'advanced-pack',
      name: 'Advanced Pack',
      price: 59.99,
      currency: 'EUR',
      billingCycle: 'month',
      description: 'Better for large team or company',
      benefits: [
        'Everything in Standard',
        'AI Analysis',
        'Priority Support',
        'Advanced Signals',
      ],
      icon: 'zap',
    ),
    SubscriptionPlan(
      id: 'premium-safe-robot',
      name: 'Premium Safe Robot',
      price: 1499,
      currency: 'EUR',
      billingCycle: 'one-time',
      description: 'Better for large team or company',
      benefits: [
        '2-7% Monthly Returns',
        'Long-term Strategy',
        'Team Installation',
        '24/7 Monitoring',
      ],
      icon: 'crown',
    ),
    SubscriptionPlan(
      id: 'premium-aggressive',
      name: 'Premium Aggressive',
      price: 999,
      currency: 'EUR',
      billingCycle: 'one-time',
      description: 'Better for large team or company',
      benefits: [
        'Faster Returns',
        'Moderate Risk',
        'Team Installation',
        'Performance Tracking',
      ],
      icon: 'crown',
    ),
  ];
}

class _SubscriptionScaffold extends StatelessWidget {
  final Widget child;

  const _SubscriptionScaffold({required this.child});

  @override
  Widget build(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final scale = textScaler.scale(1).clamp(0.8, 1.0).toDouble();
    return MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(scale)),
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF123a7a), Color(0xFF001624)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _BenefitTile extends StatelessWidget {
  final String icon;
  final String label;

  const _BenefitTile({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 64),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF143566).withValues(alpha: 0.82),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: const Color(0xFF0494f8), width: 1.3),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 36,
            child: Text(icon, style: const TextStyle(fontSize: 24)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.visible,
              softWrap: true,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                height: 1.18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanPreviewCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool selected;

  const _PlanPreviewCard({required this.plan, required this.selected});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: selected
            ? const Color(0xFF336ff0)
            : const Color(0xFF102f63).withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(10),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return SingleChildScrollView(
            physics: const NeverScrollableScrollPhysics(),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _PlanIcon(plan: plan, size: 36),
                  const SizedBox(height: 18),
                  Text(
                    plan.name.tr,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FittedBox(
                    alignment: Alignment.centerLeft,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: plan.priceLabel,
                            style: const TextStyle(fontWeight: FontWeight.w800),
                          ),
                          TextSpan(text: ' ${plan.billingLabel}'),
                        ],
                      ),
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    plan.description.tr,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 13,
                      height: 1.55,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _DetailedPlanCard extends StatelessWidget {
  final SubscriptionPlan plan;
  final bool isLoading;
  final VoidCallback onSubscribe;

  const _DetailedPlanCard({
    required this.plan,
    required this.isLoading,
    required this.onSubscribe,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFF344556).withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(
          color: const Color(0xFF8d92ff).withValues(alpha: 0.38),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.22),
            blurRadius: 14,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _PlanIcon(plan: plan),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  plan.name.tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: plan.priceLabel,
                  style: const TextStyle(
                    fontSize: 38,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                TextSpan(text: ' ${plan.billingLabel}'),
              ],
            ),
            style: GoogleFonts.poppins(color: Colors.white, fontSize: 15),
          ),
          const SizedBox(height: 18),
          Text(
            plan.description.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          Divider(color: Colors.black.withValues(alpha: 0.38)),
          const SizedBox(height: 14),
          Text(
            'What You Get'.tr,
            style: GoogleFonts.poppins(
              color: const Color(0xFF357bff),
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          for (final benefit in plan.benefits) ...[
            Row(
              children: [
                const Icon(
                  Icons.check_circle,
                  color: Color(0xFF4bd26c),
                  size: 16,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    benefit.tr,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 43,
            child: ElevatedButton(
              onPressed: isLoading ? null : onSubscribe,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3679ff),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(
                  0xFF3679ff,
                ).withValues(alpha: 0.55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              child: Text(
                (isLoading ? 'Starting...' : 'Subscribe').tr,
                style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanIcon extends StatelessWidget {
  final SubscriptionPlan plan;
  final double size;

  const _PlanIcon({required this.plan, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: size,
      width: size,
      decoration: BoxDecoration(
        color: plan.iconColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(plan.iconData, color: Colors.white, size: size * 0.62),
    );
  }
}

class _PlanFeatureStrip extends StatelessWidget {
  const _PlanFeatureStrip();

  @override
  Widget build(BuildContext context) {
    const features = [
      'Premium Feature',
      'Get AI Chat',
      'Chart Analyzing',
      'Customer Support',
    ];
    return Wrap(
      spacing: 14,
      runSpacing: 10,
      alignment: WrapAlignment.center,
      children: [
        for (final feature in features)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.check_circle,
                color: Color(0xFF38a3ff),
                size: 14,
              ),
              const SizedBox(width: 6),
              Text(
                feature.tr,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
      ],
    );
  }
}

class _WideNextButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _WideNextButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF3679ff),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Text(
          label,
          style: GoogleFonts.poppins(fontSize: 22, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}

class _PrimaryActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _PrimaryActionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 43,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF2559ed),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontSize: 16)),
      ),
    );
  }
}

class _OutlineActionButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;

  const _OutlineActionButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 43,
      child: OutlinedButton(
        onPressed: onTap,
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          side: const BorderSide(color: Color(0xFF1460df)),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(7)),
        ),
        child: Text(label, style: GoogleFonts.poppins(fontSize: 16)),
      ),
    );
  }
}

class _SubscriptionError extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _SubscriptionError({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(onPressed: onRetry, child: Text('Retry'.tr)),
          ],
        ),
      ),
    );
  }
}

class _SubscriptionSuccessDialog extends StatelessWidget {
  const _SubscriptionSuccessDialog();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: width - 32),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 56, 24, 54),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('🎉', style: TextStyle(fontSize: 72)),
                  const SizedBox(height: 24),
                  Text(
                    'Congratulations!'.tr,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF050505),
                      fontSize: 32,
                      height: 1.08,
                      fontWeight: FontWeight.w800,
                      decoration: TextDecoration.none,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    'You’ve successfully started your\nSubscription plan'.tr,
                    textAlign: TextAlign.center,
                    maxLines: 3,
                    style: GoogleFonts.poppins(
                      color: const Color(0xFF6b6b6b),
                      fontSize: 20,
                      height: 1.22,
                      fontWeight: FontWeight.w400,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: 12,
              right: 12,
              child: IconButton(
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(
                  Icons.close,
                  color: Color(0xFF5a5a5a),
                  size: 30,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

double _contentWidth(BuildContext context, {required double max}) {
  final width = MediaQuery.sizeOf(context).width - 40;
  return width.clamp(260, max).toDouble();
}

String _readFirstString(List<dynamic> values, {String fallback = ''}) {
  for (final value in values) {
    final text = value?.toString().trim() ?? '';
    if (text.isNotEmpty) return text;
  }
  return fallback;
}

double? _readDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '');
}

List<String> _readStringList(dynamic value) {
  if (value is List) {
    return value
        .map((item) => item.toString())
        .where((item) => item.isNotEmpty)
        .toList();
  }
  return const <String>[];
}

String _paymentErrorMessage(Object error) {
  final text = error.toString();
  if (text.contains('STRIPE_SECRET_KEY')) {
    return 'Payment is not configured on the server yet.'.tr;
  }
  return 'Could not start subscription. Please try again.'.tr;
}

bool _isMongoObjectId(String value) {
  return RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(value);
}
