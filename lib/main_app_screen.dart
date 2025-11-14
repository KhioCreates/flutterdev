import 'package:asflutter/screens/color_mixer_screen.dart';
import 'package:flutter/material.dart';
import 'package:asflutter/screens/saved_colors_screen.dart';
import 'package:asflutter/screens/color_diary_screen.dart';
import 'package:asflutter/screens/weather_screen.dart';
import 'package:asflutter/screens/account_screen.dart';
import 'package:asflutter/screens/live_message_board_screen.dart';

const double kCustomBottomBarHeight = 110;

class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  int _index = 0;

  final GlobalKey<ColorDiaryScreenState> _diaryKey =
  GlobalKey<ColorDiaryScreenState>();
  late final ColorDiaryScreen _diaryScreen = ColorDiaryScreen(key: _diaryKey);

  void _onColorSaved() {
    setState(() {
      _index = 1; // Switch to Saved Colors tab
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      const ColorMixerScreen(), // 0 Mixer
      const SavedColorsScreen(), // 1 Saved
      const LiveMessageBoardScreen(), // 2 Live Chat
      _diaryScreen, // 3 Diary (persistent)
      const WeatherScreen(), // 4 Weather
      const AccountScreen(), // 5 Account
    ];

    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return Scaffold(
      backgroundColor: const Color(0xFF6B6B6B),
      body: SafeArea(
        child: Stack(
          children: [
            Positioned.fill(
              bottom: kCustomBottomBarHeight + bottomInset,
              child: IndexedStack(index: _index, children: pages),
            ),
            if (_index == 3)
              Positioned(
                right: 18,
                bottom: kCustomBottomBarHeight + bottomInset + 16,
                child: GestureDetector(
                  onTap: () => _diaryKey.currentState?.openQuickAdd(),
                  child: Container(
                    width: 66,
                    height: 66,
                    decoration: BoxDecoration(
                      color: const Color(0xFF8B8B8B),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(.35),
                          blurRadius: 12,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.add, color: Colors.white, size: 36),
                  ),
                ),
              ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: SizedBox(
                height: kCustomBottomBarHeight + bottomInset,
                child: SafeArea(
                  top: false,
                  child: _BottomBar(
                    items: const [
                      _BottomItem(
                        'assets/images/colormixer.png',
                        'Color Mixer',
                      ),
                      _BottomItem(
                        'assets/images/savedcolor.png',
                        'Saved Colors',
                      ),
                      _BottomItem('assets/images/account.png', 'Live Chat'),
                      _BottomItem(
                        'assets/images/colordiary.png',
                        'Color Diary',
                      ),
                      _BottomItem('assets/images/weather.png', 'Weather'),
                      _BottomItem('assets/images/account.png', 'Account'),
                    ],
                    selectedIndex: _index,
                    onTap: (i) => setState(() => _index = i),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  final List<_BottomItem> items;
  final int selectedIndex;
  final ValueChanged<int> onTap;

  const _BottomBar({
    required this.items,
    required this.selectedIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final h = c.maxHeight;
        final double bubbleSize = (h - (8 + 6 + 16 + 4)).clamp(40.0, 60.0);


        return Container(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
          decoration: const BoxDecoration(
            color: Color(0xFF595959),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(26),
              topRight: Radius.circular(26),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (var i = 0; i < items.length; i++)
                _BottomButton(
                  item: items[i],
                  selected: i == selectedIndex,
                  onTap: () => onTap(i),
                  size: bubbleSize,
                ),
            ],
          ),
        );
      },
    );
  }
}

class _BottomItem {
  final String assetPath;
  final String label;
  const _BottomItem(this.assetPath, this.label);
}

class _BottomButton extends StatelessWidget {
  final _BottomItem item;
  final bool selected;
  final VoidCallback onTap;
  final double size;

  const _BottomButton({
    required this.item,
    required this.selected,
    required this.onTap,
    required this.size,
  });

  @override
  Widget build(BuildContext context) {
    final bubble = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF7A7A7A) : const Color(0xFF4F4F4F),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(.35),
            blurRadius: 8,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: FittedBox(
          fit: BoxFit.contain,
          child: Image.asset(
            item.assetPath,
            errorBuilder: (_, __, ___) =>
            const Icon(Icons.image_not_supported, color: Colors.white),
          ),
        ),
      ),
    );

    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          bubble,
          const SizedBox(height: 6),
          SizedBox(
            height: 16,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                item.label,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
