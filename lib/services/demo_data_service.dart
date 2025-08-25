import '../models/product.dart';
import '../models/order.dart';
import '../models/customer.dart';

class DemoDataService {
  static List<Product> getDemoProducts() {
    final now = DateTime.now();
    return [
      Product(
        id: '1',
        name: 'Custom Suit - 3 Piece',
        description: 'Complete 3-piece suit with jacket, vest, and trousers. Premium wool fabric with perfect tailoring.',
        category: ProductCategory.mensWear,
        basePrice: 15000.0,
        isActive: true,
        imageUrls: ['https://via.placeholder.com/300x300?text=3+Piece+Suit'],
        specifications: {
          'Fabric': 'Premium Wool',
          'Pieces': '3 (Jacket, Vest, Trousers)',
          'Delivery Time': '14-21 days',
          'Alterations': 'Included',
          'Measurements': 'Required'
        },
        availableSizes: ['38', '40', '42', '44', '46', '48'],
        availableFabrics: ['Wool', 'Cotton Blend', 'Polyester'],
        customizationOptions: [
          'Fabric Selection',
          'Style Options',
          'Color Choice',
          'Button Style',
          'Pocket Options'
        ],
        createdAt: now.subtract(const Duration(days: 30)),
        updatedAt: now,
      ),
      Product(
        id: '2',
        name: 'Wedding Lehenga',
        description: 'Beautiful wedding lehenga with heavy embroidery and traditional design. Perfect for special occasions.',
        category: ProductCategory.womensWear,
        basePrice: 25000.0,
        isActive: true,
        imageUrls: ['https://via.placeholder.com/300x300?text=Wedding+Lehenga'],
        specifications: {
          'Fabric': 'Heavy Silk',
          'Embroidery': 'Gold & Silver Thread',
          'Delivery Time': '21-30 days',
          'Alterations': 'Included',
          'Measurements': 'Required'
        },
        availableSizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
        availableFabrics: ['Silk', 'Satin', 'Chiffon', 'Velvet'],
        customizationOptions: [
          'Design Selection',
          'Color Choice',
          'Embroidery Style',
          'Dupatta Style',
          'Jewelry Matching'
        ],
        createdAt: now.subtract(const Duration(days: 25)),
        updatedAt: now,
      ),
      Product(
        id: '3',
        name: 'Business Shirt - Cotton',
        description: 'Professional cotton business shirt with perfect fit and comfort. Ideal for office wear.',
        category: ProductCategory.mensWear,
        basePrice: 2500.0,
        isActive: true,
        imageUrls: ['https://via.placeholder.com/300x300?text=Business+Shirt'],
        specifications: {
          'Fabric': '100% Cotton',
          'Fit': 'Slim Fit',
          'Delivery Time': '7-10 days',
          'Alterations': 'Included',
          'Care': 'Machine Washable'
        },
        availableSizes: ['38', '39', '40', '41', '42', '43', '44'],
        availableFabrics: ['Cotton', 'Cotton Blend', 'Linen'],
        customizationOptions: [
          'Collar Style',
          'Cuff Style',
          'Pocket Options',
          'Monogramming'
        ],
        createdAt: now.subtract(const Duration(days: 20)),
        updatedAt: now,
      ),
      Product(
        id: '4',
        name: 'Evening Gown - Designer',
        description: 'Elegant evening gown for parties and special events. Premium fabric with designer cuts.',
        category: ProductCategory.womensWear,
        basePrice: 18000.0,
        isActive: true,
        imageUrls: ['https://via.placeholder.com/300x300?text=Evening+Gown'],
        specifications: {
          'Fabric': 'Premium Chiffon',
          'Style': 'Designer Cut',
          'Delivery Time': '14-21 days',
          'Alterations': 'Included',
          'Occasion': 'Evening/Party'
        },
        availableSizes: ['XS', 'S', 'M', 'L', 'XL', 'XXL'],
        availableFabrics: ['Chiffon', 'Satin', 'Crepe', 'Lace'],
        customizationOptions: [
          'Length Options',
          'Sleeve Style',
          'Neck Design',
          'Color Choice'
        ],
        createdAt: now.subtract(const Duration(days: 15)),
        updatedAt: now,
      ),
      Product(
        id: '5',
        name: 'Suit Alteration Service',
        description: 'Professional suit alteration service including jacket, trousers, and vest adjustments.',
        category: ProductCategory.alterations,
        basePrice: 2000.0,
        isActive: true,
        imageUrls: ['https://via.placeholder.com/300x300?text=Suit+Alteration'],
        specifications: {
          'Service Type': 'Complete Suit Alteration',
          'Delivery Time': '3-7 days',
          'Warranty': '30 days',
          'Fitting': 'Included'
        },
        availableSizes: ['Standard Service'],
        availableFabrics: ['All Fabrics'],
        customizationOptions: [
          'Jacket Adjustments',
          'Trousers Hem',
          'Shoulder Fitting',
          'Sleeve Length'
        ],
        createdAt: now.subtract(const Duration(days: 10)),
        updatedAt: now,
      ),
    ];
  }

  static List<Customer> getDemoCustomers() {
    return [
      Customer(
        id: '1',
        name: 'Rajesh Kumar',
        email: 'rajesh@example.com',
        phone: '+91 9876543210',
        photoUrl: 'https://via.placeholder.com/100x100?text=RK',
        measurements: {
          'chest': 40.0,
          'waist': 34.0,
          'shoulder': 18.0,
          'length': 28.0,
          'inseam': 32.0,
        },
        preferences: ['Formal Wear', 'Cotton Fabrics', 'Dark Colors'],
        createdAt: DateTime.now().subtract(const Duration(days: 30)),
        updatedAt: DateTime.now(),
        totalSpent: 45000.0,
        loyaltyTier: LoyaltyTier.gold,
        isActive: true,
      ),
      Customer(
        id: '2',
        name: 'Priya Sharma',
        email: 'priya@example.com',
        phone: '+91 8765432109',
        photoUrl: 'https://via.placeholder.com/100x100?text=PS',
        measurements: {
          'bust': 36.0,
          'waist': 28.0,
          'hips': 38.0,
          'shoulder': 14.0,
          'length': 42.0,
        },
        preferences: ['Traditional Wear', 'Bright Colors', 'Heavy Work'],
        createdAt: DateTime.now().subtract(const Duration(days: 15)),
        updatedAt: DateTime.now(),
        totalSpent: 75000.0,
        loyaltyTier: LoyaltyTier.platinum,
        isActive: true,
      ),
      Customer(
        id: '3',
        name: 'Amit Patel',
        email: 'amit@example.com',
        phone: '+91 7654321098',
        measurements: {
          'chest': 42.0,
          'waist': 36.0,
          'shoulder': 19.0,
          'length': 29.0,
          'inseam': 33.0,
        },
        preferences: ['Business Casual', 'Light Fabrics', 'Navy Blue'],
        createdAt: DateTime.now().subtract(const Duration(days: 7)),
        updatedAt: DateTime.now(),
        totalSpent: 15000.0,
        loyaltyTier: LoyaltyTier.silver,
        isActive: true,
      ),
    ];
  }

  static List<Order> getDemoOrders() {
    return [];
  }

  static Map<String, dynamic> getOrderStatistics() {
    return {
      'totalOrders': 0,
      'completedOrders': 0,
      'inProgressOrders': 0,
      'totalRevenue': 0.0,
      'pendingPayments': 0.0,
      'averageOrderValue': 0.0,
      'completionRate': 0.0,
      'thisMonthOrders': 0,
      'thisMonthRevenue': 0.0,
    };
  }
}
