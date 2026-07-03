import 'dart:convert';
import 'package:flutter/foundation.dart'; // Required for debugPrint
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = "https://asontechnologies.com/api/farmtrace";

  // 1. GET all harvests (Dashboard & Dropdowns)
  static Future<List<dynamic>> getHarvests() async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/harvests/'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Failed to load harvests. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network Error: $e");
    }
  }

  // 2. GET the next available Batch ID (Auto-increment logic)
  static Future<String?> getNextBatchId() async {
    try {
      // Hits the custom @action(detail=False) in your Django HarvestViewSet
      final response = await http.get(Uri.parse('$baseUrl/harvests/next_batch_id/'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['next_id']; // Expecting e.g., "FT20260222-1"
      } else {
        debugPrint("Server error fetching ID: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Network/App Error fetching next Batch ID: $e");
    }
    return null;
  }

  // 3. HELPER: Get only Batch IDs and Crop Names for Dropdowns
  static Future<List<Map<String, String>>> getBatchIdsForDropdown() async {
    try {
      final List<dynamic> harvests = await getHarvests();
      return harvests.map((h) {
        return {
          "batch_id": h['batch_id']?.toString() ?? "Unknown",
          "crop_name": h['crop_name']?.toString() ?? "Crop",
        };
      }).toList();
    } catch (e) {
      debugPrint("Dropdown Helper Error: $e");
      return [];
    }
  }

  // 4. POST: Add new Harvest (Farmer)
  static Future<dynamic> postHarvestWithResponse(Map<String, dynamic> data) async {
  try {
    final response = await http.post(
      Uri.parse('$baseUrl/harvests/'),
      headers: {"Content-Type": "application/json"},
      body: json.encode(data),
    );

    if (response.statusCode == 201) {
      return json.decode(response.body); // Returns the created Harvest object
    } else {
      return "Server Error ${response.statusCode}";
    }
  } catch (e) {
    return "Connection Error: $e";
  }

}

  // 5. POST: Add Transit Data (Logistics)
  static Future<String?> postLogistics(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/logistics/'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );

      if (response.statusCode == 201) {
        return null;
      } else {
        return "Status ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Network Error: $e";
    }
  }

  // 6. POST: Add Wholesaler Data
  static Future<String?> postWholesaler(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/wholesalers/'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );

      if (response.statusCode == 201) {
        return null;
      } else {
        return "Status ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Network Error: $e";
    }
  }

  // 7. POST: Add Retailer Data
  static Future<String?> postRetailer(Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/retailers/'),
        headers: {"Content-Type": "application/json"},
        body: json.encode(data),
      );

      if (response.statusCode == 201) {
        return null;
      } else {
        return "Status ${response.statusCode}: ${response.body}";
      }
    } catch (e) {
      return "Network Error: $e";
    }
  }

  // 8. GET: Track specific Batch (For QR Scanner / Consumer App)
  static Future<Map<String, dynamic>> trackBatch(String batchId) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl/harvests/$batchId/'));
      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("Batch not found. Status: ${response.statusCode}");
      }
    } catch (e) {
      throw Exception("Network Error: $e");
    }
  }
}