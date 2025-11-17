import 'package:flutter/material.dart';
import 'appbase_color.dart';

class DriverSettingsPage extends StatefulWidget {
  const DriverSettingsPage({Key? key}) : super(key: key);

  @override
  State<DriverSettingsPage> createState() => _DriverSettingsPageState();
}

class _DriverSettingsPageState extends State<DriverSettingsPage> {
  bool _rideNotificationsEnabled = true;
  bool _soundAlertsEnabled = true;
  bool _autoAcceptEnabled = false;
  bool _availableForRides = true;
  String _selectedLanguage = 'English';
  String _preferredPaymentMethod = 'Cash & Digital';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text(
          'Driver Settings',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppBaseColor.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Driver Profile section
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 35,
                      backgroundColor: AppBaseColor.primary,
                      child: const Icon(
                        Icons.person,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'DRIVER NAME',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'License: DL1234567890',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '+91 934 567 8900',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Icon(Icons.star, color: AppBaseColor.primary, size: 16),
                              const SizedBox(width: 4),
                              Text(
                                '4.8 Rating',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade700,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => _editProfile(context),
                      icon: Icon(
                        Icons.edit,
                        color: AppBaseColor.primary,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Availability Status
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: _availableForRides ? Colors.green.shade50 : Colors.red.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _availableForRides ? Colors.green.shade200 : Colors.red.shade200,
                    width: 2,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      _availableForRides ? Icons.check_circle : Icons.cancel,
                      color: _availableForRides ? Colors.green : Colors.red,
                      size: 32,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _availableForRides ? 'Available for Rides' : 'Offline',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: _availableForRides ? Colors.green.shade900 : Colors.red.shade900,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _availableForRides ? 'You are receiving ride requests' : 'You won\'t receive ride requests',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey.shade600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: _availableForRides,
                      onChanged: (value) => setState(() => _availableForRides = value),
                      activeColor: Colors.green,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Driver Account
              _buildSettingsSection(
                'Driver Account',
                [
                  _buildSettingItem(
                    Icons.person_outline,
                    'Edit Profile',
                    'Update personal and license information',
                    onTap: () => _editProfile(context),
                  ),
                  _buildSettingItem(
                    Icons.directions_car,
                    'Vehicle Details',
                    'Manage your vehicle information',
                    onTap: () => _manageVehicle(context),
                  ),
                  _buildSettingItem(
                    Icons.description_outlined,
                    'Documents',
                    'License, insurance, and permits',
                    onTap: () => _manageDocuments(context),
                  ),
                  _buildSettingItem(
                    Icons.account_balance_wallet,
                    'Earnings & Payments',
                    'View earnings and payment history',
                    onTap: () => _viewEarnings(context),
                  ),
                  _buildSettingItem(
                    Icons.credit_card,
                    'Bank Account',
                    'Manage your payout account',
                    onTap: () => _manageBankAccount(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Ride Preferences
              _buildSettingsSection(
                'Ride Preferences',
                [
                  _buildSwitchItem(
                    Icons.notifications_active_outlined,
                    'Ride Notifications',
                    'Get alerts for new ride requests',
                    _rideNotificationsEnabled,
                        (value) => setState(() => _rideNotificationsEnabled = value),
                  ),
                  _buildSwitchItem(
                    Icons.volume_up_outlined,
                    'Sound Alerts',
                    'Play sound for ride requests',
                    _soundAlertsEnabled,
                        (value) => setState(() => _soundAlertsEnabled = value),
                  ),
                  _buildSwitchItem(
                    Icons.auto_awesome,
                    'Auto-Accept Rides',
                    'Automatically accept compatible rides',
                    _autoAcceptEnabled,
                        (value) => setState(() => _autoAcceptEnabled = value),
                  ),
                  _buildSettingItem(
                    Icons.map_outlined,
                    'Preferred Areas',
                    'Set your preferred pickup zones',
                    onTap: () => _setPreferredAreas(context),
                  ),
                  _buildSettingItem(
                    Icons.schedule,
                    'Working Hours',
                    'Set your availability schedule',
                    onTap: () => _setWorkingHours(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Navigation & Map
              _buildSettingsSection(
                'Navigation & Map',
                [
                  _buildSettingItem(
                    Icons.navigation_outlined,
                    'Navigation App',
                    'Choose default navigation app',
                    onTap: () => _selectNavigationApp(context),
                  ),
                  _buildSettingItem(
                    Icons.traffic,
                    'Traffic Alerts',
                    'Manage traffic and route notifications',
                    onTap: () => _manageTrafficAlerts(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Support & Resources
              _buildSettingsSection(
                'Support & Resources',
                [
                  _buildSettingItem(
                    Icons.help_outline,
                    'Driver Help Center',
                    'FAQs and driver guides',
                    onTap: () => _openHelpCenter(context),
                  ),
                  _buildSettingItem(
                    Icons.headset_mic_outlined,
                    'Contact Support',
                    '24/7 driver support line',
                    onTap: () => _contactSupport(context),
                  ),
                  _buildSettingItem(
                    Icons.feedback_outlined,
                    'Send Feedback',
                    'Help us improve driver experience',
                    onTap: () => _sendFeedback(context),
                  ),
                  _buildSettingItem(
                    Icons.school_outlined,
                    'Driver Training',
                    'Access training materials and videos',
                    onTap: () => _accessTraining(context),
                  ),
                  _buildSettingItem(
                    Icons.local_offer_outlined,
                    'Driver Incentives',
                    'View current bonuses and promotions',
                    onTap: () => _viewIncentives(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Legal & Safety
              _buildSettingsSection(
                'Legal & Safety',
                [
                  _buildSettingItem(
                    Icons.shield_outlined,
                    'Safety Center',
                    'Emergency contacts and safety features',
                    onTap: () => _openSafetyCenter(context),
                  ),
                  _buildSettingItem(
                    Icons.policy_outlined,
                    'Driver Agreement',
                    'Review terms and conditions',
                    onTap: () => _openDriverAgreement(context),
                  ),
                  _buildSettingItem(
                    Icons.privacy_tip_outlined,
                    'Privacy Policy',
                    'How we handle your data',
                    onTap: () => _openPrivacyPolicy(context),
                  ),
                  _buildSettingItem(
                    Icons.gavel_outlined,
                    'Community Guidelines',
                    'Driver code of conduct',
                    onTap: () => _openGuidelines(context),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // App Info
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.shade200,
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.local_taxi,
                      size: 36,
                      color: AppBaseColor.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'CabBook Driver',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppBaseColor.primary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Version 2.1.0',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Sign Out Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _showSignOutDialog(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade50,
                    foregroundColor: Colors.red,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                      side: BorderSide(color: Colors.red.shade200),
                    ),
                  ),
                  child: const Text(
                    'Sign Out',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsSection(String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 12),
          child: Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppBaseColor.primary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.shade200,
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: items.map((item) {
              int index = items.indexOf(item);
              return Column(
                children: [
                  item,
                  if (index < items.length - 1)
                    Divider(
                      height: 1,
                      color: Colors.grey.shade200,
                      indent: 56,
                    ),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSettingItem(IconData icon, String title, String subtitle, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppBaseColor.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            if (onTap != null)
              Icon(
                Icons.chevron_right,
                color: Colors.grey.shade400,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchItem(IconData icon, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.orange.shade50,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              icon,
              color: AppBaseColor.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppBaseColor.primary,
          ),
        ],
      ),
    );
  }

  // Action Methods
  void _editProfile(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Edit driver profile feature will be implemented')),
    );
  }

  void _manageVehicle(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Vehicle management will be implemented')),
    );
  }

  void _manageDocuments(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Document management will be implemented')),
    );
  }

  void _viewEarnings(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Earnings dashboard will be implemented')),
    );
  }

  void _manageBankAccount(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Bank account management will be implemented')),
    );
  }

  void _setPreferredAreas(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Preferred areas selection will be implemented')),
    );
  }

  void _setWorkingHours(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Working hours schedule will be implemented')),
    );
  }

  void _selectNavigationApp(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Navigation app selection will be implemented')),
    );
  }

  void _manageTrafficAlerts(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Traffic alerts settings will be implemented')),
    );
  }

  void _openHelpCenter(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening driver help center...')),
    );
  }

  void _contactSupport(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contacting driver support...')),
    );
  }

  void _sendFeedback(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Feedback form will be implemented')),
    );
  }

  void _accessTraining(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Driver training materials will be implemented')),
    );
  }

  void _viewIncentives(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Driver incentives page will be implemented')),
    );
  }

  void _openSafetyCenter(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening safety center...')),
    );
  }

  void _openDriverAgreement(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening driver agreement...')),
    );
  }

  void _openPrivacyPolicy(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening privacy policy...')),
    );
  }

  void _openGuidelines(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Opening community guidelines...')),
    );
  }

  void _showSignOutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out? You will stop receiving ride requests.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Signed out successfully')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Sign Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}