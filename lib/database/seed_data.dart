import '../core/theme/app_colors.dart';
import '../models/category.dart';

/// One starter product that is saved the first time the app runs.
class SeedProduct {
  const SeedProduct(
    this.name,
    this.category,
    this.price,
    this.stock,
    this.sku,
    this.sizes,
    this.description,
  );

  final String name;
  final String category;
  final double price;
  final int stock;
  final String sku;
  final String sizes;
  final String description;
}

/// Starter data so the app is not empty on the first run.
/// You can edit or delete all of it inside the app.
class SeedData {
  SeedData._();

  static final List<Category> categories = [
    Category(
      name: 'Men',
      colorValue: AppColors.men.toARGB32(),
      iconKey: 'checkroom',
    ),
    Category(
      name: 'Women',
      colorValue: AppColors.women.toARGB32(),
      iconKey: 'dry_cleaning',
    ),
    Category(
      name: 'Kids',
      colorValue: AppColors.kids.toARGB32(),
      iconKey: 'child_friendly',
    ),
    Category(
      name: 'Accessories',
      colorValue: AppColors.accessories.toARGB32(),
      iconKey: 'watch',
    ),
  ];

  static const List<SeedProduct> products = [
    SeedProduct('Classic Oxford Shirt', 'Men', 1850, 42, 'MEN-SH-001',
        'S,M,L,XL', 'A crisp cotton Oxford shirt with a button-down collar.'),
    SeedProduct('Slim Fit Chinos', 'Men', 2200, 8, 'MEN-TR-002',
        '30,32,34,36', 'Stretch cotton chinos with a modern slim cut.'),
    SeedProduct('Cotton Polo T-Shirt', 'Men', 950, 65, 'MEN-TS-003',
        'S,M,L,XL,XXL', 'A daily-wear polo made from pre-washed cotton pique.'),
    SeedProduct('Denim Jacket', 'Men', 3400, 5, 'MEN-JK-004', 'M,L,XL',
        'A mid-blue denim jacket with a classic fit and metal buttons.'),
    SeedProduct('Floral Summer Kurti', 'Women', 1650, 30, 'WMN-KU-005',
        'S,M,L,XL', 'A light cotton kurti with a floral print.'),
    SeedProduct('Embroidered Salwar Kameez', 'Women', 3200, 14, 'WMN-SK-006',
        'S,M,L', 'A three-piece set with embroidery on the neckline.'),
    SeedProduct('High-Waist Jeans', 'Women', 2400, 0, 'WMN-JN-007',
        '26,28,30,32', 'High-waist straight jeans in washed indigo.'),
    SeedProduct('Silk Blend Scarf', 'Accessories', 780, 24, 'ACC-SC-008',
        'One size', 'A soft silk blend scarf with a subtle sheen.'),
    SeedProduct('Kids Graphic Tee', 'Kids', 650, 48, 'KID-TS-009',
        '2-3Y,4-5Y,6-7Y', 'A soft cotton t-shirt with a fun printed design.'),
    SeedProduct('Kids Denim Shorts', 'Kids', 890, 9, 'KID-SH-010',
        '4-5Y,6-7Y,8-9Y', 'Denim shorts with an elastic waistband.'),
    SeedProduct('Leather Belt', 'Accessories', 720, 36, 'ACC-BL-011',
        '32,34,36,38', 'A genuine leather belt with a brushed metal buckle.'),
    SeedProduct('Canvas Tote Bag', 'Accessories', 950, 18, 'ACC-BG-012',
        'One size', 'A strong canvas tote with an inner pocket.'),
  ];
}
