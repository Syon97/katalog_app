import 'package:flutter/material.dart';
import 'package:katalog_app/features/catalog/domain/repositories/product_repository_impl.dart';
import 'core/utils/api_service.dart';
import 'core/theme/app_theme.dart';
import 'features/catalog/data/datasources/product_remote_datasource.dart';
// import 'features/catalog/data/repositories/product_repository_impl.dart';
import 'features/catalog/domain/usecases/get_products.dart';
import 'features/catalog/domain/usecases/get_product_detail.dart';
import 'features/catalog/domain/usecases/search_products.dart';
import 'features/catalog/domain/usecases/get_categories.dart';
import 'features/catalog/domain/models/product.dart';

/// ─────────────────────────────────────────────
/// PHASE 4 TEST APP
/// Tests the complete data → domain flow
/// ─────────────────────────────────────────────

void main() {
  runApp(const Phase4TestApp());
}

class Phase4TestApp extends StatelessWidget {
  const Phase4TestApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Phase 4 Test',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      home: const DomainLayerTestPage(),
    );
  }
}

class DomainLayerTestPage extends StatefulWidget {
  const DomainLayerTestPage({super.key});

  @override
  State<DomainLayerTestPage> createState() => _DomainLayerTestPageState();
}

class _DomainLayerTestPageState extends State<DomainLayerTestPage> {
  late final GetProducts _getProducts;
  late final GetProductDetail _getProductDetail;
  late final SearchProducts _searchProducts;
  late final GetCategories _getCategories;

  String _status = 'Ready to test';
  List<Product> _products = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    
    // Wire up the dependencies (manual DI for testing)
    final apiService = ApiService();
    final remoteDataSource = ProductRemoteDataSourceImpl(apiService);
    final repository = ProductRepositoryImpl(remoteDataSource);
    
    // Create use cases
    _getProducts = GetProducts(repository);
    _getProductDetail = GetProductDetail(repository);
    _searchProducts = SearchProducts(repository);
    _getCategories = GetCategories(repository);
  }

  Future<void> _testGetProducts() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching products via UseCase...';
    });

    final result = await _getProducts(page: 1, pageSize: 10);

    result.fold(
      (failure) {
        setState(() {
          _status = '❌ Failure: ${failure.message}';
          _isLoading = false;
        });
      },
      (paginatedResult) {
        setState(() {
          _products = paginatedResult.items;
          _status = '✅ Success! Loaded ${paginatedResult.items.length} products\n'
              'Total: ${paginatedResult.total}\n'
              'Range: ${paginatedResult.rangeDisplay}\n'
              'First product has ${paginatedResult.items.first.fullStars} stars';
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _testGetProductDetail() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching product detail...';
    });

    final result = await _getProductDetail(1);

    result.fold(
      (failure) {
        setState(() {
          _status = '❌ Failure: ${failure.message}';
          _isLoading = false;
        });
      },
      (product) {
        setState(() {
          _status = '✅ Success! Product: ${product.name}\n'
              'Reviews: ${product.reviews.length}\n'
              'Stock Status: ${product.stockStatus.displayText}\n'
              'Is on sale: ${product.isOnSale}\n'
              'Discount amount: \$${product.discountAmount.toStringAsFixed(2)}';
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _testSearch() async {
    setState(() {
      _isLoading = true;
      _status = 'Searching for "iphone"...';
    });

    final result = await _searchProducts(
      query: 'iphone',
      page: 1,
      pageSize: 5,
    );

    result.fold(
      (failure) {
        setState(() {
          _status = '❌ Failure: ${failure.message}';
          _isLoading = false;
        });
      },
      (paginatedResult) {
        setState(() {
          _products = paginatedResult.items;
          _status = '✅ Success! Found ${paginatedResult.total} products\n'
              'Showing: ${paginatedResult.rangeDisplay}';
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _testCategories() async {
    setState(() {
      _isLoading = true;
      _status = 'Fetching categories...';
    });

    final result = await _getCategories();

    result.fold(
      (failure) {
        setState(() {
          _status = '❌ Failure: ${failure.message}';
          _isLoading = false;
        });
      },
      (categories) {
        setState(() {
          _status = '✅ Success! Loaded ${categories.length} categories\n'
              'First 3: ${categories.take(3).map((c) => c.name).join(", ")}\n'
              'Total products: ${categories.fold(0, (sum, c) => sum + c.productCount)}';
          _isLoading = false;
        });
      },
    );
  }

  Future<void> _testValidation() async {
    setState(() {
      _isLoading = true;
      _status = 'Testing validation (page = -1)...';
    });

    final result = await _getProducts(page: -1, pageSize: 20);

    result.fold(
      (failure) {
        setState(() {
          _status = '✅ Validation works! Caught: ${failure.message}';
          _isLoading = false;
        });
      },
      (products) {
        setState(() {
          _status = '❌ Validation failed - should have rejected page = -1';
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Phase 4 — Domain Layer Test'),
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
                Text('Status', style: Theme.of(context).textTheme.titleMedium),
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
                  child: const Text('Test: GetProducts UseCase'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testGetProductDetail,
                  child: const Text('Test: GetProductDetail UseCase'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testSearch,
                  child: const Text('Test: SearchProducts UseCase'),
                ),
                const SizedBox(height: 8),
                ElevatedButton(
                  onPressed: _isLoading ? null : _testCategories,
                  child: const Text('Test: GetCategories UseCase'),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: _isLoading ? null : _testValidation,
                  child: const Text('Test: Validation (should fail)'),
                ),
              ],
            ),
          ),

          // Products list
          if (_products.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Products:', style: Theme.of(context).textTheme.titleMedium),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _products.length,
                itemBuilder: (context, index) {
                  final product = _products[index];
                  return ListTile(
                    title: Text(product.name),
                    subtitle: Text(
                      '\$${product.price.toStringAsFixed(2)} • '
                      '${product.stockStatus.displayText}',
                    ),
                    trailing: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('⭐ ${product.rating}'),
                        if (product.isOnSale)
                          Text(
                            'Save \$${product.discountAmount.toStringAsFixed(2)}',
                            style: const TextStyle(color: Colors.green, fontSize: 11),
                          ),
                      ],
                    ),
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