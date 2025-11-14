import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:asflutter/models/saved_color_item.dart';
import 'package:asflutter/services/firestore_service.dart';

class SavedColorsScreen extends StatefulWidget {
  const SavedColorsScreen({super.key});

  @override
  State<SavedColorsScreen> createState() => _SavedColorsScreenState();
}

class _SavedColorsScreenState extends State<SavedColorsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  String query = '';

  String _formatDate(DateTime dt) {
    final mm = dt.month.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final yy = (dt.year % 100).toString().padLeft(2, '0');
    return '$mm-$dd-$yy';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF6B6B6B),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),
            // Logo + Title
            Column(
              children: [
                Image.asset('assets/images/logo.png', height: 60),
                const SizedBox(height: 8),
                const Text(
                  'Color Mix Lab',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Search bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: TextField(
                onChanged: (v) => setState(() => query = v),
                decoration: InputDecoration(
                  prefixIcon: const Icon(Icons.search, color: Colors.black54),
                  hintText: 'Search by name or hex code',
                  hintStyle: const TextStyle(color: Colors.black54),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            // Saved colors list
            Expanded(
              child: StreamBuilder<List<SavedColorItem>>(
                stream: _firestoreService.getSavedColors(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.isEmpty) {
                    return const Center(
                      child: Text(
                        'No saved colors yet',
                        style: TextStyle(
                          color: Colors.white70,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    );
                  }

                  final filtered = snapshot.data!.where((item) {
                    final q = query.toLowerCase();
                    return item.name.toLowerCase().contains(q) ||
                        item.hex.toLowerCase().contains(q);
                  }).toList();

                  return ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: filtered.length,
                    itemBuilder: (context, i) {
                      final item = filtered[i];
                      return Dismissible(
                        key: Key(item.id!),
                        direction: DismissDirection.endToStart,
                        onDismissed: (direction) {
                          try {
                            _firestoreService.deleteSavedColor(item.id!);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Color deleted')),
                            );
                          } catch (e) {
                            print('COLOR_DELETE_ERROR: $e');
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error deleting color: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20.0),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[800],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Color preview
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  color: item.color,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                              ),
                              const SizedBox(width: 16),

                              // Text info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    Text(
                                      'HEX ${item.hex}',
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                    Text(
                                      'RGB ${item.rgb}',
                                      style: const TextStyle(color: Colors.white70),
                                    ),
                                  ],
                                ),
                              ),

                              // Copy button + date
                              Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    tooltip: 'Copy HEX',
                                    onPressed: () {
                                      Clipboard.setData(
                                        ClipboardData(text: item.hex),
                                      );
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Copied HEX to clipboard'),
                                          duration: Duration(seconds: 2),
                                        ),
                                      );
                                    },
                                    icon: const Icon(Icons.copy, color: Colors.white70),
                                  ),
                                  Text(
                                    _formatDate(item.savedAt),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
