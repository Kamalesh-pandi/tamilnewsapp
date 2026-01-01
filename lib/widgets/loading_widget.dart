import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../utils/responsive.dart';

class LoadingWidget extends StatelessWidget {
  const LoadingWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 150.w,
        height: 150.h,
        child: ColorFiltered(
          colorFilter: const ColorFilter.mode(
            Colors.blue,
            BlendMode.srcIn,
          ),
          child: Lottie.asset(
            'assets/animations/loading.json',
            width: 220,
            height: 220,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) {
              return const CircularProgressIndicator();
            },
          ),
        ),
      ),
    );
  }
}
