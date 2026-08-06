import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:ifinityfx_maraxofficiel/core/constants/api_endpoints.dart';
import 'package:ifinityfx_maraxofficiel/core/localization/language_controller.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/auth/presentation/screen/login_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/implement/profile_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/interface/profile_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/mt_account_model.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/profile_response_model.dart';
import 'package:ifinityfx_maraxofficiel/src/core/constants/assets.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/add_mt_account_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/change_password_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/edit_profile_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/faq_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/privacy_policy_screen.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/presentation/screen/terms_of_service_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  ProfileData? _profile;
  bool _isLoading = true;
  bool _isMtLoading = true;
  String? _mtError;
  String? _summaryLoadingAccountId;
  List<MtAccount> _mtAccounts = [];

  final List<_SettingItem> _settings = const [
    _SettingItem(
      icon: Icons.edit_outlined,
      title: 'Edit Profile',
      subtitle: 'Update your personal information',
      destination: _SettingsDestination.editProfile,
    ),
    _SettingItem(
      icon: Icons.lock_outline,
      title: 'Change Password',
      subtitle: 'Update your personal information',
      destination: _SettingsDestination.changePassword,
    ),
    _SettingItem(
      icon: Icons.privacy_tip_outlined,
      title: 'Privacy policy',
      subtitle: 'How we handle your data',
      destination: _SettingsDestination.privacyPolicy,
    ),
    _SettingItem(
      icon: Icons.description_outlined,
      title: 'Terms of Service',
      subtitle: 'App usage terms and conditions',
      destination: _SettingsDestination.terms,
    ),
    _SettingItem(
      icon: Icons.help_outline,
      title: 'FAQ',
      subtitle: 'Get the information you need',
      destination: _SettingsDestination.faq,
    ),
    _SettingItem(
      icon: Icons.language,
      title: 'Language',
      subtitle: 'Choose Language',
      destination: _SettingsDestination.language,
    ),
    _SettingItem(
      icon: Icons.logout,
      title: 'Log Out',
      subtitle: '',
      destination: _SettingsDestination.logout,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _fetchProfile();
    _fetchMtAccounts();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clampDouble(size.width * 0.055, 18, 26);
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
              16,
              horizontalPadding,
              140 + bottomInset,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.white,
                        size: 20,
                      ),
                    ),
                    const Spacer(),
                  ],
                ),
                const SizedBox(height: 6),
                _profileCard(profile: _profile, isLoading: _isLoading),
                const SizedBox(height: 18),
                _sectionTitle(
                  icon: Icons.account_balance_wallet_outlined,
                  title: 'MT4/MT5 Connection'.tr,
                ),
                const SizedBox(height: 12),
                _connectionCard(),
                const SizedBox(height: 18),
                _sectionTitle(icon: Icons.settings, title: 'Setting'.tr),
                const SizedBox(height: 12),
                _settingsCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _fetchProfile() async {
    setState(() => _isLoading = true);
    final profileInterface = _resolveProfileInterface();
    if (profileInterface == null) {
      setState(() => _isLoading = false);
      _showSnackBar('Profile service unavailable. Please restart the app.'.tr);
      return;
    }
    final result = await profileInterface.fetchProfile();
    if (!mounted) return;
    result.fold(
      (failure) {
        _showSnackBar(failure.uiMessage);
        setState(() {
          _isLoading = false;
          _profile = null;
        });
      },
      (success) {
        Get.find<LanguageController>().useProfileLanguage(
          success.data?.language,
        );
        setState(() {
          _isLoading = false;
          _profile = success.data;
        });
      },
    );
  }

  Future<void> _fetchMtAccounts() async {
    setState(() {
      _isMtLoading = true;
      _mtError = null;
    });
    final profileInterface = _resolveProfileInterface();
    if (profileInterface == null) {
      setState(() {
        _isMtLoading = false;
        _mtError = 'Connection service unavailable.'.tr;
      });
      return;
    }
    final result = await profileInterface.fetchMtAccounts();
    if (!mounted) return;
    result.fold(
      (failure) {
        setState(() {
          _isMtLoading = false;
          _mtAccounts = [];
          _mtError = failure.uiMessage;
        });
      },
      (success) {
        setState(() {
          _isMtLoading = false;
          _mtAccounts = success.data ?? [];
          _mtError = null;
        });
      },
    );
  }

  ProfileInterface? _resolveProfileInterface() {
    if (Get.isRegistered<ProfileInterface>()) {
      return Get.find<ProfileInterface>();
    }
    if (!Get.isRegistered<AppPigeon>()) {
      return null;
    }
    return Get.put<ProfileInterface>(
      ProfileInterfaceImpl(appPigeon: Get.find<AppPigeon>()),
    );
  }

  Widget _profileCard({required ProfileData? profile, bool isLoading = false}) {
    final String name = isLoading
        ? 'Loading profile...'.tr
        : (profile?.name?.trim().isNotEmpty ?? false)
        ? profile!.name!.trim()
        : 'Your profile'.tr;
    final String subtitle = isLoading
        ? 'Please wait'.tr
        : (profile?.email?.trim().isNotEmpty ?? false)
        ? profile!.email!.trim()
        : 'Welcome back'.tr;
    final String avatarUrl = profile?.avatarUrl ?? '';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0b2f5d), Color(0xFF081f3c)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF1c71c7).withValues(alpha: 0.6),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: const LinearGradient(
                    colors: [Color(0xFF1c73c9), Color(0xFF0e4585)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipOval(
                  child: isLoading
                      ? const Center(
                          child: SizedBox(
                            width: 22,
                            height: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          ),
                        )
                      : avatarUrl.isNotEmpty
                      ? Image.network(
                          avatarUrl,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person,
                            color: Colors.white70,
                            size: 26,
                          ),
                        )
                      : Image.asset(
                          Assets.appLogo,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => const Icon(
                            Icons.person,
                            color: Colors.white70,
                            size: 26,
                          ),
                        ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.75),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _premiumBanner(),
        ],
      ),
    );
  }

  Widget _premiumBanner() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF13a0ff), Color(0xFF0b78e6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.16),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Premium trading signals with instant notifications'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 14,
              height: 1.35,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Premium Plan - EUR 59/month'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, color: Colors.white, size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }

  Widget _connectionCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0b2f5d), Color(0xFF08213e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF2ac08a).withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Connected Accounts'.tr,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          if (_isMtLoading) _connectionLoading(),
          if (!_isMtLoading && _mtError != null) _connectionError(),
          if (!_isMtLoading && _mtError == null && _mtAccounts.isEmpty)
            _connectionEmpty(),
          if (!_isMtLoading && _mtAccounts.isNotEmpty) ...[
            for (int i = 0; i < _mtAccounts.length; i++) ...[
              _connectionItem(_mtAccounts[i]),
              if (i != _mtAccounts.length - 1) const SizedBox(height: 12),
            ],
          ],
          const SizedBox(height: 16),
          _solidButton(label: 'Add Another Account'.tr, onTap: _openAddAccount),
        ],
      ),
    );
  }

  Widget _connectionLoading() {
    return Row(
      children: [
        const SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white70),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          'Loading connections...'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _connectionError() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _mtError ?? 'Unable to load accounts.'.tr,
          style: GoogleFonts.poppins(
            color: Colors.white.withValues(alpha: 0.75),
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 10),
        _ghostButton(
          label: 'Retry'.tr,
          textColor: const Color(0xFF1c73c9),
          background: Colors.white.withValues(alpha: 0.12),
          onTap: _fetchMtAccounts,
        ),
      ],
    );
  }

  Widget _connectionEmpty() {
    return Text(
      'No MT4/MT5 accounts connected yet.'.tr,
      style: GoogleFonts.poppins(
        color: Colors.white.withValues(alpha: 0.72),
        fontSize: 13,
      ),
    );
  }

  Widget _connectionItem(MtAccount account) {
    final Color statusColor = account.connected
        ? const Color(0xFF76f89f)
        : const Color(0xFFFFC170);
    final String statusLabel = account.connected
        ? 'Connected'.tr
        : (account.status.isEmpty ? 'Pending'.tr : account.status.tr);
    final bool isSummaryLoading = _summaryLoadingAccountId == account.id;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: const Color(0xFF062446),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      account.displayPlatform,
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Name: @value'.trParams({
                        'value': account.displayAccountName,
                      }),
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Broker: @value'.trParams({
                        'value': account.displayBroker.tr,
                      }),
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Login: @value'.trParams({
                        'value': account.displayAccountNumber,
                      }),
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Server: @value'.trParams({
                        'value': account.displayServer.tr,
                      }),
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.72),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              GestureDetector(
                onTap: isSummaryLoading
                    ? null
                    : () => _openAccountSummary(account),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.08),
                    ),
                  ),
                  child: isSummaryLoading
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white,
                            ),
                          ),
                        )
                      : Text(
                          'Summary'.tr,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.check_circle, color: statusColor, size: 16),
              const SizedBox(width: 6),
              Text(
                statusLabel,
                style: GoogleFonts.poppins(
                  color: statusColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _settingsCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF0b2f5d), Color(0xFF08213e)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF1c71c7).withValues(alpha: 0.55),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 14,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          for (int i = 0; i < _settings.length; i++) ...[
            _settingsTile(_settings[i]),
            if (i != _settings.length - 1) const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _settingsTile(_SettingItem item) {
    return GestureDetector(
      onTap: () => _onSettingTap(item),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF062446),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: const Color(0xFF0d3a68),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(item.icon, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title.tr,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  if (item.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle.tr,
                      style: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.6),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _solidButton({required String label, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF1bb2ff), Color(0xFF0a6fd1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.18),
              blurRadius: 12,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  Widget _ghostButton({
    required String label,
    required Color textColor,
    required Color background,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(30),
        ),
        child: Center(
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: textColor,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Future<void> _onSettingTap(_SettingItem item) async {
    switch (item.destination) {
      case _SettingsDestination.editProfile:
        final updated = await _pushScreen<bool>(
          EditProfileScreen(profile: _profile),
        );
        if (updated == true) {
          _fetchProfile();
        }
        break;
      case _SettingsDestination.changePassword:
        await _pushScreen(const ChangePasswordScreen());
        break;
      case _SettingsDestination.privacyPolicy:
        _pushScreen(const PrivacyPolicyScreen());
        break;
      case _SettingsDestination.terms:
        _pushScreen(const TermsOfServiceScreen());
        break;
      case _SettingsDestination.faq:
        _pushScreen(const FaqScreen());
        break;
      case _SettingsDestination.language:
        await _showLanguageDialog();
        break;
      case _SettingsDestination.logout:
        _logout();
        break;
    }
  }

  Future<void> _logout() async {
    try {
      await Get.find<AppPigeon>().logOut();
    } catch (_) {
      // Even if local storage throws, keep the user on the current screen.
      _showSnackBar('Could not log out. Please try again.'.tr);
      return;
    }

    if (!mounted) return;
    Get.offAll(() => const LoginScreen());
  }

  Future<T?> _pushScreen<T>(Widget screen) {
    return Navigator.of(
      context,
    ).push(MaterialPageRoute(builder: (_) => screen));
  }

  Future<void> _openAddAccount() async {
    final result = await _pushScreen<bool>(const AddMtAccountScreen());
    if (result == true) {
      _fetchMtAccounts();
    }
  }

  Future<void> _openAccountSummary(MtAccount account) async {
    if (account.id.isEmpty) {
      _showSnackBar('Account id is missing for this connection.'.tr);
      return;
    }

    final profileInterface = _resolveProfileInterface();
    if (profileInterface == null) {
      _showSnackBar('Connection service unavailable.'.tr);
      return;
    }

    setState(() => _summaryLoadingAccountId = account.id);
    final result = await profileInterface.fetchMtAccountSummary(
      accountId: account.id,
    );
    if (!mounted) return;

    result.fold((failure) => _showSnackBar(failure.uiMessage), (success) {
      final summary = success.data;
      if (summary == null) {
        _showSnackBar('No summary data returned.'.tr);
        return;
      }
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) => _summarySheet(summary),
      );
    });

    if (mounted) {
      setState(() => _summaryLoadingAccountId = null);
    }
  }

  Widget _summarySheet(MtAccountSummary summary) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF0b2f5d), Color(0xFF08213e)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: const Color(0xFF1c71c7).withValues(alpha: 0.55),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '@platform Summary'.trParams({
                      'platform': summary.account.displayPlatform,
                    }),
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close, color: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              summary.account.displayAccountName,
              style: GoogleFonts.poppins(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _summaryTile('Broker'.tr, summary.account.displayBroker.tr),
                _summaryTile('Login'.tr, summary.account.displayAccountNumber),
                _summaryTile('Server'.tr, summary.account.displayServer.tr),
                _summaryTile(
                  'Balance'.tr,
                  '${_formatAmount(summary.balance)} ${summary.displayCurrency}',
                ),
                _summaryTile(
                  'Equity'.tr,
                  '${_formatAmount(summary.equity)} ${summary.displayCurrency}',
                ),
                _summaryTile('Leverage'.tr, _formatLeverage(summary.leverage)),
                _summaryTile(
                  'Open Positions'.tr,
                  summary.positionsCount.toString(),
                ),
                _summaryTile(
                  'Pending Orders'.tr,
                  summary.ordersCount.toString(),
                ),
                _summaryTile(
                  'Last Sync'.tr,
                  _formatSummaryDate(summary.lastSyncAt),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _summaryTile(String label, String value) {
    return Container(
      width: 150,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
      decoration: BoxDecoration(
        color: const Color(0xFF062446),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.62),
              fontSize: 11,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  String _formatLeverage(double leverage) {
    if (leverage == 0) return '0';
    if (leverage == leverage.roundToDouble()) {
      return NumberFormat.decimalPattern(
        Get.locale?.languageCode,
      ).format(leverage);
    }
    return _formatAmount(leverage);
  }

  String _formatAmount(double value) {
    return NumberFormat('#,##0.00', Get.locale?.languageCode).format(value);
  }

  String _formatSummaryDate(DateTime? value) {
    if (value == null) return 'Not synced yet'.tr;
    return DateFormat.yMMMd(
      Get.locale?.languageCode,
    ).add_Hm().format(value.toLocal());
  }

  Future<void> _showLanguageDialog() async {
    final selectedLanguage = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text('Choose Language'.tr),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('en'),
            child: _languageChoice(
              label: 'English'.tr,
              selected: Get.find<LanguageController>().languageCode == 'en',
            ),
          ),
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop('fr'),
            child: _languageChoice(
              label: 'French'.tr,
              selected: Get.find<LanguageController>().languageCode == 'fr',
            ),
          ),
        ],
      ),
    );

    if (selectedLanguage == null) return;
    await Get.find<LanguageController>().changeLanguage(selectedLanguage);
    try {
      await Get.find<AppPigeon>().put(
        ApiEndpoints.editProfile,
        data: {'language': selectedLanguage},
      );
      if (mounted) _showSnackBar('Language updated'.tr);
    } catch (_) {
      if (mounted) {
        _showSnackBar('Could not update language. Please try again.'.tr);
      }
    }
  }

  Widget _languageChoice({required String label, required bool selected}) {
    return Row(
      children: [
        Expanded(child: Text(label)),
        if (selected) const Icon(Icons.check, color: Color(0xFF50D5FF)),
      ],
    );
  }
}

class _SettingItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final _SettingsDestination destination;

  const _SettingItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.destination,
  });
}

enum _SettingsDestination {
  editProfile,
  changePassword,
  privacyPolicy,
  terms,
  faq,
  language,
  logout,
}

double _clampDouble(double value, double min, double max) {
  return value.clamp(min, max).toDouble();
}
