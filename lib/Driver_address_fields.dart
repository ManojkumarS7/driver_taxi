import 'package:flutter/material.dart';
import 'package:country_state_city_pro/country_state_city_pro.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'cab_detailPage.dart';
import 'appbase_color.dart';

class DriverAddressFieldsPage extends StatefulWidget {
  @override
  _DriverAddressFieldsPageState createState() => _DriverAddressFieldsPageState();
}

class _DriverAddressFieldsPageState extends State<DriverAddressFieldsPage> with TickerProviderStateMixin {
  TextEditingController country = TextEditingController();
  TextEditingController state = TextEditingController();
  TextEditingController city = TextEditingController();
  TextEditingController streetController = TextEditingController();
  TextEditingController doorno = TextEditingController();
  TextEditingController postalCodeController = TextEditingController();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  late AnimationController _carController;
  late AnimationController _roadController;
  late Animation<double> _carAnimation;

  @override
  void initState() {
    super.initState();

    // Car animation - moves horizontally
    _carController = AnimationController(
      duration: Duration(seconds: 3),
      vsync: this,
    )..repeat(reverse: true);

    _carAnimation = Tween<double>(begin: -0.3, end: 1.3).animate(
      CurvedAnimation(parent: _carController, curve: Curves.easeInOut),
    );

    // Road lines animation - moves vertically
    _roadController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  void _saveAddress() async {
    final addressData = {
      'country': country.text,
      'state': state.text,
      'city': city.text,
      'door_no': doorno.text,
      'street': streetController.text,
      'postal_code': postalCodeController.text,
    };

    // Convert to JSON string
    final addressString = addressData.entries
        .map((e) => '${e.key}: ${e.value}')
        .join(', ');

    // Save securely
    await _secureStorage.write(key: 'driver_address', value: addressString);

    // Show success and navigate
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Address Saved'),
          content: const Text('Your address has been securely saved!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // close dialog
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => CarDetailsPage(),
                  ),
                );
              },
              child: const Text(
                'OK',
                style: TextStyle(color: AppBaseColor.primary),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    country.dispose();
    state.dispose();
    city.dispose();
    streetController.dispose();
    doorno.dispose();
    postalCodeController.dispose();
    _carController.dispose();
    _roadController.dispose();
    super.dispose();
  }

