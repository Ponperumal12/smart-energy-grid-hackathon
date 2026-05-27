import 'package:flutter/material.dart';

class EnergyLeak {
  final String title;
  final String severity;
  final Color color;
  final IconData icon;
  final String description;

  EnergyLeak(this.title, this.severity, this.color, this.icon, this.description);
}

class EnergyData extends ChangeNotifier {
  // Global State Variables
  double _totalUsage = 12.4;
  int _ecoScore = 85;
  final double _communityGoal = 0.78;
  
  // Starting mock template for 24 hours of usage
  final List<double> _activityData = List.generate(24, (i) {
    return 1.0 + (i % 5) * 0.5 + (i == 14 ? 3 : 0);
  });
  
  final List<EnergyLeak> _detectedLeaks = [
    EnergyLeak('Old Refrigerator', 'Urgent', Colors.red, Icons.kitchen, 'Drawing 25% more power than typical modern units. Maintenance recommended.'),
    EnergyLeak('Phantom Loads', 'Standard', Colors.grey.shade600, Icons.electrical_services, 'Entertainment center drawing 15W while on standby. Consider a smart plug.'),
    EnergyLeak('Water Heater', 'Improvement', Colors.green, Icons.water, 'Insulation jacket could reduce heat loss by 10%. Easy DIY fix.')
  ];

  // Getters
  double get totalUsage => _totalUsage;
  double get carbonEmitted => _totalUsage * 0.82;
  int get ecoScore => _ecoScore;
  double get communityGoal => _communityGoal;
  List<double> get activityData => _activityData;
  List<EnergyLeak> get detectedLeaks => _detectedLeaks;

  // Setters / Business Logic Updates
  void addLeak(EnergyLeak leak) {
    _detectedLeaks.insert(0, leak); // Add to top stack
    // Drop score slightly because of new leak anomaly
    if (_ecoScore >= 65) _ecoScore -= 5;
    notifyListeners();
  }

  void updateUsage(double additionalUsage) {
    _totalUsage += additionalUsage;
    
    // Impact the Eco Score negatively if a large usage spike occurs
    if (additionalUsage > 5.0 && _ecoScore > 50) {
      _ecoScore -= 8;
    }

    // Graph the new load to the current timeline interval (mocking interval '15' for live updates)
    _activityData[15] += (additionalUsage / 2.0); 

    notifyListeners();
  }
}
