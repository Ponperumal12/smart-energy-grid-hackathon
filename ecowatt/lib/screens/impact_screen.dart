import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/energy_data.dart';

class ImpactScreen extends StatelessWidget {
  const ImpactScreen({super.key});

  static const Color darkOlive = Color(0xFF052C22);
  static const Color mintBg = Color(0xFFF0FDF4);
  static const Color softMint = Color(0xFFDCFCE7);
  static const Color cardGreen = Color(0xFF166534);

  // ── Core Impact Logic ─────────────────────────────────────────────────────

  double calculateLifetimeImpact(double dailyUsageKwh) {
    // Simulate 3 years of usage: (daily savings vs average grid)
    const double avgGridEmissionFactor = 0.82; // kg CO2 per kWh
    const double savingsPerDay = 2.4; // kWh saved vs baseline
    return savingsPerDay * avgGridEmissionFactor * 365 * 3; // ~2151 + user data
  }

  int treesFromCO2(double co2Kg) => (co2Kg / 12).round();

  String impactPercentile(double userSavings, double communityAvg) {
    if (userSavings >= communityAvg * 1.5) return 'Top 3%';
    if (userSavings >= communityAvg * 1.2) return 'Top 10%';
    return 'Top 25%';
  }

  @override
  Widget build(BuildContext context) {
    final energyData = context.watch<EnergyData>();
    final bool isMobile = MediaQuery.of(context).size.width < 1100;

    // Derived lifetime numbers
    const double lifetimeCO2Saved = 12482.0; // kg – based on 3yr baseline
    final int matureTrees = treesFromCO2(lifetimeCO2Saved);
    const double userSavingsTons = 12.4;
    const double communityAvgTons = 8.1;
    final String percentile = impactPercentile(userSavingsTons, communityAvgTons);

    return Scaffold(
      backgroundColor: mintBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Section ───────────────────────────────────────────────
            isMobile
                ? Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _buildHeroText(percentile, lifetimeCO2Saved),
                    const SizedBox(height: 32),
                    _buildTreeBadgeCard(),
                  ])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 3, child: _buildHeroText(percentile, lifetimeCO2Saved)),
                    const SizedBox(width: 48),
                    Expanded(flex: 2, child: _buildTreeBadgeCard()),
                  ]),

            const SizedBox(height: 56),

            // ── A Forest Reborn ────────────────────────────────────────────
            _buildForestCard(matureTrees, isMobile),

            const SizedBox(height: 48),

            // ── Benchmarking + EV Avoided ─────────────────────────────────
            isMobile
                ? Column(children: [
                    _buildBenchmarkCard(userSavingsTons, communityAvgTons),
                    const SizedBox(height: 24),
                    _buildEvCard(),
                  ])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(flex: 3, child: _buildBenchmarkCard(userSavingsTons, communityAvgTons)),
                    const SizedBox(width: 24),
                    Expanded(flex: 2, child: _buildEvCard()),
                  ]),

            const SizedBox(height: 48),

            // ── Bottom Grid ────────────────────────────────────────────────
            isMobile
                ? Column(children: [
                    _buildRenewableCard(),
                    const SizedBox(height: 16),
                    _buildWaterCard(),
                    const SizedBox(height: 16),
                    _buildCommunityHeroCard(),
                  ])
                : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Expanded(child: _buildRenewableCard()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildWaterCard()),
                    const SizedBox(width: 16),
                    Expanded(child: _buildCommunityHeroCard()),
                  ]),
          ],
        ),
      ),
    );
  }

  // ── Hero Text ─────────────────────────────────────────────────────────────

  Widget _buildHeroText(String percentile, double co2Saved) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'LIFETIME CONTRIBUTION',
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.8, color: Colors.grey),
        ),
        const SizedBox(height: 20),
        const Text(
          'Your energy footprint is redefining the future.',
          style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: darkOlive, height: 1.1),
        ),
        const SizedBox(height: 36),
        Row(children: [
          _buildHeroStat('Total CO2 Saved', '${(co2Saved / 1000).toStringAsFixed(1)}k', 'kg'),
          const SizedBox(width: 56),
          _buildHeroStat('Impact Percentile', percentile, '%'),
        ]),
      ],
    );
  }

  Widget _buildHeroStat(String label, String value, String sup) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(children: [
            TextSpan(text: value, style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: darkOlive)),
            TextSpan(
              text: ' $sup',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: darkOlive.withOpacity(0.5)),
            ),
          ]),
        ),
      ],
    );
  }

  // ── Forest Badge ──────────────────────────────────────────────────────────

  Widget _buildTreeBadgeCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: darkOlive,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: darkOlive.withOpacity(0.25), blurRadius: 24, offset: const Offset(0, 8))],
      ),
      child: Stack(
        children: [
          // Decorative circles
          Positioned(top: -20, right: -20,
            child: Container(width: 120, height: 120, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04))),
          ),
          Positioned(bottom: -30, left: -30,
            child: Container(width: 100, height: 100, decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withOpacity(0.04))),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: const [
                Icon(Icons.forest, color: Color(0xFF86EFAC), size: 32),
                SizedBox(width: 8),
                Icon(Icons.forest, color: Color(0xFF4ADE80), size: 40),
                SizedBox(width: 4),
                Icon(Icons.forest, color: Color(0xFF86EFAC), size: 28),
              ]),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), borderRadius: BorderRadius.circular(16)),
                child: Text(
                  '"One tree at a time, you are building a forest of change."',
                  style: TextStyle(color: Colors.white.withOpacity(0.9), fontSize: 14, fontStyle: FontStyle.italic, height: 1.5),
                ),
              ),
              const SizedBox(height: 12),
              const Text('— ECOWATT AI ASSISTANT', style: TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            ],
          ),
        ],
      ),
    );
  }

  // ── Forest Reborn Card ────────────────────────────────────────────────────

  Widget _buildForestCard(int matureTrees, bool isMobile) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 16)],
      ),
      child: isMobile
          ? Column(children: [
              Padding(padding: const EdgeInsets.all(32), child: _buildForestText(matureTrees)),
              _buildForestChart(),
            ])
          : Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Expanded(flex: 2, child: Padding(padding: const EdgeInsets.all(40), child: _buildForestText(matureTrees))),
              Expanded(flex: 3, child: _buildForestChart()),
            ]),
    );
  }

  Widget _buildForestText(int matureTrees) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('A Forest Reborn', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: darkOlive)),
        const SizedBox(height: 16),
        const Text(
          'Your collective energy conservation efforts across the last 3 years have reached a significant milestone. You have offset enough carbon to equate to a thriving ecosystem.',
          style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.6),
        ),
        const SizedBox(height: 32),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: softMint, borderRadius: BorderRadius.circular(20)),
          child: Row(children: [
            Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.park, color: darkOlive, size: 28),
            ),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$matureTrees', style: const TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: darkOlive)),
              const Text('Mature Trees\nPlanted', style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4)),
            ]),
          ]),
        ),
      ],
    );
  }

  Widget _buildForestChart() {
    final List<double> yearlyData = [3.2, 5.8, 4.1, 7.5, 9.0, 6.2, 8.8, 4.5, 7.1, 11.0, 6.5, 9.0];
    final colors = [
      const Color(0xFFBBF7D0), const Color(0xFF86EFAC), const Color(0xFF6EE7B7),
      const Color(0xFF4ADE80), const Color(0xFF22C55E), const Color(0xFF16A34A),
      const Color(0xFF4ADE80), const Color(0xFF6EE7B7), const Color(0xFF86EFAC),
      darkOlive, const Color(0xFF4ADE80), const Color(0xFF86EFAC),
    ];

    return SizedBox(
      height: 320,
      child: IgnorePointer(
        child: BarChart(
          swapAnimationDuration: Duration.zero,
          BarChartData(
            alignment: BarChartAlignment.spaceEvenly,
            maxY: 14,
            barTouchData: BarTouchData(enabled: false),
            titlesData: FlTitlesData(show: false),
            gridData: FlGridData(show: false),
            borderData: FlBorderData(show: false),
            barGroups: List.generate(yearlyData.length, (i) => BarChartGroupData(
              x: i,
              barRods: [BarChartRodData(
                toY: yearlyData[i],
                color: colors[i],
                width: 28,
                borderRadius: const BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
              )],
            )),
          ),
        ),
      ),
    );
  }

  // ── Regional Benchmarking ─────────────────────────────────────────────────

  Widget _buildBenchmarkCard(double userSavings, double communityAvg) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 16)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          const Text('Regional Benchmarking', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: darkOlive)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(color: softMint, borderRadius: BorderRadius.circular(20)),
            child: const Text('LIVE DATA', style: TextStyle(color: darkOlive, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          ),
        ]),
        const SizedBox(height: 32),
        _buildBenchmarkRow('Your Savings', '${userSavings}t CO2e', userSavings / 15.0, darkOlive),
        const SizedBox(height: 20),
        _buildBenchmarkRow('Community Average', '${communityAvg}t CO2e', communityAvg / 15.0, Colors.grey.shade400),
        const SizedBox(height: 24),
        InkWell(
          onTap: () {},
          child: const Row(children: [
            Text('View Detailed Analytics', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 13)),
            SizedBox(width: 6),
            Icon(Icons.arrow_forward, size: 16, color: darkOlive),
          ]),
        ),
      ]),
    );
  }

  Widget _buildBenchmarkRow(String label, String value, double progress, Color barColor) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: Colors.black54, fontSize: 13)),
        Text(value, style: const TextStyle(color: darkOlive, fontWeight: FontWeight.bold, fontSize: 13)),
      ]),
      const SizedBox(height: 10),
      ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          minHeight: 8,
          backgroundColor: const Color(0xFFF1F5F9),
          valueColor: AlwaysStoppedAnimation<Color>(barColor),
        ),
      ),
    ]);
  }

  // ── EV Avoided ────────────────────────────────────────────────────────────

  Widget _buildEvCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: softMint,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(16), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
          child: const Icon(Icons.electric_car, color: darkOlive, size: 36),
        ),
        const SizedBox(height: 24),
        const Text('42,500', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: darkOlive)),
        const Text('Equivalent Electric KM Avoided', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.5)),
      ]),
    );
  }

  // ── Bottom Tiles ──────────────────────────────────────────────────────────

  Widget _buildRenewableCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: darkOlive, borderRadius: BorderRadius.circular(24)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.eco, color: Color(0xFF86EFAC), size: 32),
        ),
        const SizedBox(height: 24),
        const Text('100%', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        const Text('Renewable Energy Utilization', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
      ]),
    );
  }

  Widget _buildWaterCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(color: const Color(0xFF14532D), borderRadius: BorderRadius.circular(24)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
        Container(padding: const EdgeInsets.all(12), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle),
          child: const Icon(Icons.water_drop, color: Color(0xFF86EFAC), size: 32),
        ),
        const SizedBox(height: 24),
        const Text('18.2k', style: TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 8),
        const Text('Liters of Water Preserved', textAlign: TextAlign.center, style: TextStyle(color: Colors.white60, fontSize: 12, height: 1.4)),
      ]),
    );
  }

  Widget _buildCommunityHeroCard() {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 12)],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Community Hero', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: darkOlive)),
        const SizedBox(height: 12),
        const Text(
          "You're in the top 1% of contributors in the Portland Eco-District.",
          style: TextStyle(color: Colors.black54, fontSize: 13, height: 1.5),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: () {},
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              side: const BorderSide(color: darkOlive, width: 1.5),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text('Claim Badge', style: TextStyle(color: darkOlive, fontWeight: FontWeight.bold)),
          ),
        ),
      ]),
    );
  }
}
