import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:agrokshaai/models/models.dart';

class SupabaseService {
  SupabaseService._privateConstructor();
  static final SupabaseService instance = SupabaseService._privateConstructor();

  static SupabaseClient get client => Supabase.instance.client;
  final SupabaseClient _client = Supabase.instance.client;

  // Insert a cached diagnosis
  Future<void> insertCachedDiagnosis(String disease, Map<String, dynamic> data) async {
    await _client.from('cached_diagnoses').insert({
      'disease': disease,
      'diagnosis_data': data,
    });
  }

  // Retrieve a cached diagnosis if it exists and is less than 30 days old
  Future<Map<String, dynamic>?> getCachedDiagnosis(String disease) async {
    // Simplified stub: caching not implemented yet
    return null;
  }

  // Record a chemical for which an image is missing
  Future<void> insertPendingImage(String chemicalName) async {
    await _client.from('pending_image_uploads').insert({
      'chemical_name': chemicalName,
    });
  }

  // Upload crop image to Supabase storage and return public URL
  Future<String?> uploadCropImage(String userId, Uint8List imageBytes, String filename) async {
    try {
      final storage = _client.storage.from('crop_images');
      await storage.uploadBinary(filename, imageBytes).timeout(const Duration(seconds: 15));
      final publicUrl = storage.getPublicUrl(filename);
      return publicUrl;
    } catch (e) {
      debugPrint('SupabaseService: uploadCropImage error: $e');
      return null;
    }
  }


  // Fetch user profile from farmers table
  Future<UserModel?> fetchUserProfile(String userId) async {
    try {
      final data = await _client.from('farmers').select().eq('id', userId).maybeSingle();
      if (data == null) return null;
      return UserModel.fromJson(data as Map<String, dynamic>);
    } catch (e) {
      debugPrint('SupabaseService: fetchUserProfile error: $e');
      return null;
    }
  }

  // Sync user profile to farmers table
  Future<void> syncUserProfile(UserModel user) async {
    try {
      await _client.from('farmers').upsert(user.toJson());
    } catch (e) {
      debugPrint('SupabaseService: syncUserProfile error: $e');
    }
  }

  // Delete user profile
  Future<void> deleteUserProfile(String userId) async {
    try {
      await _client.from('farmers').delete().eq('id', userId);
    } catch (e) {
      debugPrint('SupabaseService: deleteUserProfile error: $e');
    }
  }

  // Delete a single crop entry
  Future<void> deleteCropEntry(String userId, String entryId) async {
    try {
      await _client.from('crop_tracker').delete().eq('user_id', userId).eq('id', entryId);
    } catch (e) {
      debugPrint('SupabaseService: deleteCropEntry error: $e');
    }
  }

  // Save a crop entry
  Future<void> saveCropEntry(String userId, Map<String, dynamic> entry) async {
    try {
      final data = Map<String, dynamic>.from(entry);
      data['user_id'] = userId;
      await _client.from('crop_tracker').upsert(data);
    } catch (e) {
      debugPrint('SupabaseService: saveCropEntry error: $e');
    }
  }

  // Fetch all crop entries for a user
  Future<List<dynamic>> fetchCropEntries(String userId) async {
    try {
      final data = await _client.from('crop_tracker').select().eq('user_id', userId);
      return data as List<dynamic>;
    } catch (e) {
      debugPrint('SupabaseService: fetchCropEntries error: $e');
      return [];
    }
  }

  // Delete all crop entries for a user
  Future<void> deleteAllCropEntries(String userId) async {
    try {
      await _client.from('crop_tracker').delete().eq('user_id', userId);
    } catch (e) {
      debugPrint('SupabaseService: deleteAllCropEntries error: $e');
    }
  }

  // ---------------------------------------------------------------------------
  // FARM EXPENSES CRUD
  // ---------------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> fetchExpenses(String userId) async {
    try {
      final data = await _client
          .from('farm_expenses')
          .select()
          .eq('user_id', userId)
          .order('date', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('SupabaseService: fetchExpenses error: $e');
      return [];
    }
  }

  Future<bool> saveExpense(String userId, Map<String, dynamic> expense) async {
    try {
      final payload = Map<String, dynamic>.from(expense);
      payload['user_id'] = userId;
      await _client.from('farm_expenses').upsert(payload);
      return true;
    } catch (e) {
      debugPrint('SupabaseService: saveExpense error: $e');
      return false;
    }
  }

