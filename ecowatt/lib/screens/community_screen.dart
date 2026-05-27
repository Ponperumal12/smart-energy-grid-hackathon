import 'package:flutter/material.dart';
import 'dart:async';

class EcoSaver {
  final String name;
  final String location;
  final double kwh;
  final String trend;
  final String avatarUrl;

  EcoSaver(this.name, this.location, this.kwh, this.trend, this.avatarUrl);
}

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  // Constants for Theme
  static const Color mintBg = Color(0xFFF7FDF9);
  static const Color darkEmerald = Color(0xFF0F3A2E);
  static const Color actionGreen = Color(0xFF16A34A);
  static const Color lightGreen = Color(0xFFDCFCE7);

  Timer? _timer;
  double _totalEnergySaved = 42890.0;
  final double _monthlyGoal = 50000.0;

  List<EcoSaver> _topSavers = [
    EcoSaver('Elena Rodriguez', 'Maple Avenue', 142.8, '↘ 8% vs last week', 'https://picsum.photos/seed/elena/100/100'),
    EcoSaver('James Chen', 'Heights Center', 139.1, '↘ 5% vs last week', 'https://picsum.photos/seed/james/100/100'),
    EcoSaver('Marcus Thorne', 'Oak Street District', 156.4, '↘ 12% vs last week', 'https://picsum.photos/seed/marcus/100/100'),
  ];

  @override
  void initState() {
    super.initState();
    // Sort savers by kWh descending
    _topSavers.sort((a, b) => b.kwh.compareTo(a.kwh));

    // Simulate real-time community logging
    _timer = Timer.periodic(const Duration(seconds: 3), (timer) {
      if (mounted) {
        setState(() {
          _totalEnergySaved += 0.8;
        });
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _showChallengeBottomSheet() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          padding: const EdgeInsets.all(32),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(topLeft: Radius.circular(32), topRight: Radius.circular(32)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Start a Challenge', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: darkEmerald)),
              const SizedBox(height: 16),
              const Text('Invite neighbors to a Weekend Save-off. Whoever saves the most energy points wins a bonus chest!', style: TextStyle(color: Colors.grey, height: 1.5)),
              const SizedBox(height: 24),
              TextField(
                decoration: InputDecoration(
                  labelText: 'Challenge Name',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                controller: TextEditingController(text: 'Weekend Save-off'),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Challenge Invites Sent!'), backgroundColor: actionGreen));
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: darkEmerald,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Send Invites', style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              )
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 900;
    
    return Scaffold(
      backgroundColor: mintBg,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 48),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('NEIGHBORHOOD COLLECTIVE', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
            const SizedBox(height: 24),
            
            // Header Row
            if (isMobile)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeaderContent(),
                  const SizedBox(height: 32),
                  _buildCommunityStatsCard(),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildHeaderContent()),
                  const SizedBox(width: 48),
                  Expanded(flex: 2, child: _buildCommunityStatsCard()),
                ],
              ),

            const SizedBox(height: 48),

            // Middle Section (Leaderboard and Offset)
            if (isMobile)
              Column(
                children: [
                   _buildLeaderBoard(),
                   const SizedBox(height: 24),
                   _buildEnvironmentalOffset(),
                ],
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 3, child: _buildLeaderBoard()),
                  const SizedBox(width: 32),
                  Expanded(flex: 2, child: _buildEnvironmentalOffset()),
                ],
              ),

             const SizedBox(height: 48),

             // Live Feed Section
             const Text('Live Feed', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
             const SizedBox(height: 24),
             _buildLiveFeed(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.bold, height: 1.1),
            children: [
              TextSpan(text: 'Greenwood is\n', style: TextStyle(color: Color(0xFF1E293B))),
              TextSpan(text: 'powering down.', style: TextStyle(color: actionGreen)),
            ]
          )
        ),
        const SizedBox(height: 24),
        Text(
          'Join 1,240 neighbors in reducing our carbon footprint.\nTogether, we are creating a smarter, more sustainable\nlocal grid.',
          style: TextStyle(fontSize: 16, color: Colors.grey.shade700, height: 1.5),
        ),
        const SizedBox(height: 32),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          children: [
            ElevatedButton(
              onPressed: _showChallengeBottomSheet,
              style: ElevatedButton.styleFrom(
                backgroundColor: darkEmerald,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('Start a Challenge', style: TextStyle(fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: lightGreen,
                foregroundColor: darkEmerald,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 20),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text('View Events', style: TextStyle(fontWeight: FontWeight.bold)),
            )
          ],
        )
      ],
    );
  }

  Widget _buildCommunityStatsCard() {
    double progress = _totalEnergySaved / _monthlyGoal;
    
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: const [
                  Icon(Icons.bolt, color: darkEmerald, size: 20),
                  SizedBox(width: 8),
                  Text('Total Energy Saved', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold, fontSize: 13)),
                ],
              ),
              Container(
                width: 32, height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: lightGreen, width: 2),
                ),
                child: Center(
                  child: Container(width: 8, height: 8, decoration: const BoxDecoration(color: actionGreen, shape: BoxShape.circle)),
                ),
              )
            ],
          ),
          const SizedBox(height: 16),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                _totalEnergySaved.toStringAsFixed(0).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},'),
                style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
              ),
              const Padding(
                padding: EdgeInsets.only(bottom: 10, left: 8),
                child: Text('kWh', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 16)),
              )
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Progress to Goal', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B))),
              Text('${(progress * 100).toInt()}%', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF1E293B))),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              valueColor: const AlwaysStoppedAnimation<Color>(darkEmerald),
            ),
          ),
          const SizedBox(height: 12),
          Text('Goal: 50,000 kWh by end of month', style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildLeaderBoard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F9), // Very light greyish
        borderRadius: BorderRadius.circular(24),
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
                  const Text('Top Eco-Savers', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                  const SizedBox(height: 4),
                  Text('This week\'s neighborhood leaders', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                ],
              ),
              Text('Full Rankings →', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade700)),
            ],
          ),
          const SizedBox(height: 24),
          ..._topSavers.map((saver) => Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                 CircleAvatar(
                   radius: 24,
                   backgroundImage: NetworkImage(saver.avatarUrl),
                 ),
                 const SizedBox(width: 16),
                 Expanded(
                   child: Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text(saver.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B))),
                       Text(saver.location, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                     ],
                   ),
                 ),
                 Column(
                   crossAxisAlignment: CrossAxisAlignment.end,
                   children: [
                     Row(
                       crossAxisAlignment: CrossAxisAlignment.end,
                       children: [
                          Text(saver.kwh.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF1E293B))),
                          const SizedBox(width: 4),
                          const Padding(
                           padding: EdgeInsets.only(bottom: 2),
                           child: Text('kWh', style: TextStyle(fontSize: 10, color: Colors.grey)),
                          )
                       ],
                     ),
                     const SizedBox(height: 4),
                     Text(saver.trend, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                   ],
                 )
              ],
            ),
          )).toList()
        ],
      ),
    );
  }

  Widget _buildEnvironmentalOffset() {
    return Container(
      padding: const EdgeInsets.all(32),
       decoration: BoxDecoration(
        color: const Color(0xFF1B5E20), // Dark green gradient alternative
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0F3A2E), Color(0xFF1B5E20)],
        )
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: Colors.white.withOpacity(0.1), shape: BoxShape.circle), child: const Icon(Icons.eco, color: Colors.white, size: 20)),
            ],
          ),
          const SizedBox(height: 32),
          const Text('Environmental\nOffset', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold, height: 1.2)),
          const SizedBox(height: 48),
          const Text('12.4', style: TextStyle(color: actionGreen, fontSize: 64, fontWeight: FontWeight.bold, height: 1.0)),
          const Text('Tons of CO2', style: TextStyle(color: Colors.white70, fontSize: 18)),
          const SizedBox(height: 24),
          const Text('Equivalent to planting 600 trees in our neighborhood park.', style: TextStyle(color: Colors.white54, fontSize: 12, height: 1.5)),
        ],
      )
    );
  }

  Widget _buildLiveFeed() {
    return SizedBox(
      height: 200,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          _buildFeedCard(
            'Sophie G.', '2 mins ago', 
            '"Just switched my smart thermostat to Eco-Mode for the weekend. Who else is in for the weekend save-off?"', 
            24, 3, 'https://picsum.photos/seed/sophie/100/100'
          ),
          const SizedBox(width: 24),
          _buildFeedCardIcon(
            'Community Goal', '1 hour ago', 
            'New Milestone! The Oak Street sector has reached 5,000 collective saved hours of lighting this month.', 
            156, Icons.stars, actionGreen
          ),
          const SizedBox(width: 24),
           _buildFeedCard(
            'Alex M.', '3 hours ago', 
            '"Upgraded my HVAC filter based on the app\'s recommendation. Instantly noticed the efficiency jump!"', 
            89, 12, 'https://picsum.photos/seed/alex/100/100'
          ),
        ],
      ),
    );
  }

  Widget _buildFeedCard(String name, String time, String content, int likes, int comments, String avatarUrl) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               CircleAvatar(radius: 20, backgroundImage: NetworkImage(avatarUrl)),
               const SizedBox(width: 12),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                   Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                 ],
               )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: Text(content, style: TextStyle(color: Colors.grey.shade700, height: 1.5, fontSize: 13))),
          Row(
            children: [
              const Icon(Icons.thumb_up, size: 14, color: darkEmerald),
              const SizedBox(width: 4),
              Text(likes.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: darkEmerald)),
              const SizedBox(width: 16),
              const Icon(Icons.comment, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(comments.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFeedCardIcon(String name, String time, String content, int likes, IconData icon, Color iconColor) {
    return Container(
      width: 400,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Container(padding: const EdgeInsets.all(8), decoration: BoxDecoration(color: lightGreen, shape: BoxShape.circle), child: Icon(icon, color: iconColor, size: 20)),
               const SizedBox(width: 12),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text(name, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
                   Text(time, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                 ],
               )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(child: Text(content, style: TextStyle(color: Colors.grey.shade700, height: 1.5, fontSize: 13))),
          Row(
            children: [
              const Icon(Icons.favorite, size: 14, color: darkEmerald),
              const SizedBox(width: 4),
              Text(likes.toString(), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: darkEmerald)),
            ],
          )
        ],
      ),
    );
  }
}
