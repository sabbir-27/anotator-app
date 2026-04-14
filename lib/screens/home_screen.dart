import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/qa_provider.dart';
import 'annotation_screen.dart';
import 'result_screen.dart';

const Color _slateGrey = Color(0xFF707E94);

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<QAProvider>(context);
    final totalCount = provider.items.length;
    final annotatedItems = provider.items.where((item) => item.answerability.isNotEmpty).toList();
    final annotatedCount = annotatedItems.length;
    final pendingCount = totalCount - annotatedCount;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FE),
      appBar: AppBar(
        title: const Text(
          "Annotator Workspace",
          style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 22),
        ),
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: false,
        actions: [
          if (annotatedCount > 0)
            Padding(
              padding: const EdgeInsets.only(right: 8.0),
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.indigo.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.history_rounded, color: Colors.indigo, size: 20),
                ),
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultScreen())),
              ),
            ),
        ],
      ),
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF4338CA),
              ),
              currentAccountPicture: const CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(Icons.person, color: Color(0xFF4338CA), size: 40),
              ),
              accountName: Text(
                provider.currentAnnotatorName,
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              accountEmail: Text("ID: ${provider.currentAnnotatorId}"),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard_outlined),
              title: const Text("Workspace Dashboard"),
              selected: true,
              selectedTileColor: Colors.indigo.withValues(alpha: 0.05),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: const Text("Annotation History"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultScreen()));
              },
            ),
            ListTile(
              leading: const Icon(Icons.file_download_outlined),
              title: const Text("Export Annotated Data"),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultScreen()));
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.settings_outlined),
              title: const Text("Settings"),
              onTap: () {
                Navigator.pop(context);
                // Settings implementation
              },
            ),
            const Spacer(),
            ListTile(
              leading: const Icon(Icons.delete_sweep_outlined, color: Colors.redAccent),
              title: const Text("Reset Workspace", style: TextStyle(color: Colors.redAccent)),
              onTap: () {
                Navigator.pop(context);
                _showResetConfirmation(context, provider);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 500),
          child: provider.isLoading
              ? const Center(child: CircularProgressIndicator(strokeWidth: 3))
              : SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildWelcomeHeader(),
                      const SizedBox(height: 28),
                      if (!provider.hasData)
                        _buildEmptyState(context, provider)
                      else ...[
                        _buildStatsGrid(totalCount, annotatedCount, pendingCount),
                        const SizedBox(height: 28),
                        _buildMainActionCard(context, provider, annotatedCount, totalCount),
                        if (annotatedCount > 0) ...[
                          const SizedBox(height: 32),
                          _buildSectionHeader("Recent Annotations", () {
                             Navigator.push(context, MaterialPageRoute(builder: (_) => const ResultScreen()));
                          }),
                          const SizedBox(height: 16),
                          ...annotatedItems.reversed.take(3).map((item) => _buildRecentItemCard(item)),
                        ],
                        const SizedBox(height: 40),
                        Center(
                          child: TextButton.icon(
                            onPressed: () => _showResetConfirmation(context, provider),
                            icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                            label: const Text("Reset Workspace"),
                            style: TextButton.styleFrom(foregroundColor: Colors.redAccent.withValues(alpha: 0.8)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  Widget _buildWelcomeHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Hello, Annotator",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: _slateGrey.withValues(alpha: 0.8),
          ),
        ),
        const Text(
          "Work Dashboard",
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1C1E),
          ),
        ),
      ],
    );
  }

  Widget _buildStatsGrid(int total, int done, int pending) {
    return Row(
      children: [
        _buildStatCard("Total", total.toString(), Colors.indigo),
        const SizedBox(width: 12),
        _buildStatCard("Done", done.toString(), Colors.green),
        const SizedBox(width: 12),
        _buildStatCard("Pending", pending.toString(), Colors.orange),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, color: _slateGrey.withValues(alpha: 0.6), fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainActionCard(BuildContext context, QAProvider provider, int done, int total) {
    final progress = total > 0 ? done / total : 0.0;
    
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4338CA), Color(0xFF6366F1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.indigo.withValues(alpha: 0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                "Overall Progress",
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                "${(progress * 100).toInt()}%",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AnnotationScreen()),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF4338CA),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                elevation: 0,
              ),
              child: Text(
                done == 0 ? "START ANNOTATING" : "CONTINUE WORK",
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onAction) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1A1C1E)),
        ),
        TextButton(
          onPressed: onAction,
          child: const Text("See All", style: TextStyle(fontWeight: FontWeight.bold)),
        ),
      ],
    );
  }

  Widget _buildRecentItemCard(dynamic item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _slateGrey.withValues(alpha: 0.05)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getAnswerabilityColor(item.answerability).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getAnswerabilityIcon(item.answerability),
              color: _getAnswerabilityColor(item.answerability),
              size: 18,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.question,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 4),
                Text(
                  "Type: ${item.goldEvidenceType}",
                  style: TextStyle(fontSize: 12, color: _slateGrey.withValues(alpha: 0.6)),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: Colors.grey, size: 20),
        ],
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, QAProvider provider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 30,
            offset: const Offset(0, 10),
          )
        ],
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.indigo.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.cloud_upload_outlined, size: 48, color: Colors.indigo[400]),
          ),
          const SizedBox(height: 24),
          const Text(
            "Upload your dataset",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          Text(
            "Import your JSON file to start the professional annotation workflow.",
            textAlign: TextAlign.center,
            style: TextStyle(color: _slateGrey.withValues(alpha: 0.7), height: 1.5),
          ),
          const SizedBox(height: 32),
          _buildActionButton(
            label: "Select JSON File",
            icon: Icons.file_present_rounded,
            onPressed: () async {
              final errorMessage = await provider.pickAndLoadJsonFile();
              if (context.mounted && errorMessage != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(errorMessage), behavior: SnackBarBehavior.floating),
                );
              }
            },
            isPrimary: true,
          ),
          const SizedBox(height: 12),
          _buildActionButton(
            label: "Paste Raw JSON",
            icon: Icons.code_rounded,
            onPressed: () => _showLoadDialog(context, provider),
            isPrimary: false,
          ),
          const SizedBox(height: 20),
          GestureDetector(
            onTap: () => provider.loadSampleData(),
            child: Text(
              "Try Sample Data",
              style: TextStyle(color: Colors.indigo[600], fontWeight: FontWeight.w700, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required IconData icon,
    required VoidCallback onPressed,
    required bool isPrimary,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 20),
        label: Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? const Color(0xFF4338CA) : Colors.white,
          foregroundColor: isPrimary ? Colors.white : const Color(0xFF1A1C1E),
          elevation: 0,
          side: isPrimary ? null : BorderSide(color: _slateGrey.withValues(alpha: 0.2)),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
    );
  }

  void _showResetConfirmation(BuildContext context, QAProvider provider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset Workspace?"),
        content: const Text("This will clear all current data and annotations. This action cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          TextButton(
            onPressed: () {
              provider.reset();
              Navigator.pop(context);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text("RESET EVERYTHING"),
          ),
        ],
      ),
    );
  }

  void _showLoadDialog(BuildContext context, QAProvider provider) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Paste JSON Data"),
        content: TextField(
          controller: controller,
          maxLines: 8,
          style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
          decoration: InputDecoration(
            hintText: '[{"question": "...", "context": "..."}]',
            fillColor: Colors.grey[50],
            filled: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("CANCEL")),
          ElevatedButton(
            onPressed: () {
              if (provider.loadFromJson(controller.text)) {
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Invalid JSON format.")),
                );
              }
            },
            child: const Text("LOAD DATA"),
          ),
        ],
      ),
    );
  }

  Color _getAnswerabilityColor(String status) {
    switch (status) {
      case 'answerable': return Colors.green;
      case 'partial': return Colors.orange;
      case 'unanswerable': return Colors.red;
      default: return Colors.grey;
    }
  }

  IconData _getAnswerabilityIcon(String status) {
    switch (status) {
      case 'answerable': return Icons.check_circle_rounded;
      case 'partial': return Icons.remove_circle_rounded;
      case 'unanswerable': return Icons.cancel_rounded;
      default: return Icons.help_outline_rounded;
    }
  }
}
