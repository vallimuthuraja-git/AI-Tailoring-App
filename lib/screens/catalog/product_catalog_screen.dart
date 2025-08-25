import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/product.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../utils/theme_constants.dart';
import 'product_edit_screen.dart';

// Using beautiful theme-level opacity extensions
// No more deprecated withValues(alpha:) calls - everything uses withValues() internally
// ignore_for_file: deprecated_member_use

class ProductCatalogScreen extends StatefulWidget {
  const ProductCatalogScreen({super.key});

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 6, vsync: this);

    // Load products when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadProducts();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _loadProducts() async {
    final productProvider = Provider.of<ProductProvider>(context, listen: false);
    await productProvider.loadProducts();

    // If no products exist, load demo data
    if (productProvider.products.isEmpty) {
      await productProvider.loadDemoData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer3<ProductProvider, AuthProvider, ThemeProvider>(
      builder: (context, productProvider, authProvider, themeProvider, child) {
        final isShopOwner = authProvider.isShopOwnerOrAdmin;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
            elevation: 0,
            iconTheme: IconThemeData(
              color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
            ),
            actions: [
              if (isShopOwner) ...[
                IconButton(
                  icon: Icon(
                    Icons.add,
                    color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                  ),
                  onPressed: () => _showAddProductDialog(context),
                ),
              ],
              IconButton(
                icon: Icon(
                  Icons.filter_list,
                  color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                ),
                onPressed: () => _showFilterBottomSheet(context),
              ),
            ],
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(100),
              child: Column(
                children: [
                  // Enhanced Search Bar - Centered and 45% width
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width * 0.45,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).o10,
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: TextField(
                          controller: _searchController,
                          style: TextStyle(
                            color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                          decoration: InputDecoration(
                            hintText: 'Search products, categories...',
                            prefixIcon: Container(
                              padding: const EdgeInsets.all(12),
                              child: Icon(
                                Icons.search_rounded,
                                color: themeProvider.isDarkMode
                                    ? DarkAppColors.onSurface.o60
                                    : AppColors.onSurface.o60,
                                size: 20,
                              ),
                            ),
                            suffixIcon: _searchController.text.isNotEmpty
                                ? IconButton(
                                    onPressed: () {
                                      _searchController.clear();
                                      productProvider.searchProducts('');
                                    },
                                    icon: Icon(
                                      Icons.clear_rounded,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.onSurface.withValues(alpha: 0.6)
                                          : AppColors.onSurface.withValues(alpha: 0.6),
                                      size: 18,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                  )
                                : IconButton(
                                    onPressed: () {
                                      // Show search suggestions or filters
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Advanced search features coming soon!'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    icon: Icon(
                                      Icons.tune_rounded,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.onSurface.withValues(alpha: 0.6)
                                          : AppColors.onSurface.withValues(alpha: 0.6),
                                      size: 18,
                                    ),
                                    padding: const EdgeInsets.all(12),
                                  ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: themeProvider.isDarkMode
                                    ? DarkAppColors.onSurface.withValues(alpha: 0.1)
                                    : AppColors.onSurface.withValues(alpha: 0.1),
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide(
                                color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                                width: 2,
                              ),
                            ),
                            filled: true,
                            fillColor: themeProvider.isDarkMode
                                ? DarkAppColors.surface.withValues(alpha: 0.9)
                                : AppColors.surface.withValues(alpha: 0.9),
                            hintStyle: TextStyle(
                              color: themeProvider.isDarkMode
                                  ? DarkAppColors.onSurface.withValues(alpha: 0.5)
                                  : AppColors.onSurface.withValues(alpha: 0.5),
                              fontSize: 14,
                            ),
                            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          onChanged: (value) => productProvider.searchProducts(value),
                          onSubmitted: (value) {
                            if (value.isNotEmpty) {
                              // Add to recent searches (could be implemented later)
                              debugPrint('Search submitted: $value');
                            }
                          },
                        ),
                      ),
                    ),
                  ),

                  // Enhanced Category Tabs
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      color: themeProvider.isDarkMode
                          ? DarkAppColors.surface.withValues(alpha: 0.8)
                          : AppColors.surface.withValues(alpha: 0.8),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: themeProvider.isDarkMode
                            ? DarkAppColors.onSurface.withValues(alpha: 0.1)
                            : AppColors.onSurface.withValues(alpha: 0.1),
                      ),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      isScrollable: true,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      indicator: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                            (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.8),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      indicatorSize: TabBarIndicatorSize.tab,
                      labelColor: Colors.white,
                        unselectedLabelColor: themeProvider.isDarkMode
                          ? DarkAppColors.onSurface.withValues(alpha: 0.7)
                          : AppColors.onSurface.withValues(alpha: 0.7),
                      labelStyle: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                      ),
                      tabs: [
                        _buildCategoryTab('All', Icons.apps),
                        _buildCategoryTab('Men\'s Wear', Icons.person),
                        _buildCategoryTab('Women\'s Wear', Icons.person_2),
                        _buildCategoryTab('Kids Wear', Icons.child_care),
                        _buildCategoryTab('Formal Wear', Icons.business_center),
                        _buildCategoryTab('Alterations', Icons.content_cut),
                      ],
                      onTap: (index) {
                        ProductCategory? category;
                        switch (index) {
                          case 1:
                            category = ProductCategory.mensWear;
                            break;
                          case 2:
                            category = ProductCategory.womensWear;
                            break;
                          case 3:
                            category = ProductCategory.kidsWear;
                            break;
                          case 4:
                            category = ProductCategory.formalWear;
                            break;
                          case 5:
                            category = ProductCategory.alterations;
                            break;
                          default:
                            category = null;
                        }
                        productProvider.filterByCategory(category);
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          body: LayoutBuilder(
            builder: (context, constraints) {
              // Check if screen is wide (desktop/tablet)
              final isWideScreen = constraints.maxWidth >= 800;

              if (isWideScreen) {
                // Wide screen layout with enhanced left sidebar
                return Row(
                  children: [
                    // Enhanced Left sidebar for filters and stats
                    Container(
                      width: 280,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
                            (themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface).withValues(alpha: 0.95),
                          ],
                        ),
                        border: Border(
                          right: BorderSide(
                            color: themeProvider.isDarkMode
                                ? DarkAppColors.onSurface.withValues(alpha: 0.1)
                                : AppColors.onSurface.withValues(alpha: 0.1),
                            width: 1,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha:0.05),
                            blurRadius: 8,
                            offset: const Offset(2, 0),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Header with icon
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.1),
                                        (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.05),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.filter_list_rounded,
                                    color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  'Discover Products',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),

                            // Quick stats
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha:0.08),
                                    (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha:0.04),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.2),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Quick Stats',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  _buildStatItem(
                                    icon: Icons.inventory_2,
                                    label: '${productProvider.products.length} Products',
                                    themeProvider: themeProvider,
                                  ),
                                  const SizedBox(height: 8),
                                  _buildStatItem(
                                    icon: Icons.category,
                                    label: '${ProductCategory.values.length} Categories',
                                    themeProvider: themeProvider,
                                  ),
                                  const SizedBox(height: 8),
                                  _buildStatItem(
                                    icon: Icons.search,
                                    label: _searchController.text.isEmpty ? 'Ready to search' : 'Searching...',
                                    themeProvider: themeProvider,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),

                            // Enhanced filter button
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () => _showFilterBottomSheet(context),
                                icon: const Icon(Icons.filter_alt_rounded, size: 20),
                                label: const Text('Advanced Filters'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                                  foregroundColor: themeProvider.isDarkMode ? DarkAppColors.onPrimary : AppColors.onPrimary,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 2,
                                  shadowColor: (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha:0.3),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),

                            // Quick actions
                            Text(
                              'Quick Actions',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 12),
                            _buildQuickAction(
                              icon: Icons.refresh,
                              label: 'Clear Filters',
                              onTap: () {
                                _searchController.clear();
                                _tabController.animateTo(0);
                                productProvider.filterByCategory(null);
                                productProvider.searchProducts('');
                              },
                              themeProvider: themeProvider,
                            ),
                            const SizedBox(height: 8),
                            _buildQuickAction(
                              icon: Icons.favorite_border,
                              label: 'View Favorites',
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Favorites feature coming soon!')),
                                );
                              },
                              themeProvider: themeProvider,
                            ),
                            const SizedBox(height: 8),
                            _buildQuickAction(
                              icon: Icons.history,
                              label: 'Recent Searches',
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(content: Text('Search history coming soon!')),
                                );
                              },
                              themeProvider: themeProvider,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Main content area
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: productProvider.isLoading
                            ? const Center(child: CircularProgressIndicator())
                            : productProvider.products.isEmpty
                                ? _buildEmptyState()
                                : _buildProductGrid(productProvider),
                      ),
                    ),
                  ],
                );
              } else {
                // Mobile layout - use existing layout
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: productProvider.isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : productProvider.products.isEmpty
                          ? _buildEmptyState()
                          : _buildProductGrid(productProvider),
                );
              }
            },
          ),
          floatingActionButton: isShopOwner
              ? FloatingActionButton.extended(
                  onPressed: () => _showAddProductDialog(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Product'),
                  backgroundColor: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                  foregroundColor: themeProvider.isDarkMode ? DarkAppColors.onPrimary : AppColors.onPrimary,
                )
              : null,
        );
      },
    );
  }

  Widget _buildCategoryTab(String text, IconData icon) {
    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16),
          const SizedBox(width: 6),
          Text(text, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required IconData icon,
    required String label,
    required ThemeProvider themeProvider,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: themeProvider.isDarkMode
              ? DarkAppColors.primary.withValues(alpha:0.7)
              : AppColors.primary.withValues(alpha:0.7),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: themeProvider.isDarkMode
                  ? DarkAppColors.onSurface.withValues(alpha:0.8)
                  : AppColors.onSurface.withValues(alpha:0.8),
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickAction({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    required ThemeProvider themeProvider,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: themeProvider.isDarkMode
              ? DarkAppColors.surface.withValues(alpha:0.5)
              : AppColors.surface.withValues(alpha:0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: themeProvider.isDarkMode
                ? DarkAppColors.onSurface.withValues(alpha:0.1)
                : AppColors.onSurface.withValues(alpha:0.1),
          ),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 16,
              color: themeProvider.isDarkMode
                  ? DarkAppColors.primary
                  : AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: themeProvider.isDarkMode
                      ? DarkAppColors.onSurface
                      : AppColors.onSurface,
                ),
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 12,
              color: themeProvider.isDarkMode
                  ? DarkAppColors.onSurface.withValues(alpha:0.5)
                  : AppColors.onSurface.withValues(alpha:0.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Center(
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.1),
                    (themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary).withValues(alpha: 0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.inventory_2_outlined,
                size: 64,
                color: themeProvider.isDarkMode
                    ? DarkAppColors.primary.withValues(alpha:0.7)
                    : AppColors.primary.withValues(alpha:0.7),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'No Products Found',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Try adjusting your search or filter criteria',
              style: TextStyle(
                fontSize: 16,
                color: themeProvider.isDarkMode
                    ? DarkAppColors.onSurface.withValues(alpha:0.7)
                    : AppColors.onSurface.withValues(alpha:0.7),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                _searchController.clear();
                _tabController.animateTo(0);
                Provider.of<ProductProvider>(context, listen: false).filterByCategory(null);
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Show All Products'),
              style: ElevatedButton.styleFrom(
                backgroundColor: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                foregroundColor: themeProvider.isDarkMode ? DarkAppColors.onPrimary : AppColors.onPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProductGrid(ProductProvider productProvider) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid configuration
        int crossAxisCount;
        double childAspectRatio;
        double crossAxisSpacing;
        double mainAxisSpacing;

        // Since we have a sidebar on wide screens, adjust the grid accordingly
        final availableWidth = constraints.maxWidth;

        if (availableWidth >= 1200) {
          // Wide screen with sidebar - use more columns since we have more space
          crossAxisCount = 5;
          childAspectRatio = 0.7;
          crossAxisSpacing = 16;
          mainAxisSpacing = 16;
        } else if (availableWidth >= 1000) {
          // Wide screen with sidebar
          crossAxisCount = 4;
          childAspectRatio = 0.75;
          crossAxisSpacing = 14;
          mainAxisSpacing = 14;
        } else if (availableWidth >= 800) {
          // Wide screen with sidebar
          crossAxisCount = 3;
          childAspectRatio = 0.8;
          crossAxisSpacing = 12;
          mainAxisSpacing = 12;
        } else if (availableWidth >= 600) {
          // Tablet without sidebar
          crossAxisCount = 3;
          childAspectRatio = 0.75;
          crossAxisSpacing = 12;
          mainAxisSpacing = 12;
        } else {
          // Mobile without sidebar
          crossAxisCount = 2;
          childAspectRatio = 0.85;
          crossAxisSpacing = 10;
          mainAxisSpacing = 10;
        }

        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: crossAxisSpacing,
            mainAxisSpacing: mainAxisSpacing,
            childAspectRatio: childAspectRatio,
          ),
          itemCount: productProvider.products.length,
          itemBuilder: (context, index) {
            final product = productProvider.products[index];
            return _CompactProductCard(product: product);
          },
        );
      },
    );
  }

  void _showFilterBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _showAddProductDialog(BuildContext context) {
    // Navigate to add product screen
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ProductEditScreen(),
      ),
    );
  }
}

