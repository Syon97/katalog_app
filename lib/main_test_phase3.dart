import 'package:flutter/material.dart';
import 'core/utils/api_service.dart';
import 'core/theme/app_theme.dart';
import 'features/catalog/data/datasources/product_remote_datasource.dart';
import 'features/catalog/data/dto/product_dto.dart';

/// ─────────────────────────────────────────────
/// PHASE 3 TEST APP
/// Tests the data layer without BLoC or domain layer
/// ─────────────────────────────────────────────

void main() {
  runApp(const Phase3TestApp());
}

class Phase3TestApp extends StatelessWidget {
  const Phase3TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phase 3 Test',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DataLayerTestPage(),
    );
  }
}

class DataLayerTestPage extends StatefulWidget {
  const DataLayerTestPage({super.key});

  @override
  State<DataLayerTestPage> createState() => _DataLayerTestPageState();
}

class _DataLayerTestPageState extends State<DataLayerTestPage> {
  late final ProductRemoteDataSource _dataSource;
  
  String _status = 'Ready to test';
  List<ProductDto> _products = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final apiService = ApiService();
    _dataSource = ProductRemoteDataSourceImpl(apiService);
  }

  Future<void> _testGetProducts() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching products...';
    });

    try {
      final result = await _dataSource.getProducts(
        page: 1,
        pageSize: 10,
      );
      
      setState(() {
        _products = result.items;
        _status = '✅ Success! Loaded ${result.items.length} products\n'
            'Total: ${result.total}, Page: ${result.page}/${result.totalPages}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testGetProductDetail() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching product #1 detail...';
    });

    try {
      final product = await _dataSource.getProductById(1);
      
      setState(() {
        _status = '✅ Success! Product: ${product.name}\n'
            'Reviews: ${product.reviews.length}\n'
            'Weight: ${product.weight}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testSearch() async {
    setState(() {
      _isLoading = true;
      _status = 'Searching for "iphone"...';
    });

    try {
      final result = await _dataSource.searchProducts(
        query: 'iphone',
        page: 1,
        pageSize: 5,
      );
      
      setState(() {
        _products = result.items;
        _status = '✅ Success! Found ${result.total} products\n'
            'Showing ${result.items.length} results';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _testCategories() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching categories...';
    });

    try {
      final categories = await _dataSource.getCategories();
      
      setState(() {
        _status = '✅ Success! Loaded ${categories.length} categories\n'
            'First 3: ${categories.take(3).map((c) => c.name).join(", ")}';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _status = '❌ Error: $e';
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phase 3 — Data Layer Test'),
      ),
      body: Column(
        children: [
          // Status card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Status',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (_isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else
                  Text(_status),
              ],
            ),
          ),

          // Test buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ElevatedButton(
                  onPressed: _isLoading ? null : _testGetProducts,
                  child: const Text('Test: Get Products'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testGetProductDetail,
                  child: const Text('Test: Get Product Detail (#1)'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testSearch,
                  child: const Text('Test: Search "iphone"'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testCategories,
                  child: const Text('Test: Get Categories'),
                ),
              ],
            ),
          ),

          // Products list
          if (_products.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Products:',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text('\$${product.price.toStringAsFixed(2)}'),
                    trailing: Text('⭐ ${product.rating}'),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}