import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'dart:async';
import '../../theme/app_theme.dart';
import '../../models/models.dart';
import '../../widgets/common/common_widgets.dart';
import '../dashboard/dashboard_screen.dart';
import '../../services/auth_service.dart';
import '../../services/database_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with TickerProviderStateMixin {
  final AuthService _authService = AuthService();
  int _step = 1;
  bool _isLoading = false;

  final _phoneController = TextEditingController();
  final _phoneFocus = FocusNode();

  // ── OTP State ─────────────────────────────────────
  final List<String> _otpValues = List.filled(6, '');
  final List<FocusNode> _otpFocus = List.generate(6, (_) => FocusNode());

  // ── Resend timer ──────
  int _resendSeconds = 30;
  Timer? _resendTimer;
  bool _canResend = false;

  // ── Animations ───────
  late final AnimationController _slideCtrl;
  late final Animation<Offset> _slideAnim;
  late final Animation<double> _fadeAnim;
  late final AnimationController _shakeCtrl;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _slideAnim = Tween(begin: const Offset(0.06, 0), end: Offset.zero)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOutCubic));
    _fadeAnim = Tween(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _slideCtrl, curve: Curves.easeIn));
    _slideCtrl.forward();

    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 450));
    _shakeAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _slideCtrl.dispose();
    _shakeCtrl.dispose();
    _phoneController.dispose();
    _phoneFocus.dispose();
    for (final f in _otpFocus) f.dispose();
    _resendTimer?.cancel();
    super.dispose();
  }

  void _animateTransition(VoidCallback change) {
    _slideCtrl.reverse().then((_) {
      if (mounted) {
        change();
        _slideCtrl.forward();
      }
    });
  }

  Future<void> _sendOtp() async {
    final phone = _phoneController.text.trim();
    if (phone.length < 10) {
      _shakeCtrl.forward(from: 0);
      Fluttertoast.showToast(
        msg: "Please enter a valid 10-digit mobile number",
        backgroundColor: Colors.red,
        textColor: Colors.white,
      );
      return;
    }
    setState(() => _isLoading = true);
    
    final result = await _authService.sendOtp(
      mobileNumber: phone,
    );
    
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['status'] == 'SUCCESS') {
      final String msg = result['otp'] != null 
          ? "${result['message']} (OTP: ${result['otp']})" 
          : (result['message'] ?? "OTP sent successfully");
          
      Fluttertoast.showToast(
        msg: msg,
        backgroundColor: AppTheme.primary,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
      
      _animateTransition(() {
        setState(() {
          _step = 2;
          for (int i = 0; i < 6; i++) _otpValues[i] = '';
          _resendSeconds = 30;
          _canResend = false;
        });
      });
      _startResendTimer();
      Future.delayed(const Duration(milliseconds: 550), () {
        if (mounted) _otpFocus[0].requestFocus();
      });
    } else {
      _shakeCtrl.forward(from: 0);
      Fluttertoast.showToast(
        msg: result['message'] ?? "Mobile number not found or inactive",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  void _startResendTimer() {
    _resendTimer?.cancel();
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) { t.cancel(); return; }
      if (_resendSeconds <= 1) {
        t.cancel();
        setState(() { _resendSeconds = 0; _canResend = true; });
      } else {
        setState(() => _resendSeconds--);
      }
    });
  }

  void _onOtpInput(int index, String digit) {
    setState(() => _otpValues[index] = digit);
    if (index < 5) {
      _otpFocus[index + 1].requestFocus();
    } else {
      _otpFocus[index].unfocus();
    }
  }

  void _onOtpBackspace(int index) {
    if (_otpValues[index].isNotEmpty) {
      setState(() => _otpValues[index] = '');
    } else if (index > 0) {
      setState(() => _otpValues[index - 1] = '');
      _otpFocus[index - 1].requestFocus();
    }
  }

  bool get _otpComplete => _otpValues.every((v) => v.isNotEmpty);

  Future<void> _verifyOtp() async {
    if (!_otpComplete) {
      _shakeCtrl.forward(from: 0);
      return;
    }

    setState(() => _isLoading = true);
    
    final otp = _otpValues.join();
    final phone = _phoneController.text.trim();
    
    final result = await _authService.validateOtp(
      mobileNumber: phone,
      otp: otp,
    );
    
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (result['status'] == 'SUCCESS') {
      final roleId = result['role_id'];
      final userName = result['name'] ?? 'User';
      final userEmail = result['email'] ?? '';
      
      UserRole role;
      AppUser user;
      
      switch (roleId) {
        case 1:
          role = UserRole.doctor;
          user = AppUser(
            name: userName,
            mobile: phone,
            role: role,
            clinic: 'Medixcel Oncology Centre',
          );
          break;
        case 2:
          role = UserRole.nurse;
          user = AppUser(
            name: userName,
            mobile: phone,
            role: role,
            clinic: 'Medixcel Oncology Centre',
          );
          break;
        case 3:
          role = UserRole.receptionist;
          user = AppUser(
            name: userName,
            mobile: phone,
            role: role,
            clinic: 'Medixcel Oncology Centre',
          );
          break;
        default:
          Fluttertoast.showToast(
            msg: "Unknown role ID: $roleId",
            backgroundColor: Colors.red,
            textColor: Colors.white,
          );
          return;
      }

      Fluttertoast.showToast(
        msg: result['message'] ?? "OTP verified successfully",
        backgroundColor: AppTheme.primary,
        textColor: Colors.white,
      );

      // Save user to database for session management
      await DatabaseService().saveUser(user);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => DashboardScreen(user: user),
          transitionsBuilder: (_, anim, __, child) =>
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } else {
      _shakeCtrl.forward(from: 0);
      Fluttertoast.showToast(
        msg: result['message'] ?? "OTP verification failed",
        backgroundColor: Colors.red,
        textColor: Colors.white,
        toastLength: Toast.LENGTH_LONG,
      );
    }
  }

  void _goBack() {
    _resendTimer?.cancel();
    _animateTransition(() => setState(() => _step = 1));
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) _phoneFocus.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light,
        child: Stack(
          children: [
            // Background gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF001F1F), Color(0xFF003535), Color(0xFF006A6A)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
            ),
            Positioned(top: -50, right: -50,
                child: _blob(220, Colors.white.withOpacity(0.04))),
            Positioned(top: 100, right: 80,
                child: _blob(90, AppTheme.accent.withOpacity(0.07))),
            Positioned(top: 60, left: -40,
                child: _blob(130, Colors.white.withOpacity(0.03))),
            Positioned(bottom: 180, left: -60,
                child: _blob(160, AppTheme.accent.withOpacity(0.05))),

            SafeArea(
              child: Column(
                children: [
                  _HeroHeader(step: _step, onBack: _step == 2 ? _goBack : null),
                  Expanded(
                    child: Container(
                      width: double.infinity,
                      decoration: const BoxDecoration(
                        color: AppTheme.background,
                        borderRadius: BorderRadius.vertical(top: Radius.circular(36)),
                      ),
                      child: SlideTransition(
                        position: _slideAnim,
                        child: FadeTransition(
                          opacity: _fadeAnim,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                            child: _step == 1 ? _buildStep1() : _buildStep2(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Welcome Back 👋',
            style: GoogleFonts.nunito(
              fontSize: 26, fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            )),
        const SizedBox(height: 4),
        Text('Sign in to access OncoCura',
            style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textSecondary)),
        const SizedBox(height: 28),
        _label('Mobile Number'),
        const SizedBox(height: 10),
        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) =>
              Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
          child: _PhoneField(controller: _phoneController, focusNode: _phoneFocus),
        ),
        const SizedBox(height: 28),
        _ActionButton(
          label: 'Send OTP',
          icon: Icons.arrow_forward_rounded,
          isLoading: _isLoading,
          onPressed: _sendOtp,
        ),
        const SizedBox(height: 20),
        _SecurityNote(),
      ],
    );
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Verify OTP 🔐',
            style: GoogleFonts.nunito(
              fontSize: 26, fontWeight: FontWeight.w900,
              color: AppTheme.textPrimary,
            )),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            style: GoogleFonts.nunito(fontSize: 14, color: AppTheme.textSecondary),
            children: [
              const TextSpan(text: 'OTP sent to '),
              TextSpan(
                text: '+91 ${_phoneController.text}',
                style: GoogleFonts.nunito(
                    fontWeight: FontWeight.w800, color: AppTheme.primary)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        _label('Enter 6-Digit OTP'),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) =>
              Transform.translate(offset: Offset(_shakeAnim.value, 0), child: child),
          child: _OtpInputRow(
            values: _otpValues,
            focusNodes: _otpFocus,
            onInput: _onOtpInput,
            onBackspace: _onOtpBackspace,
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: _goBack,
              child: Text('← Change Number',
                  style: GoogleFonts.nunito(
                    fontSize: 13, color: AppTheme.primary, fontWeight: FontWeight.w700)),
            ),
            _canResend
                ? GestureDetector(
                    onTap: () {
                      setState(() { _canResend = false; _resendSeconds = 30; });
                      _startResendTimer();
                    },
                    child: Text('Resend OTP',
                        style: GoogleFonts.nunito(
                          fontSize: 13, color: AppTheme.primary,
                          fontWeight: FontWeight.w800)))
                : Text(
                    'Resend in 0:${_resendSeconds.toString().padLeft(2, '0')}',
                    style: GoogleFonts.nunito(
                      fontSize: 13, color: AppTheme.textLight,
                      fontWeight: FontWeight.w600)),
          ],
        ),
        const SizedBox(height: 28),
        _ActionButton(
          label: 'Verify & Sign In',
          icon: Icons.check_rounded,
          isLoading: _isLoading,
          enabled: _otpComplete,
          onPressed: _verifyOtp,
        ),
      ],
    );
  }

  Widget _blob(double size, Color color) => Container(
      width: size, height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle));

  Widget _label(String text) => Text(
      text.toUpperCase(),
      style: GoogleFonts.nunito(
        fontSize: 11, fontWeight: FontWeight.w800,
        color: AppTheme.textSecondary, letterSpacing: 1.1));
}


