import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart'; 
import 'package:latlong2/latlong.dart' as ll; 
import 'package:supabase_flutter/supabase_flutter.dart';

class TrackingScreen extends StatefulWidget {
  final String orderId;

  const TrackingScreen({super.key, required this.orderId});

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  final MapController _mapController = MapController();
  
  // الموقع الافتراضي الأولي بصرامة (الجزائر العاصمة) لحين جلب البيانات اللحظية
  ll.LatLng _currentLocation = const ll.LatLng(36.7538, 3.0588); 
  bool _isFirstLoad = true;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    _initRealtimeTracking();
  }

  // نظام التتبع اللحظي الصارم عبر Supabase Stream (محفوظ بدقة تامة وبدون أي تغيير)
  void _initRealtimeTracking() {
    try {
      Supabase.instance.client
          .from('orders_tracking')
          .stream(primaryKey: ['id'])
          .eq('id', widget.orderId)
          .listen((List<Map<String, dynamic>> data) {
            if (data.isNotEmpty && mounted) {
              final double lat = data.first['current_lat'];
              final double lng = data.first['current_lng'];
              
              setState(() {
                _currentLocation = ll.LatLng(lat, lng);
                _hasError = false;
                
                if (_isFirstLoad) {
                  _isFirstLoad = false;
                  _mapController.move(_currentLocation, 15.0);
                } else {
                  // تحريك الكاميرا بصرامة مع الموقع الجديد للحفاظ على سلاسة التتبع
                  _mapController.move(_currentLocation, _mapController.camera.zoom);
                }
              });
            }
          }, onError: (error) {
            debugPrint("خطأ في تدفق البيانات اللحظي: $error");
            if (mounted) setState(() => _hasError = true);
          });
    } catch (e) {
      debugPrint("فشل تهيئة نظام التتبع: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'تتبع توصيل طلبك', 
          style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Almarai')
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF1A237E),
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          if (_hasError)
            IconButton(
              icon: const Icon(Icons.sync_problem, color: Colors.orange),
              onPressed: _initRealtimeTracking,
            ),
        ],
      ),
      body: Stack(
        children: [
          // نظام الخرائط المفتوحة (محفوظ بدقة وبكل صرامة كما هو)
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _currentLocation,
              initialZoom: 15.0,
              interactionOptions: const InteractionOptions(
                flags: InteractiveFlag.all, 
              ),
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.ayoub.smart_access_app',
                tileDisplay: const TileDisplay.fadeIn(),
              ),
              MarkerLayer(
                markers: [
                  // مؤشر موقع عامل التوصيل (تصميم احترافي محفوظ بصرامة)
                  Marker(
                    point: _currentLocation,
                    width: 80,
                    height: 100,
                    alignment: Alignment.topCenter,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10)
                            ],
                          ),
                          child: const Icon(Icons.delivery_dining, color: Color(0xFF1A237E), size: 28),
                        ),
                        const Icon(Icons.location_on, color: Colors.red, size: 38),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
          
          // بطاقة تفاصيل التتبع السفلية (محفوظة بصرامة تامة)
          _buildTrackingDetailsCard(),
        ],
      ),
    );
  }

  Widget _buildTrackingDetailsCard() {
    return Positioned(
      bottom: 30,
      left: 20,
      right: 20,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.flash_on, color: Colors.green, size: 26),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'عامل التوصيل في طريقه إليك',
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          fontSize: 16, 
                          color: Color(0xFF1A237E),
                          fontFamily: 'Almarai'
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'إحداثيات حية: ${_currentLocation.latitude.toStringAsFixed(5)}, ${_currentLocation.longitude.toStringAsFixed(5)}',
                        style: TextStyle(
                          fontSize: 11, 
                          color: Colors.grey[600], 
                          letterSpacing: 0.5, 
                          fontFamily: 'monospace'
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const Divider(height: 30, thickness: 0.8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shield_outlined, size: 14, color: Colors.blueGrey[400]),
                const SizedBox(width: 6),
                Text(
                  "تتبع آمن ومحمي بنظام التشفير الذكي",
                  style: TextStyle(
                    fontSize: 11, 
                    color: Colors.blueGrey[400], 
                    fontWeight: FontWeight.w500,
                    fontFamily: 'Almarai'
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}