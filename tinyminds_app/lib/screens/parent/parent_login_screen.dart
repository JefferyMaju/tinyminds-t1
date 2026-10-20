import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common/tm_card.dart';
import '../../widgets/common/tm_button.dart';

class ParentLoginScreen extends StatefulWidget {
  const ParentLoginScreen({super.key});

  @override
  State<ParentLoginScreen> createState() => _ParentLoginScreenState();
}

class _ParentLoginScreenState extends State<ParentLoginScreen> {
  final _emailController = TextEditingController(text: 'parent@tinyminds.com');
  final _pinController = TextEditingController(text: '1234');
  bool _isLoading = false;
  bool _usePin = true;

  void _login() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(milliseconds: 350));
    if (mounted) {
      context.go('/parent/dashboard');
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _pinController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
          onPressed: () => context.go('/welcome'),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.mint.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Center(
                    child: Text('🏡', style: TextStyle(fontSize: 36)),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Parent Portal',
                style: Theme.of(context).textTheme.displaySmall,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'Follow your child\'s learning journey & view weekly insights',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.inkSoft,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),

              // Login card
              TmCard(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        ChoiceChip(
                          label: const Text('4-Digit PIN 🔑'),
                          selected: _usePin,
                          onSelected: (val) => setState(() => _usePin = true),
                          selectedColor: AppColors.mint.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: _usePin ? AppColors.ink : AppColors.inkSoft,
                          ),
                        ),
                        const SizedBox(width: 10),
                        ChoiceChip(
                          label: const Text('Email & Password ✉️'),
                          selected: !_usePin,
                          onSelected: (val) => setState(() => _usePin = false),
                          selectedColor: AppColors.mint.withValues(alpha: 0.2),
                          labelStyle: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: !_usePin ? AppColors.ink : AppColors.inkSoft,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    if (_usePin) ...[
                      const Text(
                        'Parent Security PIN',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _pinController,
                        obscureText: true,
                        keyboardType: TextInputType.number,
                        maxLength: 4,
                        decoration: InputDecoration(
                          hintText: 'Enter 4-digit PIN',
                          prefixIcon: const Icon(Icons.lock_rounded, color: AppColors.mint),
                          counterText: '',
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Demo PIN: 1234',
                        style: TextStyle(fontSize: 12, color: AppColors.inkSoft),
                      ),
                    ] else ...[
                      const Text(
                        'Parent Email',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: InputDecoration(
                          hintText: 'parent@example.com',
                          prefixIcon: const Icon(Icons.email_outlined, color: AppColors.mint),
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Password',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        obscureText: true,
                        decoration: InputDecoration(
                          hintText: '••••••••',
                          prefixIcon: const Icon(Icons.lock_outline_rounded, color: AppColors.mint),
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    _isLoading
                        ? const Center(child: CircularProgressIndicator(color: AppColors.mint))
                        : TmButton(
                            variant: TmButtonVariant.mint,
                            onPressed: _login,
                            child: const Text('Open Parent Portal 🏡'),
                          ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: TextButton.icon(
                  onPressed: _login,
                  icon: const Icon(Icons.flash_on_rounded, color: AppColors.mint),
                  label: const Text(
                    'Quick Demo Sign In as Alex\'s Parent',
                    style: TextStyle(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
