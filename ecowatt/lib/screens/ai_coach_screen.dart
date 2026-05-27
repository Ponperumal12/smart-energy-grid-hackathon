import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:provider/provider.dart';
import '../providers/energy_data.dart';
import '../services/energy_leak_engine.dart';

class ChatMessage {
  final String sender;
  final String text;

  ChatMessage(this.sender, this.text);
}

class AiCoachScreen extends StatefulWidget {
  const AiCoachScreen({super.key});

  @override
  State<AiCoachScreen> createState() => _AiCoachScreenState();
}

class _AiCoachScreenState extends State<AiCoachScreen> {
  // Theme Constants
  static const Color darkEmerald = Color(0xFF052C22);
  static const Color neonGreen = Color(0xFF00FF88);
  static const Color lightGreen = Color(0xFFDCFCE7);
  static const Color bgOffWhite = Color(0xFFF8FAF9);

  final TextEditingController _chatController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  List<ChatMessage> _messages = [
    ChatMessage('steward', 'How can I help you save energy today?'),
    ChatMessage('user', 'What\'s my biggest energy drain right now?'),
    ChatMessage('steward', 'Analyzing live data... Your electric kettle and water heater are currently drawing 4.2kW. Would you like to schedule high-power tasks?'),
  ];

  bool _showAcInsight = false;

