import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../../core/network/supabase_auth_service.dart';
import '../../../../core/settings/app_settings.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/ui/liquid_glass.dart';
import '../../../../core/ui/page_kit.dart';
import '../viewmodels/pin_security_provider.dart';

class PinVerificationScreen extends ConsumerStatefulWidget {
  final bool isModal;
  final String title;
  final VoidCallback? onVerified;

  const PinVerificationScreen({super.key, this.isModal = false, this.title = 'Enter your PIN', this.onVerified});

  @override
  ConsumerState<PinVerificationScreen> createState() => _PinVerificationScreenState();
}

class _PinVerificationScreenState extends ConsumerState<PinVerificationScreen> with SingleTickerProviderStateMixin {
  static const _resetKey = 'security_reset_asked';
  static const _resetWait = Duration(hours: 24);

  String _enteredPin = '';
  String _errorMessage = '';
  Timer? _cooldownTimer;
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  late List<int> _keypadDigits;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(duration: const Duration(milliseconds: 400), vsync: this);
    _shakeAnimation = Tween<double>(
      begin: 0.0,
      end: 12.0,
    ).chain(CurveTween(curve: Curves.elasticIn)).animate(_shakeController);

    _initKeypadDigits();
    _startLockoutTimerIfNeeded();
  }

  void _initKeypadDigits() {
    final isScrambled = ref.read(pinSecurityProvider).isScrambledKeypadEnabled;
    final digits = List<int>.generate(10, (i) => i);
    if (isScrambled) {
      digits.shuffle(Random());
    }
    _keypadDigits = digits;
  }

  @override
  void dispose() {
    _cooldownTimer?.cancel();
    _shakeController.dispose();
    super.dispose();
  }

  void _startLockoutTimerIfNeeded() {
    _cooldownTimer?.cancel();
    final sec = ref.read(pinSecurityProvider).lockoutSecondsRemaining;
    if (sec > 0) {
      _cooldownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        if (mounted) {
          setState(() {
            if (ref.read(pinSecurityProvider).lockoutSecondsRemaining <= 0) {
              timer.cancel();
              _errorMessage = '';
            }
          });
        }
      });
    }
  }

  void _handleNumberPress(int number) async {
    final securityState = ref.read(pinSecurityProvider);
    if (securityState.isLockedOut || _enteredPin.length >= 4) return;

    AppHaptics.lightImpact();
    setState(() {
      _enteredPin += number.toString();
      _errorMessage = '';
    });

    if (_enteredPin.length == 4) {
      final success = await ref.read(pinSecurityProvider.notifier).verifyPin(_enteredPin);
      if (!mounted) return;
      if (success) {
        AppHaptics.mediumImpact();
        if (widget.onVerified != null) {
          widget.onVerified!();
        } else {
          Navigator.of(context).pop(true);
        }
      } else {
        AppHaptics.vibrate();
        _shakeController.forward(from: 0.0);
        setState(() {
          _enteredPin = '';
          final sec = ref.read(pinSecurityProvider).lockoutSecondsRemaining;
          if (sec > 0) {
            _errorMessage = 'Too many tries. Wait $sec seconds.';
            _startLockoutTimerIfNeeded();
          } else {
            _errorMessage = 'Incorrect PIN. Try again.';
          }
        });
      }
    }
  }

  /// With an account the password removes the PIN. Without one it is removed a
  /// day after it was asked for, so that a weak moment is not enough.
  Future<void> _forgotPin() async {
    final auth = ref.read(authServiceProvider);
    final prefs = ref.read(sharedPreferencesProvider);
    if (auth.currentUser != null) {
      final password = await askText(
        context,
        title: 'Remove the PIN',
        label: 'The password of your account',
        action: 'Remove',
        obscure: true,
      );
      if (password == null) return;
      final ok = await auth.checkPassword(password);
      if (!mounted) return;
      if (!ok) {
        setState(() => _errorMessage = 'The password was not accepted.');
        return;
      }
    } else {
      final asked = prefs.getInt(_resetKey);
      final now = DateTime.now().millisecondsSinceEpoch;
      final left = asked == null ? _resetWait.inMilliseconds : asked + _resetWait.inMilliseconds - now;
      if (asked == null || left > 0) {
        final yes = await confirm(
          context,
          title: 'Remove the PIN in 24 hours?',
          text: asked == null
              ? 'Without an account nobody can check that it is you. Come back here in a day to remove the PIN.'
              : 'Still ${(left / 3600000).ceil()} hours to go.',
          action: asked == null ? 'Start waiting' : 'OK',
        );
        if (yes && asked == null) await prefs.setInt(_resetKey, now);
        return;
      }
    }
    await prefs.remove(_resetKey);
    await ref.read(pinSecurityProvider.notifier).clearPin();
    if (!mounted) return;
    widget.onVerified == null ? Navigator.of(context).pop(true) : widget.onVerified!();
  }

  void _handleDeletePress() {
    if (_enteredPin.isNotEmpty) {
      AppHaptics.lightImpact();
      setState(() {
        _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1);
        _errorMessage = '';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final securityState = ref.watch(pinSecurityProvider);
    final isLocked = securityState.isLockedOut;
    final secondsRemaining = securityState.lockoutSecondsRemaining;

    if (isLocked && _cooldownTimer == null) {
      _startLockoutTimerIfNeeded();
    }

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LiquidBackground(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, room) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: room.maxHeight),
                child: IntrinsicHeight(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Cancel Button for Modals
                      if (widget.isModal)
                        Align(
                          alignment: Alignment.topLeft,
                          child: Padding(
                            padding: const EdgeInsets.only(left: 16, top: 12),
                            child: IconButton(
                              icon: Icon(Icons.close_rounded, color: AppTheme.textSecondary, size: 28),
                              onPressed: () {
                                AppHaptics.lightImpact();
                                Navigator.of(context).pop(false);
                              },
                            ),
                          ),
                        )
                      else
                        const Spacer(flex: 1),

                      // Shield Icon & Title
                      Icon(Icons.shield_outlined, color: AppTheme.primary, size: 58),
                      const SizedBox(height: 16),
                      Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.outfit(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            isLocked ? 'Wait $secondsRemaining seconds' : 'Four digits',
                            style: GoogleFonts.inter(fontSize: 13, color: AppTheme.textSecondary),
                          ),
                          if (securityState.isScrambledKeypadEnabled && !isLocked) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.primary.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Digits mixed',
                                style: GoogleFonts.inter(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),

                      const Spacer(flex: 1),

                      // Code dots (with shake animation)
                      AnimatedBuilder(
                        animation: _shakeAnimation,
                        builder: (context, child) {
                          return Transform.translate(
                            offset: Offset(
                              _shakeController.isAnimating
                                  ? (2 *
                                        (0.5 - _shakeController.value).abs() *
                                        _shakeAnimation.value *
                                        (1 - 2 * (_enteredPin.length % 2)))
                                  : 0,
                              0,
                            ),
                            child: child,
                          );
                        },
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (index) {
                            final isActive = index < _enteredPin.length;
                            return Container(
                              width: 18,
                              height: 18,
                              margin: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isActive ? AppTheme.primary : Colors.transparent,
                                border: Border.all(color: isActive ? AppTheme.primary : AppTheme.textHint, width: 2.0),
                                boxShadow: isActive ? AppTheme.primaryGlow : null,
                              ),
                            );
                          }),
                        ),
                      ),

                      // Error or Lockout Message
                      Container(
                        constraints: const BoxConstraints(minHeight: 38),
                        alignment: Alignment.center,
                        margin: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          isLocked ? 'Locked out. Try again in $secondsRemaining seconds.' : _errorMessage,
                          style: GoogleFonts.inter(color: AppTheme.error, fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),

                      const Spacer(flex: 1),

                      // Keypad numeric panel (scrambled or ordered)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 36),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildKey(_keypadDigits[0], isLocked),
                                _buildKey(_keypadDigits[1], isLocked),
                                _buildKey(_keypadDigits[2], isLocked),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildKey(_keypadDigits[3], isLocked),
                                _buildKey(_keypadDigits[4], isLocked),
                                _buildKey(_keypadDigits[5], isLocked),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                _buildKey(_keypadDigits[6], isLocked),
                                _buildKey(_keypadDigits[7], isLocked),
                                _buildKey(_keypadDigits[8], isLocked),
                              ],
                            ),
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                const SizedBox(width: 72, height: 72),
                                _buildKey(_keypadDigits[9], isLocked),
                                _buildDeleteKey(isLocked),
                              ],
                            ),
                          ],
                        ),
                      ),

                      TextButton(onPressed: _forgotPin, child: const Text('Forgot your PIN?')),
                      const Spacer(flex: 1),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildKey(int value, bool disabled) {
    return Opacity(
      opacity: disabled ? 0.35 : 1.0,
      child: Semantics(
        button: true,
        child: GestureDetector(
          onTap: disabled ? null : () => _handleNumberPress(value),
          child: Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.surfaceCard,
              border: Border.all(color: AppTheme.borderAccent.withValues(alpha: 0.12), width: 1.2),
            ),
            alignment: Alignment.center,
            child: Text(
              value.toString(),
              style: GoogleFonts.outfit(fontSize: 26, fontWeight: FontWeight.w700, color: AppTheme.textPrimary),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeleteKey(bool disabled) {
    return Opacity(
      opacity: disabled ? 0.35 : 1.0,
      child: GestureDetector(
        onTap: disabled ? null : _handleDeletePress,
        child: Container(
          width: 72,
          height: 72,
          alignment: Alignment.center,
          child: Icon(
            Icons.backspace_rounded,
            semanticLabel: 'Delete the last digit',
            color: AppTheme.textSecondary,
            size: 24,
          ),
        ),
      ),
    );
  }
}
