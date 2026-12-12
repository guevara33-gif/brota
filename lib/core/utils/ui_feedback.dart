import 'package:flutter/material.dart';

void _show(BuildContext context, String message, IconData icon, Color bg) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: bg,
        content: Row(
          children: <Widget>[
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(message, style: const TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
}

void showErrorSnackBar(BuildContext context, String message) => _show(
      context,
      message,
      Icons.error_outline_rounded,
      Theme.of(context).colorScheme.error,
    );

void showSuccessSnackBar(BuildContext context, String message) => _show(
      context,
      message,
      Icons.check_circle_outline_rounded,
      Theme.of(context).colorScheme.primary,
    );
