import 'package:flutter/material.dart';

class PredictiveSearchScreen extends StatefulWidget {
  const PredictiveSearchScreen({super.key});

  @override
  State<PredictiveSearchScreen> createState() => _PredictiveSearchScreenState();
}

class _PredictiveSearchScreenState extends State<PredictiveSearchScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Mock Database representing Elasticsearch / backend records
  final List<String> _mockDatabase = [
    'Apple iPhone 14',
    'Apple iPhone 15 Pro',
    'Samsung Galaxy S23',
    'Samsung Galaxy S24 Ultra',
    'Sony PlayStation 5',
    'Microsoft Xbox Series X',
    'Nintendo Switch OLED',
    'MacBook Air M2',
    'MacBook Pro M3 Max',
    'Dell XPS 15',
    'AirPods Pro 2nd Gen',
    'Sony WH-1000XM5 Headphones',
    'Bose QuietComfort 45',
    'LG C3 OLED TV',
    'Samsung Neo QLED 8K',
  ];

  List<String> _suggestions = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    final query = _searchController.text;
    if (query.isEmpty) {
      setState(() {
        _suggestions = [];
      });
      return;
    }

    _fetchSuggestions(query);
  }

  // Simulates an API call to Elasticsearch / AI Model for predictions
  Future<void> _fetchSuggestions(String query) async {
    setState(() {
      _isLoading = true;
    });

    // Simulate network delay for realistic predictive typed latency
    await Future.delayed(const Duration(milliseconds: 300));

    // Simple filter simulating semantic search matching
    final results = _mockDatabase
        .where((item) => item.toLowerCase().contains(query.toLowerCase()))
        .toList();

    setState(() {
      _suggestions = results;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'Predictive Search',
          style: TextStyle(
            fontFamily: 'Poppins',
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: Colors.blueAccent,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),

        child: Column(
          children: [
            // Search Input
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search for products...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                filled: true,
                fillColor: Colors.grey.shade100,
              ),
            ),
            const SizedBox(height: 16),

            // Loading Indicator
            if (_isLoading)
              const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(),
              ),

            // Suggestions List
            Expanded(
              child:
                  _suggestions.isEmpty &&
                      _searchController.text.isNotEmpty &&
                      !_isLoading
                  ? const Center(
                      child: Text(
                        'No matching products found.',
                        style: TextStyle(color: Colors.black54, fontSize: 16),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _suggestions.length,
                      itemBuilder: (context, index) {
                        final suggestion = _suggestions[index];
                        return ListTile(
                          leading: const Icon(
                            Icons.trending_up,
                            color: Colors.blueAccent,
                          ),
                          title: Text(
                            suggestion,
                            style: const TextStyle(fontSize: 16),
                          ),
                          onTap: () {
                            // Replace search bar text with tapped suggestion
                            _searchController.text = suggestion;
                            // Optionally, navigate to a results page here
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: Colors.blueAccent,
                                content: Center(
                                  child: Text(
                                    'Selected: $suggestion',
                                    style: TextStyle(fontSize: 17),
                                  ),
                                ),
                                duration: const Duration(seconds: 1),
                              ),
                              snackBarAnimationStyle: AnimationStyle(
                                curve: Curves.bounceInOut,
                                reverseCurve: Curves.bounceInOut,
                                duration: const Duration(seconds: 1),
                              ),
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
