import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../services/newsletter_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_constants.dart';
import 'newsletter_result_dialog.dart';

class NewsletterSignup extends StatefulWidget {
  const NewsletterSignup({super.key});

  @override
  State<NewsletterSignup> createState() => _NewsletterSignupState();
}

class _NewsletterSignupState extends State<NewsletterSignup> {
  final TextEditingController _emailController = TextEditingController();
  final NewsletterService _newsletterService = NewsletterService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 80, horizontal: 24),
      decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            // Header
            Text(
              'Stay Updated',
              style: Theme.of(context).textTheme.displayMedium?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.bold,
                  ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 800.ms).slideY(begin: -0.3, end: 0),

            const SizedBox(height: 16),

            Text(
              'Subscribe to our newsletter for the latest research updates, events, and announcements.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AppColors.white.withOpacity(0.9),
                  ),
              textAlign: TextAlign.center,
            )
                .animate()
                .fadeIn(duration: 800.ms, delay: 200.ms)
                .slideY(begin: -0.2, end: 0),

            const SizedBox(height: 48),

            // Subscription form
            Container(
              constraints: const BoxConstraints(maxWidth: 500),
              child: Column(
                children: [
                  TextField(
                    controller: _emailController,
                    enabled: !_isLoading,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Enter your email address',
                      prefixIcon: const Icon(Icons.email),
                      filled: true,
                      fillColor: AppColors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                    ),
                  )
                      .animate()
                      .fadeIn(duration: 600.ms, delay: 400.ms)
                      .slideY(begin: 0.3, end: 0),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _handleSubscribe,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.white,
                        foregroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  AppColors.primary,
                                ),
                              ),
                            )
                          : const Text('Subscribe Now'),
                    ),
                  ).animate().fadeIn(duration: 600.ms, delay: 500.ms).scale(
                        begin: const Offset(0.8, 0.8),
                        end: const Offset(1.0, 1.0),
                      ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSubscribe() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await _newsletterService.subscribe(_emailController.text);

      if (!mounted) return;

      _emailController.clear();
      setState(() {
        _isLoading = false;
      });

      await NewsletterResultDialog.showSuccess(
        context,
        message:
            'Thank you for subscribing! Updates will be sent to your email. '
            'Questions? Contact us at ${AppConstants.contactEmail}.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      await NewsletterResultDialog.showFailure(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
      );
    }
  }
}
