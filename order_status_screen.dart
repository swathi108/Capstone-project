import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class OrderStatusScreen extends StatefulWidget {
  final String orderId;

  const OrderStatusScreen({super.key, required this.orderId});

  @override
  State<OrderStatusScreen> createState() => _OrderStatusScreenState();
}

class _OrderStatusScreenState extends State<OrderStatusScreen> {

  String status = "Loading...";

  @override
  void initState() {
    super.initState();
    getOrderStatus();
  }

  Future<void> getOrderStatus() async {

    final response = await Supabase.instance.client
        .from('orders')
        .select('status')
        .eq('id', widget.orderId)
        .single();

    setState(() {
      status = response['status'];
    });
  }

  Widget buildStatusStep(String step, bool completed) {
    return Row(
      children: [
        Icon(
          completed ? Icons.check_circle : Icons.radio_button_unchecked,
          color: completed ? Colors.green : Colors.grey,
        ),
        const SizedBox(width: 10),
        Text(step, style: const TextStyle(fontSize: 16))
      ],
    );
  }

  @override
  Widget build(BuildContext context) {

    List steps = [
      "Ordered",
      "Shipped",
      "Out for Delivery",
      "Delivered"
    ];

    int currentStep = steps.indexOf(status);

    return Scaffold(
      appBar: AppBar(title: const Text("Order Status")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: steps.asMap().entries.map((entry) {

            int index = entry.key;
            String step = entry.value;

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: buildStatusStep(step, index <= currentStep),
            );

          }).toList(),
        ),
      ),
    );
  }
}