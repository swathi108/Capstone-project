import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderDetailsScreen extends StatefulWidget {
  final String orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  @override
  State<OrderDetailsScreen> createState() => _OrderDetailsScreenState();
}

class _OrderDetailsScreenState extends State<OrderDetailsScreen> {

  final supabase = Supabase.instance.client;

  List items = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchItems();
  }

  Future<void> fetchItems() async {

    final response = await supabase
        .from('order_items')
        .select('''
          quantity,
          price,
          products (
            name
          )
        ''')
        .eq('order_id', widget.orderId);

    setState(() {
      items = response;
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: const Text("Order Details")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: items.length,
              itemBuilder: (context, index) {

                final item = items[index];

                return ListTile(
                  title: Text(item['products']['name']),
                  subtitle: Text("Qty: ${item['quantity']}"),
                  trailing: Text("₹${item['price']}"),
                );
              },
            ),
    );
  }
}