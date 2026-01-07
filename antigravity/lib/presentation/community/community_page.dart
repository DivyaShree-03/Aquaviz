import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

class CommunityPage extends ConsumerStatefulWidget {
  const CommunityPage({super.key});

  @override
  ConsumerState<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityPage> {
  String selectedRole = "Farmers";

  // Hardcoded Location State
  String? _selectedState = 'Tamil Nadu';
  String? _selectedDistrict = 'Ariyalur';
  
  // Hardcoded locations data
  final Map<String, List<String>> _locations = {
    'Tamil Nadu': ['Ariyalur', 'Madurai'],
    'Kerala': ['Thiruvananthapuram', 'Ernakulam', 'Kozhikode'],
    'Haryana': ['Gurugram', 'Faridabad', 'Ambala'],
    'Jharkhand': ['Ranchi', 'Jamshedpur', 'Dhanbad'],
    'Himachal Pradesh': ['Shimla', 'Kullu', 'Kangra'],
  };

  final Map<String, List<Map<String, String>>> adviceData = {
    "Farmers": [
      {
        "title": "Recommended Crops",
        "subtitle": "Millets, Pulses",
        "color": "#E5F8EC"
      },
      {
        "title": "Irrigation Schedule",
        "subtitle": "6 AM - 8 AM (Drip)",
        "color": "#FFF0D9"
      },
    ],
    "Policy Makers": [
      {
        "title": "Water Regulation",
        "subtitle": "Limit borewell approvals",
        "color": "#E2F1FF"
      },
      {
        "title": "Subsidy Allocation",
        "subtitle": "Micro-irrigation funding",
        "color": "#E7F8EF"
      },
    ],
    "Citizens": [
      {
        "title": "Household Saving",
        "subtitle": "Fix leaks, reuse RO water",
        "color": "#FFF3E2"
      },
      {
        "title": "Rainwater Harvesting",
        "subtitle": "Install rooftop systems",
        "color": "#E8F5FF"
      },
    ],
    "Researchers": [
      {
        "title": "Data Collection",
        "subtitle": "Weekly groundwater mapping",
        "color": "#FDEEFF"
      },
      {
        "title": "Model Training",
        "subtitle": "Use long-term trends",
        "color": "#F4E9FF"
      },
    ],
  };

  final Map<String, Color> iconColors = {
    "Farmers": Color(0xFF4CAF50),
    "Policy Makers": Color(0xFF2196F3),
    "Citizens": Color(0xFFFF9800),
    "Researchers": Color(0xFF9C27B0),
  };

  void _onStateChanged(String? newState) {
    if (newState != null && newState != _selectedState) {
      setState(() {
        _selectedState = newState;
        _selectedDistrict = _locations[newState]?.first;
      });
    }
  }

  void _onDistrictChanged(String? newDistrict) {
    if (newDistrict != null && newDistrict != _selectedDistrict) {
      setState(() {
        _selectedDistrict = newDistrict;
      });
    }
  }
  
  // Get graph paths for current selection
  String? _getWeeklyGraphPath() {
    if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Ariyalur') {
      return 'assets/images/graphs/ariyalur_weekly.jpg';
    } else if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Madurai') {
      return 'assets/images/graphs/madurai_weekly.jpg';
    }
    return null;
  }
  
  String? _getMonthlyGraphPath() {
    if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Ariyalur') {
      return 'assets/images/graphs/ariyalur_monthly.jpg';
    } else if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Madurai') {
      return 'assets/images/graphs/madurai_monthly.jpg';
    }
    return null;
  }
  
  String? _getSensSlopeGraphPath() {
    if (_selectedState == 'Tamil Nadu' && (_selectedDistrict == 'Ariyalur' || _selectedDistrict == 'Madurai')) {
      return 'assets/images/graphs/ariyalur_sens_slope.jpg';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF7F5),

      // ---------------- AppBar with logo + AquaViz + centered title ----------------
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _locationSelector(),
              const SizedBox(height: 10),
              _graphsSection(),
              const SizedBox(height: 10),
              _roleSelector(),
              const SizedBox(height: 10),
              _adviceList(),
              const SizedBox(height: 10),
              _userManual(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- Location Selector ----------------
  Widget _locationSelector() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Location for Graphs",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 6,
                  offset: const Offset(2, 3),
                ),
              ],
            ),
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                _buildDropdown(
                  label: 'State',
                  value: _selectedState,
                  items: _locations.keys.toList(),
                  onChanged: _onStateChanged,
                ),
                const SizedBox(height: 12),
                if (_selectedState != null)
                  _buildDropdown(
                    label: 'District',
                    value: _selectedDistrict,
                    items: _locations[_selectedState] ?? [],
                    onChanged: _onDistrictChanged,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
        ),
        Expanded(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: Colors.grey.shade100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade300),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: value,
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down),
                items: items.map((String item) {
                  return DropdownMenuItem<String>(
                    value: item,
                    child: Text(item, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: onChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------------- Graphs Section ----------------
  Widget _graphsSection() {
    final weeklyPath = _getWeeklyGraphPath();
    final monthlyPath = _getMonthlyGraphPath();
    final sensPath = _getSensSlopeGraphPath();
    
    final hasGraphs = weeklyPath != null || monthlyPath != null || sensPath != null;
    
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Groundwater Trend Graphs",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          if (!hasGraphs)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Text('No graphs available for this region', 
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey)),
            )
          else
            Column(
              children: [
                if (weeklyPath != null)
                  _buildGraphCard(
                    title: '7 Day Trend Analysis',
                    subtitle: 'Short-term weekly variations in groundwater levels.',
                    imagePath: weeklyPath,
                  ),
                if (monthlyPath != null) ...[
                  const SizedBox(height: 16),
                  _buildGraphCard(
                    title: 'Monthly Trend Analysis',
                    subtitle: 'Month-wise groundwater levels for multiple years.',
                    imagePath: monthlyPath,
                  ),
                ],
                if (sensPath != null) ...[
                  const SizedBox(height: 16),
                  _buildGraphCard(
                    title: 'Trend Sens Slope Analysis',
                    subtitle: 'Long-term trend detection using Sen\'s Slope method.',
                    imagePath: sensPath,
                  ),
                ],
              ],
            ),
        ],
      ),
    );
  }
  
  Widget _buildGraphCard({required String title, required String subtitle, required String imagePath}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 7,
            offset: const Offset(2, 3),
          )
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.asset(
              imagePath,
              fit: BoxFit.contain,
              width: double.infinity,
              errorBuilder: (context, error, stackTrace) => Container(
                height: 150,
                color: Colors.grey.shade100,
                child: const Center(
                  child: Text('Failed to load graph', style: TextStyle(color: Colors.grey)),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- Role Selector ----------------
  Widget _roleSelector() {
    final roles = [
      {
        "name": "Farmers",
        "icon": Icons.agriculture,
        "color": const Color(0xFF8FD19E)
      },
      {
        "name": "Policy Makers",
        "icon": Icons.account_balance,
        "color": const Color(0xFF87C4F7)
      },
      {
        "name": "Citizens",
        "icon": Icons.people,
        "color": const Color(0xFFFFCC99)
      },
      {
        "name": "Researchers",
        "icon": Icons.science,
        "color": const Color(0xFFD2A5F5)
      },
    ];

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Select Your Role",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 14),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            childAspectRatio: 1.15,
            crossAxisSpacing: 14,
            mainAxisSpacing: 14,
            physics: const NeverScrollableScrollPhysics(),
            children: roles.map((role) {
              String roleName = role["name"] as String;
              bool active = selectedRole == roleName;
              Color base = role["color"] as Color;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedRole = roleName;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 280),
                  decoration: BoxDecoration(
                    gradient: active
                        ? LinearGradient(
                            colors: [
                              base.withOpacity(0.9),
                              base.withOpacity(0.65),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          )
                        : const LinearGradient(
                            colors: [
                              Colors.white,
                              Color(0xFFF3F3F3),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 6,
                        offset: const Offset(2, 3),
                      ),
                    ],
                    border: Border.all(
                      color:
                          active ? base.withOpacity(0.8) : Colors.transparent,
                      width: 1.4,
                    ),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        role["icon"] as IconData,
                        size: 32,
                        color: active ? Colors.white : iconColors[roleName],
                      ),
                      const SizedBox(height: 7),
                      Text(
                        roleName,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: active ? Colors.white : Colors.black87,
                        ),
                      )
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ---------------- Advice List ----------------
  Widget _adviceList() {
    final list = adviceData[selectedRole]!;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Advice For $selectedRole",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Column(
            children: list.map((item) {
              return Container(
                margin: const EdgeInsets.only(bottom: 14),
                decoration: BoxDecoration(
                  color: _hexToColor(item["color"]!),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.08),
                      blurRadius: 7,
                      offset: const Offset(2, 3),
                    )
                  ],
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                  leading: Container(
                    width: 6,
                    height: 55,
                    decoration: BoxDecoration(
                      color: Colors.deepPurpleAccent.shade100,
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                  title: Text(
                    item["title"]!,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: Text(
                    item["subtitle"]!,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                ),
              );
            }).toList(),
          )
        ],
      ),
    );
  }

  // ---------------- User Manual ----------------
  Widget _userManual() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "User Manual",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () async {
              const url =
                  'https://youtu.be/CA5viX5Y5EU?si=rzyeEH0Lmn4XQK8W';
              final uri = Uri.parse(url);
              try {
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                } else {
                  debugPrint("Could not launch $url");
                }
              } catch (e) {
                debugPrint("Error launching url: $e");
              }
            },
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 7,
                    offset: const Offset(2, 3),
                  )
                ],
                image: const DecorationImage(
                  image: NetworkImage('https://img.youtube.com/vi/CA5viX5Y5EU/hqdefault.jpg'),
                  fit: BoxFit.cover,
                  opacity: 0.8,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  // Gradient overlay for better text visibility
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black54,
                        ],
                      ),
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      Icon(Icons.play_circle_fill,
                          color: Colors.white, size: 64),
                      SizedBox(height: 8),
                      Text(
                        "Watch Tutorial Video",
                        style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 18),
                      )
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Convert hex string to color
  Color _hexToColor(String hex) {
    hex = hex.replaceFirst("#", "");
    return Color(int.parse("FF$hex", radix: 16));
  }
}

