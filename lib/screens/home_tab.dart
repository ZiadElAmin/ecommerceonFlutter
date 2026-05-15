import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';
import '../services/firestore_service.dart';
import 'package:product_card/product_card.dart';
import 'product_detail_screen.dart';

class HomeTab extends StatefulWidget {
  @override
  _HomeTabState createState() => _HomeTabState();
}

class _HomeTabState extends State<HomeTab> {
  ApiService apiService = ApiService();
  StorageService storageService = StorageService();
  FirestoreService firestoreService = FirestoreService();

  List<Product> allProducts = [];
  List<Product> displayedProducts = [];
  bool isLoading = true;
  String selectedCategory = 'all';

  // Banner texts and colors for the carousel
  List<String> bannerTexts = [
    'Summer Sale — Up to 50% Off!',
    'New Arrivals Just Landed',
    'Free Shipping on Orders Over \$50',
  ];

  List<Color> bannerColors = [
    Colors.blue,
    Colors.purple,
    Colors.orange,
  ];

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  // Fetch products from FakeStore API and Firestore combined
  void loadProducts() async {
    try {
      // Load from FakeStore API
      List<Product> apiProducts = await apiService.getProducts();

      // Load admin-added products from Firestore
      List<Product> firestoreProducts = await firestoreService.getAdminProducts();

      // Show Firestore (admin) products first, then API products
      List<Product> combined = [...firestoreProducts, ...apiProducts];

      setState(() {
        allProducts = combined;
        displayedProducts = combined;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load products. Check your internet.')),
      );
    }
  }

  // Filter the product list by category
  void filterByCategory(String category) {
    setState(() {
      selectedCategory = category;
      if (category == 'all') {
        displayedProducts = allProducts;
      } else {
        displayedProducts =
            allProducts.where((p) => p.category == category).toList();
      }
    });
  }

  // Add a product to the local cart
  void addToCart(Product product) async {
    List<Product> cart = await storageService.loadCart();

    bool alreadyInCart = cart.any((p) => p.id == product.id);

    if (!alreadyInCart) {
      cart.add(product);
      await storageService.saveCart(cart);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Added to cart!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Already in your cart!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('ShopEase'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : Column(
              children: [
                SizedBox(height: 8),

                // Carousel banner — from carousel_slider package (pub.dev)
                CarouselSlider(
                  options: CarouselOptions(
                    height: 140,
                    autoPlay: true,
                    autoPlayInterval: Duration(seconds: 3),
                    enlargeCenterPage: true,
                  ),
                  items: List.generate(bannerTexts.length, (index) {
                    return Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: bannerColors[index],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text(
                          bannerTexts[index],
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  }),
                ),
                SizedBox(height: 8),

                // Category filter buttons (scrollable row)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Row(
                    children: [
                      buildCategoryButton('all', 'All'),
                      buildCategoryButton('electronics', 'Electronics'),
                      buildCategoryButton('jewelery', 'Jewelry'),
                      buildCategoryButton("men's clothing", "Men's"),
                      buildCategoryButton("women's clothing", "Women's"),
                    ],
                  ),
                ),
                SizedBox(height: 8),

                // Product grid
                Expanded(
                  child: GridView.builder(
                    padding: EdgeInsets.all(8),
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 0.68,
                      crossAxisSpacing: 8,
                      mainAxisSpacing: 8,
                    ),
                    itemCount: displayedProducts.length,
                    itemBuilder: (context, index) {
                      Product product = displayedProducts[index];

                      // Using our custom ProductCard widget
                      return ProductCard(
                        title: product.title,
                        price: product.price,
                        rating: product.rating,
                        imageUrl: product.image,
                        onTap: () {
                          // Stack navigation — push product detail screen
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  ProductDetailScreen(product: product),
                            ),
                          );
                        },
                        onAddToCart: () {
                          addToCart(product);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  // Helper method to build each category filter button
  Widget buildCategoryButton(String category, String label) {
    bool isSelected = selectedCategory == category;

    return GestureDetector(
      onTap: () => filterByCategory(category),
      child: Container(
        margin: EdgeInsets.only(right: 8),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : Colors.grey[200],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.black,
            fontWeight:
                isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
