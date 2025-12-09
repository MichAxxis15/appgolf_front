import 'package:flutter/material.dart';
import 'package:golf_location/constants/app_colors.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class LoadingWidget extends StatelessWidget {
  final String? message;
  final double? width;
  final double? height;

  const LoadingWidget({Key? key, this.message, this.width, this.height}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width ?? double.infinity,
      height: height ?? double.infinity,
      color: AppColors.black.withValues(alpha: 0.9), // Semi-transparente
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            LoadingAnimationWidget.threeArchedCircle(
              color: AppColors.secondaryGreen,
              size: 80, 
            ),
            if (message != null) ...[
              const SizedBox(height: 12),
              Text(
                message!,
                style: const TextStyle(color: AppColors.white, fontSize: 24),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
