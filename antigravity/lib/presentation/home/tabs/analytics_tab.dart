import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/theme/app_theme.dart';
import '../../common/widgets/custom_card.dart';
import '../../../data/datasources/groundwater_remote_data_source.dart';

class AnalyticsTab extends ConsumerStatefulWidget {
  const AnalyticsTab({super.key});

  @override
  ConsumerState<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends ConsumerState<AnalyticsTab> {
  // State Management
  String? _selectedState;
  String? _selectedDistrict;
  
  // Data States
  bool _isLoading = false;
  bool _isLoadingLocations = true;
  Map<String, List<String>> _locations = {};
  
  String? _weeklyImageUrl;
  String? _monthlyImageUrl;
  String? _sensSlopeImageUrl;

  @override
  void initState() {
    super.initState();
    _fetchLocations();
  }

  Future<void> _fetchLocations() async {
    try {
      final dataSource = ref.read(groundwaterRemoteDataSourceProvider);
      final locations = await dataSource.getLocations();
      
      if (mounted) {
        setState(() {
          _locations = locations;
          _isLoadingLocations = false;
          
          // Set initial values if available
          if (_locations.isNotEmpty) {
             _selectedState = _locations.keys.first;
             if (_locations[_selectedState] != null && _locations[_selectedState]!.isNotEmpty) {
               _selectedDistrict = _locations[_selectedState]!.first;
             }
             // Fetch trends once initial location is set
             _fetchTrendData();
          }
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoadingLocations = false);
    }
  }

  Future<void> _fetchTrendData() async {
    if (_selectedState == null || _selectedDistrict == null) return;

    setState(() => _isLoading = true);
    final state = _selectedState!;
    final district = _selectedDistrict!;

    // Hardcoded local assets for Ariyalur and Madurai
    if (state == 'Tamil Nadu' && district == 'Ariyalur') {
      setState(() {
        _weeklyImageUrl = 'ASSET:assets/images/graphs/ariyalur_weekly.jpg';
        _monthlyImageUrl = 'ASSET:assets/images/graphs/ariyalur_monthly.jpg';
        _sensSlopeImageUrl = 'ASSET:assets/images/graphs/ariyalur_sens_slope.jpg';
        _isLoading = false;
      });
      return;
    } else if (state == 'Tamil Nadu' && district == 'Madurai') {
      setState(() {
        _weeklyImageUrl = 'ASSET:assets/images/graphs/madurai_weekly.jpg';
        _monthlyImageUrl = 'ASSET:assets/images/graphs/madurai_monthly.jpg';
        _sensSlopeImageUrl = 'ASSET:assets/images/graphs/ariyalur_sens_slope.jpg'; // Using Ariyalur sens slope as placeholder
        _isLoading = false;
      });
      return;
    }

    try {
      final dataSource = ref.read(groundwaterRemoteDataSourceProvider);
      final results = await Future.wait([
        dataSource.getWeeklyTrend(state, district),
        dataSource.getMonthlyTrend(state, district),
        dataSource.getSensSlopeTrend(state, district),
      ]);
      
      if (mounted) {
        setState(() {
          _weeklyImageUrl = results[0];
          _monthlyImageUrl = results[1];
          _sensSlopeImageUrl = results[2];
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // Dropdown Handlers
  void _onStateChanged(String? newState) {
    if (newState != null && newState != _selectedState) {
      setState(() {
        _selectedState = newState;
        // Reset district to first available in new state
        _selectedDistrict = _locations[newState]?.first;
        _fetchTrendData();
      });
    }
  }

  void _onDistrictChanged(String? newDistrict) {
    if (newDistrict != null && newDistrict != _selectedDistrict) {
      setState(() {
        _selectedDistrict = newDistrict;
        _fetchTrendData();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppTheme.spacingM),

          // Dropdowns Section
          if (_isLoadingLocations)
             const Center(child: Padding(
               padding: EdgeInsets.all(20.0),
               child: CircularProgressIndicator(),
             ))
          else if (_locations.isEmpty)
             const Center(child: Text('No locations available'))
          else
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDropdown(
                    context,
                    label: 'Select State',
                    value: _selectedState,
                    items: _locations.keys.toList(),
                    onChanged: _onStateChanged,
                  ),
                  const SizedBox(height: AppTheme.spacingM),
                  if (_selectedState != null)
                    _buildDropdown(
                      context,
                      label: 'Select District',
                      value: _selectedDistrict,
                      items: _locations[_selectedState] ?? [],
                      onChanged: _onDistrictChanged,
                    ),
                ],
              ),
            ),
          const SizedBox(height: AppTheme.spacingL),

          if (_isLoading)
            const Center(child: CircularProgressIndicator())
          else if (_selectedState != null && _selectedDistrict != null)
            Column(
              children: [
                _buildImageCard(
                  context,
                  title: '7 Day Trend Analysis',
                  subtitle: 'Short-term weekly variations in groundwater levels.',
                  imageUrl: _weeklyImageUrl,
                  // Cache buster if needed, but simple network image for now
                ),
                const SizedBox(height: AppTheme.spacingL),
                
                _buildImageCard(
                  context,
                  title: 'Monthly Trend Analysis',
                  subtitle: 'Month-wise groundwater levels for multiple years.',
                  imageUrl: _monthlyImageUrl,
                ),
                const SizedBox(height: AppTheme.spacingL),

                _buildImageCard(
                  context,
                  title: 'Trend Sens Slope Analysis',
                  subtitle: 'Long-term trend detection using Sen\'s Slope method.',
                  imageUrl: _sensSlopeImageUrl,
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildImageCard(BuildContext context, {required String title, required String subtitle, required String? imageUrl}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
         boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(AppTheme.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
          ),
          const SizedBox(height: 16),
          // Image Container
          Container(
             width: double.infinity,
             height: 250, 
             decoration: BoxDecoration(
               borderRadius: BorderRadius.circular(16),
               color: Colors.grey.shade50,
               border: Border.all(color: Colors.grey.withValues(alpha: 0.2)),
             ),
             child: imageUrl == 'SERVER_ERROR'
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.cloud_off, color: Colors.orange, size: 40),
                        SizedBox(height: 8),
                        Text('Server temporarily unavailable', 
                          style: TextStyle(color: Colors.orange, fontWeight: FontWeight.w500)),
                        SizedBox(height: 4),
                        Text('Please try again later', 
                          style: TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  )
                : imageUrl != null && imageUrl.startsWith('ASSET:')
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.asset(
                      imageUrl.replaceFirst('ASSET:', ''), 
                      fit: BoxFit.contain,
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                            const SizedBox(height: 8),
                            Text('Failed to load local graph', 
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : imageUrl != null 
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.network(
                      imageUrl, 
                      fit: BoxFit.contain,
                      headers: const {
                        'ngrok-skip-browser-warning': 'true',
                      },
                      errorBuilder: (context, error, stackTrace) => Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.broken_image, color: Colors.grey, size: 40),
                            const SizedBox(height: 8),
                            Text('Failed to load graph: ${error.toString().length > 50 ? error.toString().substring(0, 50) : error.toString()}...', 
                              style: const TextStyle(color: Colors.grey, fontSize: 10),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return const Center(child: CircularProgressIndicator());
                      },
                    ),
                  )
                : const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.image_not_supported, color: Colors.grey, size: 40),
                        SizedBox(height: 8),
                        Text('Graph not available for this region', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildDropdown(
    BuildContext context, {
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
            color: Colors.grey.withValues(alpha: 0.1),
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
}
