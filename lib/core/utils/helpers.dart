/// ============================================================================
/// MealMate - Utility Helpers
/// Common utility functions used across the application
/// ============================================================================

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppHelpers {
  AppHelpers._();

  // ── Date Formatting ───────────────────────────────────────────────────────

  /// Formats a DateTime to 'yyyy-MM-dd' for database storage
  static String formatDateForDb(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  /// Formats a DateTime to a human-readable string like 'Mon, May 5'
  static String formatDateShort(DateTime date) {
    return DateFormat('EEE, MMM d').format(date);
  }

  /// Formats a DateTime to 'May 5, 2026'
  static String formatDateLong(DateTime date) {
    return DateFormat('MMMM d, yyyy').format(date);
  }

  /// Returns 'Today', 'Yesterday', 'Tomorrow', or formatted date
  static String formatDateRelative(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(date.year, date.month, date.day);
    final diff = target.difference(today).inDays;

    if (diff == 0) return 'Today';
    if (diff == 1) return 'Tomorrow';
    if (diff == -1) return 'Yesterday';
    return formatDateShort(date);
  }

  // ── Number Formatting ─────────────────────────────────────────────────────

  /// Formats a double to 1 decimal place (e.g., 123.4)
  static String formatCalories(double value) {
    if (value == value.roundToDouble()) {
      return value.round().toString();
    }
    return value.toStringAsFixed(1);
  }

  /// Formats grams (e.g., '31.5g')
  static String formatGrams(double value) {
    return '${formatCalories(value)}g';
  }

  /// Calculates percentage (0 to 1) with clamping
  static double calculateProgress(double current, double target) {
    if (target <= 0) return 0;
    return (current / target).clamp(0.0, 1.0);
  }

  /// Calculates percentage (0 to 100)
  static double calculatePercentage(double current, double target) {
    if (target <= 0) return 0;
    return ((current / target) * 100).clamp(0.0, 999.0);
  }

  // ── Validation ────────────────────────────────────────────────────────────

  /// Validates that a string is not empty
  static String? validateNotEmpty(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  /// Validates that a value is a positive number
  static String? validatePositiveNumber(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    final number = double.tryParse(value);
    if (number == null) {
      return 'Please enter a valid number';
    }
    if (number <= 0) {
      return '$fieldName must be greater than 0';
    }
    return null;
  }

  // ── SnackBar Helpers ──────────────────────────────────────────────────────

  /// Shows a success SnackBar
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Color(0xFF66BB6A)),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  /// Shows an error SnackBar
  static void showErrorSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.error_rounded, color: Color(0xFFCF6679)),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
          duration: const Duration(seconds: 3),
        ),
      );
  }

  // ── Greeting ──────────────────────────────────────────────────────────────

  /// Returns a time-appropriate greeting
  static String getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }
}
