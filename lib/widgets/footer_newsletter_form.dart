import 'package:flutter/material.dart';

import '../services/newsletter_service.dart';
import '../utils/app_constants.dart';
import 'newsletter_result_dialog.dart';

class FooterNewsletterForm extends StatefulWidget {
  const FooterNewsletterForm({super.key});

  @override
  State<FooterNewsletterForm> createState() => _FooterNewsletterFormState();
}

class _FooterNewsletterFormState extends State<FooterNewsletterForm> {
  final TextEditingController _emailController = TextEditingController();
  final NewsletterService _newsletterService = NewsletterService();
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubscribe() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _newsletterService.subscribe(_emailController.text);

      if (!mounted) return;

      _emailController.clear();
      await NewsletterResultDialog.showSuccess(
        context,
        message:
            'Thank you for subscribing! Updates will be sent to your email. '
            'Questions? Contact us at ${AppConstants.contactEmail}.',
      );
    } catch (e) {
      if (!mounted) return;

      await NewsletterResultDialog.showFailure(
        context,
        message: e.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 400) {
          return Column(
            children: [
              TextFormField(
                controller: _emailController,
                enabled: !_isLoading,
                decoration: InputDecoration(
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email_outlined),
                  suffixIcon: IconButton(
                    onPressed: _isLoading ? null : _handleSubscribe,
                    icon: _isLoading
                        ? SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          )
                        : const Icon(Icons.send),
                    tooltip: 'Subscribe',
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: _isLoading ? null : (_) => _handleSubscribe(),
              ),
            ],
          );
        }

        return TextFormField(
          controller: _emailController,
          enabled: !_isLoading,
          decoration: InputDecoration(
            hintText: 'Enter your email',
            prefixIcon: const Icon(Icons.email_outlined),
            suffixIcon: Padding(
              padding: const EdgeInsets.only(right: 4.0),
              child: ElevatedButton(
                onPressed: _isLoading ? null : _handleSubscribe,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(8),
                  minimumSize: const Size(40, 40),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.send, size: 18),
              ),
            ),
          ),
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: _isLoading ? null : (_) => _handleSubscribe(),
        );
      },
    );
  }
}
