import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'dart:math';

import '../../../core/theme/app_theme.dart';
import '../../common/widgets/custom_card.dart';
import '../../../data/datasources/groundwater_remote_data_source.dart';

class LiveDataSection extends ConsumerStatefulWidget {
  const LiveDataSection({super.key});

  @override
  ConsumerState<LiveDataSection> createState() => _LiveDataSectionState();
}

class _LiveDataSectionState extends ConsumerState<LiveDataSection> {
  String? _selectedState = 'Tamil Nadu';
  String? _selectedDistrict = 'Coimbatore';

  // Mock Data Definitions
  final Map<String, List<String>> _districtsByState = {
    'Tamil Nadu': ['Coimbatore', 'Chennai', 'Madurai', 'Salem', 'Tiruchirappalli'],
    'Kerala': ['Thiruvananthapuram', 'Kochi', 'Kozhikode', 'Wayanad', 'Thrissur'],
    'Haryana': ['Gurugram', 'Faridabad', 'Panipat', 'Ambala', 'Hisar'],
    'Jharkhand': ['Ranchi', 'Jamshedpur', 'Dhanbad', 'Bokaro', 'Hazaribagh'],
  };

  // Live Data Mock Values
  late String _waterLevel;
  late String _rainfall;
  late String _evapotranspiration;
  late String _lastUpdated;

  // Recharge Data
  bool _isLoadingRecharge = false;
  Map<String, dynamic>? _rechargeData;

  @override
  void initState() {
    super.initState();
    _refreshLiveData();
    _fetchRechargeData();
  }

  Future<void> _fetchRechargeData() async {
    setState(() => _isLoadingRecharge = true);
    try {
      final dataSource = ref.read(groundwaterRemoteDataSourceProvider);
      final data = await dataSource.getRechargeEstimation();
      setState(() {
        _rechargeData = data;
        _isLoadingRecharge = false;
      });
    } catch (e) {
      setState(() => _isLoadingRecharge = false);
    }
  }

  void _refreshLiveData() {
    final random = Random();
    // Simulate realistic variations
    _waterLevel = (10 + random.nextDouble() * 20).toStringAsFixed(2); // 10m - 30m
    _rainfall = (random.nextInt(100)).toString(); // 0mm - 100mm
    _evapotranspiration = (2 + random.nextDouble() * 5).toStringAsFixed(1); // 2mm - 7mm
    _lastUpdated = DateFormat('dd MMM yyyy').format(DateTime.now());
    setState(() {});
  }

  void _onStateChanged(String? newState) {
    if (newState != null && newState != _selectedState) {
      setState(() {
        _selectedState = newState;
        _selectedDistrict = _districtsByState[newState]?.first;
        _refreshLiveData();
      });
    }
  }

  void _onDistrictChanged(String? newDistrict) {
    if (newDistrict != null && newDistrict != _selectedDistrict) {
      setState(() {
        _selectedDistrict = newDistrict;
        _refreshLiveData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Live Data Analysis',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        CustomCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDropdown(
                label: 'Select State',
                value: _selectedState,
                items: _districtsByState.keys.toList(),
                onChanged: _onStateChanged,
              ),
              const SizedBox(height: AppTheme.spacingM),
              if (_selectedState != null)
                _buildDropdown(
                  label: 'Select District',
                  value: _selectedDistrict,
                  items: _districtsByState[_selectedState] ?? [],
                  onChanged: _onDistrictChanged,
                ),
            ],
          ),
        ),
        const SizedBox(height: AppTheme.spacingM),
        _buildAnalysisCard(context),
        const SizedBox(height: AppTheme.spacingM),
        _buildRechargeCard(context),
      ],
    );
  }

  Widget _buildDropdown({
    required String label,
    required String? value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              isExpanded: true,
              icon: const Icon(Icons.keyboard_arrow_down),
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              items: items.map((String item) {
                return DropdownMenuItem<String>(
                  value: item,
                  child: Text(item),
                );
              }).toList(),
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAnalysisCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20), 
        border: Border.all(color: Colors.blue.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
            BoxShadow(
              color: Colors.blue.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ]
      ),
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Icon(Icons.analytics_outlined, color: Colors.blue[700]), 
               const SizedBox(width: 8),
               Expanded(
                 child: Text(
                  'Dynamic Real-time Analysis',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[800],
                      ),
                             ),
               ),
            ],
          ),
          const Divider(height: 24),
          _buildAnalysisRow(
            label: 'Last updated WL',
            value: '$_waterLevel m',
            date: _lastUpdated,
          ),
          const SizedBox(height: 16),
          _buildAnalysisRow(
            label: 'Last updated Rainfall',
            value: '$_rainfall mm',
            date: _lastUpdated,
          ),
          const SizedBox(height: 16),
          _buildAnalysisRow(
            label: 'Last updated Evapotranspiration', 
            value: '$_evapotranspiration mm/day',
            date: _lastUpdated,
             isLongLabel: true,
          ),
        ],
      ),
    );
  }

  Widget _buildRechargeCard(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.teal.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [
            BoxShadow(
              color: Colors.teal.withValues(alpha: 0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ]
      ),
      padding: const EdgeInsets.all(AppTheme.spacingL),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
               Icon(Icons.bolt, color: Colors.teal[700]), 
               const SizedBox(width: 8),
               Expanded(
                 child: Text(
                  'Latest Recharge Estimation Rate',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.teal[800],
                      ),
                             ),
               ),
            ],
          ),
          const Divider(height: 24),
          if (_isLoadingRecharge)
             const Center(child: Padding(
               padding: EdgeInsets.all(8.0),
               child: CircularProgressIndicator(),
             ))
          else if (_rechargeData != null)
             Column(
               children: [
                 _buildAnalysisRow(
                    label: 'Recharge Rate', 
                    value: '${_rechargeData!['recharge_rate'] ?? 0} ${_rechargeData!['unit'] ?? ''}', 
                    date: _lastUpdated
                 ),
               ],
             )
          else
            const Text('No data available'),
        ],
      ),
    );
  }

  Widget _buildAnalysisRow({
    required String label,
    required String value,
    required String date,
    bool isLongLabel = false,
  }) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment:
          isLongLabel ? CrossAxisAlignment.start : CrossAxisAlignment.center,
      children: [
        Expanded(
          flex: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w500,
                  color: Colors.black87,
                ),
              ),
              if (isLongLabel) const SizedBox(height: 4),
            ],
          ),
        ),
        Expanded(
          flex: 1,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                value,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
              Text(
                date,
                style: textTheme.bodySmall?.copyWith(
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
