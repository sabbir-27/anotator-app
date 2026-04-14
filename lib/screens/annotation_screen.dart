import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/qa_provider.dart';
import 'result_screen.dart';

class AnnotationScreen extends StatefulWidget {
  const AnnotationScreen({super.key});

  @override
  State<AnnotationScreen> createState() => _AnnotationScreenState();
}

class _AnnotationScreenState extends State<AnnotationScreen> {
  late TextEditingController answerController;
  int? _lastIndex;

  @override
  void initState() {
    super.initState();
    answerController = TextEditingController();
  }

  @override
  void dispose() {
    answerController.dispose();
    super.dispose();
  }

  bool _isDataValid(dynamic qa) {
    return qa.answerability.isNotEmpty &&
           qa.goldEvidenceType.isNotEmpty &&
           (qa.answer?.toString().trim().isNotEmpty ?? false) &&
           qa.evidenceAlignment.isNotEmpty;
  }

  void _onNext(QAProvider provider) {
    final qa = provider.currentQA;
    
    if (!_isDataValid(qa)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all fields before proceeding."),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    if (provider.isFinished) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const ResultScreen()),
      );
    } else {
      provider.next();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QAProvider>(context);
    final qa = provider.currentQA;
    
    // Refresh controller only when index changes
    if (_lastIndex != provider.currentIndex) {
      answerController.text = qa.answer?.toString() ?? "";
      _lastIndex = provider.currentIndex;
    }
    
    final total = provider.items.length;
    final progress = total > 0 ? (provider.currentIndex + 1) / total : 0.0;
    
    const answerabilityOptions = ["answerable", "partial", "unanswerable"];
    const evidenceTypeOptions = ["explicit", "multi_sentence", "multi_hop", "implicit", "external"];
    const alignmentOptions = ["aligned", "partially", "misaligned"];

    return Scaffold(
      // Use ValueKey to force refresh all fields when moving to next question
      key: ValueKey("qa_${provider.currentIndex}"),
      appBar: AppBar(
        title: const Text("Continuous Annotation"),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.indigo.withValues(alpha: 0.1),
            valueColor: const AlwaysStoppedAnimation<Color>(Colors.indigo),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Center(
              child: Text(
                "${provider.currentIndex + 1} / $total",
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
            ),
          )
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    color: Colors.indigo.withValues(alpha: 0.05),
                    elevation: 0,
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text("QUESTION", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo, letterSpacing: 1.2)),
                          const SizedBox(height: 6),
                          Text(qa.question, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.black87)),
                          const SizedBox(height: 18),
                          const Text("CONTEXT", style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.indigo, letterSpacing: 1.2)),
                          const SizedBox(height: 6),
                          Text(qa.context, style: TextStyle(color: Colors.grey[800], height: 1.5, fontSize: 15)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  _buildSectionTitle("Step 1 — Answerability"),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(hintText: "Select Answerability"),
                    value: answerabilityOptions.contains(qa.answerability) ? qa.answerability : null,
                    items: answerabilityOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) => setState(() => qa.answerability = v!),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle("Step 2 — Evidence Type"),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(hintText: "Select Evidence Type"),
                    value: evidenceTypeOptions.contains(qa.goldEvidenceType) ? qa.goldEvidenceType : null,
                    items: evidenceTypeOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) => setState(() => qa.goldEvidenceType = v!),
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle("Human Answer"),
                  TextField(
                    controller: answerController,
                    maxLines: null,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(
                      hintText: "Type your answer here...",
                      alignLabelWithHint: true,
                    ),
                    onChanged: (v) => qa.answer = v,
                  ),
                  const SizedBox(height: 20),

                  _buildSectionTitle("Step 3 — Alignment (Model vs Human)"),
                  DropdownButtonFormField<String>(
                    decoration: const InputDecoration(hintText: "Select Alignment"),
                    value: alignmentOptions.contains(qa.evidenceAlignment) ? qa.evidenceAlignment : null,
                    items: alignmentOptions.map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
                    onChanged: (v) => setState(() => qa.evidenceAlignment = v!),
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -5))],
            ),
            child: Row(
              children: [
                if (provider.currentIndex > 0)
                  Expanded(
                    flex: 1,
                    child: OutlinedButton(
                      onPressed: provider.previous,
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.indigo),
                    ),
                  ),
                if (provider.currentIndex > 0) const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: ElevatedButton(
                    onPressed: () => _onNext(provider),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      elevation: 0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(provider.isFinished ? "COMPLETE & VIEW RESULTS" : "SAVE & NEXT QUESTION", 
                             style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                        const SizedBox(width: 8),
                        Icon(provider.isFinished ? Icons.check_circle : Icons.arrow_forward),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0, left: 4.0),
      child: Text(
        title.toUpperCase(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: Colors.black45,
          letterSpacing: 1.1,
        ),
      ),
    );
  }
}
