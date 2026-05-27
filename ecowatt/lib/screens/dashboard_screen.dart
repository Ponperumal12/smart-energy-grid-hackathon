import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/energy_data.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  static const Color darkOlive = Color(0xFF052C22);
  static const Color mintBg = Color(0xFFDEFBE1);
  static const Color offWhite = Color(0xFFF7FDF9);

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 1200;

    return Consumer<EnergyData>(
      builder: (context, data, _) {
        final bool isEcoGood = data.ecoScore > 80;

        return Scaffold(
          backgroundColor: offWhite,
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── 1. Header ──────────────────────────────────────────────
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Good morning, Rocky.',
                      style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: darkOlive, letterSpacing: -1.0),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isEcoGood
                          ? 'Your home is breathing easy.'
                          : 'Alert: High energy demand detected.',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w600,
                        color: isEcoGood ? darkOlive.withOpacity(0.45) : Colors.orange.shade700,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'AI analysis suggests a 12% potential saving today by shifting your\nlaundry cycle to 3:00 PM when solar production peaks.',
                      style: TextStyle(fontSize: 14, color: Colors.black45, height: 1.6),
                    ),
                  ],
                ),

                const SizedBox(height: 48),

                // ── 2. KPI Cards ───────────────────────────────────────────
                isMobile
                    ? Column(children: [
                        _buildUsageCard(data),
                        const SizedBox(height: 24),
                        _buildCarbonCard(data),
                        const SizedBox(height: 24),
                        _buildEcoScoreCard(data),
                      ])
                    : IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Expanded(child: _buildUsageCard(data)),
                            const SizedBox(width: 24),
                            Expanded(child: _buildCarbonCard(data)),
                            const SizedBox(width: 24),
                            Expanded(child: _buildEcoScoreCard(data)),
                          ],
                        ),
                      ),

                const SizedBox(height: 48),

                // ── 3. Activity + Side Panel ───────────────────────────────
                isMobile
                    ? Column(children: [
                        _buildActivityGraph(data),
                        const SizedBox(height: 32),
                        _buildCoachTipCard(),
                        const SizedBox(height: 32),
                        _buildCommunityCard(data),
                      ])
                    : Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: _buildActivityGraph(data)),
                          const SizedBox(width: 32),
                          Expanded(
                            flex: 2,
                            child: Column(children: [
                              _buildCoachTipCard(),
                              const SizedBox(height: 24),
                              _buildCommunityCard(data),
                            ]),
                          ),
                        ],
                      ),

                const SizedBox(height: 56),

                // ── 4. Leaks Detected ──────────────────────────────────────
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('EFFICIENCY', style: TextStyle(fontSize: 10, letterSpacing: 1.6, color: Colors.grey, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 6),
                        const Text('Energy Leaks Detected', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: darkOlive)),
                      ],
                    ),
                    TextButton(
                      onPressed: () {},
                      child: const Text('View All Analysis', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                data.detectedLeaks.isEmpty
                    ? const Text('No leaks detected! Great job.', style: TextStyle(color: Colors.grey))
                    : isMobile
                        ? Column(
                            children: data.detectedLeaks
                                .map((l) => Padding(
                                      padding: const EdgeInsets.only(bottom: 16),
                                      child: _buildLeakCard(l),
                                    ))
                                .toList())
                        : Wrap(
                            spacing: 24,
                            runSpacing: 24,
                            children: data.detectedLeaks.map((l) => SizedBox(width: 280, child: _buildLeakCard(l))).toList(),
                          ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ── Widget Builders ──────────────────────────────────────────────────────

  Widget _buildUsageCard(EnergyData data) {
    return _kpiCard(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: mintBg, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.bolt, color: darkOlive, size: 26),
      ),
      pill: _pill('+2.4% from yesterday', const Color(0xFFD1FAE5), darkOlive),
      label: "Today's Usage",
      value: data.totalUsage.toStringAsFixed(1),
      unit: ' kWh',
    );
  }

  Widget _buildCarbonCard(EnergyData data) {
    return _kpiCard(
      icon: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: mintBg, borderRadius: BorderRadius.circular(12)),
        child: const Text('CO₂', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 15)),
      ),
      pill: _pill('Offsetting 2 trees', darkOlive, Colors.white),
      label: 'Carbon Emitted',
      value: data.carbonEmitted.toStringAsFixed(1),
      unit: ' kg CO2',
    );
  }

  Widget _kpiCard({required Widget icon, required Widget pill, required String label, required String value, required String unit}) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [icon, pill]),
          const SizedBox(height: 28),
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(children: [
              TextSpan(text: value, style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: darkOlive)),
              TextSpan(text: unit, style: TextStyle(fontSize: 15, color: darkOlive.withOpacity(0.55), fontWeight: FontWeight.bold)),
            ]),
          )
        ],
      ),
    );
  }

  Widget _pill(String text, Color bg, Color fg) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(20)),
        child: Text(text, style: TextStyle(color: fg, fontSize: 10, fontWeight: FontWeight.bold)),
      );

  Widget _buildEcoScoreCard(EnergyData data) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Eco Score', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 24),
          Center(
            child: SizedBox(
              width: 140, height: 140,
              child: Stack(fit: StackFit.expand, children: [
                CircularProgressIndicator(
                  value: data.ecoScore / 100,
                  strokeWidth: 10,
                  backgroundColor: const Color(0xFFF0FDF4),
                  valueColor: const AlwaysStoppedAnimation<Color>(darkOlive),
                ),
                Center(
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text(data.ecoScore.toString(), style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: darkOlive)),
                    const Text('EXCELLENT', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
                  ]),
                )
              ]),
            ),
          ),
          const SizedBox(height: 24),
          Row(children: [
            Expanded(child: _miniStatCard('Top 5%', 'RANK')),
            const SizedBox(width: 12),
            Expanded(child: _miniStatCard('12 Days', 'STREAK')),
          ])
        ],
      ),
    );
  }

  Widget _miniStatCard(String value, String label) => Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
        decoration: BoxDecoration(color: offWhite, borderRadius: BorderRadius.circular(12)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.0)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: darkOlive)),
        ]),
      );

  Widget _buildActivityGraph(EnergyData data) {
    final double maxY = data.activityData.reduce((a, b) => a > b ? a : b) + 1;
    final barGroups = List.generate(data.activityData.length, (i) {
      return BarChartGroupData(x: i, barRods: [
        BarChartRodData(
          toY: data.activityData[i],
          color: i == 14 ? darkOlive : const Color(0xFFC6F6D5),
          width: 14,
          borderRadius: BorderRadius.circular(4),
        )
      ]);
    });

    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 16)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: const [
              Text('Energy Activity', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkOlive)),
              SizedBox(height: 4),
              Text('Last 24 hours consumption flow', style: TextStyle(fontSize: 12, color: Colors.grey)),
            ]),
            Container(
              decoration: BoxDecoration(color: offWhite, borderRadius: BorderRadius.circular(20)),
              child: Row(children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Live', style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(color: darkOlive, borderRadius: BorderRadius.circular(20)),
                  child: const Text('History', style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
                ),
              ]),
            )
          ]),
          const SizedBox(height: 48),
          SizedBox(
            height: 220,
            child: IgnorePointer(
              child: BarChart(
                swapAnimationDuration: Duration.zero,
                BarChartData(
                  alignment: BarChartAlignment.spaceEvenly,
                  maxY: maxY,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (val, meta) {
                          const style = TextStyle(color: Colors.grey, fontSize: 10, fontWeight: FontWeight.bold);
                          String text = '';
                          if (val == 0) text = '00:00';
                          else if (val == 6) text = '06:00';
                          else if (val == 12) text = '12:00';
                          else if (val == 18) text = '18:00';
                          else if (val == 23) text = '23:59';
                          return SideTitleWidget(meta: meta, child: Text(text, style: style));
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 2,
                    getDrawingHorizontalLine: (v) => FlLine(color: Colors.grey.shade100, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: barGroups,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCoachTipCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF063825), darkOlive]),
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: darkOlive.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.12), shape: BoxShape.circle), child: const Icon(Icons.psychology, color: Colors.white, size: 20)),
          const SizedBox(width: 12),
          const Text('Coach Tip', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 20),
        const Text(
          '"Reducing your AC temperature by just 2°C while the sun is down will save you approximately 15% on tonight\'s grid pull."',
          style: TextStyle(color: Colors.white, fontSize: 15, height: 1.55),
        ),
        const SizedBox(height: 24),
        Row(children: const [
          Text('Apply Optimization', style: TextStyle(color: mintBg, fontWeight: FontWeight.bold)),
          SizedBox(width: 6),
          Icon(Icons.arrow_forward, color: mintBg, size: 16),
        ]),
      ]),
    );
  }

  Widget _buildCommunityCard(EnergyData data) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: mintBg, shape: BoxShape.circle), child: const Icon(Icons.public, color: darkOlive, size: 18)),
          const SizedBox(width: 12),
          const Text('Community Impact', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 16)),
        ]),
        const SizedBox(height: 24),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Global Goal', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 13)),
          Text('${(data.communityGoal * 100).toInt()}%', style: const TextStyle(color: darkOlive, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: data.communityGoal, minHeight: 8, backgroundColor: const Color(0xFFF0FDF4), valueColor: const AlwaysStoppedAnimation<Color>(darkOlive)),
        ),
        const SizedBox(height: 20),
        const Text('EcoWatt users have collectively saved enough energy to power 1,200 schools for a year.', style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.5)),
      ]),
    );
  }

  Widget _buildLeakCard(EnergyLeak leak) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Container(padding: const EdgeInsets.all(10), decoration: BoxDecoration(color: offWhite, shape: BoxShape.circle), child: Icon(leak.icon, color: darkOlive, size: 20)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: leak.color.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
            child: Text(leak.severity.toUpperCase(), style: TextStyle(color: leak.color, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
          ),
        ]),
        const SizedBox(height: 20),
        Text(leak.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: darkOlive)),
        const SizedBox(height: 8),
        Text(leak.description, style: const TextStyle(color: Colors.black45, fontSize: 12, height: 1.5)),
      ]),
    );
  }
}
