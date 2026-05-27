import 'package:flutter/material.dart';
import '../services/energy_leak_engine.dart';
import '../services/twilio_service.dart';
import 'dart:async';

class EnergyLeaksScreen extends StatefulWidget {
  const EnergyLeaksScreen({super.key});

  @override
  State<EnergyLeaksScreen> createState() => _EnergyLeaksScreenState();
}

class _EnergyLeaksScreenState extends State<EnergyLeaksScreen> with SingleTickerProviderStateMixin {
  // Constants for colors
  static const Color darkEmerald = Color(0xFF052C22);
  static const Color neonGreen = Color(0xFF00FF88);
  
  // State variables for the monitor
  double _acHours = 5.0;
  double _fridgeHours = 24.0;
  double _ovenHours = 1.0;
  
  // Base constants for the specific user prompt model
  double _actualUnits = 20.0;
  double _solarGen = 2.0;

  bool _isScanning   = false;
  bool _isSendingSms = false;
  bool _smsSent      = false;
  EnergyLeakResult? _leakResult;
  
  late AnimationController _scanController;

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1000))..repeat();
  }

  @override
  void dispose() {
    _scanController.dispose();
    super.dispose();
  }

  void _runScan() async {
    setState(() {
      _isScanning = true;
      _leakResult = null;
      _smsSent    = false;
    });

    // Stage 1 – Neural scan animation
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;

    final result = EnergyLeakEngine.checkLeaks(
      actualUnits: _actualUnits,
      acHours: _acHours,
      solarGeneration: _solarGen,
    );

    setState(() {
      _isScanning = false;
      _leakResult = result;
    });

    // Stage 2 – Auto-send SMS alert when a HIGH-SEVERITY leak is found
    if (result.hasLeak && mounted) {
      await _sendLeakAlert(result);
    }
  }

  /// Calls [TwilioService.sendLeakAlert] and shows a premium toast.
  Future<void> _sendLeakAlert(EnergyLeakResult result) async {
    setState(() => _isSendingSms = true);

    final smsResult = await TwilioService.sendLeakAlert(
      deviceName: result.deviceName ?? 'Unknown Device',
      severity:   'High',
      costPerDay: result.costImpactPerDay ?? 12.40,
    );

    if (!mounted) return;
    setState(() {
      _isSendingSms = false;
      _smsSent      = smsResult.success;
    });

    _showSmsToast(smsResult);
  }

  void _showSmsToast(TwilioSmsResult smsResult) {
    final isOk = smsResult.success;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.transparent,
        elevation: 0,
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        duration: const Duration(seconds: 4),
        content: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          decoration: BoxDecoration(
            color: isOk ? darkEmerald : const Color(0xFF7F1D1D),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: (isOk ? neonGreen : Colors.redAccent).withOpacity(0.25),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isOk ? Icons.check_circle_outline : Icons.error_outline,
                  color: isOk ? neonGreen : Colors.redAccent,
                  size: 22,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      isOk ? 'SMS Alert Sent' : 'SMS Failed',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isOk
                          ? 'Alert delivered to Registered Mobile Number.'
                          : (smsResult.errorMessage ?? 'Unknown error'),
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.75),
                        fontSize: 12,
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

  void _showActionDialog(String actionName) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Action'),
        content: Text('Are you sure you want to $actionName?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('$actionName successful.'), backgroundColor: neonGreen, behavior: SnackBarBehavior.floating),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: darkEmerald, foregroundColor: Colors.white),
            child: const Text('Confirm'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    bool isMobile = MediaQuery.of(context).size.width < 768;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Energy Leaks',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Your Digital Conservatory is sensing unusual vibrations in the grid. We've detected anomalies that require your attention to maintain ecological balance and cost efficiency.",
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey.shade600,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isMobile) const SizedBox(width: 32),
                if (!isMobile) _buildLiveScanIndicator(),
              ],
            ),
            if (isMobile) const SizedBox(height: 24),
            if (isMobile) _buildLiveScanIndicator(),
            
            const SizedBox(height: 32),

            // Base inputs explicitly for logic 
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200)
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Actual Units Consumed: ${_actualUnits.toStringAsFixed(1)} kWh', style: const TextStyle(fontWeight: FontWeight.bold, color: darkEmerald)),
                        Slider(
                           value: _actualUnits,
                           min: 0,
                           max: 50,
                           activeColor: darkEmerald,
                           onChanged: (v) => setState(() => _actualUnits = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 32),
                   Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Solar Generation: ${_solarGen.toStringAsFixed(1)} kWh', style: const TextStyle(fontWeight: FontWeight.bold, color: darkEmerald)),
                        Slider(
                           value: _solarGen,
                           min: 0,
                           max: 20,
                           activeColor: neonGreen,
                           onChanged: (v) => setState(() => _solarGen = v),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Alert Section
            AnimatedSize(
              duration: const Duration(milliseconds: 500),
              child: _leakResult != null && _leakResult!.hasLeak
                  ? (isMobile 
                      ? Column(
                          children: [
                            _buildAlertCard(),
                            const SizedBox(height: 24),
                            _buildCostImpactCard(),
                          ],
                        )
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 3, child: _buildAlertCard()),
                            const SizedBox(width: 24),
                            Expanded(flex: 2, child: _buildCostImpactCard()),
                          ],
                        ))
                  : const SizedBox.shrink(),
            ),

            if (_leakResult != null) const SizedBox(height: 48),

            // Live Device Monitor Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Live Device Monitor',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                ),
                Row(
                  children: [
                    IconButton(icon: const Icon(Icons.filter_list), onPressed: () {}),
                    IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Live Device Monitor Cards
            isMobile
                ? Column(
                    children: [
                      _buildDeviceCard('Air Conditioner', Icons.ac_unit, 'OPTIMAL', _acHours, 24, (v) => setState(() => _acHours = v), 1.2),
                      const SizedBox(height: 16),
                      _buildDeviceCard('Smart Refrigerator', Icons.kitchen, 'STEADY', _fridgeHours, 24, (v) => setState(() => _fridgeHours = v), 0.45),
                      const SizedBox(height: 16),
                      _buildDeviceCard('Electric Oven', Icons.microwave, 'IN USE', _ovenHours, 12, (v) => setState(() => _ovenHours = v), 2.1),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildDeviceCard('Air Conditioner', Icons.ac_unit, 'OPTIMAL', _acHours, 24, (v) => setState(() => _acHours = v), 1.2)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDeviceCard('Smart Refrigerator', Icons.kitchen, 'STEADY', _fridgeHours, 24, (v) => setState(() => _fridgeHours = v), 0.45)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildDeviceCard('Electric Oven', Icons.microwave, 'IN USE', _ovenHours, 12, (v) => setState(() => _ovenHours = v), 2.1)),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: darkEmerald,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Did you know?', style: TextStyle(color: Colors.white70)),
                              const SizedBox(height: 8),
                               Row(
                                children: const [
                                   Icon(Icons.auto_awesome, color: neonGreen, size: 24),
                                   SizedBox(width: 8),
                                   Expanded(child: Text('Auto-Fix Active Leaks', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16))),
                                ],
                              ),
                              const SizedBox(height: 32),
                              const Text('Apply Now →', style: TextStyle(color: neonGreen, fontSize: 12)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

            const SizedBox(height: 64),

            // Bottom Section
            isMobile
                ? Column(
                    children: [
                      _buildBlueprintIcon(),
                      const SizedBox(height: 32),
                      _buildAIBottomList(),
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildBlueprintIcon()),
                      const SizedBox(width: 64),
                      Expanded(child: _buildAIBottomList()),
                    ],
                  ),
          ],
        ),
      ),
      floatingActionButton: _buildScanFAB(),
    );
  }

  // ── Animated "Neural Scan" FAB ────────────────────────────────────────────

  Widget _buildScanFAB() {
    final bool busy = _isScanning || _isSendingSms;

    String label;
    IconData iconData;
    if (_isScanning) {
      label    = 'Neural Scanning…';
      iconData = Icons.radar;
    } else if (_isSendingSms) {
      label    = 'Sending SMS Alert…';
      iconData = Icons.send;
    } else if (_smsSent) {
      label    = 'Scan Again';
      iconData = Icons.check_circle;
    } else {
      label    = 'Check for Leaks';
      iconData = Icons.search;
    }

    return FloatingActionButton.extended(
      backgroundColor: darkEmerald,
      foregroundColor: neonGreen,
      onPressed: busy ? null : _runScan,
      icon: busy
          ? SizedBox(
              width: 22,
              height: 22,
              child: _isScanning
                  ? RotationTransition(
                      turns: _scanController,
                      child: const Icon(Icons.radar, size: 22),
                    )
                  : const CircularProgressIndicator(
                      color: neonGreen,
                      strokeWidth: 2,
                    ),
            )
          : Icon(iconData),
      label: AnimatedSwitcher(
        duration: const Duration(milliseconds: 300),
        child: Text(
          label,
          key: ValueKey(label),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget _buildBlueprintIcon() {
    return Container(
      height: 280,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF38B2AC), // Teal
        borderRadius: BorderRadius.circular(24),
      ),
      child: Stack(
        children: [
           Center(child: Icon(Icons.home_outlined, size: 160, color: Colors.white.withOpacity(0.8))),
           const Positioned(
             bottom: 24,
             left: 0,
             right: 0,
             child: Center(child: Text('Safe energy hub', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
           )
        ]
      )
    );
  }

  Widget _buildAIBottomList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'AI Anomaly\nRecognition',
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1E293B),
            height: 1.2,
          ),
        ),
        const SizedBox(height: 32),
        _buildInfoRow(Icons.pattern, 'Pattern Matching', 'Our models compare your daily usage against 50,000+ similar eco-homes to spot irregularities before they hit your bill.'),
        const SizedBox(height: 24),
        _buildInfoRow(Icons.health_and_safety, 'Health Diagnostics', 'Constant monitoring of voltage fluctuations protects your expensive appliances from power surge damage.'),
      ],
    );
  }

  Widget _buildLiveScanIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              shape: BoxShape.circle,
              border: Border.all(color: neonGreen.withOpacity(0.5)),
            ),
            child: _isScanning
                ? RotationTransition(turns: _scanController, child: const Icon(Icons.radar, color: darkEmerald))
                : const Icon(Icons.sensors, color: darkEmerald),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text('LIVE SCAN', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
              Text('98% Grid\nIntegrity', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildAlertCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: darkEmerald,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.red.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text('HIGH SEVERITY', style: TextStyle(color: Colors.redAccent, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 12),
              const Text('Detected JUST NOW', style: TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Abnormal Usage Alert: ${_leakResult!.deviceName}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white, height: 1.2),
          ),
          const SizedBox(height: 16),
          Text(
            _leakResult!.description ?? '',
            style: const TextStyle(fontSize: 14, color: Colors.white70, height: 1.5),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              // ── Primary action: Shut down ──────────────────────────────
              ElevatedButton(
                onPressed: () => _showActionDialog('Shut Down Remotely'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: darkEmerald,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Shut Down Remotely', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              // ── SMS Alert button ───────────────────────────────────────
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 350),
                child: _smsSent
                    ? OutlinedButton.icon(
                        key: const ValueKey('sms_done'),
                        onPressed: null,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: neonGreen,
                          side: const BorderSide(color: neonGreen),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        icon: const Icon(Icons.check_circle, size: 18),
                        label: const Text('SMS Sent ✓', style: TextStyle(fontWeight: FontWeight.bold)),
                      )
                    : OutlinedButton.icon(
                        key: const ValueKey('sms_idle'),
                        onPressed: _isSendingSms
                            ? null
                            : () {
                                if (_leakResult != null) {
                                  _sendLeakAlert(_leakResult!);
                                }
                              },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white54),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        icon: _isSendingSms
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.sms_outlined, size: 18),
                        label: Text(
                          _isSendingSms ? 'Sending…' : 'Send SMS Alert',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
              ),
              // ── Tertiary action: Schedule ──────────────────────────────
              OutlinedButton(
                onPressed: () => _showActionDialog('Schedule Repair'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white54),
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
                child: const Text('Schedule Repair', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildCostImpactCard() {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 15, offset: const Offset(0, 8))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('COST IMPACT', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.5)),
          const SizedBox(height: 8),
           Row(
             crossAxisAlignment: CrossAxisAlignment.end,
             children: [
               Text('\$${_leakResult!.costImpactPerDay!.toStringAsFixed(2)}', style: const TextStyle(fontSize: 42, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
               const Padding(
                 padding: EdgeInsets.only(bottom: 8.0, left: 4.0),
                 child: Text('/day', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
               )
             ],
           ),
          const SizedBox(height: 32),
          _buildImpactRow('Leak Duration', 'Active', false),
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          _buildImpactRow('Avg. Waste', '${_leakResult!.excessUnits!.toStringAsFixed(1)} kWh', false),
           const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),
          _buildImpactRow('Grid Strain', 'Critical', true),
        ],
      ),
    );
  }

  Widget _buildImpactRow(String label, String value, bool isCritical) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: const TextStyle(color: Colors.grey)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: isCritical ? Colors.redAccent : const Color(0xFF1E293B))),
      ],
    );
  }

  Widget _buildDeviceCard(String name, IconData icon, String status, double currentHours, double maxHours, Function(double) onChanged, double kw) {
    return Container(
       padding: const EdgeInsets.all(24),
       decoration: BoxDecoration(
         color: Colors.white,
         boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
         borderRadius: BorderRadius.circular(16)
       ),
       child: Column(
         crossAxisAlignment: CrossAxisAlignment.start,
         children: [
             Row(
               mainAxisAlignment: MainAxisAlignment.spaceBetween,
               children: [
                 Container(
                   padding: const EdgeInsets.all(8),
                   decoration: const BoxDecoration(color: Color(0xFFF1F5F9), shape: BoxShape.circle),
                   child: Icon(icon, size: 20, color: darkEmerald),
                 ),
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                   decoration: BoxDecoration(color: neonGreen.withOpacity(0.2), borderRadius: BorderRadius.circular(12)),
                   child: Text(status, style: const TextStyle(color: darkEmerald, fontSize: 8, fontWeight: FontWeight.bold)),
                 )
               ],
             ),
             const SizedBox(height: 24),
             Text(name, style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
             Text('${currentHours.toStringAsFixed(1)} hrs', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
             Slider(
               value: currentHours,
               min: 0,
               max: maxHours,
               activeColor: darkEmerald,
               inactiveColor: Colors.grey.shade300,
               onChanged: onChanged,
             ),
             Text('$kw kW baseline', style: const TextStyle(fontSize: 10, color: Colors.grey)),
         ],
       ),
    );
  }

  Widget _buildInfoRow(IconData icon, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(12)
          ),
          child: Icon(icon, color: darkEmerald),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E293B))),
               const SizedBox(height: 8),
               Text(desc, style: TextStyle(color: Colors.grey.shade600, height: 1.5)),
            ],
          )
        )
      ],
    );
  }
}
