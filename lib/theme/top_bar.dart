import 'package:flutter/material.dart';
import 'colors.dart';

class TopBar extends StatelessWidget {
  final String greeting;

  const TopBar({
    super.key,
    this.greeting = "Good Evening 👋",
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        // Logo
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.purple,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: AppColors.purple.withOpacity(.35),
                blurRadius: 25,
                spreadRadius: -6,
              ),
            ],
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),

        const SizedBox(width: 16),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                "JoyFlow",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.5,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "Good Evening 👋",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 9,
          ),
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: AppColors.purple.withOpacity(.45),
            ),
          ),
          child: Row(
            children: const [
              Icon(
                Icons.bolt_rounded,
                color: AppColors.purpleLight,
                size: 18,
              ),
              SizedBox(width: 6),
              Text(
                "AI",
                style: TextStyle(
                  color: AppColors.purpleLight,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}