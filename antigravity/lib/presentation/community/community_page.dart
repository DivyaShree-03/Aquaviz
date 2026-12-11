import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/layout/breakpoints.dart';
import '../../core/layout/content_frame.dart';
import '../../core/theme/app_theme.dart';

class CommunityPage extends ConsumerStatefulWidget {
  const CommunityPage({super.key});

  @override
  ConsumerState<CommunityPage> createState() => _CommunityPageState();
}

class _CommunityPageState extends ConsumerState<CommunityPage> {
  String selectedRole = 'Farmers';

  // Location State
  String? _selectedState = 'Tamil Nadu';
  String? _selectedDistrict = 'Ariyalur';

  // Locations data
  final Map<String, List<String>> _locations = {
    'Tamil Nadu': ['Ariyalur', 'Madurai'],
    'Kerala': ['Thiruvananthapuram', 'Ernakulam', 'Kozhikode'],
    'Haryana': ['Gurugram', 'Faridabad', 'Ambala'],
    'Jharkhand': ['Ranchi', 'Jamshedpur', 'Dhanbad'],
    'Himachal Pradesh': ['Shimla', 'Kullu', 'Kangra'],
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

  final Map<String, List<Map<String, String>>> adviceData = {
    'Farmers': [
      {
        'title': 'Recommended Crops',
        'subtitle': 'Millets, Pulses',
        'color': '#E5F8EC',
      },
      {
        'title': 'Irrigation Schedule',
        'subtitle': '6 AM - 8 AM (Drip)',
        'color': '#FFF0D9',
      },
    ],
    'Policy Makers': [
      {
        'title': 'Water Regulation',
        'subtitle': 'Limit borewell approvals',
        'color': '#E2F1FF',
      },
      {
        'title': 'Subsidy Allocation',
        'subtitle': 'Micro-irrigation funding',
        'color': '#E7F8EF',
      },
    ],
    'Citizens': [
      {
        'title': 'Household Saving',
        'subtitle': 'Fix leaks, reuse RO water',
        'color': '#FFF3E2',
      },
      {
        'title': 'Rainwater Harvesting',
        'subtitle': 'Install rooftop systems',
        'color': '#E8F5FF',
      },
    ],
    'Researchers': [
      {
        'title': 'Data Collection',
        'subtitle': 'Weekly groundwater mapping',
        'color': '#FDEEFF',
      },
      {
        'title': 'Model Training',
        'subtitle': 'Use long-term trends',
        'color': '#F4E9FF',
      },
    ],
  };

  final Map<String, Color> iconColors = {
    'Farmers': const Color(0xFF4CAF50),
    'Policy Makers': const Color(0xFF2196F3),
    'Citizens': const Color(0xFFFF9800),
    'Researchers': const Color(0xFF9C27B0),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFEFF7F5),
      body: SafeArea(
        child: SingleChildScrollView(
          child: ContentFrame.wide(
            verticalPadding: AppTheme.spacingM,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _locationSelector(),
                const SizedBox(height: 24),
                _roleSelector(),
                const SizedBox(height: 24),
                _adviceList(),
                const SizedBox(height: 24),
                _userManual(),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _locationSelector() {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Location',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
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
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        SizedBox(
          width: 70,
          child: Text(
            label,
            style: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
          ),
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

  Widget _roleSelector() {
    final textTheme = Theme.of(context).textTheme;
    final roles = [
      {
        'name': 'Farmers',
        'icon': Icons.agriculture,
        'color': const Color(0xFF8FD19E),
      },
      {
        'name': 'Policy Makers',
        'icon': Icons.account_balance,
        'color': const Color(0xFF87C4F7),
      },
      {
        'name': 'Citizens',
        'icon': Icons.people,
        'color': const Color(0xFFFFCC99),
      },
      {
        'name': 'Researchers',
        'icon': Icons.science,
        'color': const Color(0xFFD2A5F5),
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Your Role',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 14),
        LayoutBuilder(
          builder: (context, constraints) {
            final sizeClass = WindowSizeClass.fromWidth(
              MediaQuery.sizeOf(context).width,
            );
            final columns = sizeClass.gridColumns;
            const spacing = 14.0;
            final itemWidth =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;
            final aspectRatio = (itemWidth / 125.0).clamp(1.15, 1.85);

            return GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: roles.length,
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                crossAxisSpacing: spacing,
                mainAxisSpacing: spacing,
                childAspectRatio: aspectRatio,
              ),
              itemBuilder: (context, index) {
                final role = roles[index];
                final roleName = role['name'] as String;
                final active = selectedRole == roleName;
                final base = role['color'] as Color;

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
                                base.withValues(alpha: 0.9),
                                base.withValues(alpha: 0.65),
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
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 6,
                          offset: const Offset(2, 3),
                        ),
                      ],
                      border: Border.all(
                        color: active
                            ? base.withValues(alpha: 0.8)
                            : Colors.transparent,
                        width: 1.4,
                      ),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          role['icon'] as IconData,
                          size: 32,
                          color: active ? Colors.white : iconColors[roleName],
                        ),
                        const SizedBox(height: 7),
                        Text(
                          roleName,
                          textAlign: TextAlign.center,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: active ? Colors.white : Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _adviceList() {
    final textTheme = Theme.of(context).textTheme;
    final list = adviceData[selectedRole]!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Advice For $selectedRole',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        Column(
          children: list.map((item) {
            return Container(
              margin: const EdgeInsets.only(bottom: 14),
              decoration: BoxDecoration(
                color: _hexToColor(item['color']!),
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 7,
                    offset: const Offset(2, 3),
                  ),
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
                  item['title']!,
                  style: textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w800),
                ),
                subtitle: ReadableText(
                  child: Text(
                    item['subtitle']!,
                    style: textTheme.bodyMedium
                        ?.copyWith(color: Colors.black87),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _userManual() {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'User Manual',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 12),
        GestureDetector(
          onTap: () async {
            const url = 'https://youtu.be/CA5viX5Y5EU?si=rzyeEH0Lmn4XQK8W';
            final uri = Uri.parse(url);
            try {
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              } else {
                debugPrint('Could not launch $url');
              }
            } catch (e) {
              debugPrint('Error launching url: $e');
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
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 7,
                  offset: const Offset(2, 3),
                ),
              ],
              image: const DecorationImage(
                image: NetworkImage(
                    'https://img.youtube.com/vi/CA5viX5Y5EU/hqdefault.jpg'),
                fit: BoxFit.cover,
                opacity: 0.8,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              alignment: Alignment.center,
              children: [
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
                  children: [
                    const Icon(Icons.play_circle_fill,
                        color: Colors.white, size: 64),
                    const SizedBox(height: 8),
                    Text(
                      'Watch Tutorial Video',
                      style: textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Color _hexToColor(String hex) {
    hex = hex.replaceFirst('#', '');
    return Color(int.parse('FF$hex', radix: 16));
  }
}
