import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:math';

class Transaction {
  final String entity;
  final String type;
  final double amount;
  final double rate;
  final double total;
  final String status;

  Transaction(this.entity, this.type, this.amount, this.rate, this.total, this.status);
}

class SellerOffer {
  final String name;
  final double available;
  final double rate;
  final String imageUrl;

  SellerOffer(this.name, this.available, this.rate, this.imageUrl);
}

class TradingScreen extends StatefulWidget {
  const TradingScreen({super.key});

  @override
  State<TradingScreen> createState() => _TradingScreenState();
}

class _TradingScreenState extends State<TradingScreen> with SingleTickerProviderStateMixin {
  // Theme constants
  static const Color darkGreen = Color(0xFF052C22);
  static const Color lightGreen = Color(0xFFDCFCE7);
  static const Color mintBg = Color(0xFFF7FDF9);
  static const Color neonGreen = Color(0xFF00FF88);
  
  double walletBalance = 142.80;
  double surplusKwh = 8.4;
  double sellPricePerKwh = 0.14;
  
  late AnimationController _rotationController;

  final List<SellerOffer> availableOffers = [
    SellerOffer('Sun-Drenched Villa', 14.2, 0.12, 'https://picsum.photos/seed/villa/100/100'),
    SellerOffer('Oak Ridge Microgrid', 45.0, 0.11, 'https://picsum.photos/seed/grid/100/100'),
  ];

