import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/product.dart';

class ApiService {
  // Get all products from FakeStore API
  Future<List<Product>> getProducts() async {
    String url = 'https://fakestoreapi.com/products';

    var response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      // Decode the JSON response
      List<dynamic> data = json.decode(response.body);

      // Turn each item into a Product object
      List<Product> products = [];
      for (var item in data) {
        products.add(Product.fromJson(item));
      }

      return products;
    } else {
      throw Exception('Failed to load products');
    }
  }
}
