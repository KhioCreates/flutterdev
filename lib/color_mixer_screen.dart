import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:asflutter/models/saved_color_item.dart';
import 'package:asflutter/services/firestore_service.dart';

class ColorMixerExactScreen extends StatefulWidget {
  final VoidCallback? onColorSaved;
  const ColorMixerExactScreen({super.key, this.onColorSaved});

  @override
  State<ColorMixerExactScreen> createState() => _ColorMixerExactScreenState();
}

class _ColorMixerExactScreenState extends State<ColorMixerExactScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  Color c1 = const Color(0xFFFF3131); // red bar in your mock
  Color c2 = const Color(0xFF38B6FF); // blue bar in your mock
  Color? mixed; // computed when user taps MIX

  String hex(Color c) =>
      '#${c.red.toRadixString(16).padLeft(2, '0')}${c.green.toRadixString(16).padLeft(2, '0')}${c.blue.toRadixString(16).padLeft(2, '0')}'
          .toUpperCase();

  String rgb(Color c) => '(${c.red}, ${c.green}, ${c.blue})';

  Color mix(Color a, Color b, [double t = .5]) {
    final r = (a.red * (1 - t) + b.red * t).round().clamp(0, 255);
    final g = (a.green * (1 - t) + b.green * t).round().clamp(0, 255);
    final b2 = (a.blue * (1 - t) + b.blue * t).round().clamp(0, 255);
    return Color.fromARGB(255, r, g, b2);
  }

  void _openPicker(Color current, ValueChanged<Color> onChanged) {
    Color temp = current;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Pick a color'),
        content: SingleChildScrollView(
          child: ColorPicker(
            pickerColor: current,
            onColorChanged: (c) => temp = c,
            enableAlpha: false,
            displayThumbColor: true,
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () {
                onChanged(temp);
                Navigator.pop(context);
              },
              child: const Text('Select')),
        ],
      ),
    );
  }

  void _showSaveDialog() {
    if (mixed == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please mix a color first')),
      );
      return;
    }

    final nameController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Save Color'),
        content: TextField(
          controller: nameController,
          decoration: const InputDecoration(hintText: 'Enter a name for the color'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (nameController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a name')),
                );
                return;
              }
              final newItem = SavedColorItem(
                color: mixed!,
                name: nameController.text.trim(),
                savedAt: DateTime.now(),
              );
              _firestoreService.addSavedColor(newItem);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Saved to collection')),
              );
              widget.onColorSaved?.call();
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const panel = Color(0xFF757575);
    const card = Color(0xFF676767);

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 140),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Column(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.25),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
              ),
              const SizedBox(height: 8),
              const Text(
                'Color Mix Lab',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .3,
                  shadows: [
                    Shadow(
                      color: Colors.black38,
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 12),
            padding: const EdgeInsets.fromLTRB(12, 18, 12, 22),
            decoration: BoxDecoration(
              color: panel,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.25),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              children: [
                const _PanelTitle('Pick First Color'),
                const SizedBox(height: 12),
                _ColorBar(
                  color: c1,
                  onTap: () => _openPicker(c1, (c) => setState(() => c1 = c)),
                ),
                const SizedBox(height: 10),
                _SmallSpec(label: 'HEX', value: hex(c1)),
                _SmallSpec(label: 'RGB', value: rgb(c1)),
                const SizedBox(height: 26),
                const _PanelTitle('Pick Second Color'),
                const SizedBox(height: 12),
                _ColorBar(
                  color: c2,
                  onTap: () => _openPicker(c2, (c) => setState(() => c2 = c)),
                ),
                const SizedBox(height: 10),
                _SmallSpec(label: 'HEX', value: hex(c2)),
                _SmallSpec(label: 'RGB', value: rgb(c2)),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _PillOutlineButton(
            label: 'MIX',
            onPressed: () => setState(() => mixed = mix(c1, c2, .5)),
          ),
          const SizedBox(height: 24),
          const _CardHeader('Mixed Color'),
          const SizedBox(height: 8),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 18),
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(.25),
                  blurRadius: 14,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  width: 220,
                  height: 150,
                  decoration: BoxDecoration(
                    color: mixed ?? const Color(0xFFC48A9E),
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Rosy Brown',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'HEX ${hex(mixed ?? const Color(0xFFC48A9E))}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'RGB ${rgb(mixed ?? const Color(0xFFC48A9E))}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final v = hex(mixed ?? const Color(0xFFC48A9E));
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(SnackBar(content: Text('Copied $v')));
                  },
                  icon: const Icon(Icons.content_paste, color: Colors.white),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _PillOutlineButton(
            label: 'SAVE',
            onPressed: _showSaveDialog,
          ),
        ],
      ),
    );
  }
}

class _PanelTitle extends StatelessWidget {
  final String text;
  const _PanelTitle(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: .2,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _ColorBar extends StatelessWidget {
  final Color color;
  final VoidCallback onTap;
  const _ColorBar({required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 70,
        margin: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.20),
              blurRadius: 10,
              offset: const Offset(0, 6),
            ),
          ],
        ),
      ),
    );
  }
}

class _SmallSpec extends StatelessWidget {
  final String label;
  final String value;
  const _SmallSpec({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Text(
      '$label : $value',
      style: const TextStyle(
        color: Colors.white,
        fontWeight: FontWeight.w800,
        fontSize: 16,
        letterSpacing: .3,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _CardHeader extends StatelessWidget {
  final String text;
  const _CardHeader(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: const TextStyle(
        color: Colors.white,
        fontSize: 22,
        fontWeight: FontWeight.w800,
        letterSpacing: .2,
      ),
      textAlign: TextAlign.center,
    );
  }
}

class _PillOutlineButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  const _PillOutlineButton({required this.label, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 300,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(26),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(26),
              side: BorderSide(color: Colors.white.withOpacity(.9), width: 2.5),
            ),
            padding: const EdgeInsets.symmetric(vertical: 18),
            elevation: 0,
          ),
          onPressed: onPressed,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              letterSpacing: .6,
            ),
          ),
        ),
      ),
    );
  }
}
