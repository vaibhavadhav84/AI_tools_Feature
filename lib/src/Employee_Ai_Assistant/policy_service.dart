import 'dart:convert';
import 'package:flutter/services.dart';

class PolicyService {
  List<dynamic> _policies = [];

  Future<void> loadPolicies() async {
    final data = await rootBundle.loadString('assets/policies/policies.json');

    _policies = jsonDecode(data) ?? [];
  }

  String searchPolicy(String query, String role) {
    if (_policies.isEmpty) {
      return "Policies not loaded.";
    }

    query = query.toLowerCase();

    for (var policy in _policies) {
      List roles = policy["roles"] ?? [];

      if (!roles.contains(role)) continue;

      if (policy["title"].toLowerCase().contains(query) ||
          policy["content"].toLowerCase().contains(query)) {
        return policy["content"];
      }
    }

    return "No relevant policy found.";
  }
}
