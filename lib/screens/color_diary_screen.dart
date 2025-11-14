import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:asflutter/models/diary_entry.dart';
import 'package:asflutter/services/firestore_service.dart';

const double kCustomBottomBarHeight = 110;

class ColorDiaryScreen extends StatefulWidget {
  const ColorDiaryScreen({super.key});

  @override
  ColorDiaryScreenState createState() => ColorDiaryScreenState();
}

class ColorDiaryScreenState extends State<ColorDiaryScreen>
    with SingleTickerProviderStateMixin {
  final FirestoreService _firestoreService = FirestoreService();

  bool _fabOpen = false;
  late final AnimationController _menuCtrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 220),
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _menuCtrl,
    curve: Curves.easeOut,
  );

  @override
  void dispose() {
    _menuCtrl.dispose();
    super.dispose();
  }

  void openQuickAdd() {
    if (_fabOpen) return;
    _fabOpen = true;
    _menuCtrl.forward();
    _openAddSheet().whenComplete(() {
      _fabOpen = false;
      _menuCtrl.reverse();
    });
  }

  Future<void> _openAddSheet() async {
    final entry = await showModalBottomSheet<DiaryEntry>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _AddEntrySheet(),
    );
    if (entry != null) {
      try {
        await _firestoreService.addDiaryEntry(entry);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Saved to diary')),
        );
      } catch (e) {
        print('DIARY_ADD_ERROR: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving diary: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _updateEntry(DiaryEntry oldE, DiaryEntry newE) {
    try {
      _firestoreService.updateDiaryEntry(oldE.id!, newE);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Entry updated')),
      );
    } catch (e) {
      print('DIARY_UPDATE_ERROR: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error updating diary: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _confirmAndDelete(DiaryEntry entry) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete entry?'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true) {
      try {
        _firestoreService.deleteDiaryEntry(entry.id!);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry deleted')),
        );
      } catch (e) {
        print('DIARY_DELETE_ERROR: $e');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting diary: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const bg = Color(0xFF6B6B6B);
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;
    final bottomPad = kCustomBottomBarHeight + bottomInset + 24;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: StreamBuilder<List<DiaryEntry>>(
          stream: _firestoreService.getDiaryEntries(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return const _EmptyState();
            }

            final entries = snapshot.data!;
            return Stack(
              children: [
                Align(
                  alignment: Alignment.topCenter,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: const [SizedBox(height: 6), _Header()],
                    ),
                  ),
                ),
                Positioned.fill(
                  top: 110,
                  child: MasonryGridView.count(
                    padding: EdgeInsets.fromLTRB(12, 12, 12, bottomPad),
                    crossAxisCount: 2,
                    itemCount: entries.length,
                    itemBuilder: (context, i) {
                      final e = entries[i];
                      return _DiaryCard(
                        entry: e,
                        onOpen: () => Navigator.of(context).push(
                          PageRouteBuilder(
                            opaque: false,
                            barrierColor: Colors.black45,
                            pageBuilder: (_, __, ___) => _DiaryDetailOverlay(
                              entry: e,
                              onDelete: () async {
                                Navigator.pop(context);
                                await _confirmAndDelete(e);
                              },
                              onUpdate: (updated) {
                                Navigator.pop(context);
                                _updateEntry(e, updated);
                              },
                            ),
                          ),
                        ),
                        onDelete: () => _confirmAndDelete(e),
                      );
                    },
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                  ),
                ),
                IgnorePointer(
                  ignoring: true,
                  child: FadeTransition(
                    opacity: _fade,
                    child: Container(color: Colors.black.withOpacity(0.0)),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.25),
                blurRadius: 10,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
        ),
        const SizedBox(height: 10),
        const Text(
          'Color Mix Lab',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: .2,
          ),
        ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text(
        'No diary entries yet',
        style: TextStyle(color: Colors.white70, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _DiaryCard extends StatelessWidget {
  final DiaryEntry entry;
  final VoidCallback onOpen;
  final VoidCallback onDelete;

  const _DiaryCard({
    required this.entry,
    required this.onOpen,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: Material(
            color: Colors.white,
            elevation: 6,
            borderRadius: BorderRadius.circular(22),
            shadowColor: Colors.black.withOpacity(.30),
            child: InkWell(
              borderRadius: BorderRadius.circular(22),
              onTap: onOpen,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    const Text(
                      'Color',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 90,
                      decoration: BoxDecoration(
                        color: entry.color,
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (entry.note.isNotEmpty)
                      Text(
                        entry.note,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    const SizedBox(height: 10),
                    if (entry.hashtag.isNotEmpty)
                      Text(
                        entry.hashtag,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        entry.longDate,
                        style: const TextStyle(
                          color: Colors.black87,
                          fontWeight: FontWeight.w700,
                          fontSize: 12.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          right: 6,
          top: 6,
          child: PopupMenuButton<String>(
            onSelected: (v) {
              if (v == 'delete') onDelete();
            },
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 10),
                    Text('Delete'),
                  ],
                ),
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(6.0),
              child: Icon(Icons.more_vert, color: Colors.black54, size: 20),
            ),
          ),
        ),
      ],
    );
  }
}

class _AddEntrySheet extends StatefulWidget {
  @override
  State<_AddEntrySheet> createState() => _AddEntrySheetState();
}

class _AddEntrySheetState extends State<_AddEntrySheet> {
  Color _color = const Color(0xFF8FD3FE);
  double _r = 143, _g = 211, _b = 254;
  final _note = TextEditingController();
  final _hashtag = TextEditingController();
  DateTime _when = DateTime.now();

  @override
  void dispose() {
    _note.dispose();
    _hashtag.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.86,
      minChildSize: 0.5,
      builder: (context, controller) {
        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(.35),
                blurRadius: 16,
                offset: const Offset(0, -6),
              ),
            ],
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 20),
          child: ListView(
            controller: controller,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Add Diary Entry',
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 12),
              Container(
                height: 90,
                decoration: BoxDecoration(
                  color: _color,
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: const [
                  0xFF8FD3FE,
                  0xFF71D1C9,
                  0xFFFF7A7A,
                  0xFFFFDD51,
                  0xFF000000,
                  0xFF7B7B7B,
                  0xFFB565A7,
                  0xFF38B6FF,
                ]
                    .map(
                      (hex) => _Swatch(
                    color: Color(hex),
                    selected: _color.value == hex,
                    onTap: () => setState(() => _color = Color(hex)),
                  ),
                )
                    .toList(),
              ),
              const SizedBox(height: 12),
              const Text(
                'Custom color',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              _rgb(
                'R',
                _r,
                    (v) => setState(() {
                  _r = v;
                  _applyRGB();
                }),
              ),
              _rgb(
                'G',
                _g,
                    (v) => setState(() {
                  _g = v;
                  _applyRGB();
                }),
              ),
              _rgb(
                'B',
                _b,
                    (v) => setState(() {
                  _b = v;
                  _applyRGB();
                }),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _note,
                minLines: 3,
                maxLines: null,
                decoration: _field('Description (note)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _hashtag,
                decoration: _field('Hashtag (e.g. #happy)'),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Date: ${_long(_when)}  ${_hhmm(_when)}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  TextButton(
                    onPressed: _pickDate,
                    child: const Text('Pick date'),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _save,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7A7A7A),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                  child: const Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _applyRGB() =>
      _color = Color.fromARGB(255, _r.toInt(), _g.toInt(), _b.toInt());

  Widget _rgb(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 26,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Slider(min: 0, max: 255, value: value, onChanged: onChanged),
        ),
        SizedBox(
          width: 38,
          child: Text(value.toInt().toString(), textAlign: TextAlign.right),
        ),
      ],
    );
  }

  InputDecoration _field(String hint) => InputDecoration(
    hintText: hint,
    filled: true,
    fillColor: Colors.grey.shade100,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide.none,
    ),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
  );

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _when,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (d == null) return;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_when),
    );
    setState(() {
      _when = DateTime(
        d.year,
        d.month,
        d.day,
        t?.hour ?? _when.hour,
        t?.minute ?? _when.minute,
      );
    });
  }

  void _save() {
    if (_note.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a description')),
      );
      return;
    }
    final entry = DiaryEntry(
      color: _color,
      note: _note.text.trim(),
      hashtag: _hashtag.text.trim(),
      when: _when,
    );
    Navigator.pop(context, entry);
  }

  String _long(DateTime d) {
    const m = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${m[d.month - 1]} ${d.day.toString().padLeft(2, '0')}, ${d.year}';
  }

  String _hhmm(DateTime d) {
    int h = d.hour;
    final mm = d.minute.toString().padLeft(2, '0');
    final am = h < 12;
    h = h % 12;
    if (h == 0) h = 12;
    return '$h:$mm ${am ? "AM" : "PM"}';
  }
}

class _Swatch extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback? onTap;
  const _Swatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? Colors.black : Colors.black12,
            width: selected ? 2 : 1,
          ),
        ),
      ),
    );
  }
}

