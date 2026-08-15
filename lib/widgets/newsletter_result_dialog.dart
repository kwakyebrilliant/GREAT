import 'package:flutter/material.dart';

class NewsletterResultDialog {
  NewsletterResultDialog._();

  static Future<void> showSuccess(
    BuildContext context, {
    required String message,
  }) {
    return _show(
      context,
      title: 'Successfully Subscribed!',
      message: message,
      icon: Icons.check_circle_outline,
      iconColor: Theme.of(context).colorScheme.primary,
    );
  }

  static Future<void> showFailure(
    BuildContext context, {
    required String message,
  }) {
    return _show(
      context,
      title: 'Subscription Failed',
      message: message,
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
    );
  }

  static Future<void> _show(
    BuildContext context, {
    required String title,
    required String message,
    required IconData icon,
    required Color iconColor,
  }) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 56,
                    color: iconColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    title,
                    style: Theme.of(dialogContext).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    message,
                    style: Theme.of(dialogContext).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(dialogContext)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.8),
                        ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      child: const Text('OK'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
