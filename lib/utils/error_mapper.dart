import 'package:flutter/material.dart';
import 'package:mobile_app/l10n/app_localizations.dart';

class ErrorMapper {
  /// Returns a localized error message based on the raw [error] string.
  /// Falls back to the generic "Error: <message>" format if no specific mapping exists.
  static String map(BuildContext context, dynamic error) {
    final l10n = AppLocalizations.of(context)!;
    final lowered = error.toString().toLowerCase();

    // Common network/connection issues
    if (lowered.contains('connection failed') || lowered.contains('socketexception')) {
      return l10n.connectionFailed;
    }
    // Generic server error
    if (lowered.contains('server error') || lowered.contains('status code')) {
      return l10n.serverError;
    }
    // Authentication errors
    if (lowered.contains('invalid credentials') || lowered.contains('login failed')) {
      return l10n.invalidCredentials;
    }
    // Registration conflicts
    if (lowered.contains('already exists') || lowered.contains('duplicate')) {
      return l10n.userExists;
    }
    // Fallback – keep original error with prefix
    return '${l10n.error}: $error';
  }
}
