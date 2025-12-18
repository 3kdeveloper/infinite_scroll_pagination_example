class ProductModel {
  final String title;
  final num price;

  ProductModel({required this.title, required this.price});

  factory ProductModel.fromJson(Map<String, dynamic> json) =>
      ProductModel(title: json['title'], price: json['price']);
}
