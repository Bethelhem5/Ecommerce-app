// admin/report_page.dart
import 'package:flutter/material.dart';
import '../../../core/api_service.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  DateTime? from;
  DateTime? to;
  List reports = [];
  double total = 0;

  Future<void> fetchReport() async {
    final data = await ApiService.getList(
        "reports?from=$from&to=$to");

    total = 0;
    for (var r in data) {
      total += r['price'] * r['quantity'];
    }

    setState(() => reports = data);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Sales Report")),
      body: Column(
        children: [
          Row(
            children: [
              TextButton(
                child: const Text("From Date"),
                onPressed: () async {
                  from = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                },
              ),
              TextButton(
                child: const Text("To Date"),
                onPressed: () async {
                  to = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                },
              ),
              ElevatedButton(
                onPressed: fetchReport,
                child: const Text("Generate"),
              ),
            ],
          ),
          Text("Total Amount: \$${total.toStringAsFixed(2)}"),
          Expanded(
            child: ListView.builder(
              itemCount: reports.length,
              itemBuilder: (_, i) => ListTile(
                title: Text(reports[i]['product']),
                trailing: Text(
                    "\$${reports[i]['price'] * reports[i]['quantity']}"),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
