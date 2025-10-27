import 'package:flutter/material.dart';

import '../../../core/helpers/database_helper.dart';
import '../../../core/helpers/responsive_fonts.dart';
import '../../../core/widgets/app_header.dart';
import '../../../core/widgets/continue_button.dart';


class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  List<Map<String, dynamic>> _savedAddresses = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSavedAddresses();
  }

  Future<void> _loadSavedAddresses() async {
    try {
      final addresses = await _databaseHelper.getSavedAddresses();
      if (mounted) {
        setState(() {
          _savedAddresses = addresses;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addNewAddress() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddAddressScreen(),
      ),
    );

    if (result == true) {
      _loadSavedAddresses();
    }
  }

  Future<void> _deleteAddress(int id) async {
    try {
      await _databaseHelper.deleteSavedAddress(id);
      _loadSavedAddresses();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address deleted successfully'),
            backgroundColor: Color(0xFF3CB371),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error deleting address: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/appbackground.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Header
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SimpleAppHeader(
                height: 200,
                showBackButton: true,
              ),
            ),
            // White content container with transparency
            Positioned(
              top: 180,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(0, 255, 255, 255).withOpacity(0.4),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(40),
                    topLeft: Radius.circular(40),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.only(left: 4.0, bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Saved Addresses',
                            style: ResponsiveFonts.secondaryText(
                              context,
                              ResponsiveFonts.headlineLarge(context),
                            ).copyWith(letterSpacing: -1),
                          ),
                          if (_savedAddresses.length == 1 &&
                              _savedAddresses.first['type']
                                      ?.toString()
                                      .toLowerCase() ==
                                  'home')
                            Container(
                              margin: const EdgeInsets.only(top: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFFE8F5E8),
                                    Color(0xFFF0F8F0),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color:
                                      const Color(0xFF3CB371).withOpacity(0.3),
                                ),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(6),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFF3CB371),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.home,
                                      color: Colors.white,
                                      size: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Welcome! 🎉',
                                          style: ResponsiveFonts.primaryText(
                                            context,
                                            ResponsiveFonts.bodyMedium(context),
                                          ).copyWith(
                                            color: const Color(0xFF3CB371),
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          'Your home address is ready for quick booking!',
                                          style: ResponsiveFonts.primaryText(
                                            context,
                                            ResponsiveFonts.bodySmall(context),
                                          ).copyWith(
                                            color: const Color(0xFF3CB371),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    // Addresses List
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _savedAddresses.isEmpty
                              ? _buildEmptyState()
                              : _buildAddressesList(),
                    ),
                    // Add New Address Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Center(
                        child: ContinueButton(
                          text: 'Add New Address',
                          height: 60,
                          enabled: true,
                          onPressed: _addNewAddress,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: const Color(0xFFD6F5E6),
              borderRadius: BorderRadius.circular(60),
            ),
            child: const Icon(
              Icons.location_on_outlined,
              size: 60,
              color: Color(0xFF3CB371),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'No Saved Addresses',
            style: ResponsiveFonts.headlineMedium(context).copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF22223B),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your frequently used addresses\nfor quick booking',
            textAlign: TextAlign.center,
            style: ResponsiveFonts.bodyLarge(context).copyWith(
              color: const Color(0xFF727292),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFFE8F5E8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF3CB371).withOpacity(0.3),
                width: 1,
              ),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3CB371),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.home,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Quick Tip!',
                        style: ResponsiveFonts.bodyMedium(context).copyWith(
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF3CB371),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Your home address is automatically saved when you register. Check if it appears here!',
                        style: ResponsiveFonts.bodySmall(context).copyWith(
                          color: const Color(0xFF3CB371),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressesList() {
    return ListView.builder(
      itemCount: _savedAddresses.length,
      itemBuilder: (context, index) {
        final address = _savedAddresses[index];
        return _buildAddressCard(address);
      },
    );
  }

  Widget _buildAddressCard(Map<String, dynamic> address) {
    final isHomeAddress = address['type']?.toString().toLowerCase() == 'home';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: isHomeAddress
            ? Border.all(
                color: const Color(0xFF3CB371).withOpacity(0.3),
                width: 2,
              )
            : null,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(20),
        leading: Stack(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: _getAddressTypeColor(address['type']),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getAddressTypeIcon(address['type']),
                color: Colors.white,
                size: 24,
              ),
            ),
            if (isHomeAddress)
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: const BoxDecoration(
                    color: Color(0xFF3CB371),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.star,
                    color: Colors.white,
                    size: 12,
                  ),
                ),
              ),
          ],
        ),
        title: Text(
          address['name'] ?? 'Address',
          style: ResponsiveFonts.headlineSmall(context).copyWith(
            fontWeight: FontWeight.w600,
            color: const Color(0xFF22223B),
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(
              address['address'] ?? '',
              style: ResponsiveFonts.bodyMedium(context).copyWith(
                color: const Color(0xFF727292),
              ),
            ),
            if (address['city'] != null &&
                address['city'].toString().isNotEmpty)
              Text(
                '${address['city']}, ${address['state'] ?? ''} ${address['pin_code'] ?? ''}',
                style: ResponsiveFonts.bodyMedium(context).copyWith(
                  color: const Color(0xFF727292),
                ),
              ),
          ],
        ),
        trailing: PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, color: Color(0xFF727292)),
          onSelected: (value) {
            if (value == 'delete') {
              _deleteAddress(address['id']);
            } else if (value == 'edit') {
              // TODO: Implement edit functionality
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(
              value: 'edit',
              child: Row(
                children: [
                  Icon(Icons.edit, color: Color(0xFF3CB371)),
                  SizedBox(width: 8),
                  Text('Edit'),
                ],
              ),
            ),
            const PopupMenuItem(
              value: 'delete',
              child: Row(
                children: [
                  Icon(Icons.delete, color: Colors.red),
                  SizedBox(width: 8),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getAddressTypeColor(String? type) {
    switch (type?.toLowerCase()) {
      case 'home':
        return const Color(0xFF3CB371);
      case 'office':
        return const Color(0xFF167489);
      case 'other':
        return const Color(0xFFF39C12);
      default:
        return const Color(0xFFC7C7E6);
    }
  }

  IconData _getAddressTypeIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'home':
        return Icons.home;
      case 'office':
        return Icons.work;
      case 'other':
        return Icons.location_on;
      default:
        return Icons.location_on;
    }
  }
}

class AddAddressScreen extends StatefulWidget {
  const AddAddressScreen({super.key});

  @override
  State<AddAddressScreen> createState() => _AddAddressScreenState();
}

class _AddAddressScreenState extends State<AddAddressScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pinCodeController = TextEditingController();

  String? selectedAddressType;
  final DatabaseHelper _databaseHelper = DatabaseHelper();
  bool _isLoading = false;

  final List<String> addressTypes = ['Home', 'Office', 'Other'];

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _pinCodeController.dispose();
    super.dispose();
  }

  Future<void> _saveAddress() async {
    if (!_isFormValid) return;

    setState(() {
      _isLoading = true;
    });

    try {
      await _databaseHelper.saveAddress({
        'name': _nameController.text.trim(),
        'type': selectedAddressType,
        'address': _addressController.text.trim(),
        'city': _cityController.text.trim(),
        'state': _stateController.text.trim(),
        'pin_code': _pinCodeController.text.trim(),
      });

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Address saved successfully'),
            backgroundColor: Color(0xFF3CB371),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error saving address: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  bool get _isFormValid {
    return _nameController.text.trim().isNotEmpty &&
        selectedAddressType != null &&
        _addressController.text.trim().isNotEmpty &&
        _cityController.text.trim().isNotEmpty &&
        _stateController.text.trim().isNotEmpty &&
        _pinCodeController.text.trim().isNotEmpty;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/appbackground.png'),
            fit: BoxFit.cover,
          ),
        ),
        child: Stack(
          children: [
            // Header
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: SimpleAppHeader(
                height: 200,
                showBackButton: true,
              ),
            ),
            // White content container with transparency
            Positioned(
              top: 180,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: BoxDecoration(
                  color:
                      const Color.fromARGB(0, 255, 255, 255).withOpacity(0.4),
                  borderRadius: const BorderRadius.only(
                    topRight: Radius.circular(40),
                    topLeft: Radius.circular(40),
                  ),
                ),
                padding: const EdgeInsets.fromLTRB(20, 40, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Title
                    Padding(
                      padding: const EdgeInsets.only(left: 4.0, bottom: 24),
                      child: Text(
                        'Add New Address',
                        style: ResponsiveFonts.headlineSmall(context).copyWith(
                          letterSpacing: -1,
                          color: const Color(0xFF727292),
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ),
                    // Form Fields
                    Expanded(
                      child: SingleChildScrollView(
                        child: Column(
                          children: [
                            _buildInputField(
                              controller: _nameController,
                              label: 'Address Name',
                              hint: 'e.g., Home, Office, Gym',
                              icon: Icons.label,
                            ),
                            const SizedBox(height: 16),
                            _buildDropdownField(),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _addressController,
                              label: 'Street Address',
                              hint: 'Enter your street address',
                              icon: Icons.location_on,
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildInputField(
                                    controller: _cityController,
                                    label: 'City',
                                    hint: 'Enter city',
                                    icon: Icons.location_city,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: _buildInputField(
                                    controller: _stateController,
                                    label: 'State',
                                    hint: 'Enter state',
                                    icon: Icons.map,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _buildInputField(
                              controller: _pinCodeController,
                              label: 'PIN Code',
                              hint: 'Enter PIN code',
                              icon: Icons.pin_drop,
                              keyboardType: TextInputType.number,
                            ),
                          ],
                        ),
                      ),
                    ),
                    // Save Button
                    Padding(
                      padding: const EdgeInsets.only(bottom: 40.0),
                      child: Center(
                        child: _isLoading
                            ? const CircularProgressIndicator()
                            : ContinueButton(
                                text: 'Save Address',
                                height: 60,
                                enabled: _isFormValid,
                                onPressed: _saveAddress,
                              ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F2FF),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        style: ResponsiveFonts.bodyMedium(context).copyWith(
          color: const Color(0xFF22223B),
        ),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          prefixIcon: Icon(icon, color: const Color(0xFF167489)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          labelStyle: ResponsiveFonts.bodySmall(context).copyWith(
            color: const Color(0xFF727292),
          ),
          hintStyle: ResponsiveFonts.bodySmall(context).copyWith(
            color: const Color(0xFF9E9E9E),
          ),
        ),
        onChanged: (value) {
          setState(() {
            // Trigger rebuild to update button state
          });
        },
      ),
    );
  }

  Widget _buildDropdownField() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F2FF),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: selectedAddressType,
        decoration: InputDecoration(
          labelText: 'Address Type',
          prefixIcon: const Icon(Icons.category, color: Color(0xFF167489)),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          labelStyle: ResponsiveFonts.bodySmall(context).copyWith(
            color: const Color(0xFF727292),
          ),
        ),
        items: addressTypes.map((String type) {
          return DropdownMenuItem<String>(
            value: type,
            child: Text(
              type,
              style: ResponsiveFonts.bodyMedium(context).copyWith(
                color: const Color(0xFF22223B),
              ),
            ),
          );
        }).toList(),
        onChanged: (String? newValue) {
          setState(() {
            selectedAddressType = newValue;
          });
        },
        style: ResponsiveFonts.bodyMedium(context).copyWith(
          color: const Color(0xFF22223B),
        ),
      ),
    );
  }
}
