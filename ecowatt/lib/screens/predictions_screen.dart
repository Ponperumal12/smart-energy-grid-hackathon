import 'dart:math';
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class PredictionsScreen extends StatefulWidget {
  const PredictionsScreen({super.key});

  @override
  State<PredictionsScreen> createState() => _PredictionsScreenState();
}

class _PredictionsScreenState extends State<PredictionsScreen> {
  List<FlSpot> _spots = [];
  double _peakValue = 0;
  int _peakIndex = 0;
  double _lowestValue = double.maxFinite;
  int _lowestIndex = 0;
  
  final double _tomorrowUsage = 12.8;

  @override
  void initState() {
    super.initState();
    _generateSimulatedData();
  }

  void _generateSimulatedData() {
    final Random random = Random(42); // deterministic mock
    List<FlSpot> generated = [];
    double highest = 0;
    double lowest = 100;
    int pIndex = 0;
    int lIndex = 0;

    for (int i = 0; i <= 48; i++) {
      // Simulate diurnal cycle: peak in the evening (approx 18h and 42h)
      // trough at night (approx 4h and 28h)
      double base = 5.0 + 4.0 * sin((i - 12) * pi / 12); 
      double noise = (random.nextDouble() - 0.5) * 1.5;
      double val = base + noise + (i * 0.05); // slight upward trend to match screenshot
      if (val < 1) val = 1.0;
      
      generated.add(FlSpot(i.toDouble(), val));

      if (val > highest) {
        highest = val;
        pIndex = i;
      }
      if (val < lowest) {
        lowest = val;
        lIndex = i;
      }
    }

    setState(() {
      _spots = generated;
      _peakValue = highest;
      _peakIndex = pIndex;
      _lowestValue = lowest;
      _lowestIndex = lIndex;
    });
  }

  String _formatHourOffset(int hoursFromNow) {
    DateTime now = DateTime.now();
    DateTime future = now.add(Duration(hours: hoursFromNow));
    int hour = future.hour;
    String ampm = hour >= 12 ? 'PM' : 'AM';
    int displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    String min = future.minute.toString().padLeft(2, '0');
    
    String dayStr = '';
    if (future.day == now.day) {
      dayStr = (hour >= 18) ? 'Tonight' : 'Today';
    } else if (future.day == now.add(const Duration(days: 1)).day) {
      dayStr = (hour < 6) ? 'Tonight' : 'Tomorrow';
    } else {
      dayStr = 'Later';
    }
    return '$displayHour:$min $ampm $dayStr';
  }

