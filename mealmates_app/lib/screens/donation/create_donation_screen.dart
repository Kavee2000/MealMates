// ============================================================================
// CREATE DONATION SCREEN - FOOD DONATION CREATION
// ============================================================================
// This screen allows donors to create new food donations with detailed
// information including images, location, quantity, and expiry details.
//
// KEY FEATURES:
// - Form validation for all required fields
// - Image upload using ImageUploadWidget
// - Location services integration
// - Quantity type selection
// - Expiry date picker
// - Real-time location detection
// - ImageBB integration for image hosting
//
// FORM FIELDS:
// - Food name (required)
// - Description (required)
// - Quantity and type (required)
// - Location (required)
// - Expiry date (required)
// - Additional notes (optional)
// - Food image (optional)
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Default category: Line 35 (change 'Cooked Meals' to 'Fresh Food', etc.)
// - Default quantity: Line 36 (change 1 to 2, 5, etc.)
// - Default expiry: Line 37 (change Duration(days: 1) to 2, 3, 7 days)
// - Form validation: Lines 45-55 (change validation rules)
// - Button text: Line 60 (change 'Create Donation' to 'Post Food', etc.)
// - Add/remove fields: Add new TextFormField widgets
// ============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/donation_provider.dart';
import '../../models/donation_model.dart';
import '../../services/database_service.dart';
import '../../services/google_maps_service.dart';
import '../../config/routes.dart';
import '../../config/colors.dart';
import '../../config/sri_lanka_constants.dart';
import '../../config/enhanced_theme.dart';
import '../../widgets/enhanced_components.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/image_upload_widget.dart';
import '../../widgets/bottom_navigation.dart';
import '../../widgets/osm_map_picker_widget.dart';
import 'package:latlong2/latlong.dart';

/// Screen for creating new food donations
///
/// This screen provides a comprehensive form for donors to create
/// detailed food donation listings with images and location data.
class CreateDonationScreen extends StatefulWidget {
  const CreateDonationScreen({super.key});

  @override
  State<CreateDonationScreen> createState() => _CreateDonationScreenState();
}

class _CreateDonationScreenState extends State<CreateDonationScreen> {
  // ===== FORM CONTROLLERS =====
  // Text controllers for form input fields

  final _formKey = GlobalKey<FormState>(); // Form validation key
  final _foodNameController = TextEditingController(); // Food name input
  final int _currentIndex = 2; // My Donations tab index for donors
  final _descriptionController = TextEditingController(); // Description input
  final _quantityController = TextEditingController(); // Quantity input
  final _locationController = TextEditingController(); // Location input
  final _notesController = TextEditingController(); // Additional notes input

  // ===== FORM STATE VARIABLES =====
  // Variables to track form selections and state

  String _selectedQuantityType = 'portions'; // Selected quantity unit
  String _selectedCategory = 'Fresh Produce'; // Selected food category
  DateTime _selectedExpiryDate = DateTime.now().add(
    const Duration(days: 1),
  ); // Expiry date
  String? _selectedImageUrl; // Uploaded image URL from ImageBB
  bool _isLoading = false; // Loading state for form submission

  // ===== LOCATION VARIABLES =====
  // GPS coordinates and location state

  double? _latitude; // GPS latitude
  double? _longitude; // GPS longitude
  bool _isGettingLocation = false; // Location detection loading state

  // ===== QUANTITY TYPES =====
  // Available quantity measurement units

  final List<String> _quantityTypes = [
    'portions', // Individual servings
    'items', // Individual items
    'kg', // Kilograms
    'grams', // Grams
    'liters', // Liters
  ];

  // ===== FOOD CATEGORIES =====
  // Available food categories

  final List<String> _categories = SriLankaConstants.sriLankanFoodCategories;