  final List<Transaction> recentTrades = [
    Transaction('City Green Park', 'Bought', 12.5, 0.12, 1.50, 'Completed'),
    Transaction('Neighbor #304', 'Sold', 5.0, 0.14, 0.70, 'Completed'),
    Transaction('Community Battery A', 'Sold', 24.1, 0.13, 3.13, 'Pending'),
  ];

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
        vsync: this, duration: const Duration(seconds: 4))..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  void _instantBuy(SellerOffer offer) {
    double totalCost = offer.available * offer.rate;
    if (walletBalance >= totalCost) {
      setState(() {
        walletBalance -= totalCost;
        // Optionally insert into recentTrades
        recentTrades.insert(0, Transaction(offer.name, 'Bought', offer.available, offer.rate, totalCost, 'Completed'));
        availableOffers.remove(offer);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Successfully bought energy from ${offer.name}'), backgroundColor: Colors.green.shade700)
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: const Text('Insufficient funds for this purchase.'), backgroundColor: Colors.red.shade400)
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 1000;
    
    return Scaffold(
      backgroundColor: mintBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Peer-to-Peer Marketplace', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      const SizedBox(height: 16),
                      Text('Trade your surplus solar energy directly with your\ncommunity. Transparent, decentralized, and 100% green.', style: TextStyle(fontSize: 16, color: Colors.grey.shade600, height: 1.5)),
                    ],
                  ),
                ),
                if (!isMobile) _buildBalanceCard(),
              ],
            ),
            if (isMobile) const SizedBox(height: 24),
            if (isMobile) _buildBalanceCard(),

            const SizedBox(height: 48),

            // Top Row: Chart & Live Efficiency
            isMobile
                ? Column(
                    children: [
                      _buildPriceTrendChart(),
                      const SizedBox(height: 24),
                      _buildLiveEfficiencyCard(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                       Expanded(flex: 2, child: _buildPriceTrendChart()),
                       const SizedBox(width: 32),
                       Expanded(flex: 1, child: _buildLiveEfficiencyCard()),
                    ],
                  ),
            
            const SizedBox(height: 48),

            // Middle Row: Buy Energy & Sell Excess
            isMobile
                 ? Column(
                     children: [
                       _buildBuyEnergySection(),
                       const SizedBox(height: 24),
                       _buildSellExcessSection(),
                     ],
                   )
                 : Row(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Expanded(child: _buildBuyEnergySection()),
                       const SizedBox(width: 32),
                       Expanded(child: _buildSellExcessSection()),
                     ],
                   ),
            
            const SizedBox(height: 48),

            // Bottom Row: Transaction History
            const Text('Recent Trades', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  horizontalMargin: 12,
                  columnSpacing: 48,
                  headingTextStyle: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 12, letterSpacing: 1.2),
                  columns: const [
                    DataColumn(label: Text('ENTITY')),
                    DataColumn(label: Text('TYPE')),
                    DataColumn(label: Text('AMOUNT')),
                    DataColumn(label: Text('RATE')),
                    DataColumn(label: Text('TOTAL')),
                    DataColumn(label: Text('STATUS')),
                  ],
                  rows: recentTrades.map((t) => DataRow(
                    cells: [
                      DataCell(Text(t.entity, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))),
                      DataCell(Text(t.type, style: TextStyle(color: t.type == 'Bought' ? Colors.red.shade400 : Colors.green.shade700))),
                      DataCell(Text('${t.amount} kWh')),
                      DataCell(Text('\$${t.rate.toStringAsFixed(2)}')),
                      DataCell(Text('\$${t.total.toStringAsFixed(2)}')),
                      DataCell(
                        Chip(
                          label: Text(t.status, style: TextStyle(color: t.status == 'Completed' ? Colors.green.shade700 : Colors.grey.shade700, fontSize: 10, fontWeight: FontWeight.bold)),
                          backgroundColor: t.status == 'Completed' ? lightGreen : Colors.grey.shade200,
                          side: BorderSide.none,
                          padding: EdgeInsets.zero,
                        )
                      ),
                    ]
                  )).toList()
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBalanceCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
             padding: const EdgeInsets.all(12),
             decoration: const BoxDecoration(color: lightGreen, shape: BoxShape.circle),
             child: const Icon(Icons.account_balance_wallet, color: Colors.green),
          ),
          const SizedBox(width: 16),
          Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               const Text('TRADING BALANCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
               Text('\$${walletBalance.toStringAsFixed(2)}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
             ],
          )
        ],
      )
    );
  }

  Widget _buildPriceTrendChart() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('Price Trend', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                   const SizedBox(height: 4),
                   Text('Real-time market price per kWh', style: TextStyle(fontSize: 12, color: Colors.grey.shade600))
                 ],
               ),
               Row(
                 children: [
                   _buildTimeChip('24h', false),
                   _buildTimeChip('7d', true),
                   _buildTimeChip('30d', false),
                 ],
               )
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            height: 200,
            child: IgnorePointer(
              child: BarChart(
                swapAnimationDuration: Duration.zero,
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: 0.20,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          const style = TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 10);
                          Widget text;
                          switch (value.toInt()) {
                            case 0: text = const Text('MON', style: style); break;
                            case 1: text = const Text('TUE', style: style); break;
                            case 2: text = const Text('WED', style: style); break;
                            case 3: text = const Text('THU', style: style); break;
                            case 4: text = const Text('FRI', style: style); break;
                            case 5: text = const Text('SAT', style: style); break;
                            case 6: text = const Text('SUN', style: style); break;
                            default: text = const Text('', style: style); break;
                          }
                          return SideTitleWidget(meta: meta, child: text);
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: 0.05,
                    getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade100, strokeWidth: 1),
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _createBarGroup(0, 0.10, false),
                    _createBarGroup(1, 0.12, false),
                    _createBarGroup(2, 0.09, false),
                    _createBarGroup(3, 0.14, false),
                    _createBarGroup(4, 0.17, false),
                    _createBarGroup(5, 0.13, false),
                    _createBarGroup(6, 0.19, true),
                  ],
                ),
              ),
            ),
          )
        ],
      )
    );
  }

  BarChartGroupData _createBarGroup(int x, double y, bool isToday) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isToday ? darkGreen : const Color(0xFFCBD5E1), // light grey/slate
          width: 32,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(6), topRight: Radius.circular(6)),
        )
      ],
    );
  }

  Widget _buildTimeChip(String label, bool isSelected) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isSelected ? darkGreen : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(16)
      ),
      child: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.grey, fontSize: 10, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildLiveEfficiencyCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: darkGreen,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Live Efficiency', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
          const SizedBox(height: 8),
          const Text('Your micro-grid is currently\noperating at peak synergy.', style: TextStyle(color: Colors.white70, fontSize: 12, height: 1.5)),
          const SizedBox(height: 48),
          Center(
            child: Stack(
              alignment: Alignment.center,
              children: [
                RotationTransition(
                  turns: _rotationController,
                  child: Container(
                    width: 120, height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.green.withOpacity(0.3), width: 2),
                    ),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: Container(
                         margin: const EdgeInsets.only(top: 8),
                         width: 12, height: 12, 
                         decoration: BoxDecoration(
                           color: neonGreen, 
                           shape: BoxShape.circle,
                           boxShadow: [BoxShadow(color: neonGreen.withOpacity(0.8), blurRadius: 10)]
                         ),
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 80, height: 80,
                   decoration: BoxDecoration(color: Colors.green.withOpacity(0.1), shape: BoxShape.circle),
                   child: const Icon(Icons.bolt, color: Colors.white, size: 40),
                )
              ],
            ),
          ),
          const SizedBox(height: 48),
          const Text('98%', style: TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Colors.white)),
          const Text('OPTIMIZATION SCORE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white54, letterSpacing: 1.5)),
        ],
      )
    );
  }

  Widget _buildBuyEnergySection() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: lightGreen, shape: BoxShape.circle), child: const Icon(Icons.shopping_cart, color: darkGreen, size: 20)),
              const SizedBox(width: 16),
              const Text('Buy Energy', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 24),
          if (availableOffers.isEmpty) const Text('No offers available at the moment', style: TextStyle(color: Colors.grey)),
          ...availableOffers.map((offer) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFF8FAFC), borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
            child: Row(
              children: [
                ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(offer.imageUrl, width: 48, height: 48, fit: BoxFit.cover)),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(offer.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                      Text('Available: ${offer.available} kWh', style: TextStyle(fontSize: 10, color: Colors.grey.shade600))
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(text: '\$${offer.rate}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkGreen)),
                          const TextSpan(text: '/kWh', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        ]
                      )
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () => _instantBuy(offer),
                      child: const Text('Instant Buy', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: darkGreen)),
                    )
                  ],
                )
              ],
            )
          )).toList(),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
               onPressed: () {},
               style: OutlinedButton.styleFrom(
                 padding: const EdgeInsets.symmetric(vertical: 16),
                 side: BorderSide(color: Colors.grey.shade300),
                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
               ),
               child: const Text('View All Offers', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
            ),
          )
        ],
      )
    );
  }

  Widget _buildSellExcessSection() {
    double estProfit = surplusKwh * sellPricePerKwh;

    return Container(
      padding: const EdgeInsets.all(32),
       decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Row(
                children: [
                  Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: lightGreen, shape: BoxShape.circle), child: const Icon(Icons.local_offer, color: darkGreen, size: 20)),
                  const SizedBox(width: 16),
                  const Text('Sell Excess', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: lightGreen, borderRadius: BorderRadius.circular(12)),
                child: const Text('LIVE TRADING', style: TextStyle(color: darkGreen, fontSize: 8, fontWeight: FontWeight.bold, letterSpacing: 1.0)),
              )
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: const Color(0xFFF8FAFC),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade200)
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('YOUR SOLAR SURPLUS', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                             Text(surplusKwh.toString(), style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                             const Padding(padding: EdgeInsets.only(bottom: 6, left: 4), child: Text('kWh', style: TextStyle(fontWeight: FontWeight.bold, color: darkGreen)))
                          ],
                        )
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text('Est. Profit Today', style: TextStyle(fontSize: 10, color: Colors.grey)),
                        Text('\$${estProfit.toStringAsFixed(2)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)))
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 32),
                const Text('Set Your Price (per kWh)', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                const SizedBox(height: 12),
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: Colors.grey.shade300,
                    inactiveTrackColor: Colors.grey.shade300,
                    thumbColor: darkGreen,
                    overlayColor: darkGreen.withOpacity(0.1),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: sellPricePerKwh,
                    min: 0.08,
                    max: 0.25,
                    onChanged: (val) => setState(() => sellPricePerKwh = val),
                  ),
                ),
                Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                      const Text('\$0.08 (Auto)', style: TextStyle(fontSize: 10, color: Colors.grey)),
                      Text('\$${sellPricePerKwh.toStringAsFixed(2)}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: darkGreen)),
                      const Text('\$0.25 (Max)', style: TextStyle(fontSize: 10, color: Colors.grey)),
                   ],
                )
              ],
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
               Expanded(
                 child: ElevatedButton(
                   onPressed: () {
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Energy Listed for Sale Successfully!'), backgroundColor: Colors.green));
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: darkGreen,
                     foregroundColor: Colors.white,
                     padding: const EdgeInsets.symmetric(vertical: 20),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                   ),
                   child: const Text('List for Sale', style: TextStyle(fontWeight: FontWeight.bold)),
                 ),
               ),
               const SizedBox(width: 16),
               Container(
                 padding: const EdgeInsets.all(16),
                 decoration: BoxDecoration(
                   shape: BoxShape.circle,
                   border: Border.all(color: Colors.grey.shade300),
                 ),
                 child: const Icon(Icons.settings, color: Color(0xFF1E293B), size: 20),
               )
            ],
          )
        ],
      )
    );
  }
}
