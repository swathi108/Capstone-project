import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartStructure extends StatefulWidget {
  const CartStructure({super.key});

  @override
  State<CartStructure> createState() => _CartStructureState();
}

class _CartStructureState extends State<CartStructure> {

  final supabase = Supabase.instance.client;

  List cartItems = [];
  bool loading = true;

  double total = 0;

  @override
  void initState() {
    super.initState();
    fetchCart();
  }

  Future<void> fetchCart() async {

    final user = supabase.auth.currentUser;

    final data = await supabase
        .from('cart_items')
        .select('*, products(*)')
        .eq('user_id', user!.id);

    cartItems = data;

    calculateTotal();

    setState(() {
      loading = false;
    });
  }

  void calculateTotal() {

    double price = 0;

    for (var item in cartItems) {
      price += item['products']['price'] * item['quantity'];
    }

    total = price;
  }

  Future<void> increaseQty(Map item) async {

    await supabase
        .from('cart_items')
        .update({'quantity': item['quantity'] + 1})
        .eq('id', item['id']);

    fetchCart();
  }

  Future<void> decreaseQty(Map item) async {

    if (item['quantity'] == 1) return;

    await supabase
        .from('cart_items')
        .update({'quantity': item['quantity'] - 1})
        .eq('id', item['id']);

    fetchCart();
  }

  Future<void> removeItem(int id) async {

    await supabase
        .from('cart_items')
        .delete()
        .eq('id', id);

    fetchCart();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("My Cart"),
      ),

      body: loading
          ? const Center(child: CircularProgressIndicator())

          : cartItems.isEmpty
              ? const Center(child: Text("Cart is empty"))

              : Column(
                  children: [

                    /// CART LIST
                    Expanded(
                      child: ListView.builder(

                        itemCount: cartItems.length,

                        itemBuilder: (context, index) {

                          final item = cartItems[index];
                          final product = item['products'];

                          return Card(

                            margin: const EdgeInsets.symmetric(
                                vertical: 8, horizontal: 10),

                            child: Padding(
                              padding: const EdgeInsets.all(10),

                              child: Row(
                                children: [

                                  /// PRODUCT IMAGE
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      product['image_url'],
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  const SizedBox(width: 10),

                                  /// PRODUCT INFO
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,

                                      children: [

                                        Text(
                                          product['name'],
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),

                                        const SizedBox(height: 5),

                                        Text(
                                          "₹${product['price']}",
                                          style: const TextStyle(
                                            color: Colors.grey,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  /// QUANTITY
                                  Row(
                                    children: [

                                      IconButton(
                                        icon: const Icon(Icons.remove),
                                        onPressed: () =>
                                            decreaseQty(item),
                                      ),

                                      Text(
                                        item['quantity'].toString(),
                                      ),

                                      IconButton(
                                        icon: const Icon(Icons.add),
                                        onPressed: () =>
                                            increaseQty(item),
                                      ),
                                    ],
                                  ),

                                  /// DELETE BUTTON
                                  IconButton(
                                    icon: const Icon(
                                      Icons.delete,
                                      color: Colors.red,
                                    ),
                                    onPressed: () =>
                                        removeItem(item['id']),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    /// TOTAL + CHECKOUT
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 5,
                            color: Colors.black12,
                          )
                        ],
                      ),

                      child: Column(
                        children: [

                          Row(
                            mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,

                            children: [

                              const Text(
                                "Total",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),

                              Text(
                                "₹$total",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          SizedBox(
                            width: double.infinity,

                            child: ElevatedButton(

                              onPressed: () async {

                                /// GO TO CHECKOUT
                                await Navigator.pushNamed(
                                    context, '/checkout');

                                /// REFRESH CART AFTER RETURN
                                fetchCart();
                              },

                              child: const Text("Proceed to Checkout"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}