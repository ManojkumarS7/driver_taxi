import 'package:flutter/material.dart';
import 'user_document.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'appbase_color.dart';

class CarDetailsPage extends StatefulWidget {
  @override
  _CarDetailsPageState createState() => _CarDetailsPageState();
}

class _CarDetailsPageState extends State<CarDetailsPage> with TickerProviderStateMixin {
  TextEditingController plateNumberController = TextEditingController();
  TextEditingController cabModelController = TextEditingController();
  TextEditingController cabColourController = TextEditingController();
  TextEditingController registrationNumberController = TextEditingController();

  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();



  final List<String> carTypes = [
    'SUV',
    'Sedan',
    'Hatchback',
    'Coupe',
    'Convertible',
    'Wagon',
    'Pickup Truck',
    'Van',
    'Minivan',
    'Crossover'
  ];

  final List<String> seatOptions = [
    '2',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9+'
  ];

  AnimationController? _carController;
  AnimationController? _roadController;
  Animation<double>? _carAnimation;

  String? selectedCarType;
  String? selectedSeats;

// In initState(), keep everything the same:
  @override
  void initState() {
    super.initState();

    _carController = AnimationController(
      duration: Duration(seconds: 8),
      vsync: this,
    )..repeat();

    _roadController = AnimationController(
      duration: Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _carAnimation = Tween<double>(begin: -0.3, end: 1.3).animate(
      CurvedAnimation(parent: _carController!, curve: Curves.linear),
    );
  }


  void _saveCarDetails() {
    // Handle save logic here
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text('Success!'),
            ],
          ),
          content: Text('Car details have been saved successfully!'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => DocumentUploadPage(),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue.shade600,
              ),
              child: Text('OK', style: TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background
          if (_carAnimation != null && _roadController != null)
            AnimatedBackground(
              carAnimation: _carAnimation!,
              roadController: _roadController!,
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
                              Icon(
                                Icons.directions_car,
                                size: 48,
                                color: AppBaseColor.primary,
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Vehicle Information',
                                style: TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Please provide your vehicle details',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.grey.shade600,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),

                        // Car Details Form Card
                        Card(
                          elevation: 8,
                          shadowColor: AppBaseColor.primary,
                          color: Colors.black12,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Vehicle Type Section
                                Text(
                                  'Vehicle Type',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 12),

                                // Car Type Dropdown
                                _buildDropdownField(
                                  label: 'Car Type',
                                  value: selectedCarType,
                                  items: carTypes,
                                  icon: Icons.car_rental,
                                  hint: 'Select car type',
                                  onChanged: (value) {
                                    setState(() {
                                      selectedCarType = value;
                                    });
                                  },
                                ),

                                SizedBox(height: 16),

                                // Number of Seats Dropdown
                                _buildDropdownField(
                                  label: 'Number of Seats',
                                  value: selectedSeats,
                                  items: seatOptions,
                                  icon: Icons.airline_seat_recline_normal,
                                  hint: 'Select seats',
                                  onChanged: (value) {
                                    setState(() {
                                      selectedSeats = value;
                                    });
                                  },
                                ),

                                SizedBox(height: 24),

                                // Vehicle Details Section
                                Text(
                                  'Vehicle Details',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: 12),

                                // Plate Number Field
                                _buildTextField(
                                  controller: plateNumberController,
                                  label: 'Plate Number',
                                  hint: 'Enter vehicle plate number',
                                  icon: Icons.confirmation_number,
                                ),

                                SizedBox(height: 16),

                                // Cab Model Field
                                _buildTextField(
                                  controller: cabModelController,
                                  label: 'Car Model',
                                  hint: 'Enter car model (e.g., Toyota Camry)',
                                  icon: Icons.drive_eta,
                                ),

                                SizedBox(height: 16),

                                // Cab Colour Field
                                _buildTextField(
                                  controller: cabColourController,
                                  label: 'Car Colour',
                                  hint: 'Enter car colour',
                                  icon: Icons.palette,
                                ),

                                SizedBox(height: 16),

                                // Registration Number Field
                                _buildTextField(
                                  controller: registrationNumberController,
                                  label: 'Registration Number',
                                  hint: 'Enter registration number',
                                  icon: Icons.assignment,
                                ),
                              ],
                            ),
                          ),
                        ),

                        SizedBox(height: 24),

                        // Car Details Preview Card
                        if (_hasAnyInput())
                          Card(
                            elevation: 4,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.preview,
                                        color: Colors.white,
                                        size: 20,
                                      ),
                                      SizedBox(width: 8),
                                      Text(
                                        'Vehicle Summary',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 12),
                                  _buildPreviewItem('Type', selectedCarType ?? 'Not selected'),
                                  _buildPreviewItem('Seats', selectedSeats ?? 'Not selected'),
                                  _buildPreviewItem('Model', cabModelController.text.isEmpty ? 'Not entered' : cabModelController.text),
                                  _buildPreviewItem('Colour', cabColourController.text.isEmpty ? 'Not entered' : cabColourController.text),
                                  _buildPreviewItem('Plate', plateNumberController.text.isEmpty ? 'Not entered' : plateNumberController.text),
                                  _buildPreviewItem('Registration', registrationNumberController.text.isEmpty ? 'Not entered' : registrationNumberController.text),
                                ],
                              ),
                            ),
                          ),

                        SizedBox(height: 32),

                        // Save Button
                        ElevatedButton(
                          onPressed: _saveCarDetails,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppBaseColor.primary,
                            foregroundColor: Colors.white,
                            padding: EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            elevation: 4,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.save, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Save Car Details',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
        SizedBox(height: 8),
        TextFormField(
          controller: controller,
          onChanged: (value) => setState(() {}),
          decoration: InputDecoration(
            hintText: hint,
            fillColor: Colors.white,
            filled: true,
            prefixIcon: Icon(
              icon,
              color: AppBaseColor.primary,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.orange.shade200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.orange.shade200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.orange.shade600, width: 2),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String? value,
    required List<String> items,
    required IconData icon,
    required String hint,
    required Function(String?) onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white70,
          ),
        ),
        SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppBaseColor.primary),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(
                icon,
                color: AppBaseColor.primary,
              ),
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            dropdownColor: Colors.white,
            items: items.map((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text(item),
              );
            }).toList(),
            onChanged: (value) {
              onChanged(value);
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPreviewItem(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasAnyInput() {
    return selectedCarType != null ||
        selectedSeats != null ||
        plateNumberController.text.isNotEmpty ||
        cabModelController.text.isNotEmpty ||
        cabColourController.text.isNotEmpty ||
        registrationNumberController.text.isNotEmpty;
  }

  @override
  void dispose() {
    _carController?.dispose();
    _roadController?.dispose();
    plateNumberController.dispose();
    cabModelController.dispose();
    cabColourController.dispose();
    registrationNumberController.dispose();
    super.dispose();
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
