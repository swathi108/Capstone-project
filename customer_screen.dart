import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_application_1/product_details_screen.dart';

class CustomerScreen extends StatefulWidget {
  const CustomerScreen({super.key});

  @override
  State<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends State<CustomerScreen> {

  final supabase = Supabase.instance.client;

  List products = [];
  List filteredProducts = [];

  bool isLoading = true;

  TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchProducts();
  }

  /// FETCH PRODUCTS
  Future<void> fetchProducts() async {
    try {

      final response = await supabase
          .from('products')
          .select();

      setState(() {
        products = response;
        filteredProducts = response;
        isLoading = false;
      });

    } catch (e) {

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error loading products")),
      );
    }
  }

  /// SEARCH PRODUCTS
  void searchProducts(String query) {

    final results = products.where((product) {

      final name = product['name']
          .toString()
          .toLowerCase();

      return name.contains(query.toLowerCase());

    }).toList();

    setState(() {
      filteredProducts = results;
    });
  }

  /// ADD TO CART
  Future<void> addToCart(Map product) async {

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    try {

      await supabase.from('cart_items').insert({
        'user_id': user.id,
        'product_id': product['id'],
        'quantity': 1
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product['name']} added to cart")),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Cart error")),
      );
    }
  }

  /// ADD TO WISHLIST
  Future<void> addToWishlist(Map product) async {

    final user = supabase.auth.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please login first")),
      );
      return;
    }

    try {

      /// CHECK IF ALREADY EXISTS
      final existing = await supabase
          .from('wishlist')
          .select()
          .eq('user_id', user.id)
          .eq('product_id', product['id']);

      if (existing.isNotEmpty) {

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Already in wishlist ❤️")),
        );

        return;
      }

      await supabase.from('wishlist').insert({
        'user_id': user.id,
        'product_id': product['id'],
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("${product['name']} added to wishlist ❤️")),
      );

    } catch (e) {

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Wishlist error")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey[100],

      /// APP BAR
      appBar: AppBar(
        title: const Text("Shop"),
        backgroundColor: Colors.deepPurple,

        actions: [

          /// WISHLIST
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () {
              Navigator.pushNamed(context, '/wishlist');
            },
          ),

          /// ORDERS
          IconButton(
            icon: const Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.pushNamed(context, '/orders');
            },
          ),

          /// CART
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () {
              Navigator.pushNamed(context, '/cart');
            },
          ),
        ],
      ),

      body: Column(
        children: [

          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),

            child: TextField(

              controller: searchController,

              onChanged: (value) {
                searchProducts(value);
              },

              decoration: InputDecoration(
                hintText: "Search products...",
                prefixIcon: const Icon(Icons.search),

                filled: true,
                fillColor: Colors.white,

                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// CATEGORY CHIPS
          SizedBox(
            height: 40,

            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 10),

              children: const [

                CategoryChip(label: "All"),
                CategoryChip(label: "Phones"),
                CategoryChip(label: "Laptops"),
                CategoryChip(label: "Accessories"),
                CategoryChip(label: "Electronics"),

              ],
            ),
          ),

          const SizedBox(height: 10),

          /// PRODUCT GRID
          Expanded(

            child: isLoading
                ? const Center(child: CircularProgressIndicator())

                : GridView.builder(

                    padding: const EdgeInsets.all(12),

                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 0.72,
                    ),

                    itemCount: filteredProducts.length,

                    itemBuilder: (context, index) {

                      final product = filteredProducts[index];

                      return InkWell(

                        onTap: () {

                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  ProductDetailsScreen(product: product),
                            ),
                          );
                        },

                        child: Card(

                          elevation: 5,

                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),

                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              /// IMAGE + WISHLIST
                              Expanded(
                                flex: 5,

                                child: Stack(
                                  children: [

                                    ClipRRect(
                                      borderRadius:
                                          const BorderRadius.vertical(
                                        top: Radius.circular(16),
                                      ),

                                      child: Image.network(
                                        product['image_url'] ?? '',
                                        width: double.infinity,
                                        height: double.infinity,
                                        fit: BoxFit.cover,

                                        errorBuilder:
                                            (context, error, stackTrace) {

                                          return const Center(
                                            child: Icon(Icons.image_not_supported),
                                          );
                                        },
                                      ),
                                    ),

                                    /// WISHLIST BUTTON
                                    Positioned(
                                      right: 8,
                                      top: 8,

                                      child: CircleAvatar(
                                        backgroundColor: Colors.white,

                                        child: IconButton(
                                          icon: const Icon(
                                            Icons.favorite_border,
                                            color: Colors.red,
                                          ),

                                          onPressed: () async {
                                            await addToWishlist(product);
                                          },
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              /// PRODUCT INFO
                              Expanded(
                                flex: 4,

                                child: Padding(
                                  padding: const EdgeInsets.all(10),

                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,

                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,

                                    children: [

                                      /// NAME
                                      Text(
                                        product['name'],

                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,

                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                        ),
                                      ),

                                      /// PRICE
                                      Text(
                                        "₹${product['price']}",

                                        style: const TextStyle(
                                          color: Colors.deepPurple,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      /// ADD TO CART
                                      SizedBox(
                                        width: double.infinity,
                                        height: 34,

                                        child: ElevatedButton(

                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                Colors.deepPurple,

                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                          ),

                                          onPressed: () =>
                                              addToCart(product),

                                          child: const Text(
                                            "Add to Cart",
                                            style:
                                                TextStyle(fontSize: 13),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class CategoryChip extends StatelessWidget {

  final String label;

  const CategoryChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6),

      child: Chip(
        label: Text(label),
        backgroundColor: Colors.deepPurple.withOpacity(0.1),
      ),
    );
  }
}