// ─── Hero Header ─────────────────────────────────────────────────────────────

class _HeroHeader extends StatelessWidget {
  final int step;
  final VoidCallback? onBack;
  const _HeroHeader({required this.step, this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              gradient: const LinearGradient(
                colors: [Color(0xFF00AEAE), Color(0xFF005A5A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.accent.withOpacity(0.4),
                  blurRadius: 20, offset: const Offset(0, 6)),
              ],
              border: Border.all(color: Colors.white.withOpacity(0.2)),
            ),
            child: const Center(child: Text('🧬', style: TextStyle(fontSize: 28))),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('OncoCura',
                    style: GoogleFonts.nunito(
                      fontSize: 32, fontWeight: FontWeight.w900,
                      color: Colors.white, letterSpacing: -1, height: 1)),
                Text('by Medixcel · Clinical Suite',
                    style: GoogleFonts.nunito(
                      fontSize: 12, color: Colors.white.withOpacity(0.6),
                      fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Phone Field ───────────
class _PhoneField extends StatelessWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  const _PhoneField({required this.controller, required this.focusNode});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: TextInputType.phone,
      maxLength: 10,
      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
      style: GoogleFonts.nunito(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: AppTheme.textPrimary,
        letterSpacing: 1.5,
      ),
      decoration: InputDecoration(
        hintText: '98765 43210',
        hintStyle: GoogleFonts.nunito(
          color: AppTheme.textLight,
          fontSize: 16,
          letterSpacing: 1,
        ),
        prefixIcon: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          margin: const EdgeInsets.only(right: 12),
          decoration: const BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.horizontal(left: Radius.circular(14)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('🇮🇳', style: TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Text(
                '+91',
                style: GoogleFonts.nunito(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
        prefixIconConstraints: const BoxConstraints(minHeight: 56),
        filled: false,
        counterText: '',
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primary, width: 2),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: AppTheme.primary, width: 2),
        ),
      ),
    );
  }
}

// ─── OTP Input Row ───────────
class _OtpInputRow extends StatelessWidget {
  final List<String> values;
  final List<FocusNode> focusNodes;
  final void Function(int index, String digit) onInput;
  final void Function(int index) onBackspace;

  const _OtpInputRow({
    required this.values,
    required this.focusNodes,
    required this.onInput,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(6, (i) => Expanded(
        child: Padding(
          padding: EdgeInsets.only(right: i < 5 ? 9 : 0),
          child: _OtpBox(
            index: i,
            value: values[i],
            focusNode: focusNodes[i],
            onInput: (digit) => onInput(i, digit),
            onBackspace: () => onBackspace(i),
          ),
        ),
      )),
    );
  }
}
// ─── OTP Single Box ─────────── /
class _OtpBox extends StatefulWidget {
  final int index;
  final String value;
  final FocusNode focusNode;
  final ValueChanged<String> onInput;
  final VoidCallback onBackspace;

  const _OtpBox({
    required this.index,
    required this.value,
    required this.focusNode,
    required this.onInput,
    required this.onBackspace,
  });

  @override
  State<_OtpBox> createState() => _OtpBoxState();
}

class _OtpBoxState extends State<_OtpBox> with SingleTickerProviderStateMixin {
  late final AnimationController _bounceCtrl;
  late final Animation<double> _bounceAnim;
  final TextEditingController _textCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 160));
    _bounceAnim = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.14), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.14, end: 1.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _bounceCtrl, curve: Curves.easeInOut));

    _syncText();
    widget.focusNode.addListener(_onFocus);
  }

  void _onFocus() { if (mounted) setState(() {}); }

  void _syncText() {
    final target = widget.value;
    if (_textCtrl.text != target) {
      _textCtrl.value = TextEditingValue(
        text: target,
        selection: TextSelection.collapsed(offset: target.length),
      );
    }
  }

  @override
  void didUpdateWidget(covariant _OtpBox old) {
    super.didUpdateWidget(old);
    if (widget.value != old.value) {
      _syncText();
      if (widget.value.isNotEmpty) _bounceCtrl.forward(from: 0);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    _bounceCtrl.dispose();
    _textCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final focused = widget.focusNode.hasFocus;
    final filled = widget.value.isNotEmpty;

    return ScaleTransition(
      scale: _bounceAnim,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        height: 58,
        decoration: BoxDecoration(
          color: filled ? AppTheme.primaryContainer : AppTheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: filled
                ? AppTheme.primary
                : focused
                ? AppTheme.primary
                : AppTheme.divider,
            width: (filled || focused) ? 2.5 : 1.5,
          ),
          boxShadow: (filled || focused)
              ? [BoxShadow(
              color: AppTheme.primary.withOpacity(0.18),
              blurRadius: 12, offset: const Offset(0, 4))]
              : null,
        ),
        child: KeyboardListener(                              // ← wrap with this
          focusNode: FocusNode(skipTraversal: true),
          onKeyEvent: (event) {
            if (event is KeyDownEvent &&
                event.logicalKey == LogicalKeyboardKey.backspace) {
              if (_textCtrl.text.isEmpty) {
                widget.onBackspace();                        // ← fires when box already empty
              }
            }
          },
          child: TextField(
            controller: _textCtrl,
            focusNode: widget.focusNode,
            textAlign: TextAlign.center,
            keyboardType: TextInputType.number,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(1),
            ],
            onTap: () {
              _textCtrl.selection = TextSelection.collapsed(
                  offset: _textCtrl.text.length);
            },
            style: GoogleFonts.nunito(
              fontSize: 24,
              fontWeight: FontWeight.w900,
              color: AppTheme.primary,
            ),
            decoration: const InputDecoration(
              counterText: '',
              filled: false,
              border: InputBorder.none,
              enabledBorder: InputBorder.none,
              focusedBorder: InputBorder.none,
              errorBorder: InputBorder.none,
              disabledBorder: InputBorder.none,
              contentPadding: EdgeInsets.zero,
            ),
            onChanged: (val) {
              if (val.isEmpty) {
                widget.onBackspace();                        // ← fires when box had a digit
              } else {
                widget.onInput(val);
              }
            },
            onEditingComplete: () {},
          ),
        ),
      ),
    );
  }
}


