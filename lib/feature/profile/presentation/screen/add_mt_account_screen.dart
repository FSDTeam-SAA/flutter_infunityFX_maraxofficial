import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:ifinityfx_maraxofficiel/core/services/app_pigeon/app_pigeon.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/implement/profile_interface_impl.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/interface/profile_interface.dart';
import 'package:ifinityfx_maraxofficiel/feature/profile/model/mt_account_model.dart';

class AddMtAccountScreen extends StatefulWidget {
  const AddMtAccountScreen({super.key});

  @override
  State<AddMtAccountScreen> createState() => _AddMtAccountScreenState();
}

class _AddMtAccountScreenState extends State<AddMtAccountScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _brokerController = TextEditingController();
  final TextEditingController _accountNameController = TextEditingController();
  final TextEditingController _loginController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _serverController = TextEditingController();

  bool _isSubmitting = false;
  bool _obscurePassword = true;
  String _platform = 'mt5';

  @override
  void dispose() {
    _brokerController.dispose();
    _accountNameController.dispose();
    _loginController.dispose();
    _passwordController.dispose();
    _serverController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size size = MediaQuery.sizeOf(context);
    final double horizontalPadding = _clampDouble(size.width * 0.06, 18, 28);
    final double fieldHeight = _clampDouble(size.height * 0.07, 52, 66);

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
              32,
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
                Text(
                  'Connect MT4/MT5 Account'.tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Enter the same credentials you use in MetaTrader.'.tr,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.fromLTRB(16, 18, 16, 20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0b2f5d), Color(0xFF08213e)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: const Color(0xFF1c71c7).withOpacity(0.55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 14,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildLabel('Broker'.tr),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _brokerController,
                          hint: 'e.g. demo-broker',
                          icon: Icons.apartment_outlined,
                          fieldHeight: fieldHeight,
                          validator: (value) =>
                              _validateRequired(value, 'Broker'.tr),
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Account Name'.tr),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _accountNameController,
                          hint: 'e.g. Maxime Martin',
                          icon: Icons.person_outline,
                          fieldHeight: fieldHeight,
                          validator: (value) =>
                              _validateRequired(value, 'Account name'.tr),
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Login / Account Number'.tr),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _loginController,
                          hint: 'e.g. 99354963',
                          icon: Icons.badge_outlined,
                          fieldHeight: fieldHeight,
                          keyboardType: TextInputType.number,
                          validator: (value) => _validateRequired(
                            value,
                            'Login / account number'.tr,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Password'.tr),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _passwordController,
                          hint: 'Enter your password'.tr,
                          icon: Icons.lock_outline,
                          fieldHeight: fieldHeight,
                          obscureText: _obscurePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off
                                  : Icons.visibility,
                              color: Colors.white70,
                              size: fieldHeight * 0.35,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                          validator: (value) =>
                              _validateRequired(value, 'Password'.tr),
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Server'.tr),
                        const SizedBox(height: 8),
                        _buildTextField(
                          controller: _serverController,
                          hint: 'e.g. demo-broker-live',
                          icon: Icons.cloud_outlined,
                          fieldHeight: fieldHeight,
                          validator: (value) =>
                              _validateRequired(value, 'Server'.tr),
                        ),
                        const SizedBox(height: 16),
                        _buildLabel('Platform'.tr),
                        const SizedBox(height: 8),
                        _buildPlatformField(fieldHeight),
                        const SizedBox(height: 22),
                        _buildPrimaryButton(
                          label: _isSubmitting
                              ? 'Connecting...'.tr
                              : 'Connect Account'.tr,
                          height: fieldHeight,
                          onTap: _isSubmitting ? null : _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.poppins(
        color: Colors.white.withOpacity(0.9),
        fontWeight: FontWeight.w600,
        fontSize: 16,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required double fieldHeight,
    required String? Function(String?) validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    Widget? suffixIcon,
  }) {
    final BorderRadius radius = BorderRadius.circular(fieldHeight);
    final Color neutralBorder = const Color(0xff0A4390CC);
    final Color focusBorder = const Color(0xFF1c73c9);

    return FormField<String>(
      initialValue: controller.text,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      validator: validator,
      builder: (field) {
        final bool hasError = field.hasError;
        final BorderSide enabledSide = BorderSide(
          color: hasError ? Colors.redAccent : neutralBorder,
        );
        final BorderSide focusedSide = BorderSide(
          color: hasError ? Colors.redAccent : focusBorder,
          width: 2.2,
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: fieldHeight,
              decoration: BoxDecoration(
                color: const Color(0xFF0f3d76),
                borderRadius: radius,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 14),
                  ),
                ],
              ),
              alignment: Alignment.center,
              padding: EdgeInsets.symmetric(horizontal: fieldHeight * 0.14),
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                obscureText: obscureText,
                textAlignVertical: TextAlignVertical.center,
                onChanged: field.didChange,
                style: GoogleFonts.poppins(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                cursorColor: Colors.white,
                validator: (_) => null,
                decoration: InputDecoration(
                  isCollapsed: true,
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: EdgeInsets.symmetric(
                    vertical: fieldHeight * 0.16,
                    horizontal: fieldHeight * 0.1,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(fieldHeight),
                    borderSide: enabledSide,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(fieldHeight),
                    borderSide: enabledSide,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(fieldHeight),
                    borderSide: focusedSide,
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(fieldHeight),
                    borderSide: BorderSide(
                      color: Colors.redAccent.shade200,
                      width: 2,
                    ),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(fieldHeight),
                    borderSide: BorderSide(
                      color: Colors.redAccent.shade200,
                      width: 2.2,
                    ),
                  ),
                  prefixIcon: Icon(
                    icon,
                    color: Colors.white,
                    size: fieldHeight * 0.36,
                  ),
                  prefixIconConstraints: BoxConstraints(
                    minWidth: fieldHeight * 0.98,
                  ),
                  suffixIcon: suffixIcon,
                  hintText: hint,
                  hintStyle: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.7),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ),
            if (hasError)
              Padding(
                padding: EdgeInsets.only(
                  top: fieldHeight * 0.14,
                  left: fieldHeight * 0.1,
                ),
                child: Text(
                  field.errorText ?? '',
                  style: GoogleFonts.poppins(
                    color: Colors.redAccent.shade100,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPlatformField(double fieldHeight) {
    final BorderRadius radius = BorderRadius.circular(fieldHeight);

    return Container(
      height: fieldHeight,
      padding: EdgeInsets.symmetric(horizontal: fieldHeight * 0.14),
      decoration: BoxDecoration(
        color: const Color(0xFF0f3d76),
        borderRadius: radius,
        border: Border.all(color: const Color(0xff0A4390CC)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _platform,
          isExpanded: true,
          dropdownColor: const Color(0xFF0d2f55),
          iconEnabledColor: Colors.white,
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
          items: const [
            DropdownMenuItem(value: 'mt4', child: Text('MetaTrader 4')),
            DropdownMenuItem(value: 'mt5', child: Text('MetaTrader 5')),
          ],
          onChanged: (value) {
            if (value == null) return;
            setState(() => _platform = value);
          },
        ),
      ),
    );
  }

  Widget _buildPrimaryButton({
    required String label,
    required double height,
    required VoidCallback? onTap,
  }) {
    final BorderRadius radius = BorderRadius.circular(height);

    return SizedBox(
      height: height,
      width: double.infinity,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          gradient: const LinearGradient(
            colors: [Color(0xFF1c73c9), Color(0xFF0f3d76)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.32),
              blurRadius: 20,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(borderRadius: radius),
          ),
          onPressed: onTap,
          child: Text(
            label,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.2,
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    FocusScope.of(context).unfocus();
    final profileInterface = _resolveProfileInterface();
    if (profileInterface == null) {
      _showSnackBar('Service unavailable. Please restart the app.'.tr);
      return;
    }

    setState(() => _isSubmitting = true);
    final request = MtConnectRequest(
      broker: _brokerController.text.trim(),
      accountName: _accountNameController.text.trim(),
      login: _loginController.text.trim(),
      password: _passwordController.text,
      server: _serverController.text.trim(),
      platform: _platform,
    );

    final result = await profileInterface.connectMtAccount(param: request);
    if (!mounted) return;

    result.fold((failure) => _showSnackBar(failure.uiMessage), (success) {
      _showSnackBar(success.message);
      Navigator.of(context).pop(true);
    });

    if (mounted) {
      setState(() => _isSubmitting = false);
    }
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

  String? _validateRequired(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return '@label is required'.trParams({'label': label});
    }
    return null;
  }
}

double _clampDouble(double value, double min, double max) {
  return value.clamp(min, max).toDouble();
}
