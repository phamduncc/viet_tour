import 'package:flutter/material.dart';

import 'favorites_screen.dart';
import 'home_screen.dart';
import 'itineraries_screen.dart';
import 'journal_screen.dart';
import 'quiz_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  final _navKeys = List.generate(5, (_) => GlobalKey<NavigatorState>());

  void _onTap(int newIndex) {
    if (newIndex == _index) {
      _navKeys[newIndex].currentState?.popUntil((route) => route.isFirst);
      return;
    }
    setState(() => _index = newIndex);
  }

  Future<bool> _onWillPop() async {
    final currentNav = _navKeys[_index].currentState;
    if (currentNav == null) return true;

    if (await currentNav.maybePop()) return false;

    if (_index != 0) {
      setState(() => _index = 0);
      return false;
    }

    return true;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        body: IndexedStack(
          index: _index,
          children: [
            _TabNavigator(
              navigatorKey: _navKeys[0],
              builder: (_) => const HomeScreen(),
            ),
            _TabNavigator(
              navigatorKey: _navKeys[1],
              builder: (_) => const ItinerariesScreen(),
            ),
            _TabNavigator(
              navigatorKey: _navKeys[2],
              builder: (_) => const JournalScreen(),
            ),
            _TabNavigator(
              navigatorKey: _navKeys[3],
              builder: (_) => const FavoritesScreen(),
            ),
            _TabNavigator(
              navigatorKey: _navKeys[4],
              builder: (_) => const QuizScreen(),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          top: false,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: colorScheme.surface,
              border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
            ),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: _onTap,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.route_outlined),
                  selectedIcon: Icon(Icons.route),
                  label: 'Lịch trình',
                ),
                NavigationDestination(
                  icon: Icon(Icons.book_outlined),
                  selectedIcon: Icon(Icons.book),
                  label: 'Nhật ký',
                ),
                NavigationDestination(
                  icon: Icon(Icons.favorite_outline),
                  selectedIcon: Icon(Icons.favorite),
                  label: 'Yêu thích',
                ),
                NavigationDestination(
                  icon: Icon(Icons.quiz_outlined),
                  selectedIcon: Icon(Icons.quiz),
                  label: 'Quiz',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TabNavigator extends StatelessWidget {
  final GlobalKey<NavigatorState> navigatorKey;
  final WidgetBuilder builder;

  const _TabNavigator({
    required this.navigatorKey,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: navigatorKey,
      onGenerateRoute: (settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: builder,
        );
      },
    );
  }
}
