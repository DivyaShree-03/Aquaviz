import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/layout/content_frame.dart';
import '../../../core/theme/app_theme.dart';

class AnalyticsTab extends ConsumerStatefulWidget {
  const AnalyticsTab({super.key});

  @override
  ConsumerState<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends ConsumerState<AnalyticsTab> {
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

  String? _getWeeklyGraphPath() {
    if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Ariyalur') {
      return 'assets/images/graphs/ariyalur_weekly.jpg';
    } else if (_selectedState == 'Tamil Nadu' &&
        _selectedDistrict == 'Madurai') {
      return 'assets/images/graphs/madurai_weekly.jpg';
    }
    return null;
  }

  String? _getMonthlyGraphPath() {
    if (_selectedState == 'Tamil Nadu' && _selectedDistrict == 'Ariyalur') {
      return 'assets/images/graphs/ariyalur_monthly.jpg';
    } else if (_selectedState == 'Tamil Nadu' &&
        _selectedDistrict == 'Madurai') {
      return 'assets/images/graphs/madurai_monthly.jpg';
    }
    return null;
  }

  String? _getSensSlopeGraphPath() {
    if (_selectedState == 'Tamil Nadu' &&
        (_selectedDistrict == 'Ariyalur' || _selectedDistrict == 'Madurai')) {
      return 'assets/images/graphs/ariyalur_sens_slope.jpg';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ContentFrame.narrow(
        verticalPadding: AppTheme.spacingM,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _locationSelector(),
            const SizedBox(height: 24),
            _graphsSection(),
            const SizedBox(height: 20),
          ],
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
          'Select Location for Graphs',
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

  Widget _graphsSection() {
    final textTheme = Theme.of(context).textTheme;
    final weeklyPath = _getWeeklyGraphPath();
    final monthlyPath = _getMonthlyGraphPath();
    final sensPath = _getSensSlopeGraphPath();

    final hasGraphs =
        weeklyPath != null || monthlyPath != null || sensPath != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Groundwater Trend Graphs',
          style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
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
            child: Text(
              'No graphs available for this region',
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
          )
        else
          Column(
            children: [
              if (weeklyPath != null)
                _buildGraphCard(
                  title: '7 Day Trend Analysis',
                  subtitle:
                      'Short-term weekly variations in groundwater levels.',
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
                  subtitle:
                      'Long-term trend detection using Sen\'s Slope method.',
                  imagePath: sensPath,
                ),
              ],
            ],
          ),
      ],
    );
  }

  Widget _buildGraphCard({
    required String title,
    required String subtitle,
    required String imagePath,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 7,
            offset: const Offset(2, 3),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          ReadableText(
            child: Text(
              subtitle,
              style: textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
            ),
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
                child: Center(
                  child: Text(
                    'Failed to load graph',
                    style: textTheme.bodyMedium?.copyWith(color: Colors.grey),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