  @override
  void dispose() {
    _foodNameController.dispose();
    _descriptionController.dispose();
    _quantityController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectExpiryDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedExpiryDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    if (picked != null && picked != _selectedExpiryDate) {
      setState(() {
        _selectedExpiryDate = picked;
      });
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() {
      _isGettingLocation = true;
    });

    try {
      // Show initial loading message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                SizedBox(width: 12),
                Text('Getting your current location...'),
              ],
            ),
            backgroundColor: Colors.blue,
            duration: Duration(seconds: 3),
          ),
        );
      }

      // Get current location using Google Maps service
      final currentLocation = await GoogleMapsService.getCurrentLocation();

      if (currentLocation != null) {
        // Get address from coordinates
        final address = await GoogleMapsService.getAddressFromCoordinates(
          currentLocation,
        );

        setState(() {
          _latitude = currentLocation.latitude;
          _longitude = currentLocation.longitude;

          // Auto-fill location field with detailed address
          if (address != null && address.isNotEmpty) {
            _locationController.text = address;
          } else {
            // Fallback to a more descriptive location
            _locationController.text =
                'GPS Location (${currentLocation.latitude.toStringAsFixed(4)}, ${currentLocation.longitude.toStringAsFixed(4)})';
          }
        });

        if (mounted) {
          // Clear previous snackbar
          ScaffoldMessenger.of(context).clearSnackBars();

          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.white),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'Location captured successfully!',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          address ?? 'GPS Location',
                          style: const TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } else {
        if (mounted) {
          // Clear previous snackbar
          ScaffoldMessenger.of(context).clearSnackBars();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Row(
                children: [
                  Icon(Icons.location_off, color: Colors.white),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Could not get current location. Please check location permissions and try again.',
                    ),
                  ),
                ],
              ),
              backgroundColor: Colors.orange,
              duration: Duration(seconds: 4),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        // Clear previous snackbar
        ScaffoldMessenger.of(context).clearSnackBars();

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(child: Text('Location error: ${e.toString()}')),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGettingLocation = false;
        });
      }
    }
  }

  void _clearLocation() {
    setState(() {
      _latitude = null;
      _longitude = null;
      _locationController.clear();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Row(
            children: [
              Icon(Icons.clear, color: Colors.white),
              SizedBox(width: 8),
              Text('Location cleared. You can enter a new location manually.'),
            ],
          ),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _openOSMMapPicker() async {
    try {
      LatLng? initialLocation;
      if (_latitude != null && _longitude != null) {
        initialLocation = LatLng(_latitude!, _longitude!);
      }

      final result = await Navigator.push<Map<String, dynamic>>(
        context,
        MaterialPageRoute(
          builder: (context) => OSMMapPickerWidget(
            initialLocation: initialLocation,
            title: 'Select Donation Location',
          ),
        ),
      );

      if (result != null && mounted) {
        final coordinates = result['coordinates'] as LatLng;
        final address = result['address'] as String?;

        setState(() {
          _latitude = coordinates.latitude;
          _longitude = coordinates.longitude;
          _locationController.text = address?.isNotEmpty == true
              ? address!
              : 'Selected Location (${coordinates.latitude.toStringAsFixed(4)}, ${coordinates.longitude.toStringAsFixed(4)})';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white),
                SizedBox(width: 8),
                Text('Location selected from map successfully!'),
              ],
            ),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error opening map: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _submitDonation() async {
    if (!_formKey.currentState!.validate()) return;

    // Check if user is authenticated
    final user = context.read<AuthProvider>().user;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to create a donation'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      String? imageUrl = _selectedImageUrl;

      // Create donation first to get the ID
      // Get user data from database to get the real name
      final databaseService = DatabaseService();
      final userModel = await databaseService.getUser(user.uid);
      if (userModel == null) throw Exception('User data not found');

      final donation = DonationModel(
        id: '',
        donorId: user.uid,
        donorName: userModel.name,
        foodName: _foodNameController.text.trim(),
        description: _descriptionController.text.trim(),
        quantity: int.parse(_quantityController.text),
        quantityType: _selectedQuantityType,
        category: _selectedCategory,
        imageUrl: imageUrl,
        pickupLocation: _locationController.text.trim(),
        additionalNotes: _notesController.text.trim().isEmpty
            ? null
            : _notesController.text.trim(),
        expiryDate: _selectedExpiryDate,
        status: 'available',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        latitude: _latitude,
        longitude: _longitude,
      );

      // Create donation in Firestore first
      if (!mounted) return;
      final donationProvider = context.read<DonationProvider>();
      final donationId = await donationProvider.createDonation(donation);

      if (donationId == null) {
        throw Exception('Failed to create donation: ${donationProvider.error}');
      }

      // Update donation with image URL if selected
      if (_selectedImageUrl != null && _selectedImageUrl!.isNotEmpty) {
        try {
          if (!mounted) return;
          await context.read<DonationProvider>().updateDonation(donationId, {
            'imageUrl': _selectedImageUrl,
            'updatedAt': DateTime.now(),
          });
        } catch (e) {
          // Don't fail the entire donation creation if image update fails
        }
      }

      if (!mounted) return;

      // Show success snackbar first
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: Colors.white),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'Surplus food submitted successfully!',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 3),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      );

      // Show detailed success dialog
      await showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Success!',
                  style: TextStyle(
                    color: Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Your surplus food has been submitted successfully!',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.verified,
                            color: Colors.green,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'Submission Status: Verified',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Donation ID: $donationId',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                          fontFamily: 'monospace',
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Food: ${_foodNameController.text}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        'Quantity: $_quantityController.text $_selectedQuantityType',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Recipients can now find your donation in the "Find Food" section.',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            color: Colors.blue,
                            size: 16,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'What happens next?',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '• Recipients will be notified of your donation',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Text(
                        '• You can track requests in "My Donations"',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                      const Text(
                        '• You\'ll receive notifications for new requests',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pop(context); // Close the create donation screen
                },
                child: const Text(
                  'Done',
                  style: TextStyle(
                    color: Colors.grey,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.pop(context); // Close the create donation screen
                  // Navigate to My Donations to see the created donation
                  Navigator.pushNamed(context, AppRoutes.myDonations);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text(
                  'View My Donations',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (!mounted) return;
      String errorMessage = 'An error occurred while creating the donation';

      if (e.toString().contains('permission-denied')) {
        errorMessage = 'Permission denied. Please check your authentication.';
      } else if (e.toString().contains('network')) {
        errorMessage = 'Network error. Please check your internet connection.';
      } else if (e.toString().contains('quota-exceeded')) {
        errorMessage = 'Storage quota exceeded. Please try again later.';
      } else {
        errorMessage = 'Error: ${e.toString()}';
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 5),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _onTabTapped(int index) {
    switch (index) {
      case 0:
        Navigator.pushNamedAndRemoveUntil(
          context,
          AppRoutes.donorDashboard,
          (route) => false,
        );
        break;
      case 1:
        Navigator.pushNamed(context, AppRoutes.matches);
        break;
      case 2:
        // Already on my donations screen
        break;
      case 3:
        Navigator.pushNamed(context, AppRoutes.profile);
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.createDonation),
        backgroundColor: EnhancedTheme.primaryGreen,
        foregroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: EnhancedTheme.softGradient),
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Responsive padding based on screen size
            final horizontalPadding = constraints.maxWidth < 400
                ? EnhancedTheme.spacingM
                : EnhancedTheme.spacingL;
            final verticalPadding = constraints.maxWidth < 400
                ? EnhancedTheme.spacingM
                : EnhancedTheme.spacingL;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: verticalPadding,
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Upload Section
                    _buildImageUploadSection(),
                    const SizedBox(height: 24),

                    // Food Name
                    EnhancedTextField(
                      controller: _foodNameController,
                      label: l10n.donationTitle,
                      prefixIcon: Icons.restaurant,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.pleaseEnterName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Food Category
                    Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(
                          EnhancedTheme.radiusM,
                        ),
                        boxShadow: EnhancedTheme.softShadow,
                      ),
                      child: DropdownButtonFormField<String>(
                        initialValue: _selectedCategory,
                        decoration: InputDecoration(
                          labelText: 'Food Category',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(
                              EnhancedTheme.radiusM,
                            ),
                          ),
                          prefixIcon: const Icon(
                            Icons.category,
                            color: EnhancedTheme.primaryGreen,
                          ),
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        items: _categories.map((category) {
                          return DropdownMenuItem(
                            value: category,
                            child: Text(
                              category,
                              style: EnhancedTheme.bodyMedium,
                              overflow: TextOverflow.ellipsis,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please select a category';
                          }
                          return null;
                        },
                        isExpanded: true, // Prevent overflow in dropdown
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Quantity and Type
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Use column layout on small screens, row on larger screens
                        if (constraints.maxWidth < 400) {
                          return Column(
                            children: [
                              EnhancedTextField(
                                controller: _quantityController,
                                label: l10n.quantity,
                                hint: 'Enter quantity (e.g., 2 kg, 5 pieces)',
                                prefixIcon: Icons.numbers,
                                keyboardType: TextInputType.number,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.pleaseEnterName;
                                  }
                                  if (int.tryParse(value) == null) {
                                    return l10n.pleaseEnterValidEmail;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 16),
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(
                                    EnhancedTheme.radiusM,
                                  ),
                                  boxShadow: EnhancedTheme.softShadow,
                                ),
                                child: DropdownButtonFormField<String>(
                                  initialValue: _selectedQuantityType,
                                  decoration: InputDecoration(
                                    labelText: 'Type',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(
                                        EnhancedTheme.radiusM,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: Colors.white,
                                  ),
                                  items: _quantityTypes.map((type) {
                                    return DropdownMenuItem(
                                      value: type,
                                      child: Text(
                                        type,
                                        style: EnhancedTheme.bodyMedium,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (value) {
                                    setState(() {
                                      _selectedQuantityType = value!;
                                    });
                                  },
                                  isExpanded:
                                      true, // Prevent overflow in dropdown
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: EnhancedTextField(
                                  controller: _quantityController,
                                  label: l10n.quantity,
                                  hint: 'Enter quantity (e.g., 2 kg, 5 pieces)',
                                  prefixIcon: Icons.numbers,
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n.pleaseEnterName;
                                    }
                                    if (int.tryParse(value) == null) {
                                      return l10n.pleaseEnterValidEmail;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: EnhancedTheme.spacingM),
                              Expanded(
                                flex: 1,
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(
                                      EnhancedTheme.radiusM,
                                    ),
                                    boxShadow: EnhancedTheme.softShadow,
                                  ),
                                  child: DropdownButtonFormField<String>(
                                    initialValue: _selectedQuantityType,
                                    decoration: InputDecoration(
                                      labelText: 'Type',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(
                                          EnhancedTheme.radiusM,
                                        ),
                                      ),
                                      filled: true,
                                      fillColor: Colors.white,
                                    ),
                                    items: _quantityTypes.map((type) {
                                      return DropdownMenuItem(
                                        value: type,
                                        child: Text(
                                          type,
                                          style: EnhancedTheme.bodyMedium,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (value) {
                                      setState(() {
                                        _selectedQuantityType = value!;
                                      });
                                    },
                                    isExpanded:
                                        true, // Prevent overflow in dropdown
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    EnhancedTextField(
                      controller: _descriptionController,
                      label: l10n.donationDescription,
                      prefixIcon: Icons.description,
                      maxLines: 3,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return l10n.pleaseEnterName;
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Pickup Location
                    LayoutBuilder(
                      builder: (context, constraints) {
                        // Use column layout on small screens, row on larger screens
                        if (constraints.maxWidth < 350) {
                          return Column(
                            children: [
                              EnhancedTextField(
                                controller: _locationController,
                                label: l10n.location,
                                hint:
                                    'Enter location in Sri Lanka (e.g., Colombo, Kandy, Galle)',
                                prefixIcon: Icons.location_on,
                                validator: (value) {
                                  if (value == null || value.isEmpty) {
                                    return l10n.pleaseEnterName;
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 12),
                              // OSM Map Picker Button - Full width on small screens
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.primary.withOpacity(0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: GestureDetector(
                                    onTap: _openOSMMapPicker,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.map,
                                            color: AppColors.primary,
                                            size: 22,
                                          ),
                                          const SizedBox(width: 8),
                                          const Text(
                                            'Select Location on Map',
                                            style: TextStyle(
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),
                              // GPS Location Button - Full width on small screens
                              SizedBox(
                                width: double.infinity,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: _latitude != null
                                        ? Colors.green.withOpacity(0.1)
                                        : AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _latitude != null
                                          ? Colors.green.withOpacity(0.3)
                                          : AppColors.primary.withOpacity(0.3),
                                      width: 1.5,
                                    ),
                                  ),
                                  child: GestureDetector(
                                    onTap: _isGettingLocation
                                        ? null
                                        : _getCurrentLocation,
                                    onLongPress:
                                        _latitude != null && !_isGettingLocation
                                        ? () => _clearLocation()
                                        : null,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          _isGettingLocation
                                              ? const SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: CircularProgressIndicator(
                                                    strokeWidth: 2,
                                                    valueColor:
                                                        AlwaysStoppedAnimation<
                                                          Color
                                                        >(Colors.green),
                                                  ),
                                                )
                                              : Icon(
                                                  _latitude != null
                                                      ? Icons.location_on
                                                      : Icons.my_location,
                                                  color: _latitude != null
                                                      ? Colors.green
                                                      : AppColors.primary,
                                                  size: 22,
                                                ),
                                          const SizedBox(width: 8),
                                          Text(
                                            _latitude != null
                                                ? 'GPS Location Captured'
                                                : 'Get GPS Location',
                                            style: TextStyle(
                                              color: _latitude != null
                                                  ? Colors.green
                                                  : AppColors.primary,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        } else {
                          return Row(
                            children: [
                              Expanded(
                                child: EnhancedTextField(
                                  controller: _locationController,
                                  label: l10n.location,
                                  hint:
                                      'Enter location in Sri Lanka (e.g., Colombo, Kandy, Galle)',
                                  prefixIcon: Icons.location_on,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return l10n.pleaseEnterName;
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              // OSM Map Picker Button
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: AppColors.primary.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: IconButton(
                                  onPressed: _openOSMMapPicker,
                                  icon: const Icon(
                                    Icons.map,
                                    color: AppColors.primary,
                                    size: 22,
                                  ),
                                  tooltip: 'Select Location on Map',
                                ),
                              ),
                              const SizedBox(width: 8),
                              // GPS Location Button
                              Container(
                                decoration: BoxDecoration(
                                  color: _latitude != null
                                      ? Colors.green.withOpacity(0.1)
                                      : AppColors.primary.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: _latitude != null
                                        ? Colors.green.withOpacity(0.3)
                                        : AppColors.primary.withOpacity(0.3),
                                    width: 1.5,
                                  ),
                                ),
                                child: GestureDetector(
                                  onTap: _isGettingLocation
                                      ? null
                                      : _getCurrentLocation,
                                  onLongPress:
                                      _latitude != null && !_isGettingLocation
                                      ? () => _clearLocation()
                                      : null,
                                  child: IconButton(
                                    onPressed:
                                        null, // Handled by GestureDetector
                                    icon: _isGettingLocation
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              valueColor:
                                                  AlwaysStoppedAnimation<Color>(
                                                    Colors.green,
                                                  ),
                                            ),
                                          )
                                        : Icon(
                                            _latitude != null
                                                ? Icons.location_on
                                                : Icons.my_location,
                                            color: _latitude != null
                                                ? Colors.green
                                                : AppColors.primary,
                                            size: 22,
                                          ),
                                    tooltip: _latitude != null
                                        ? 'GPS Location Captured (Long press to clear)'
                                        : 'Get GPS Location',
                                  ),
                                ),
                              ),
                            ],
                          );
                        }
                      },
                    ),
                    // Location Status Indicator
                    if (_latitude != null) ...[
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.3),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: Colors.green,
                              size: 16,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              'Location verified and ready for matching',
                              style: TextStyle(
                                color: Colors.green[700],
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 16),

                    // Expiry Date
                    InkWell(
                      onTap: _selectExpiryDate,
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Expiry Date',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          '${_selectedExpiryDate.day}/${_selectedExpiryDate.month}/${_selectedExpiryDate.year}',
                          style: const TextStyle(fontSize: 16),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Additional Notes
                    EnhancedTextField(
                      controller: _notesController,
                      label: 'Additional Notes (Optional)',
                      hint: 'Allergies, special instructions, etc.',
                      prefixIcon: Icons.note,
                      maxLines: 2,
                    ),
                    const SizedBox(height: 24),

                    // Submit Button
                    EnhancedButton(
                      text: 'Submit Donation',
                      icon: Icons.add_circle_outline,
                      onPressed: _isLoading ? null : _submitDonation,
                      isLoading: _isLoading,
                      width: double.infinity,
                      style: EnhancedButtonStyle.gradient,
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: BottomNavigation(
        currentIndex: _currentIndex,
        onTap: _onTabTapped,
        userRole: 'donor', // This screen is only for donors
      ),
    );
  }

  Widget _buildImageUploadSection() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive image size based on screen width
        final imageSize = constraints.maxWidth < 400 ? 150.0 : 200.0;

        return Center(
          child: ImageUploadWidget(
            imageUrl: _selectedImageUrl,
            onImageUploaded: (imageUrl) {
              setState(() {
                _selectedImageUrl = imageUrl;
              });
            },
            onImageRemoved: () {
              setState(() {
                _selectedImageUrl = null;
              });
            },
            size: imageSize,
            borderRadius: 12,
            placeholderText: 'Upload food image',
            placeholderIcon: Icons.restaurant,
          ),
        );
      },
    );
  }
}
