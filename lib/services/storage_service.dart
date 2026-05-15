import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

// Handles saving and loading the cart using local storage (SharedPreferences)
class StorageService {
  // Save the cart to local storage
  Future<void> saveCart(List<Product> cartItems) async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    // Turn each product into a JSON string so we can store it
    List<String> cartJson = [];
    for (var product in cartItems) {
      cartJson.add(json.encode({
        'id': product.id,
        'title': product.title,
        'price': product.price,
        'image': product.image,
        'category': product.category,
        'description': product.description,
        'rating': product.rating,
      }));
    }

    await prefs.setStringList('cart', cartJson);
  }

  // Load the cart from local storage
  Future<List<Product>> loadCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? cartJson = prefs.getStringList('cart');

    // If nothing is saved yet, return an empty list
    if (cartJson == null) {
      return [];
    }

    // Turn each JSON string back into a Product object
    List<Product> cartItems = [];
    for (var item in cartJson) {
      Map<String, dynamic> data = json.decode(item);
      cartItems.add(Product(
        id: data['id'],
        title: data['title'],
        price: data['price'],
        image: data['image'],
        category: data['category'],
        description: data['description'],
        rating: data['rating'],
      ));
    }

    return cartItems;
  }

  // Clear the cart from local storage
  Future<void> clearCart() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.remove('cart');
  }
}