// ─── Action Button ────────────────────────────────────────────────────────────

class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isLoading;
  final bool enabled;
  final VoidCallback onPressed;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: (!isLoading && enabled) ? onPressed : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        height: 56,
        decoration: BoxDecoration(
          gradient: enabled
              ? const LinearGradient(
                  colors: [AppTheme.primary, AppTheme.accent],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight)
              : null,
          color: enabled ? null : AppTheme.divider,
          borderRadius: BorderRadius.circular(16),
          boxShadow: enabled
              ? [BoxShadow(
                  color: AppTheme.primary.withOpacity(0.4),
                  blurRadius: 20, offset: const Offset(0, 6))]
              : null,
        ),
        child: Center(
          child: isLoading
              ? const SizedBox(
                  width: 24, height: 24,
                  child: CircularProgressIndicator(
                      color: Colors.white, strokeWidth: 2.5))
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(label,
                        style: GoogleFonts.nunito(
                          fontSize: 16, fontWeight: FontWeight.w900,
                          color: enabled ? Colors.white : AppTheme.textLight,
                          letterSpacing: 0.3)),
                    const SizedBox(width: 8),
                    Icon(icon,
                        color: enabled ? Colors.white : AppTheme.textLight,
                        size: 20),
                  ],
                ),
        ),
      ),
    );
  }
}

// ─── Security Note ────────────────────────────────────────────────────────────

class _SecurityNote extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.primaryContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.primary.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 32, height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8)),
            child: const Icon(Icons.shield_rounded,
                color: AppTheme.primary, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'End-to-end encrypted · Healthcare data compliance enabled',
              style: GoogleFonts.nunito(
                fontSize: 11, color: AppTheme.primary, fontWeight: FontWeight.w600)),
          ),
        ],
      ),
    );
  }
}
