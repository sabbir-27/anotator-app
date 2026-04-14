import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../provider/qa_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  Future<void> _downloadJson(BuildContext context, String jsonData) async {
    try {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = "annotated_data_${DateTime.now().millisecondsSinceEpoch}.json";
      final file = File('${directory.path}/$fileName');
      
      await file.writeAsString(jsonData);
      
      final xFile = XFile(file.path);
      await Share.shareXFiles([xFile], text: 'Annotated JSON Data');
      
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error exporting file: $e")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QAProvider>(context);
    final annotatedItems = provider.items.where((item) => item.answerability.isNotEmpty).toList();
    
    final jsonData = const JsonEncoder.withIndent('  ').convert(
      provider.items.map((e) => e.toJson()).toList(),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("Annotated Results"),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_rounded),
            tooltip: "Download/Share JSON",
            onPressed: () => _downloadJson(context, jsonData),
          ),
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: "Copy JSON",
            onPressed: () {
              Clipboard.setData(ClipboardData(text: jsonData));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("JSON copied to clipboard")),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.code),
            tooltip: "View Raw JSON",
            onPressed: () => _showRawJson(context, jsonData),
          ),
        ],
      ),
      body: annotatedItems.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.notes_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    "No annotations yet",
                    style: TextStyle(color: Colors.grey[600], fontSize: 18),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: annotatedItems.length,
              itemBuilder: (context, index) {
                final item = annotatedItems[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  child: ExpansionTile(
                    title: Text(
                      item.question,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      "Status: ${item.answerability}",
                      style: TextStyle(color: _getAnswerabilityColor(item.answerability)),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildInfoRow("Type", item.type),
                            _buildInfoRow("Evidence", item.goldEvidenceType),
                            _buildInfoRow("Alignment", item.evidenceAlignment),
                            const Divider(),
                            const Text("Answer:", style: TextStyle(fontWeight: FontWeight.bold)),
                            const SizedBox(height: 4),
                            Text(item.answer?.toString() ?? "N/A"),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Text("$label: ", style: const TextStyle(fontWeight: FontWeight.w600)),
          Text(value.isEmpty ? "Not set" : value),
        ],
      ),
    );
  }

  Color _getAnswerabilityColor(String status) {
    switch (status) {
      case 'answerable':
        return Colors.green;
      case 'partial':
        return Colors.orange;
      case 'unanswerable':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  void _showRawJson(BuildContext context, String json) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Raw JSON Output", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                child: SelectableText(
                  json,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
