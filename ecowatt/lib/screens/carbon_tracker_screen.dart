import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class CarbonTrackerScreen extends StatelessWidget {
  const CarbonTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth >= 1000;
        bool isTablet = constraints.maxWidth >= 600 && constraints.maxWidth < 1000;

        return SingleChildScrollView(
          padding: EdgeInsets.all(isWide ? 32 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              if (isWide)
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: _buildHeaderContent(context)),
                    const SizedBox(width: 32),
                    _buildIntensityBadge(),
                  ],
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderContent(context),
                    const SizedBox(height: 24),
                    _buildIntensityBadge(),
                  ],
                ),
                
              const SizedBox(height: 48),

              // Main Graph & Breakdowns
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildEmissionChartCard(context)),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          _buildCategoryBreakdownCard(context),
                          const SizedBox(height: 24),
                          _buildGridImpactCard(),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildEmissionChartCard(context),
                    const SizedBox(height: 24),
                    _buildCategoryBreakdownCard(context),
                    const SizedBox(height: 24),
                    _buildGridImpactCard(),
                  ],
                ),
                
              const SizedBox(height: 32),
              
              // Key Metrics Row
              isWide || isTablet
                ? Row(
                    children: [
                      Expanded(child: _buildMetricCard(context, 'TOTAL OFFSET', '1.2 Tons', 'Equivalent to 48 trees planted')),
                      const SizedBox(width: 24),
                      Expanded(child: _buildMetricCard(context, 'GRID SAVINGS', '\$142.50', 'Saved by shifting peak usage')),
                      const SizedBox(width: 24),
                      Expanded(child: _buildMetricCard(context, 'COMMUNITY RANK', 'Top 12%', 'More efficient than your neighbors')),
                    ],
                  )
                : Column(
                    children: [
                      _buildMetricCard(context, 'TOTAL OFFSET', '1.2 Tons', 'Equivalent to 48 trees planted'),
                      const SizedBox(height: 16),
                      _buildMetricCard(context, 'GRID SAVINGS', '\$142.50', 'Saved by shifting peak usage'),
                      const SizedBox(height: 16),
                      _buildMetricCard(context, 'COMMUNITY RANK', 'Top 12%', 'More efficient than your neighbors'),
                    ],
                  ),
                  
              const SizedBox(height: 32),
              
              // Bottom Banner Area
              _buildInsightBanner(context, isWide),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeaderContent(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'IMPACT REPORT',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Color(0xFF166534)),
        ),
        const SizedBox(height: 8),
        Text('Carbon Tracker', style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 42, color: const Color(0xFF1E293B))),
        const SizedBox(height: 16),
        Text(
          'Visualizing your household\'s ecological footprint. Our AI calculates your\nemissions based on real-time grid intensity and appliance usage.',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF475569), height: 1.5),
        ),
      ],
    );
  }

  Widget _buildIntensityBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Very light slate
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('CURRENT INTENSITY', style: TextStyle(color: Color(0xFF64748B), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              SizedBox(height: 4),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: '124 ', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF166534))),
                    TextSpan(text: 'gCO2/kWh', style: TextStyle(fontSize: 14, color: Color(0xFF1E293B), fontWeight: FontWeight.w500)),
                  ],
                )
              )
            ],
          ),
          const SizedBox(width: 24),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Color(0xFFBBF7D0), shape: BoxShape.circle),
            child: const Icon(Icons.eco, color: Color(0xFF16A34A)),
          )
        ],
      ),
    );
  }

  Widget _styledCard({required Widget child, Color? color, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 16)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Padding(padding: padding ?? const EdgeInsets.all(32), child: child),
      ),
    );
  }

  Widget _buildEmissionChartCard(BuildContext context) {
    return _styledCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Emission Over Time', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Color(0xFF1E293B))),
                  const SizedBox(height: 4),
                  const Text('Measured in Kg of CO2 equivalent', style: TextStyle(color: Color(0xFF64748B), fontSize: 13)),
                ],
              ),
              Container(
                decoration: BoxDecoration(color: const Color(0xFFF1F5F9), borderRadius: BorderRadius.circular(20)),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(color: const Color(0xFF06402B), borderRadius: BorderRadius.circular(20)),
                      child: const Text('Daily', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                      decoration: BoxDecoration(color: Colors.transparent, borderRadius: BorderRadius.circular(20)),
                      child: const Text('Weekly', style: TextStyle(color: Color(0xFF475569), fontWeight: FontWeight.bold, fontSize: 13)),
                    ),
                  ],
                ),
              )
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            height: 250,
            child: LineChart(
              LineChartData(
                minX: 0, maxX: 6,
                minY: 0, maxY: 10,
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => const FlLine(color: Color(0xFFF8FAFC), strokeWidth: 1),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 30,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold);
                        const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
                        if(value.toInt() >= 0 && value.toInt() <= 6) {
                           return SideTitleWidget(meta: meta, space: 10, child: Text(days[value.toInt()], style: style));
                        }
                        return const SizedBox();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: const [
                      FlSpot(0, 2),
                      FlSpot(1, 3.5),
                      FlSpot(2, 2.5),
                      FlSpot(3, 4.5),
                      FlSpot(4, 7),
                      FlSpot(5, 1.5),
                      FlSpot(6, 6),
                    ],
                    isCurved: true,
                    color: const Color(0xFF22C55E).withOpacity(0.5),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, data) => spot.x == 4, // highlight FRI
                      getDotPainter: (spot, percent, data, index) {
                        return FlDotCirclePainter(radius: 6, color: const Color(0xFF166534), strokeWidth: 2, strokeColor: Colors.white);
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF22C55E).withOpacity(0.2),
                          const Color(0xFF22C55E).withOpacity(0.0),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryRow(IconData icon, String title, String percentage, double fraction) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(8)),
            child: Icon(icon, color: const Color(0xFF166534), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF1E293B))),
                    Text(percentage, style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
                  ],
                ),
                const SizedBox(height: 8),
                LayoutBuilder(
                  builder: (context, constraints) {
                    return Stack(
                      children: [
                        Container(height: 4, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(2))),
                        Container(
                          height: 4,
                          width: constraints.maxWidth * fraction,
                          decoration: BoxDecoration(color: const Color(0xFF06402B), borderRadius: BorderRadius.circular(2)),
                        ),
                      ],
                    );
                  }
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildCategoryBreakdownCard(BuildContext context) {
    return _styledCard(
      color: const Color(0xFFE2E8F0).withOpacity(0.5), // Grey match from screenshot
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Category Breakdown', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
          const SizedBox(height: 32),
          _buildCategoryRow(Icons.thermostat, 'Heating', '42%', 0.42),
          _buildCategoryRow(Icons.kitchen, 'Appliances', '28%', 0.28),
          _buildCategoryRow(Icons.lightbulb_outline, 'Lighting', '15%', 0.15),
          _buildCategoryRow(Icons.ev_station, 'EV Charging', '15%', 0.15),
        ],
      )
    );
  }

  Widget _buildGridImpactCard() {
    return _styledCard(
      color: const Color(0xFF06402B),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('LIVE GRID IMPACT', style: TextStyle(color: Color(0xFF86EFAC), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: const [
                    Text('Low', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.white)),
                    SizedBox(width: 8),
                    Flexible(child: Text('Grid is 82% Renewable', style: TextStyle(color: Color(0xFFCBD5E1), fontSize: 12))),
                  ],
                )
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: Colors.transparent, shape: BoxShape.circle, border: Border.all(color: const Color(0xFF22C55E).withOpacity(0.5), width: 1)),
            child: Container(
              width: 12, height: 12, decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle),
            ),
          )
        ]
      )
    );
  }

  Widget _buildMetricCard(BuildContext context, String title, String largeValue, String desc) {
    return _styledCard(
      color: const Color(0xFFF8FAFC),
      padding: const EdgeInsets.all(28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Text(largeValue, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          Text(desc, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        ],
      )
    );
  }

  Widget _buildInsightBanner(BuildContext context, bool isWide) {
    Widget contentPart = Container(
      padding: EdgeInsets.all(isWide ? 48 : 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Reduce your impact with\nAI-driven insights', style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 24),
          const Text('Our Carbon Coach has identified three high-\nimpact actions you can take today to lower your\nfootprint by 15%.', style: TextStyle(fontSize: 16, color: Color(0xFF475569), height: 1.5)),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF06402B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  elevation: 0,
                ),
                child: const Text('View Suggestions', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF06402B),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                ),
                child: const Text('Learn More', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          )
        ],
      ),
    );

    Widget imagePart = Container(
      height: 350,
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: NetworkImage('https://images.unsplash.com/photo-1500382017468-9049fed747ef?ixlib=rb-4.0.3&auto=format&fit=crop&w=800&q=80'), // Green field mock
          fit: BoxFit.cover,
        )
      ),
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 16)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: isWide 
          ? Row(
              children: [
                Expanded(child: contentPart),
                Expanded(child: imagePart),
              ],
            )
          : Column(
              children: [
                imagePart,
                contentPart,
              ],
            ),
      ),
    );
  }
}