class _CompactProductCard extends StatefulWidget {
  final Product product;

  const _CompactProductCard({required this.product});

  @override
  State<_CompactProductCard> createState() => _CompactProductCardState();
}

class _CompactProductCardState extends State<_CompactProductCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onHover(bool isHovered) {
    setState(() {
      _isHovered = isHovered;
    });
    if (isHovered) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final authProvider = Provider.of<AuthProvider>(context);
    final isShopOwner = authProvider.isShopOwnerOrAdmin;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: AnimatedBuilder(
        animation: _animationController,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: GestureDetector(
              onTap: () => _showProductDetails(context, widget.product),
              child: Container(
                decoration: BoxDecoration(
                  color: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isHovered
                        ? (themeProvider.isDarkMode
                            ? DarkAppColors.primary.withValues(alpha:0.3)
                            : AppColors.primary.withValues(alpha:0.3))
                        : (themeProvider.isDarkMode
                            ? DarkAppColors.onSurface.withValues(alpha:0.08)
                            : AppColors.onSurface.withValues(alpha:0.08)),
                    width: _isHovered ? 2 : 1,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _isHovered
                          ? (themeProvider.isDarkMode
                              ? DarkAppColors.primary.withValues(alpha:0.1)
                              : AppColors.primary.withValues(alpha:0.1))
                          : (themeProvider.isDarkMode
                              ? DarkAppColors.onSurface.withValues(alpha:0.04)
                              : AppColors.onSurface.withValues(alpha:0.04)),
                      blurRadius: _isHovered ? 12 : 8,
                      offset: Offset(0, _isHovered ? 4 : 2),
                      spreadRadius: _isHovered ? 1 : 0,
                    ),
                  ],
                  gradient: _isHovered
                      ? LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            (themeProvider.isDarkMode
                                ? DarkAppColors.surface
                                : AppColors.surface).withValues(alpha:0.95),
                            (themeProvider.isDarkMode
                                ? DarkAppColors.surface
                                : AppColors.surface),
                          ],
                        )
                      : null,
                ),
                child: Stack(
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Product Image Section
                        Stack(
                          children: [
                            Container(
                              height: 150,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                color: themeProvider.isDarkMode
                                    ? DarkAppColors.surface
                                    : AppColors.background,
                              ),
                              child: widget.product.imageUrls.isNotEmpty
                                  ? Hero(
                                      tag: 'product_${widget.product.id}',
                                      child: ClipRRect(
                                        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                        child: Image.network(
                                          widget.product.imageUrls.first,
                                          fit: BoxFit.cover,
                                          width: double.infinity,
                                          height: 150,
                                          loadingBuilder: (context, child, loadingProgress) {
                                            if (loadingProgress == null) return child;
                                            return Container(
                                              color: themeProvider.isDarkMode
                                                  ? DarkAppColors.surface
                                                  : AppColors.background,
                                              child: Center(
                                                child: CircularProgressIndicator(
                                                  strokeWidth: 2,
                                                  valueColor: AlwaysStoppedAnimation<Color>(
                                                    themeProvider.isDarkMode
                                                        ? DarkAppColors.primary
                                                        : AppColors.primary,
                                                  ),
                                                ),
                                              ),
                                            );
                                          },
                                          errorBuilder: (context, error, stackTrace) {
                                            return Container(
                                              color: themeProvider.isDarkMode
                                                  ? DarkAppColors.surface
                                                  : AppColors.background,
                                              child: Icon(
                                                Icons.inventory_2,
                                                size: 40,
                              color: themeProvider.isDarkMode
                                  ? DarkAppColors.onSurface.withValues(alpha: 0.3)
                                  : AppColors.onSurface.withValues(alpha: 0.3),
                                              ),
                                            );
                                          },
                                        ),
                                      ),
                                    )
                                  : Container(
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.surface
                                          : AppColors.background,
                                      child: Icon(
                                        Icons.inventory_2,
                                        size: 40,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.onSurface.withValues(alpha: 0.3)
                                          : AppColors.onSurface.withValues(alpha: 0.3),
                                      ),
                                    ),
                            ),

                            // Out of stock overlay
                            if (!widget.product.isActive)
                              Container(
                                height: 150,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha:0.6),
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                                ),
                                child: const Center(
                                  child: Text(
                                    'Out of Stock',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),

                            // Category badge and image count
                            Positioned(
                              top: 10,
                              left: 10,
                              right: 10,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  // Category badge with icon
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          _getCategoryColor(widget.product.category, themeProvider).withValues(alpha: 0.9),
                                          _getCategoryColor(widget.product.category, themeProvider).withValues(alpha: 0.7),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: _getCategoryColor(widget.product.category, themeProvider).withValues(alpha:0.3),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          _getCategoryIcon(widget.product.category),
                                          size: 10,
                                          color: Colors.white,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          widget.product.categoryName.length > 10
                                              ? '${widget.product.categoryName.substring(0, 10)}...'
                                              : widget.product.categoryName,
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Image count indicator
                                  if (widget.product.imageUrls.length > 1)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withValues(alpha:0.7),
                                        borderRadius: BorderRadius.circular(10),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withValues(alpha:0.2),
                                            blurRadius: 4,
                                            offset: const Offset(0, 2),
                                          ),
                                        ],
                                      ),
                                      child: Row(
                                        children: [
                                          const Icon(
                                            Icons.photo_library,
                                            size: 11,
                                            color: Colors.white,
                                          ),
                                          const SizedBox(width: 4),
                                          Text(
                                            '${widget.product.imageUrls.length}',
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 9,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                ],
                              ),
                            ),

                            // Edit button for shop owners
                            if (isShopOwner)
                              Positioned(
                                top: 10,
                                right: 10,
                                child: GestureDetector(
                                  onTap: () => _navigateToEditProduct(context, widget.product),
                                  child: Container(
                                    padding: const EdgeInsets.all(8),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          Colors.white.withValues(alpha:0.95),
                                          Colors.white.withValues(alpha:0.9),
                                        ],
                                      ),
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withValues(alpha:0.15),
                                          blurRadius: 6,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.edit,
                                      size: 16,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.primary
                                          : AppColors.primary,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),

                        // Product Details Section
                        Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Product Name
                              Text(
                                widget.product.name,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: themeProvider.isDarkMode
                                      ? DarkAppColors.onSurface
                                      : AppColors.onSurface,
                                  height: 1.3,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),

                              const SizedBox(height: 10),

                              // Price and rating row
                              Row(
                                children: [
                                  // Price with enhanced styling
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          (themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary).withValues(alpha:0.1),
                                          (themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary).withValues(alpha:0.05),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: (themeProvider.isDarkMode
                                            ? DarkAppColors.primary
                                            : AppColors.primary).withValues(alpha:0.2),
                                        width: 1,
                                      ),
                                    ),
                                    child: Text(
                                      '₹${widget.product.basePrice.toStringAsFixed(0)}',
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: themeProvider.isDarkMode
                                            ? DarkAppColors.primary
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),

                                  const Spacer(),

                                  // Rating with enhanced design
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: Colors.amber.shade50,
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: Colors.amber.shade200,
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.star,
                                          size: 12,
                                          color: Colors.amber.shade600,
                                        ),
                                        const SizedBox(width: 3),
                                        Text(
                                          '4.5',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.amber.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  // Sizes count with enhanced styling
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          (themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary).withValues(alpha:0.15),
                                          (themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary).withValues(alpha:0.08),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(6),
                                      border: Border.all(
                                        color: (themeProvider.isDarkMode
                                            ? DarkAppColors.primary
                                            : AppColors.primary).withValues(alpha:0.3),
                                        width: 1,
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          Icons.straighten,
                                          size: 10,
                                          color: themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary,
                                        ),
                                        const SizedBox(width: 2),
                                        Text(
                                          '${widget.product.availableSizes.length}',
                                          style: TextStyle(
                                            fontSize: 9,
                                            fontWeight: FontWeight.w700,
                                            color: themeProvider.isDarkMode
                                                ? DarkAppColors.primary
                                                : AppColors.primary,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Hover overlay with quick actions
                    if (_isHovered)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha:0.02),
                              ],
                            ),
                          ),
                          child: Align(
                            alignment: Alignment.bottomRight,
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      // Add to favorites
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Added to favorites!')),
                                      );
                                    },
                                    icon: const Icon(Icons.favorite_border),
                                    iconSize: 18,
                                    color: Colors.red.shade400,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha:0.9),
                                      padding: const EdgeInsets.all(6),
                                    ),
                                  ),
                                  const SizedBox(width: 4),
                                  IconButton(
                                    onPressed: () {
                                      // Share product
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Share link copied!')),
                                      );
                                    },
                                    icon: const Icon(Icons.share),
                                    iconSize: 18,
                                    color: themeProvider.isDarkMode
                                        ? DarkAppColors.primary
                                        : AppColors.primary,
                                    style: IconButton.styleFrom(
                                      backgroundColor: Colors.white.withValues(alpha:0.9),
                                      padding: const EdgeInsets.all(6),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getCategoryIcon(ProductCategory category) {
    switch (category) {
      case ProductCategory.mensWear:
        return Icons.person;
      case ProductCategory.womensWear:
        return Icons.person_2;
      case ProductCategory.kidsWear:
        return Icons.child_care;
      case ProductCategory.formalWear:
        return Icons.business_center;
      case ProductCategory.casualWear:
        return Icons.beach_access;
      case ProductCategory.traditionalWear:
        return Icons.celebration;
      case ProductCategory.alterations:
        return Icons.content_cut;
      case ProductCategory.customDesign:
        return Icons.design_services;
    }
  }

  Color _getCategoryColor(ProductCategory category, ThemeProvider themeProvider) {
    final isDark = themeProvider.isDarkMode;

    switch (category) {
      case ProductCategory.mensWear:
        return isDark ? Colors.blue.shade400 : Colors.blue.shade600;
      case ProductCategory.womensWear:
        return isDark ? Colors.pink.shade400 : Colors.pink.shade600;
      case ProductCategory.kidsWear:
        return isDark ? Colors.orange.shade400 : Colors.orange.shade600;
      case ProductCategory.formalWear:
        return isDark ? Colors.purple.shade400 : Colors.purple.shade600;
      case ProductCategory.casualWear:
        return isDark ? Colors.green.shade400 : Colors.green.shade600;
      case ProductCategory.traditionalWear:
        return isDark ? Colors.indigo.shade400 : Colors.indigo.shade600;
      case ProductCategory.alterations:
        return isDark ? Colors.teal.shade400 : Colors.teal.shade600;
      case ProductCategory.customDesign:
        return isDark ? Colors.red.shade400 : Colors.red.shade600;
    }
  }

  void _showProductDetails(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductDetailsScreen(product: product),
      ),
    );
  }

  void _navigateToEditProduct(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditScreen(product: product),
      ),
    );
  }
}