  void _sendMessage() async {
    final text = _chatController.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _messages.add(ChatMessage('user', text));
    });
    _chatController.clear();
    _scrollToBottom();

    // 1. Contextual Mapping & Data Extraction (NLP)
    String lowercaseText = text.toLowerCase();
    
    // Simulate processing delay
    await Future.delayed(const Duration(milliseconds: 600));

    if (lowercaseText.contains('ac') || lowercaseText.contains('air conditioner')) {
      final regExp = RegExp(r'\b\d+\b');
      final match = regExp.firstMatch(lowercaseText);
      
      if (match != null) {
        double extractedAcHours = double.parse(match.group(0)!);
        
        final result = EnergyLeakEngine.checkLeaks(
          actualUnits: 20.0, 
          acHours: extractedAcHours, 
          solarGeneration: 2.0
        );

        if (!mounted) return;
        // Dispatch to global EnergyData provider
        final energyData = context.read<EnergyData>();
        energyData.updateUsage(extractedAcHours * 0.3);

        if (result.hasLeak || extractedAcHours >= 8) {
           // Push a new leak to the Dashboard automatically
           energyData.addLeak(EnergyLeak(
             'High AC Load',
             'Urgent',
             Colors.red,
             Icons.ac_unit,
             'AC ran for ${extractedAcHours.toInt()}h exceeding optimal. Consider raising set-point by 2°C.',
           ));
           setState(() {
             _showAcInsight = true;
             _messages.add(ChatMessage('steward', 'Logged ${extractedAcHours.toInt()}h of AC usage. High load detected — Dashboard updated with a new Urgent alert!'));
           });
        } else {
           setState(() {
             _showAcInsight = false;
             _messages.add(ChatMessage('steward', 'Logged $extractedAcHours hours of AC usage. Your efficiency looks steady!'));
           });
        }
      } else {
        setState(() {
          _messages.add(ChatMessage('steward', 'Got it. I\'m logging your AC feedback.'));
        });
      }
    } else {
        setState(() {
          _messages.add(ChatMessage('steward', 'I\'m recording that in your energy diary. Keep up the good work!'));
        });
    }
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
         _scrollController.animateTo(
           _scrollController.position.maxScrollExtent,
           duration: const Duration(milliseconds: 300),
           curve: Curves.easeOut,
         );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 1000;

    return Scaffold(
      backgroundColor: bgOffWhite,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Section (Header & Avatar)
            isMobile
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildHeader(),
                      const SizedBox(height: 32),
                      Center(child: _buildAvatar()),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 3, child: _buildHeader()),
                      const SizedBox(width: 48),
                      Expanded(flex: 2, child: Align(alignment: Alignment.centerRight, child: _buildAvatar())),
                    ],
                  ),

            const SizedBox(height: 64),

            // Middle Section (Insight Card & Chat)
            isMobile
                 ? Column(
                     children: [
                       if (_showAcInsight) _buildInsightCard(),
                       if (_showAcInsight) const SizedBox(height: 32),
                       _buildEcoChatCard(),
                     ],
                   )
                 : Row(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Expanded(child: _showAcInsight ? _buildInsightCard() : Container()),
                       const SizedBox(width: 32),
                       Expanded(child: _buildEcoChatCard()),
                     ],
                   ),
            
            const SizedBox(height: 48),

            // Bottom Section (Stewardship Level & Grid Pulse)
            isMobile
                 ? Column(
                     children: [
                       _buildStewardshipLevel(),
                       const SizedBox(height: 32),
                       _buildGridPulse(),
                     ],
                   )
                 : Row(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Expanded(child: _buildStewardshipLevel()),
                       const SizedBox(width: 32),
                       Expanded(child: _buildGridPulse()),
                     ],
                   )

          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('MEET YOUR STEWARD', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5, color: Colors.grey)),
        const SizedBox(height: 16),
        RichText(
          text: TextSpan(
            style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold, height: 1.1, fontFamily: 'Inter'),
            children: [
              const TextSpan(text: 'Good morning,\nRocky. ', style: TextStyle(color: darkEmerald)),
              TextSpan(text: 'Ready to\nsave?', style: TextStyle(color: darkEmerald.withOpacity(0.3))),
            ]
          )
        ),
        const SizedBox(height: 24),
        Text(
          'I\'ve analyzed your household\'s energy footprint over the\nlast 24 hours. Your efficiency score is currently at 84%.',
          style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5),
        ),
      ],
    );
  }

  Widget _buildAvatar() {
    return SizedBox(
      width: 250,
      height: 250,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(color: darkEmerald.withOpacity(0.2), blurRadius: 40, spreadRadius: 10)]
            ),
            child: const CircleAvatar(
              radius: 125,
              backgroundImage: NetworkImage('https://images.unsplash.com/photo-1560250097-0b93528c311a?q=80&w=256&auto=format&fit=crop'), // AI Steward prompt
            ),
          ),
          Positioned(
            left: -20,
            bottom: 20,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.9),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white10),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 20)],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 70, height: 70,
                    decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: Colors.grey.shade300, width: 2, style: BorderStyle.solid)),
                  ),
                  const Align(
                    alignment: Alignment.topCenter,
                    child: Padding(
                      padding: EdgeInsets.only(top: 11),
                      child: CircleAvatar(radius: 4, backgroundColor: neonGreen),
                    )
                  ),
                  const Icon(Icons.bolt, color: darkEmerald, size: 32),
                ],
              ),
            )
          )
        ],
      ),
    );
  }

  Widget _buildInsightCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               Row(
                 children: [
                   Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: lightGreen, shape: BoxShape.circle), child: const Icon(Icons.lightbulb, color: darkEmerald, size: 20)),
                   const SizedBox(width: 12),
                   const Text('Personalized Tip', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                 ],
               ),
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                 decoration: BoxDecoration(color: neonGreen.withOpacity(0.5), borderRadius: BorderRadius.circular(12)),
                 child: const Text('ACTIONABLE NOW', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: darkEmerald)),
               )
             ],
           ),
           const SizedBox(height: 32),
           const Text('Your AC is running 2 degrees lower than optimal for current occupancy.', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkEmerald, height: 1.3)),
           const SizedBox(height: 16),
           Text('Adjusting this will save you approximately 12% on today\'s cooling costs without sacrificing comfort. Would you like me to automate this shift for you?', style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5)),
           const SizedBox(height: 32),
           Row(
             children: [
               Expanded(
                 child: ElevatedButton(
                   onPressed: () {
                     setState(() {
                       _showAcInsight = false;
                       _messages.add(ChatMessage('steward', 'Optimization applied! I have remotely adjusted your AC thermostat upwards by 2 degrees.'));
                     });
                     _scrollToBottom();
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Optimization successfully applied to API.'), backgroundColor: darkEmerald));
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: darkEmerald,
                     foregroundColor: Colors.white,
                     padding: const EdgeInsets.symmetric(vertical: 20),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                   ),
                   child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [Text('Apply Optimization ', style: TextStyle(fontWeight: FontWeight.bold)), Icon(Icons.arrow_forward, size: 16)]),
                 ),
               ),
               const SizedBox(width: 16),
               Expanded(
                 child: ElevatedButton(
                   onPressed: () {
                     setState(() => _showAcInsight = false);
                   },
                   style: ElevatedButton.styleFrom(
                     backgroundColor: const Color(0xFFBBE5CD), // soft dim green
                     foregroundColor: darkEmerald,
                     elevation: 0,
                     padding: const EdgeInsets.symmetric(vertical: 20),
                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                   ),
                   child: const Text('Dismiss', style: TextStyle(fontWeight: FontWeight.bold)),
                 ),
               )
             ],
           )
        ],
      )
    );
  }

  Widget _buildEcoChatCard() {
    return Container(
      height: 450,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // light gray bg
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: const BoxDecoration(color: darkEmerald, shape: BoxShape.circle), child: const Icon(Icons.chat_bubble, color: Colors.white, size: 16)),
              const SizedBox(width: 12),
              const Text('Eco-Chat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: darkEmerald))
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                bool isUser = msg.sender == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(16),
                    constraints: const BoxConstraints(maxWidth: 300),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFFE2F3E9) : Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(isUser ? 16 : 0),
                        bottomRight: Radius.circular(isUser ? 0 : 16)
                      ),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 4, offset: const Offset(0, 2))]
                    ),
                    child: Text(msg.text, style: TextStyle(color: darkEmerald.withOpacity(0.9), fontSize: 13, height: 1.4)),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _chatController,
                    decoration: const InputDecoration(
                      hintText: 'Ask your steward...',
                      hintStyle: TextStyle(color: Colors.grey, fontSize: 14),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(horizontal: 24, vertical: 16)
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  )
                ),
                InkWell(
                  onTap: _sendMessage,
                  child: Container(
                    margin: const EdgeInsets.all(6),
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(color: darkEmerald, shape: BoxShape.circle),
                    child: const Icon(Icons.send, color: Colors.white, size: 18),
                  ),
                )
              ],
            ),
          )
        ],
      )
    );
  }

  Widget _buildStewardshipLevel() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: darkEmerald,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.eco, color: neonGreen, size: 24)),
          const SizedBox(height: 24),
          const Text('Energy\nStewardship Level', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold, height: 1.2)),
          const SizedBox(height: 8),
          const Text('You\'re in the top 5% of your\ncommunity.', style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 32),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Level\n14', style: TextStyle(color: neonGreen, fontSize: 48, fontWeight: FontWeight.bold, height: 1.0)),
              const Padding(padding: EdgeInsets.only(bottom: 8), child: Text('2,450 / 3,000\nXP', textAlign: TextAlign.right, style: TextStyle(color: Colors.white54, fontSize: 12))),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: const LinearProgressIndicator(
              value: 2450 / 3000,
              minHeight: 8,
              backgroundColor: Colors.white12,
              valueColor: AlwaysStoppedAnimation<Color>(neonGreen),
            ),
          )
        ],
      )
    );
  }

  Widget _buildGridPulse() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Live Grid Pulse', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          const Text('Grid cleaner than usual. Good time for EV\ncharging or laundry.', style: TextStyle(color: Colors.grey, fontSize: 13, height: 1.5)),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('GRID SOURCE', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                   const SizedBox(height: 6),
                   const Text('74% Renewables', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkEmerald)),
                 ],
               ),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   const Text('CO2 INTENSITY', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
                   const SizedBox(height: 6),
                   const Text('124g/kWh', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: darkEmerald)),
                 ],
               )
            ],
          ),
          const SizedBox(height: 48),
          SizedBox(
            height: 100,
            child: IgnorePointer(
              child: BarChart(
                swapAnimationDuration: Duration.zero,
                BarChartData(
                  alignment: BarChartAlignment.spaceEvenly,
                  maxY: 100,
                  barTouchData: BarTouchData(enabled: false),
                  titlesData: FlTitlesData(show: false),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  barGroups: [
                    _createPulseBar(0, 40, false),
                    _createPulseBar(1, 60, false),
                    _createPulseBar(2, 50, false),
                    _createPulseBar(3, 80, true),
                    _createPulseBar(4, 100, true),
                    _createPulseBar(5, 70, false),
                    _createPulseBar(6, 40, false),
                  ]
                )
              ),
            )
          )
        ],
      )
    );
  }

  BarChartGroupData _createPulseBar(int x, double y, bool isDeepGreen) {
    return BarChartGroupData(
      x: x,
      barRods: [
        BarChartRodData(
          toY: y,
          color: isDeepGreen ? darkEmerald : const Color(0xFFC6F6D5), // Bright green vs deep emerald
          width: 24,
          borderRadius: const BorderRadius.only(topLeft: Radius.circular(4), topRight: Radius.circular(4)),
        )
      ]
    );
  }
}
