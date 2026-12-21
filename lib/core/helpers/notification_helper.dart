import 'package:another_flushbar/flushbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';

import 'package:train_schedule/core/constants/app_constants.dart';

void showCustomDialog(
  BuildContext context,
  String title,
  String message,
  VoidCallback? okPressed,
) {
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => AlertDialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
      ),
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
            okPressed?.call();
          },
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

void showInFlushBar(BuildContext context, String value) {
  FocusScope.of(context).requestFocus(FocusNode());
  Flushbar(
    forwardAnimationCurve: Curves.fastLinearToSlowEaseIn,
    reverseAnimationCurve: Curves.fastOutSlowIn,
    animationDuration: const Duration(milliseconds: 500),
    messageText: Text(
      value,
      textAlign: TextAlign.center,
      style: const TextStyle(color: Colors.white, fontSize: 14),
    ),
    duration: const Duration(seconds: 3),
    backgroundColor: AppColors.occupied,
  ).show(context);
}

class DataLoader extends StatelessWidget {
  const DataLoader(this.message, {super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SpinKitRing(
            lineWidth: 3,
            color: cs.primary,
            size: 40,
            duration: const Duration(milliseconds: 1000),
          ),
          const SizedBox(height: 10),
          Text(
            message,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
          ),
        ],
      ),
    );
  }
}