  String _buildAddressPreview() {
    List<String> addressParts = [];

    if (doorno.text.isNotEmpty) addressParts.add(doorno.text);
    if (streetController.text.isNotEmpty) addressParts.add(streetController.text);
    if (city.text.isNotEmpty) addressParts.add(city.text);
    if (state.text.isNotEmpty) addressParts.add(state.text);
    if (country.text.isNotEmpty) addressParts.add(country.text);
    if (postalCodeController.text.isNotEmpty) addressParts.add(postalCodeController.text);

    return addressParts.isEmpty
        ? 'Enter address details to see preview'
        : addressParts.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          AnimatedBackground(
            carAnimation: _carAnimation,
            roadController: _roadController,
          ),

          // Content
          SafeArea(
            child: Column(
              children: [
                // App Bar
                Padding(
                  padding: EdgeInsets.all(8.0),
                  child: Align(
                    alignment: Alignment.topLeft,
                    child: IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ),

                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Header
                        Container(
                          padding: EdgeInsets.symmetric(vertical: 20),
                          child: Column(
                            children: [
                              Icon(Icons.location_on, size: 48, color: AppBaseColor.primary),
                              SizedBox(height: 12),
                              Text(
                                'Enter Your Address Details',
                                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Please provide your complete address information',
                                style: TextStyle(fontSize: 16, color: Colors.white),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        // Address Form Card
                        Card(
                          elevation: 8,
                          color: Colors.black12,
                          shadowColor: AppBaseColor.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Location',
                                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                                SizedBox(height: 12),
                                CountryStateCityPicker(
                                  country: country,
                                  state: state,
                                  city: city,
                                  dialogColor: Colors.white,
                                  textFieldDecoration: InputDecoration(
                                    fillColor: Colors.white,
                                    filled: true,
                                    suffixIcon: Icon(Icons.arrow_drop_down, color: AppBaseColor.primary),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppBaseColor.primary, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 8),
                                TextFormField(
                                  controller: streetController,
                                  decoration: InputDecoration(
                                    hintText: 'Area / Village',
                                    fillColor: Colors.white,
                                    filled: true,
                                    prefixIcon: Icon(Icons.home, color: AppBaseColor.primary),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppBaseColor.primary, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 8),
                                TextFormField(
                                  controller: doorno,
                                  decoration: InputDecoration(
                                    hintText: 'Door no',
                                    fillColor: Colors.white,
                                    filled: true,
                                    prefixIcon: Icon(Icons.home, color: AppBaseColor.primary),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppBaseColor.primary, width: 2)),
                                  ),
                                ),
                                SizedBox(height: 20),
                                Text(
                                  'Postal Code',
                                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                                ),
                                SizedBox(height: 8),
                                TextFormField(
                                  controller: postalCodeController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: 'Enter postal code',
                                    fillColor: Colors.white,
                                    filled: true,
                                    prefixIcon: Icon(Icons.mail, color: AppBaseColor.primary),
                                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: AppBaseColor.primary, width: 2)),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 24),

                        // Address Preview
                        if (country.text.isNotEmpty ||
                            state.text.isNotEmpty ||
                            city.text.isNotEmpty ||
                            streetController.text.isNotEmpty ||
                            postalCodeController.text.isNotEmpty)
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(Icons.preview, color: AppBaseColor.primary, size: 20),
                                      SizedBox(width: 8),
                                      Text(
                                        'Address Preview',
                                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppBaseColor.primary),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    _buildAddressPreview(),
                                    style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.4),
                                  ),
                                ],
                              ),
                            ),
                          ),

                        SizedBox(height: 32),

                        // Save Button
                        ElevatedButton(
                          onPressed: _saveAddress,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppBaseColor.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            elevation: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save, size: 20),
                              SizedBox(width: 8),
                              Text('Save Address', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}


class AnimatedBackground extends StatelessWidget {
  final Animation<double> carAnimation;
  final AnimationController roadController;

  const AnimatedBackground({
    required this.carAnimation,
    required this.roadController,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3c3c3c),
            Color(0xFF1e1e1e),
            Color(0xFF111111),
          ],
        ),
      ),
      child: Stack(
        children: [
          // Animated road lines
          AnimatedBuilder(
            animation: roadController,
            builder: (context, child) {
              return CustomPaint(
                painter: RoadLinesPainter(roadController.value),
                size: Size.infinite,
              );
            },
          ),

          // Animated taxi cars
          AnimatedBuilder(
            animation: carAnimation,
            builder: (context, child) {
              return Positioned(
                left: MediaQuery.of(context).size.width * carAnimation.value,
                top: 150,
                child: Transform.scale(
                  scale: 0.8,
                  child: Icon(
                    Icons.local_taxi,
                    size: 40,
                    color: AppBaseColor.primary.withOpacity(0.3),
                  ),
                ),
              );
            },
          ),

          // Second car with different timing
          AnimatedBuilder(
            animation: carAnimation,
            builder: (context, child) {
              double reversedValue = 1.3 - carAnimation.value;
              return Positioned(
                left: MediaQuery.of(context).size.width * reversedValue,
                top: 400,
                child: Transform.scale(
                  scale: 0.6,
                  child: Icon(
                    Icons.local_taxi,
                    size: 40,
                    color: AppBaseColor.primary.withOpacity(0.2),
                  ),
                ),
              );
            },
          ),

          // Decorative dots
          ...List.generate(20, (index) {
            return Positioned(
              left: (index * 50.0) % MediaQuery.of(context).size.width,
              top: (index * 80.0) % MediaQuery.of(context).size.height,
              child: Container(
                width: 4,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}

// Custom painter for road lines (same as before)
class RoadLinesPainter extends CustomPainter {
  final double animationValue;

  RoadLinesPainter(this.animationValue);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.1)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    double dashHeight = 30;
    double dashSpace = 20;
    double startY = -dashHeight + (animationValue * (dashHeight + dashSpace));

    // Draw multiple columns of dashed lines
    for (int col = 0; col < 3; col++) {
      double x = size.width * (0.25 + col * 0.25);
      double y = startY;

      while (y < size.height) {
        canvas.drawLine(
          Offset(x, y),
          Offset(x, y + dashHeight),
          paint,
        );
        y += dashHeight + dashSpace;
      }
    }
  }

  @override
  bool shouldRepaint(RoadLinesPainter oldDelegate) => true;
}