  Future<bool> deleteExpense(String userId, String expenseId) async {
    try {
      await _client
          .from('farm_expenses')
          .delete()
          .eq('user_id', userId)
          .eq('id', expenseId);
      return true;
    } catch (e) {
      debugPrint('SupabaseService: deleteExpense error: $e');
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // FARM INVENTORY / STOCK CRUD
  // ---------------------------------------------------------------------------

  Future<List<Map<String, dynamic>>> fetchInventory(String userId) async {
    try {
      final data = await _client
          .from('farm_inventory')
          .select()
          .eq('user_id', userId)
          .order('updated_at', ascending: false);
      return List<Map<String, dynamic>>.from(data);
    } catch (e) {
      debugPrint('SupabaseService: fetchInventory error: $e');
      return [];
    }
  }

  Future<bool> saveInventoryItem(String userId, Map<String, dynamic> item) async {
    try {
      final payload = Map<String, dynamic>.from(item);
      payload['user_id'] = userId;
      payload['updated_at'] = DateTime.now().toUtc().toIso8601String();
      await _client.from('farm_inventory').upsert(payload);
      return true;
    } catch (e) {
      debugPrint('SupabaseService: saveInventoryItem error: $e');
      return false;
    }
  }

  Future<bool> deleteInventoryItem(String userId, String itemId) async {
    try {
      await _client
          .from('farm_inventory')
          .delete()
          .eq('user_id', userId)
          .eq('id', itemId);
      return true;
    } catch (e) {
      debugPrint('SupabaseService: deleteInventoryItem error: $e');
      return false;
    }
  }

  // Notify admin via mailto link (fire-and-forget)
  Future<void> notifyAdmin(String chemicalName) async {
    try {
      final Uri emailUri = Uri(
        scheme: 'mailto',
        path: 'agrokshaai@gmail.com',
        queryParameters: {
          'subject': 'Missing chemical image request',
          'body': 'Please upload an image for the chemical: $chemicalName',
        },
      );
      await launchUrl(emailUri);
    } catch (e) {
      debugPrint('SupabaseService: notifyAdmin error: $e');
    }
  }
  // ---------------------------------------------------------------------------
  // V3 ENTERPRISE DATABASE METHODS
  // ---------------------------------------------------------------------------

  /// Look up Crop ID by name (case-insensitive)
  Future<int?> fetchCropIdByName(String cropName) async {
    try {
      final response = await _client
          .from('crops')
          .select('id')
          .ilike('crop_name', '%$cropName%')
          .limit(1)
          .maybeSingle();
      if (response == null) return null;
      return response['id'] as int;
    } catch (e) {
      debugPrint('SupabaseService: fetchCropIdByName error: $e');
      return null;
    }
  }

  /// Look up Disease ID by name for a specific crop
  Future<int?> fetchDiseaseIdByName(int cropId, String diseaseName) async {
    try {
      final response = await _client
          .from('diseases')
          .select('id')
          .eq('crop_id', cropId)
          .ilike('disease_name', '%$diseaseName%')
          .limit(1)
          .maybeSingle();
      if (response == null) return null;
      return response['id'] as int;
    } catch (e) {
      debugPrint('SupabaseService: fetchDiseaseIdByName error: $e');
      return null;
    }
  }

  /// Look up Active Ingredient ID by name
  Future<int?> fetchIngredientIdByName(String ingredientName) async {
    try {
      final response = await _client
          .from('active_ingredients')
          .select('id')
          .ilike('ingredient_name', '%$ingredientName%')
          .limit(1)
          .maybeSingle();
      if (response == null) return null;
      return response['id'] as int;
    } catch (e) {
      debugPrint('SupabaseService: fetchIngredientIdByName error: $e');
      return null;
    }
  }

  /// Fetch organic remedies for a given crop and disease
  Future<List<Map<String, dynamic>>> fetchOrganicRemedies(int cropId, int diseaseId) async {
    try {
      final response = await _client
          .from('organic_remedies')
          .select('*')
          .eq('crop_id', cropId)
          .eq('disease_id', diseaseId);
      return List<Map<String, dynamic>>.from(response);
    } catch (e) {
      debugPrint('SupabaseService: fetchOrganicRemedies error: $e');
      return [];
    }
  }
}
