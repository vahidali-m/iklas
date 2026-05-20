import 'package:flutter/material.dart';
import 'package:noor_al_tarikh/app_theme.dart';
import 'package:noor_al_tarikh/audio_player_provider.dart';
import 'package:noor_al_tarikh/bookmarkscreen.dart';
import 'package:noor_al_tarikh/historyscreen.dart';
import 'package:noor_al_tarikh/main_screen.dart';
import 'package:noor_al_tarikh/miniplayer.dart';
import 'package:provider/provider.dart';


class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  // Not const because screens might have non-const constructors
  final List<Widget> _screens = [
    const HomeScreen(),
    const BookmarksScreen(),
    const HistoryScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AudioPlayerProvider>();

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppTheme.midnightBlue,
              border: Border(
                top: BorderSide(color: AppTheme.divider, width: 0.5),
              ),
            ),
            child: BottomNavigationBar(
              currentIndex: _currentIndex,
              onTap: (i) => setState(() => _currentIndex = i),
              backgroundColor: Colors.transparent,
              elevation: 0,
              selectedLabelStyle: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.5,
              ),
              unselectedLabelStyle: const TextStyle(
                fontSize: 11,
                letterSpacing: 0.5,
              ),
              items: [
                _navItem(Icons.mosque_rounded, 'Discover', 0),
                _navItem(Icons.bookmark_rounded, 'Bookmarks', 1),
                _navItem(Icons.history_rounded, 'History', 2),
              ],
            ),
          ),
        ],
      ),
    );
  }

  BottomNavigationBarItem _navItem(IconData icon, String label, int index) {
    final isSelected = _currentIndex == index;
    return BottomNavigationBarItem(
      icon: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.golden.withOpacity(0.12)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Icon(icon, size: 22),
      ),
      label: label,
    );
  }
}