class _DiaryDetailOverlay extends StatefulWidget {
  final DiaryEntry entry;
  final VoidCallback onDelete;
  final ValueChanged<DiaryEntry> onUpdate;

  const _DiaryDetailOverlay({
    required this.entry,
    required this.onDelete,
    required this.onUpdate,
  });

  @override
  State<_DiaryDetailOverlay> createState() => _DiaryDetailOverlayState();
}

class _DiaryDetailOverlayState extends State<_DiaryDetailOverlay> {
  bool _editingColor = false;
  bool _editingNote = false;
  late Color _color = widget.entry.color;
  late double _r = widget.entry.color.red.toDouble();
  late double _g = widget.entry.color.green.toDouble();
  late double _b = widget.entry.color.blue.toDouble();
  late final TextEditingController _note = TextEditingController(
    text: widget.entry.note,
  );

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  void _applyRGB() => setState(
        () => _color = Color.fromARGB(255, _r.toInt(), _g.toInt(), _b.toInt()),
  );

  void _saveChanges() {
    final updated = DiaryEntry(
      color: _color,
      note: _note.text.trim(),
      hashtag: widget.entry.hashtag,
      when: widget.entry.when,
    );
    widget.onUpdate(updated);
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    return Scaffold(
      backgroundColor: const Color(0xFF6B6B6B).withOpacity(.98),
      body: SafeArea(
        child: Stack(
          children: [
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(22, 96, 22, 22),
                child: Container(
                  height: h - 140,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(.35),
                        blurRadius: 16,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 22),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Text(
                              'Title',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${widget.entry.longDate}   ${widget.entry.hhmmA}',
                              style: const TextStyle(
                                color: Colors.black87,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        GestureDetector(
                          onTap: () =>
                              setState(() => _editingColor = !_editingColor),
                          child: Container(
                            height: 66,
                            decoration: BoxDecoration(
                              color: _color,
                              borderRadius: BorderRadius.circular(24),
                            ),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Icon(
                              _editingColor
                                  ? Icons.arrow_drop_up
                                  : Icons.arrow_drop_down,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        if (_editingColor) ...[
                          const SizedBox(height: 12),
                          _rgb('R', _r, (v) {
                            _r = v;
                            _applyRGB();
                          }),
                          _rgb('G', _g, (v) {
                            _g = v;
                            _applyRGB();
                          }),
                          _rgb('B', _b, (v) {
                            _b = v;
                            _applyRGB();
                          }),
                        ],
                        const SizedBox(height: 22),
                        const Text(
                          'Note',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () => setState(() => _editingNote = true),
                            child: SizedBox(
                              width: double.infinity,
                              child: _editingNote
                                  ? TextField(
                                controller: _note,
                                expands: true,
                                maxLines: null,
                                minLines: null,
                                textAlign: TextAlign.start,
                                textAlignVertical: TextAlignVertical.top,
                                autofocus: true,
                                decoration: InputDecoration(
                                  hintText: 'Edit note',
                                  filled: true,
                                  fillColor: Colors.grey.shade100,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                  contentPadding:
                                  const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                ),
                              )
                                  : Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.grey.shade300,
                                    width: 1,
                                  ),
                                ),
                                child: SingleChildScrollView(
                                  child: Text(
                                    widget.entry.note,
                                    style: const TextStyle(
                                      color: Colors.black87,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      height: 1.5,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                          child: SizedBox(
                            width: 220,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                elevation: 3,
                              ),
                              onPressed: () {
                                setState(() {
                                  _editingColor = false;
                                  _editingNote = false;
                                });
                                _saveChanges();
                              },
                              child: const Text(
                                'SAVE',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: Row(
                children: [
                  const SizedBox(width: 18),
                  const _Dot(),
                  const SizedBox(width: 6),
                  const _Dot(),
                  const SizedBox(width: 6),
                  const _Dot(),
                  const Spacer(),
                  IconButton(
                    tooltip: 'Delete',
                    onPressed: widget.onDelete,
                    icon: const Icon(Icons.delete, color: Colors.red, size: 28),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _rgb(String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 26,
          child: Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
        Expanded(
          child: Slider(min: 0, max: 255, value: value, onChanged: onChanged),
        ),
        SizedBox(
          width: 38,
          child: Text(value.toInt().toString(), textAlign: TextAlign.right),
        ),
      ],
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) {
    return Container(
      width: 8,
      height: 8,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
    );
  }
}
