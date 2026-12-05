class OrderItem {
  final int id, quantity, totalPrice;
  final String productName, status, paymentProof, userName, address;
  final String? productImage;

  OrderItem.fromJson(Map j)
    : id = j['id_order'],
      quantity = j['quantity'],
      totalPrice = j['total_price'],
      productName = j['product_name'],
      status = j['status'],
      paymentProof = j['payment_proof'],
      userName = j['user_name'] ?? '',
      address = j['shipping_address'],
      productImage = j['product_image'];
}
