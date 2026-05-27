import 'package:flutter/material.dart';
import 'dashboard_screen.dart';
import 'predictions_screen.dart';
import 'energy_leaks_screen.dart';
import 'carbon_tracker_screen.dart';
import 'ai_coach_screen.dart';
import 'rewards_screen.dart';
import 'community_screen.dart';
import 'trading_screen.dart';
import 'impact_screen.dart';

class DummyScreen extends StatelessWidget {
  final String title;
  const DummyScreen(this.title, {super.key});
  @override
  Widget build(BuildContext context) => Center(child: Text(title, style: Theme.of(context).textTheme.headlineMedium));
}

class NavItem extends StatefulWidget {
  final IconData icon;
  final String title;
  final bool isSelected;
  final VoidCallback onTap;

  const NavItem({
    super.key,
    required this.icon,
    required this.title,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<NavItem> createState() => _NavItemState();
}

class _NavItemState extends State<NavItem> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bgColor = widget.isSelected
        ? const Color(0xFF22C55E)
        : _isHovered
            ? const Color(0xFF22C55E).withOpacity(0.1)
            : Colors.transparent;

    final textColor = widget.isSelected ? Colors.white : const Color(0xFF475569);
    final iconColor = widget.isSelected ? Colors.white : const Color(0xFF64748B);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.only(bottom: 8),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Stack(
            children: [
              if (widget.isSelected)
                Positioned(
                  left: 0,
                  top: 0,
                  bottom: 0,
                  child: Container(
                    width: 4,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(8),
                        bottomLeft: Radius.circular(8),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    Icon(widget.icon, color: iconColor, size: 20),
                    const SizedBox(width: 12),
                    Text(
                      widget.title,
                      style: TextStyle(
                        color: textColor,
                        fontWeight: widget.isSelected ? FontWeight.bold : FontWeight.w500,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AnimatedOptimizeButton extends StatefulWidget {
  const AnimatedOptimizeButton({super.key});
  @override
  State<AnimatedOptimizeButton> createState() => _AnimatedOptimizeButtonState();
}

class _AnimatedOptimizeButtonState extends State<AnimatedOptimizeButton> {
  bool _isHovered = false;
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTapDown: (_) => setState(() => _isPressed = true),
        onTapUp: (_) => setState(() => _isPressed = false),
        onTapCancel: () => setState(() => _isPressed = false),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF16A34A), // Richer green for bottom button
            borderRadius: BorderRadius.circular(12),
            boxShadow: _isHovered && !_isPressed
                ? [
                    BoxShadow(
                      color: const Color(0xFF16A34A).withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    )
                  ]
                : [],
          ),
          child: Center(
            child: AnimatedScale(
              scale: _isPressed ? 0.95 : 1.0,
              duration: const Duration(milliseconds: 100),
              child: const Text(
                'Optimize Now',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _selectedIndex = 0;


  final List<String> _titles = ['Dashboard', 'Predictions', 'Carbon Tracker', 'Rewards', 'Energy Leaks', 'Community', 'Trading', 'AI Coach', 'Impact'];

  final List<IconData> _icons = [
    Icons.dashboard, Icons.auto_graph, Icons.cloud, Icons.star, Icons.warning, Icons.people, Icons.swap_horiz, Icons.person, Icons.public
  ];

  @override
  Widget build(BuildContext context) {
    // ── Lazily built here so that Provider context is always available ────────
    final List<Widget> screens = [
      const DashboardScreen(),
      const PredictionsScreen(),
      const CarbonTrackerScreen(),
      const RewardsScreen(),
      const EnergyLeaksScreen(),
      const CommunityScreen(),
      const TradingScreen(),
      const AiCoachScreen(),
      const ImpactScreen(),
    ];

    bool isWide = MediaQuery.of(context).size.width > 800;

    Widget sidebar = Container(
      width: 250,
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(right: BorderSide(color: Color(0xFFE2E8F0))), // Slate 200 line separating sidebar
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.eco, color: Color(0xFF22C55E), size: 32),
              SizedBox(width: 8),
              Text(
                'EcoWatt',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
            ],
          ),
          const SizedBox(height: 48),
          Expanded(
            child: ListView.builder(
              itemCount: _titles.length,
              itemBuilder: (context, index) {
                return NavItem(
                  icon: _icons[index],
                  title: _titles[index],
                  isSelected: _selectedIndex == index,
                  onTap: () {
                    setState(() => _selectedIndex = index);
                    if (!isWide && Navigator.canPop(context)) Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          const AnimatedOptimizeButton(),
        ],
      ),
    );

    return Scaffold(
      appBar: isWide ? null : AppBar(
        title: Text(_titles[_selectedIndex], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF1E293B),
        elevation: 1,
        shadowColor: Colors.black12,
      ),
      drawer: isWide ? null : Drawer(child: sidebar),
      body: Row(
        children: [
          if (isWide) sidebar,
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: screens[_selectedIndex],
            ),
          ),
        ],
      ),
    );
  }
}
