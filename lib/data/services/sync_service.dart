/// ============================================================================
/// MealMate - Sync Service
/// Background sync service that pushes pending local writes to Supabase
/// when internet connectivity is restored.
/// ============================================================================

import 'dart:async';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/local_repository.dart';
import '../../core/constants/app_constants.dart';

class SyncService {
  final LocalRepository _localRepo = LocalRepository();
  final SupabaseClient _supabase = Supabase.instance.client;
  final Connectivity _connectivity = Connectivity();

  StreamSubscription? _connectivitySubscription;
  Timer? _syncTimer;
  bool _isSyncing = false;

  /// Initializes the sync service with connectivity monitoring
  void initialize() {
    // Listen for connectivity changes
    _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
      (results) {
        final hasConnection = results.any(
          (r) => r != ConnectivityResult.none,
        );
        if (hasConnection) {
          syncPendingEntries();
        }
      },
    );

    // Periodic sync timer as a fallback
    _syncTimer = Timer.periodic(AppConstants.syncInterval, (_) {
      syncPendingEntries();
    });
  }

  /// Syncs all pending meal entries to Supabase
  Future<void> syncPendingEntries() async {
    if (_isSyncing) return;
    _isSyncing = true;

    try {
      // Check connectivity first
      final connectivityResults = await _connectivity.checkConnectivity();
      final hasConnection = connectivityResults.any(
        (r) => r != ConnectivityResult.none,
      );

      if (!hasConnection) {
        _isSyncing = false;
        return;
      }

      // Get all entries pending sync
      final pendingEntries = await _localRepo.getPendingSyncEntries();

      if (pendingEntries.isEmpty) {
        _isSyncing = false;
        return;
      }

      // Sync each entry to Supabase
      for (final entry in pendingEntries) {
        try {
          await _supabase
              .from(AppConstants.mealEntriesTable)
              .upsert(entry.toSupabaseJson());

          // Mark as synced in local DB
          await _localRepo.markAsSynced(entry.id);
        } catch (e) {
          // Log error but continue with other entries
          print('Sync failed for entry ${entry.id}: $e');
        }
      }
    } catch (e) {
      print('Sync service error: $e');
    } finally {
      _isSyncing = false;
    }
  }

  /// Pulls food items from Supabase to update local cache
  Future<void> syncFoodItemsFromServer() async {
    try {
      final connectivityResults = await _connectivity.checkConnectivity();
      final hasConnection = connectivityResults.any(
        (r) => r != ConnectivityResult.none,
      );
      if (!hasConnection) return;

      final response = await _supabase
          .from(AppConstants.foodItemsTable)
          .select()
          .order('name');

      if (response is List && response.isNotEmpty) {
        final items = response.map((json) {
          return _localRepo.upsertFoodItem(
            _parseFoodItemFromSupabase(json),
          );
        });
        await Future.wait(items);
      }
    } catch (e) {
      print('Food items sync error: $e');
    }
  }

  /// Helper to parse food item from Supabase response
  _parseFoodItemFromSupabase(Map<String, dynamic> json) {
    return _FoodItemHelper(
      id: json['id'] as String,
      name: json['name'] as String,
      defaultCalories: (json['default_calories'] as num).toDouble(),
      defaultProtein: (json['default_protein'] as num).toDouble(),
      defaultCarbs: (json['default_carbs'] as num).toDouble(),
      defaultFats: (json['default_fats'] as num).toDouble(),
      category: json['category'] as String?,
    );
  }

  /// Disposes of the sync service resources
  void dispose() {
    _connectivitySubscription?.cancel();
    _syncTimer?.cancel();
  }
}

/// Minimal food item helper for sync parsing
class _FoodItemHelper {
  final String id, name;
  final double defaultCalories, defaultProtein, defaultCarbs, defaultFats;
  final String? category;

  _FoodItemHelper({
    required this.id, required this.name,
    required this.defaultCalories, required this.defaultProtein,
    required this.defaultCarbs, required this.defaultFats,
    this.category,
  });
}
