import 'package:flutter/material.dart';
import '../theme/colors.dart';

Future<void> showQuoteDialog(BuildContext context, String quote) {
  return showDialog(
    context: context,
    barrierColor: Colors.black.withOpacity(0.75),
    builder: (context) {
      return Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppColors.black,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.glassPurpleFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.format_quote_rounded, color: AppColors.purpleLight, size: 22),
              ),
              const SizedBox(height: 20),
              const Text(
                "Today's Quote",
                style: TextStyle(color: AppColors.textTertiary, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 0.5),
              ),
              const SizedBox(height: 10),
              Text(
                quote,
                style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.w600, height: 1.5),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.glassFill,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Close', style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w600)),
                ),
              ),
            ],
          ),
        ),
      );
    },
  );
}