  void _scheduleTask() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Auto-Task scheduled for 10 PM. You\'ll save 15%.', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF22C55E),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        bool isWide = constraints.maxWidth >= 1000;
        
        return SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Section
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 42, color: const Color(0xFF1E293B)),
                            children: const [
                              TextSpan(text: 'Tomorrow\'s '),
                              TextSpan(text: 'Energy', style: TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF22C55E))),
                              TextSpan(text: ' Today.'),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Harnessing neural network models to visualize your usage patterns and\npinpoint optimization windows for the next 48 hours.',
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: const Color(0xFF475569), height: 1.5),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(20)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: const [
                        Icon(Icons.verified_user, color: Color(0xFF15803D), size: 16),
                        SizedBox(width: 8),
                        Text('AI Insights Live', style: TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold, fontSize: 12)),
                      ],
                    ),
                  )
                ],
              ),
              const SizedBox(height: 48),

              // Main Dashboard content
              if (isWide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildLineChartCard()),
                    const SizedBox(width: 24),
                    Expanded(
                      flex: 1,
                      child: Column(
                        children: [
                          _buildTomorrowUsageCard(),
                          const SizedBox(height: 24),
                          _buildGridHealthCard(),
                        ],
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    _buildLineChartCard(),
                    const SizedBox(height: 24),
                    _buildTomorrowUsageCard(),
                    const SizedBox(height: 24),
                    _buildGridHealthCard(),
                  ],
                ),
                
              const SizedBox(height: 32),
              
              // Recommendation Action Card
              _buildRecommendationCard(isWide),
              
              const SizedBox(height: 32),
              
              // Bottom Footer Metrics
              isWide 
                ? Row(
                    children: [
                      Expanded(child: _buildNeuralConfidenceCard()),
                      const SizedBox(width: 24),
                      Expanded(child: _buildCarbonImpactCard()),
                    ],
                  )
                : Column(
                    children: [
                      _buildNeuralConfidenceCard(),
                      const SizedBox(height: 24),
                      _buildCarbonImpactCard(),
                    ],
                  )
            ],
          ),
        );
      },
    );
  }

  Widget _styledCard({required Widget child, Color? color, EdgeInsetsGeometry? padding}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: color ?? Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x0A000000), offset: Offset(0, 4), blurRadius: 16)],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Padding(padding: padding ?? const EdgeInsets.all(24), child: child),
      ),
    );
  }

  Widget _buildLineChartCard() {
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
                  Text('48-Hour Forecast', style: Theme.of(context).textTheme.headlineMedium),
                  const SizedBox(height: 4),
                  Text('Projected kilowatt-hour (kWh) demand', style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
              Row(
                children: [
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFF22C55E), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('PREDICTED', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF475569), letterSpacing: 1.2)),
                  const SizedBox(width: 16),
                  Container(width: 8, height: 8, decoration: const BoxDecoration(color: Color(0xFFCBD5E1), shape: BoxShape.circle)),
                  const SizedBox(width: 8),
                  const Text('HISTORICAL', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 1.2)),
                ],
              )
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            height: 220,
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: 48,
                minY: 0,
                maxY: 12,
                clipData: const FlClipData.all(),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  getDrawingHorizontalLine: (value) => const FlLine(color: Color(0xFFF1F5F9), strokeWidth: 1),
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
                      interval: 12,
                      getTitlesWidget: (value, meta) {
                        const style = TextStyle(color: Color(0xFF94A3B8), fontSize: 10, fontWeight: FontWeight.bold);
                        String text = '';
                        if (value == 0) text = 'CURRENT';
                        if (value == 12) text = '12H';
                        if (value == 24) text = '24H';
                        if (value == 36) text = '36H';
                        if (value == 48) text = '48H';
                        return SideTitleWidget(meta: meta, space: 10, child: Text(text, style: style));
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(show: false),
                lineBarsData: [
                  LineChartBarData(
                    spots: _spots,
                    isCurved: true,
                    color: const Color(0xFF22C55E),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      checkToShowDot: (spot, barData) => spot.x == _peakIndex, // Highlights the peak
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(radius: 6, color: const Color(0xFF22C55E), strokeWidth: 2, strokeColor: Colors.white);
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFF22C55E).withOpacity(0.3),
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
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              _buildForecastTab('PEAK TIME', _formatHourOffset(_peakIndex)),
              const SizedBox(width: 16),
              _buildForecastTab('LOW TIME', _formatHourOffset(_lowestIndex)),
              const SizedBox(width: 16),
              _buildForecastTab('VARIABILITY', 'Moderate'),
            ],
          )
        ],
      )
    );
  }

  Widget _buildForecastTab(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(8)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Color(0xFF94A3B8), letterSpacing: 1.2)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
        ],
      ),
    );
  }

  Widget _buildTomorrowUsageCard() {
    return _styledCard(
      color: const Color(0xFF166534), // Deep emerald
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Tomorrow Usage', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
          const SizedBox(height: 4),
          const Text('AGGREGATED FORECAST', style: TextStyle(color: Color(0xFF86EFAC), fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
          const SizedBox(height: 24),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(_tomorrowUsage.toStringAsFixed(1), style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              const Text('kWh', style: TextStyle(color: Color(0xFF86EFAC), fontSize: 20, fontStyle: FontStyle.italic)),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Icon(Icons.trending_down, color: Colors.white, size: 20),
              SizedBox(width: 8),
              Text('4% lower than today', style: TextStyle(color: Colors.white, fontSize: 14)),
            ],
          )
        ],
      )
    );
  }

  Widget _buildGridHealthCard() {
    return _styledCard(
      color: const Color(0xFFF8FAFC),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(color: Color(0xFFDCFCE7), shape: BoxShape.circle),
                child: const Icon(Icons.bolt, color: Color(0xFF166534), size: 20),
              ),
              const SizedBox(width: 12),
              const Text('Grid Health', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B), fontSize: 16)),
            ],
          ),
          const SizedBox(height: 16),
          RichText(
            text: const TextSpan(
              style: TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
              children: [
                TextSpan(text: 'Local grid stability is '),
                TextSpan(text: 'Optimal', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                TextSpan(text: '.\nHigh capacity for solar feeding at 11:00 AM.'),
              ]
            ),
          )
        ],
      )
    );
  }

  Widget _buildRecommendationCard(bool isWide) {
    return _styledCard(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isWide)
             Container(
               width: 120,
               height: 120,
               decoration: BoxDecoration(
                 color: const Color(0xFF1E293B),
                 borderRadius: BorderRadius.circular(16),
                 image: const DecorationImage(
                   image: NetworkImage('https://images.unsplash.com/photo-1582735689369-4fe89db7114c?ixlib=rb-4.0.3&auto=format&fit=crop&w=300&q=80'), // laundry room mock
                   fit: BoxFit.cover,
                   colorFilter: ColorFilter.mode(Colors.black45, BlendMode.darken),
                 )
               ),
               child: const Center(
                 child: Icon(Icons.local_laundry_service, color: Colors.white, size: 40),
               ),
             ),
          if (isWide) const SizedBox(width: 32),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Shift laundry to 10 PM for 15% savings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 24, color: Color(0xFF1E293B))),
                const SizedBox(height: 16),
                const Text('Our AI Coach has analyzed the upcoming price surges. By delaying your high-energy cycles by just 3 hours, you bypass the peak demand window and leverage the overnight renewable surplus.', style: TextStyle(color: Color(0xFF475569), fontSize: 16, height: 1.5)),
                const SizedBox(height: 24),
                Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _scheduleTask,
                      icon: const Icon(Icons.arrow_forward, size: 16),
                      label: const Text('Schedule Auto-Task'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF06402B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        elevation: 0,
                      )
                    ),
                    TextButton.icon(
                      onPressed: () {},
                      icon: const Icon(Icons.insert_chart_outlined, size: 16),
                      label: const Text('View Full Analysis'),
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        backgroundColor: const Color(0xFFF1F5F9),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                      )
                    ),
                  ],
                )
              ],
            ),
          )
        ],
      )
    );
  }

  Widget _buildNeuralConfidenceCard() {
    return _styledCard(
      color: const Color(0xFFF8FAFC),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -20,
            child: Icon(Icons.settings, size: 120, color: const Color(0xFFE2E8F0).withOpacity(0.5)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Neural Confidence', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text('Model Accuracy', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569), fontSize: 14)),
                  Text('98.2%', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B), fontSize: 14)),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: const LinearProgressIndicator(
                  value: 0.982,
                  backgroundColor: Color(0xFFE2E8F0),
                  color: Color(0xFF15803D),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'Based on local weather patterns, household activity logs from the last 90 days, and real-time grid telemetry.',
                style: TextStyle(fontStyle: FontStyle.italic, color: Color(0xFF94A3B8), fontSize: 12, height: 1.5),
              )
            ],
          ),
        ],
      )
    );
  }

  Widget _buildCarbonImpactCard() {
    return _styledCard(
      color: const Color(0xFFF8FAFC),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFBBF7D0), borderRadius: BorderRadius.circular(16)),
            child: const Icon(Icons.eco, color: Color(0xFF166534), size: 32),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Carbon Impact Avoided', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                const SizedBox(height: 12),
                RichText(
                  text: const TextSpan(
                    style: TextStyle(color: Color(0xFF475569), fontSize: 14, height: 1.5),
                    children: [
                      TextSpan(text: 'If you follow today\'s 4 recommendations, you\'ll prevent approximately '),
                      TextSpan(text: '2.4kg', style: TextStyle(color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                      TextSpan(text: ' of CO2 emission—equivalent to planting 1 new sapling.'),
                    ]
                  )
                )
              ],
            ),
          )
        ],
      )
    );
  }
}
