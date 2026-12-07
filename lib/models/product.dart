class Product {
  final int id, idCategory, price, stock;
  final String name, categoryName, description, careGuide;
  final String? imageUrl;

  Product.fromJson(Map j)
    : id = j['id_product'],
      idCategory = j['id_category'],
      price = j['price'],
      stock = j['stock'],
      name = j['name'],
      categoryName = j['category_name'] ?? '',
      description = j['description'] ?? '',
      careGuide = j['care_guide'] ?? '',
      imageUrl = j['image_url'];
}
