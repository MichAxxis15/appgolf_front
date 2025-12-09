import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';

class CustomDialog {
  static void show(
    BuildContext context, {
    required String title,
    required Widget content,
    bool showActions = false,
    String confirmText = "Aceptar",
    String cancelText = "Cancelar",
    VoidCallback? onConfirm,
    VoidCallback? onCancel,
    Color confirmColor = AppColors.secondaryGreen,
    Color cancelColor = const Color(0xFF7F8F88),
    bool autoDismiss = false, // <-- nuevo parámetro
    Duration dismissDuration = const Duration(seconds: 2),
  }) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Dialog',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, animation, secondaryAnimation) {
        if (autoDismiss) {
          final navigator = Navigator.of(context);
          Future.delayed(dismissDuration, () {
            if (navigator.canPop()) {
              navigator.pop();
            }
          });
        }

        return Center(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.black.withValues(alpha: 0.2),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  content,
                  const SizedBox(height: 20),
                  if (showActions)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: cancelColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            if (onCancel != null) onCancel();
                          },
                          child: Text(
                            cancelText,
                            style: const TextStyle(color: AppColors.white),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: confirmColor,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () {
                            Navigator.pop(context);
                            if (onConfirm != null) onConfirm();
                          },
                          child: Text(
                            confirmText,
                            style: const TextStyle(color: AppColors.white),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutBack,
            ),
            child: child,
          ),
        );
      },
    );
  }
}
