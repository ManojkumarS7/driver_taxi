import 'package:driver_taxi/dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'driver_home.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class DocumentUploadPage extends StatefulWidget {
  @override
  _DocumentUploadPageState createState() => _DocumentUploadPageState();
}

class _DocumentUploadPageState extends State<DocumentUploadPage> with TickerProviderStateMixin {
  // Driver Documents
  File? adharCardImage;
  File? drivingLicenceImage;
  File? driverPhotoImage;

  // Cab Documents
  File? cabPhotoImage;
  File? rcDocumentImage;
  File? insuranceImage;

  final ImagePicker _picker = ImagePicker();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  late AnimationController _carController;
  late AnimationController _roadController;
  late Animation<double> _carAnimation;

  bool _isUploading = false;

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

  Future<void> _pickImage(String documentType) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        switch (documentType) {
          case 'adhar_card':
            adharCardImage = File(image.path);
            break;
          case 'driving_licence':
            drivingLicenceImage = File(image.path);
            break;
          case 'driver_photo':
            driverPhotoImage = File(image.path);
            break;
          case 'cab_photo':
            cabPhotoImage = File(image.path);
            break;
          case 'rc_document':
            rcDocumentImage = File(image.path);
            break;
          case 'insurance':
            insuranceImage = File(image.path);
            break;
        }
      });
    }
  }

  Future<void> _takePhoto(String documentType) async {
    final XFile? image = await _picker.pickImage(
      source: ImageSource.camera,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 85,
    );

    if (image != null) {
      setState(() {
        switch (documentType) {
          case 'adhar_card':
            adharCardImage = File(image.path);
            break;
          case 'driving_licence':
            drivingLicenceImage = File(image.path);
            break;
          case 'driver_photo':
            driverPhotoImage = File(image.path);
            break;
          case 'cab_photo':
            cabPhotoImage = File(image.path);
            break;
          case 'rc_document':
            rcDocumentImage = File(image.path);
            break;
          case 'insurance':
            insuranceImage = File(image.path);
            break;
        }
      });
    }
  }

  void _showImageSourceDialog(String documentType) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Select Image Source',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Color(0xFFFEBE10),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: Icon(Icons.camera_alt, color: Color(0xFFFEBE10)),
                title: Text('Camera'),
                onTap: () {
                  Navigator.pop(context);
                  _takePhoto(documentType);
                },
              ),
              ListTile(
                leading: Icon(Icons.photo_library, color: Color(0xFFFEBE10)),
                title: Text('Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(documentType);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveDocuments() async {
    // Validate that all required documents are uploaded
    if (adharCardImage == null || drivingLicenceImage == null ||
        driverPhotoImage == null || cabPhotoImage == null ||
        rcDocumentImage == null || insuranceImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please upload all required documents'),
          backgroundColor: Colors.red.shade400,
        ),
      );
      return;
    }

    setState(() {
      _isUploading = true;
    });

    try {
      // Retrieve all stored data from secure storage
      String? name = await _secureStorage.read(key: 'name');
      String? email = await _secureStorage.read(key: 'email');
      // String? password = await _secureStorage.read(key: 'password') ?? 'default123'; // You may need to add password field
      String? phoneNumber = await _secureStorage.read(key: 'phone_number');
      String? address = await _secureStorage.read(key: 'address');
      String? latitude = await _secureStorage.read(key: 'latitude');
      String? longitude = await _secureStorage.read(key: 'longitude');

      // Address details
      String? driverAddress = await _secureStorage.read(key: 'driver_address');
      Map<String, String> addressData = {};
      if (driverAddress != null) {
        driverAddress.split(', ').forEach((item) {
          var parts = item.split(': ');
          if (parts.length == 2) {
            addressData[parts[0]] = parts[1];
          }
        });
      }

      // Car details
      String? plateNumber = await _secureStorage.read(key: 'plate_number');
      String? cabModel = await _secureStorage.read(key: 'cab_model');
      String? cabColour = await _secureStorage.read(key: 'cab_colour');
      String? noOfSeats = await _secureStorage.read(key: 'no_of_seats');
      String? registrationNumber = await _secureStorage.read(key: 'registration_number');
      String? hasAc = await _secureStorage.read(key: 'has_ac');
      String? cabType = await _secureStorage.read(key: 'cab_type');
      String? noOfLuggageCarry = await _secureStorage.read(key: 'no_of_luggage_carry');
      String? locationType = await _secureStorage.read(key: 'location_type');

      // Create multipart request
      var uri = Uri.parse('https://cabnew.staging-rdegi.com/api/driver/register');
      var request = http.MultipartRequest('POST', uri);

      // Add text fields
      request.fields['name'] = name ?? '';
      request.fields['email'] = email ?? '';
      // request.fields['password'] = password;
      request.fields['phone_number'] = phoneNumber ?? '';
      request.fields['address'] = address ?? '';
      request.fields['latitude'] = latitude ?? '';
      request.fields['longitude'] = longitude ?? '';

      // Add address details
      request.fields['country'] = addressData['country'] ?? '';

      // Add car details
      request.fields['location_type'] = locationType ?? '';
      request.fields['plate_number'] = plateNumber ?? '';
      request.fields['cab_model'] = cabModel ?? '';
      request.fields['cab_colour'] = cabColour ?? '';
      request.fields['no_of_seats'] = noOfSeats ?? '';
      request.fields['registration_number'] = registrationNumber ?? '';
      request.fields['has_ac'] = hasAc ?? '0';
      request.fields['cab_type'] = cabType ?? '';
      request.fields['no_of_luggage_carry'] = noOfLuggageCarry ?? '';

      // Add image files
      if (adharCardImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'adhar_card',
          adharCardImage!.path,
        ));
      }

      if (drivingLicenceImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'driving_licence',
          drivingLicenceImage!.path,
        ));
      }

      if (driverPhotoImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'driver_photo',
          driverPhotoImage!.path,
        ));
      }

      if (cabPhotoImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'cab_photo',
          cabPhotoImage!.path,
        ));
      }

      if (rcDocumentImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'rc_document',
          rcDocumentImage!.path,
        ));
      }

      if (insuranceImage != null) {
        request.files.add(await http.MultipartFile.fromPath(
          'insurance',
          insuranceImage!.path,
        ));
      }

      // Send request
      var response = await request.send();
      var responseData = await response.stream.bytesToString();
      var jsonResponse = json.decode(responseData);

      setState(() {
        _isUploading = false;
      });

      if (response.statusCode == 200 || response.statusCode == 201) {
        // Success
        showDialog(
          context: context,
          barrierDismissible: false,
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
              content: Text('Registration completed successfully!'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => MapPage(),
                      ),
                    );
                  },
                  style: TextButton.styleFrom(
                    foregroundColor: Color(0xFFFEBE10),
                  ),
                  child: Text('OK', style: TextStyle(fontWeight: FontWeight.w600)),
                ),
              ],
            );
          },
        );
      } else {
        // Error
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Registration failed: ${jsonResponse['message'] ?? 'Unknown error'}'),
            backgroundColor: Colors.red.shade400,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isUploading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red.shade400,
        ),
      );
      print('Error uploading documents: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated Background - behind everything
          AnimatedBackground(
            carAnimation: _carAnimation,
            roadController: _roadController,
          ),

          SingleChildScrollView(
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
                        Icons.upload_file,
                        size: 48,
                        color: Color(0xFFFEBE10),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'Upload Documents',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white70,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Please upload all required documents',
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Driver Documents Section
                Card(
                  elevation: 8,
                  shadowColor: Colors.blue.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.person,
                              color: Color(0xFFFEBE10),
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Driver Documents',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFEBE10),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        _buildDocumentUploadCard(
                          title: 'Aadhar Card',
                          icon: Icons.credit_card,
                          image: adharCardImage,
                          documentType: 'adhar_card',
                          isRequired: true,
                        ),

                        SizedBox(height: 16),

                        _buildDocumentUploadCard(
                          title: 'Driving Licence',
                          icon: Icons.drive_eta,
                          image: drivingLicenceImage,
                          documentType: 'driving_licence',
                          isRequired: true,
                        ),

                        SizedBox(height: 16),

                        _buildDocumentUploadCard(
                          title: 'Driver Photo',
                          icon: Icons.photo_camera,
                          image: driverPhotoImage,
                          documentType: 'driver_photo',
                          isRequired: true,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24),

                // Cab Documents Section
                Card(
                  elevation: 8,
                  shadowColor: Colors.blue.shade100,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.directions_car,
                              color: Color(0xFFFEBE10),
                              size: 24,
                            ),
                            SizedBox(width: 12),
                            Text(
                              'Cab Documents',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFEBE10),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 20),

                        _buildDocumentUploadCard(
                          title: 'Cab Photo',
                          icon: Icons.camera_alt,
                          image: cabPhotoImage,
                          documentType: 'cab_photo',
                          isRequired: true,
                        ),

                        SizedBox(height: 16),

                        _buildDocumentUploadCard(
                          title: 'RC Document',
                          icon: Icons.description,
                          image: rcDocumentImage,
                          documentType: 'rc_document',
                          isRequired: true,
                        ),

                        SizedBox(height: 16),

                        _buildDocumentUploadCard(
                          title: 'Insurance',
                          icon: Icons.security,
                          image: insuranceImage,
                          documentType: 'insurance',
                          isRequired: true,
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 24),

                // Upload Progress Card
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.assignment_turned_in,
                              color: Color(0xFFFEBE10),
                              size: 20,
                            ),
                            SizedBox(width: 8),
                            Text(
                              'Upload Progress',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFFEBE10),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 12),
                        LinearProgressIndicator(
                          value: _getUploadProgress(),
                          backgroundColor: Colors.grey.shade300,
                          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFEBE10)),
                          minHeight: 8,
                        ),
                        SizedBox(height: 8),
                        Text(
                          '${(_getUploadProgress() * 100).round()}% Complete (${_getUploadedCount()}/6 documents)',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                SizedBox(height: 32),

                // Save Button
                ElevatedButton(
                  onPressed: _isUploading ? null : _saveDocuments,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFFEBE10),
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 4,
                    disabledBackgroundColor: Colors.grey.shade400,
                  ),
                  child: _isUploading
                      ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      ),
                      SizedBox(width: 12),
                      Text(
                        'Uploading...',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  )
                      : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.cloud_upload, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Upload Documents',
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

          // Loading Overlay
          if (_isUploading)
            Container(
              color: Colors.black54,
              child: Center(
                child: Card(
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(32),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation(Color(0xFFFEBE10)),
                        ),
                        SizedBox(height: 24),
                        Text(
                          'Uploading Documents...',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          'Please wait',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDocumentUploadCard({
    required String title,
    required IconData icon,
    required File? image,
    required String documentType,
    required bool isRequired,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black12,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: image != null ? Colors.green.shade300 : Color(0xFFFEBE10),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: image != null ? Colors.green.shade100 : Colors.white,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                image != null ? Icons.check_circle : icon,
                color: image != null ? Colors.green.shade600 : Color(0xFFFEBE10),
                size: 24,
              ),
            ),
            title: Row(
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
                if (isRequired)
                  Text(
                    ' *',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            ),
            subtitle: Text(
              image != null ? 'Document uploaded' : 'Tap to upload document',
              style: TextStyle(
                color: image != null ? Colors.green.shade600 : Colors.grey.shade600,
                fontSize: 14,
              ),
            ),
            trailing: Icon(
              image != null ? Icons.edit : Icons.add_a_photo,
              color: Color(0xFFFEBE10),
            ),
            onTap: () => _showImageSourceDialog(documentType),
          ),
          if (image != null)
            Container(
              margin: EdgeInsets.fromLTRB(16, 0, 16, 16),
              height: 120,
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.file(
                  image,
                  fit: BoxFit.cover,
                ),
              ),
            ),
        ],
      ),
    );
  }

  double _getUploadProgress() {
    int uploadedCount = _getUploadedCount();
    return uploadedCount / 6.0;
  }

  int _getUploadedCount() {
    int count = 0;
    if (adharCardImage != null) count++;
    if (drivingLicenceImage != null) count++;
    if (driverPhotoImage != null) count++;
    if (cabPhotoImage != null) count++;
    if (rcDocumentImage != null) count++;
    if (insuranceImage != null) count++;
    return count;
  }

  @override
  void dispose() {
    _carController.dispose();
    _roadController.dispose();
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
                    color: Color(0xFFFEBE10).withOpacity(0.3),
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
                    color: Color(0xFFFEBE10).withOpacity(0.2),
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

