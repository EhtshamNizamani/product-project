import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';
import 'package:zyneventures/config/app_colors.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:zyneventures/core/widgets/custom_text_widget.dart';

class CustomButton extends StatelessWidget {
  // CORE PROPERTIES
  final String text;
  final VoidCallback? onPressed;

  // STATE
  final bool isLoading;
  final bool isDisabled;

  // STYLING
  final double? width;
  final double height;
  final double borderRadius;
  final Gradient? gradient;
  final Color? backgroundColor;

  // TEXT STYLING
  final Color textColor;
  final double fontSize;
  final FontWeight fontWeight;

  // BORDER STYLING
  final Color? borderColor;
  final double borderWidth;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.width,
    this.height = 56.0,
    this.borderRadius = 12.0,
    this.gradient,
    this.backgroundColor = AppColors.primary, // Default solid color
    this.textColor = Colors.white,
    this.fontSize = 14.0,
    this.fontWeight = FontWeight.w600,
    this.borderColor,
    this.borderWidth = 1.0,
  }) : assert(
         backgroundColor == null || gradient == null,
         'Cannot provide both a backgroundColor and a gradient.',
       );

  @override
  Widget build(BuildContext context) {
    // Determine if the button should be non-interactive
    final bool isButtonDisabled = isDisabled || isLoading || onPressed == null;

    return SafeArea(
      child: Container(
        width: width,
        height: height.h,
        decoration: BoxDecoration(
          // Use gradient if provided and button is enabled
          gradient: (gradient != null && !isButtonDisabled) ? gradient : null,
          // Use backgroundColor if gradient is not provided or button is disabled
          color: (gradient == null && !isButtonDisabled)
              ? backgroundColor
              : (isButtonDisabled ? AppColors.buttonDisable : null), // Disabled color
          borderRadius: BorderRadius.circular(borderRadius.r),
          border: borderColor != null
              ? Border.all(color: borderColor!, width: borderWidth)
              : null,
        ),
        child: InkWell(
          onTap: isButtonDisabled ? null : onPressed,
          borderRadius: BorderRadius.circular(borderRadius.r),
          child: Center(
            child: isLoading
                ? LoadingAnimationWidget.newtonCradle(
                    color: AppColors.primary,
                    size: 80.0.h,
                  )
                : CustomTextWidget(text:
                    text,
                      fontSize: fontSize.sp,
                      fontWeight: fontWeight,
                      color: isButtonDisabled ? AppColors.grey600 : textColor,
                  ),
          ),
        ),
      ),
    );
  }
}

// Helper for your specific gradient
class AppGradients {
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [
      AppColors.backgroundGradientStart,
      AppColors.backgroundGradientEnd,
      AppColors.backgroundGradientDark,
    ],
    stops: [0.1, 0.7, 0.9],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
}