class FilterBottomSheet extends StatefulWidget {
  const FilterBottomSheet({super.key});

  @override
  State<FilterBottomSheet> createState() => _FilterBottomSheetState();
}

class _FilterBottomSheetState extends State<FilterBottomSheet> {
  RangeValues _priceRange = const RangeValues(0, 10000);
  ProductCategory? _selectedCategory;
  String _selectedSort = 'name';
  bool _isApplyingFilters = false;

  void _applyFilters(BuildContext context) async {
    setState(() {
      _isApplyingFilters = true;
    });

    try {
      // Get the ProductProvider instance
      final productProvider = Provider.of<ProductProvider>(context, listen: false);

      // Apply filters using the ProductProvider methods
      productProvider.filterByCategory(_selectedCategory);
      productProvider.filterByPriceRange((_priceRange.start != 0 || _priceRange.end != 10000)
          ? _priceRange
          : null);
      productProvider.sortProducts(_selectedSort);

      // Close the bottom sheet
      Navigator.pop(context);

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Filters applied successfully!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error applying filters: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      setState(() {
        _isApplyingFilters = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filter Products',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 20),

            // Price Range
            const Text(
              'Price Range',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            RangeSlider(
              values: _priceRange,
              min: 0,
              max: 10000,
              divisions: 20,
              labels: RangeLabels(
                '₹${_priceRange.start.toInt()}',
                '₹${_priceRange.end.toInt()}',
              ),
              onChanged: (values) {
                setState(() {
                  _priceRange = values;
                });
              },
            ),

            const SizedBox(height: 20),

            // Category Filter
            const Text(
              'Category',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ProductCategory.values.map((category) {
                return FilterChip(
                  label: Text(category.toString().split('.').last),
                  selected: _selectedCategory == category,
                  onSelected: (selected) {
                    setState(() {
                      _selectedCategory = selected ? category : null;
                    });
                  },
                );
              }).toList(),
            ),

            const SizedBox(height: 20),

            // Sort Options
            const Text(
              'Sort By',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Column(
              children: [
                RadioListTile<String>(
                  title: const Text('Name (A-Z)'),
                  value: 'name',
                  groupValue: _selectedSort,
                  onChanged: (value) => setState(() => _selectedSort = value!),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<String>(
                  title: const Text('Price (Low to High)'),
                  value: 'price_asc',
                  groupValue: _selectedSort,
                  onChanged: (value) => setState(() => _selectedSort = value!),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                RadioListTile<String>(
                  title: const Text('Price (High to Low)'),
                  value: 'price_desc',
                  groupValue: _selectedSort,
                  onChanged: (value) => setState(() => _selectedSort = value!),
                  dense: true,
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Apply Filters Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _isApplyingFilters ? null : () => _applyFilters(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: _isApplyingFilters
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text(
                        'Apply Filters',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
     final themeProvider = Provider.of<ThemeProvider>(context);
     final authProvider = Provider.of<AuthProvider>(context);
     final isShopOwner = authProvider.isShopOwnerOrAdmin;

     return Scaffold(
       appBar: AppBar(
         title: Text(product.name),
         backgroundColor: themeProvider.isDarkMode ? DarkAppColors.surface : AppColors.surface,
         elevation: 0,
         iconTheme: IconThemeData(
           color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
         ),
         titleTextStyle: TextStyle(
           color: themeProvider.isDarkMode ? DarkAppColors.onSurface : AppColors.onSurface,
           fontSize: 18,
           fontWeight: FontWeight.w600,
         ),
        actions: [
          if (isShopOwner)
            IconButton(
              icon: const Icon(Icons.edit),
              onPressed: () => _editProductFromDetails(context, product),
            ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () {
              // Share product
            },
          ),
          IconButton(
            icon: const Icon(Icons.favorite_border),
            onPressed: () {
              // Add to favorites
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Product Images
            SizedBox(
              height: 320,
              child: product.imageUrls.isNotEmpty
                  ? Stack(
                      children: [
                        PageView.builder(
                          itemCount: product.imageUrls.length,
                          itemBuilder: (context, index) {
                            return Hero(
                              tag: 'product_${product.id}_$index',
                              child: Image.network(
                                product.imageUrls[index],
                                fit: BoxFit.cover,
                                loadingBuilder: (context, child, loadingProgress) {
                                  if (loadingProgress == null) return child;
                                  return Container(
                                    color: themeProvider.isDarkMode
                                        ? DarkAppColors.surface
                                        : AppColors.background,
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        value: loadingProgress.expectedTotalBytes != null
                                            ? loadingProgress.cumulativeBytesLoaded / loadingProgress.expectedTotalBytes!
                                            : null,
                                        strokeWidth: 2,
                                        valueColor: AlwaysStoppedAnimation<Color>(
                                          themeProvider.isDarkMode
                                              ? DarkAppColors.primary
                                              : AppColors.primary,
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                errorBuilder: (context, error, stack) => Container(
                                  color: themeProvider.isDarkMode
                                      ? DarkAppColors.surface
                                      : AppColors.background,
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.broken_image,
                                        size: 48,
                                        color: themeProvider.isDarkMode
                                            ? DarkAppColors.onSurface.withValues(alpha:0.5)
                                            : AppColors.onSurface.withValues(alpha:0.5),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        'Failed to load image',
                                        style: TextStyle(
                                          color: themeProvider.isDarkMode
                                                  ? DarkAppColors.onSurface.withValues(alpha: 0.7)
                                                  : AppColors.onSurface.withValues(alpha: 0.7),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),

                        // Image indicator
                        if (product.imageUrls.length > 1)
                          Positioned(
                            bottom: 16,
                            left: 0,
                            right: 0,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(
                                product.imageUrls.length,
                                (index) => Container(
                                  margin: const EdgeInsets.symmetric(horizontal: 4),
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white.withValues(alpha:0.8),
                                  ),
                                ),
                              ),
                            ),
                          ),

                        // Image count badge
                        Positioned(
                          top: 16,
                          right: 16,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha:0.7),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${product.imageUrls.length} image${product.imageUrls.length > 1 ? 's' : ''}',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : Container(
                      color: themeProvider.isDarkMode
                          ? DarkAppColors.surface
                          : AppColors.background,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.inventory_2,
                            size: 80,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.onSurface.withValues(alpha: 0.3)
                                          : AppColors.onSurface.withValues(alpha: 0.3),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No product images available',
                            style: TextStyle(
                              fontSize: 16,
                                      color: themeProvider.isDarkMode
                                          ? DarkAppColors.onSurface.withValues(alpha: 0.6)
                                          : AppColors.onSurface.withValues(alpha: 0.6),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),

            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Product Name and Price
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          product.name,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Text(
                        '₹${product.basePrice.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Product Description
                  Text(
                    product.description,
                    style: TextStyle(
                      fontSize: 16,
                      color: themeProvider.isDarkMode
                          ? DarkAppColors.onSurface.withValues(alpha:0.7)
                          : AppColors.onSurface.withValues(alpha:0.7),
                      height: 1.5,
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Specifications
                  Text(
                    'Specifications',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...product.specifications.entries.map((spec) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Text(
                              '${spec.key}: ',
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            Text(spec.value),
                          ],
                        ),
                      )),

                  const SizedBox(height: 20),

                  // Available Sizes
                  Text(
                    'Available Sizes',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    children: product.availableSizes.map((size) {
                      return Chip(
                        label: Text(size),
                        backgroundColor: Colors.grey.shade100,
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 20),

                  // Available Fabrics
                  Text(
                    'Available Fabrics',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: themeProvider.isDarkMode ? DarkAppColors.onBackground : AppColors.onBackground,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Wrap(
                    spacing: 8,
                    children: product.availableFabrics.map((fabric) {
                      return Chip(
                        label: Text(fabric),
                        backgroundColor: themeProvider.isDarkMode
                            ? DarkAppColors.primary.withValues(alpha:0.1)
                            : AppColors.primary.withValues(alpha:0.1),
                        labelStyle: TextStyle(
                          color: themeProvider.isDarkMode ? DarkAppColors.primary : AppColors.primary,
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 30),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            // Add to cart or place order
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Order placement coming soon!')),
                            );
                          },
                          icon: const Icon(Icons.shopping_cart),
                          label: const Text('Place Order'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade700,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton.icon(
                        onPressed: () {
                          // Contact tailor
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Chat with tailor coming soon!')),
                          );
                        },
                        icon: const Icon(Icons.chat),
                        label: const Text('Chat'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editProductFromDetails(BuildContext context, Product product) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductEditScreen(product: product),
      ),
    );
  }
}
