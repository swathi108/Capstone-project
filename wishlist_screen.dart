import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {

  final supabase = Supabase.instance.client;

  List wishlistItems = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    fetchWishlist();
  }

  Future<void> fetchWishlist() async {

    final user = supabase.auth.currentUser;

    final data = await supabase
        .from('wishlist')
        .select('*, products(*)')
        .eq('user_id', user!.id);

    setState(() {
      wishlistItems = data;
      loading = false;
    });
  }

  Future<void> removeItem(int id) async {

    await supabase
        .from('wishlist')
        .delete()
        .eq('id', id);

    fetchWishlist();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("My Wishlist"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())

          : wishlistItems.isEmpty
              ? const Center(child: Text("Wishlist is empty"))

              : ListView.builder(

                  itemCount: wishlistItems.length,

                  itemBuilder: (context, index) {

                    final item = wishlistItems[index];
                    final product = item['products'];

                    return Card(

                      margin: const EdgeInsets.all(10),

                      child: ListTile(

                        leading: Image.network(
                          product['image_url'],
                          width: 60,
                          fit: BoxFit.cover,
                        ),

                        title: Text(product['name']),

                        subtitle: Text("₹${product['price']}"),

                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete,
                            color: Colors.red,
                          ),
                          onPressed: () =>
                              removeItem(item['id']),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}