import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../utils/responsive.dart';

class NetworkErrorWidget extends StatelessWidget {
  final VoidCallback onRetry;
  final String message;

  const NetworkErrorWidget({
    super.key,
    required this.onRetry,
    this.message = 'Network Error',
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onRetry,
        child: SizedBox(
          width: 250.w,
          height: 250.h,
          child: Lottie.asset(
            'assets/animations/no_internet.json',
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.wifi_off, size: 80.sp, color: Colors.grey);
            },
          ),
        ),
      ),
    );
  }
}
