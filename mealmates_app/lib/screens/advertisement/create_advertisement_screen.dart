// =============================================================================
// CREATE ADVERTISEMENT SCREEN - BUSINESS ADVERTISEMENT CREATION
// =============================================================================
// This screen allows businesses to create promotional advertisements
// for their food-related services with payment integration.
//
// KEY FEATURES:
// - Business information form
// - Advertisement details and pricing
// - Image upload functionality
// - Payment integration (demo)
// - Category and offer type selection
// - Expiry date management
//
// FORM FIELDS:
// - Advertisement title and description
// - Business information (name, address, phone, email)
// - Offer details (original price, discount percentage)
// - Category selection
// - Expiry date
// - Advertisement image
//
// ===== VIVA TIP: EASY CHANGES FOR PANEL =====
// - Fixed price: Line 22 (change LKR 599 to different amount)
// - Default category: Line 35 (change 'Cooked Meals' to 'Fresh Food', etc.)
// - Default expiry: Line 37 (change Duration(days: 7) to different days)
// - Business types: Line 47 (change 'restaurant' to 'cafe', 'bakery', etc.)
// - Offer types: Line 48 (change 'discount' to 'special', 'promotion', etc.)
// - Button text: Line 60 (change 'Create Advertisement' to 'Post Ad', etc.)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/advertisement_provider.dart';
import '../../models/advertisement_model.dart';
import '../../config/colors.dart';
import '../../widgets/image_upload_widget.dart';
import '../../widgets/demo_payment_widget.dart';

class CreateAdvertisementScreen extends StatefulWidget {
  const CreateAdvertisementScreen({super.key});

  @override
  State<CreateAdvertisementScreen> createState() =>
      _CreateAdvertisementScreenState();
}

class _CreateAdvertisementScreenState extends State<CreateAdvertisementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  // Price is fixed at LKR 599 for all advertisements
  final _locationController = TextEditingController();
  final _tagsController = TextEditingController();

  // Business fields
  final _businessNameController = TextEditingController();
  final _businessAddressController = TextEditingController();
  final _businessPhoneController = TextEditingController();
  final _businessEmailController = TextEditingController();
  final _offerDescriptionController = TextEditingController();
  final _originalPriceController = TextEditingController();
  final _discountPercentageController = TextEditingController();

  String _selectedCategory =
      'Cooked Meals'; // VIVA TIP: CHANGE THIS - Default category (can change to 'Fresh Food', 'Baked Goods', etc.)
  // Currency is fixed at LKR for all advertisements
  DateTime _expiryDate = DateTime.now().add(
    const Duration(days: 7),
  ); // VIVA TIP: CHANGE THIS - Default expiry (can change to 14, 30 days)
  String? _selectedImageUrl;
  bool _isLoading = false;
  bool _isPremium = false;
  bool _isPaid = false;
  String _paymentStatus = 'pending';
  DateTime? _lastAdCreationTime;

  // Business advertisement fields - all ads are business ads
  bool _isBusinessAd = true;
  String _selectedBusinessType = 'restaurant';
  String _selectedOfferType = 'discount';
  String _selectedPaymentMethod = 'card';
  DateTime _offerStartTime = DateTime.now();
  DateTime _offerEndTime = DateTime.now().add(const Duration(days: 7));
  List<String> _businessHours = [
    'Monday: 9:00 AM - 6:00 PM',
    'Tuesday: 9:00 AM - 6:00 PM',
    'Wednesday: 9:00 AM - 6:00 PM',
    'Thursday: 9:00 AM - 6:00 PM',
    'Friday: 9:00 AM - 6:00 PM',
    'Saturday: 9:00 AM - 4:00 PM',
    'Sunday: Closed',
  ];

  // Offer types
  final List<String> _offerTypes = [
    'discount',
    'free_delivery',
    'buy_one_get_one',
    'time_limited',
    'happy_hour',
    'lunch_special',
  ];

  // Payment methods removed - only card payment for LKR 599

  // Card payment fields
  final _cardNumberController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _cardExpiryController = TextEditingController();
  final _cardCvvController = TextEditingController();
  final _cardPinController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _expiryDate = DateTime.now().add(const Duration(days: 7));

    // Check if editing existing advertisement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      if (args != null && args['editAdvertisement'] != null) {
        _loadAdvertisementForEdit(
          args['editAdvertisement'] as AdvertisementModel,
        );
      }
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    // _priceController removed - price is fixed
    _locationController.dispose();
    _tagsController.dispose();
    _businessNameController.dispose();
    _businessAddressController.dispose();
    _businessPhoneController.dispose();
    _businessEmailController.dispose();
    _offerDescriptionController.dispose();
    _originalPriceController.dispose();
    _discountPercentageController.dispose();
    _cardNumberController.dispose();
    _cardNameController.dispose();
    _cardExpiryController.dispose();
    _cardCvvController.dispose();
    _cardPinController.dispose();
    super.dispose();
  }

  /// Load advertisement data for editing
  void _loadAdvertisementForEdit(AdvertisementModel ad) {
    setState(() {
      _titleController.text = ad.title;
      _descriptionController.text = ad.description;
      _locationController.text = ad.location;
      _selectedImageUrl = ad.imageUrl;
      _selectedCategory = ad.category;
      _expiryDate = ad.expiryDate;
      _isPaid = ad.isPaid;
      _paymentStatus = ad.paymentStatus ?? 'pending';

      // Business fields
      _businessNameController.text = ad.businessName ?? '';
      _businessAddressController.text = ad.businessAddress ?? '';
      _businessPhoneController.text = ad.businessPhone ?? '';
      _businessEmailController.text = ad.businessEmail ?? '';
      _offerDescriptionController.text = ad.offerDescription ?? '';
      _originalPriceController.text = ad.originalPrice?.toString() ?? '';
      _discountPercentageController.text =
          ad.discountPercentage?.toString() ?? '';
      _selectedBusinessType = ad.businessType ?? 'restaurant';
      _selectedOfferType = ad.offerType ?? 'discount';
      _offerStartTime = ad.offerStartTime ?? DateTime.now();
      _offerEndTime =
          ad.offerEndTime ?? DateTime.now().add(const Duration(days: 1));
    });
  }

  Future<void> _submitAdvertisement() async {
    if (!_formKey.currentState!.validate()) return;

    // Check 15-minute cooldown
    if (_lastAdCreationTime != null) {
      final now = DateTime.now();
      final fifteenMinutesAgo = now.subtract(const Duration(minutes: 15));
      if (_lastAdCreationTime!.isAfter(fifteenMinutesAgo)) {
        final remainingTime = _lastAdCreationTime!
            .add(const Duration(minutes: 15))
            .difference(now);
        final minutes = remainingTime.inMinutes;
        final seconds = remainingTime.inSeconds % 60;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Please wait ${minutes}m ${seconds}s before creating another advertisement',
              style: const TextStyle(color: Colors.white),
            ),
            backgroundColor: Colors.orange[600],
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
        return;
      }
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final auth = Provider.of<AuthProvider>(context, listen: false);
      final user = auth.user;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please log in to create an advertisement'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() {
          _isLoading = false;
        });
        return;
      }

      // Upload image if selected
      String? imageUrl;
      if (_selectedImageUrl != null && _selectedImageUrl!.isNotEmpty) {
        imageUrl = _selectedImageUrl;
      }

      // Payment is handled inline on the create advertisement page
      // No separate payment screen needed

      final advertisement = AdvertisementModel(
        id: '',
        donorId: auth.user!.uid,
        donorName: user.displayName ?? 'User',
        title: _titleController.text.trim(),
        description: _descriptionController.text.trim(),
        imageUrl: imageUrl,
        price: 599.0, // Fixed advertising fee
        currency: 'LKR', // Fixed currency
        category: _selectedCategory,
        location: _locationController.text.trim(),
        expiryDate: _expiryDate,
        status: 'active',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        tags: _tagsController.text
            .trim()
            .split(',')
            .map((tag) => tag.trim())
            .where((tag) => tag.isNotEmpty)
            .toList(),
        views: 0,
        clicks: 0,
        // Business fields
        businessType: _isBusinessAd ? _selectedBusinessType : null,
        businessName: _isBusinessAd
            ? _businessNameController.text.trim()
            : null,
        businessAddress: _isBusinessAd
            ? _businessAddressController.text.trim()
            : null,
        businessPhone: _isBusinessAd
            ? _businessPhoneController.text.trim()
            : null,
        businessEmail: _isBusinessAd
            ? _businessEmailController.text.trim()
            : null,
        offerType: _isBusinessAd ? _selectedOfferType : null,
        originalPrice: _isBusinessAd && _originalPriceController.text.isNotEmpty
            ? double.parse(_originalPriceController.text)
            : null,
        discountPercentage:
            _isBusinessAd && _discountPercentageController.text.isNotEmpty
            ? double.parse(_discountPercentageController.text)
            : null,
        offerDescription: _isBusinessAd
            ? _offerDescriptionController.text.trim()
            : null,
        offerStartTime: _isBusinessAd ? _offerStartTime : null,
        offerEndTime: _isBusinessAd ? _offerEndTime : null,
        businessHours: _isBusinessAd ? _businessHours : null,
        paymentMethod: _selectedPaymentMethod,
        isPaid: _isPaid,
        paymentStatus: _paymentStatus,
        isPremium: _isPremium,
        paymentDetails: _isPaid
            ? {
                'method': _selectedPaymentMethod,
                'amount': 599.0,
                'currency': 'LKR',
                'status': _paymentStatus,
                'timestamp': DateTime.now().toIso8601String(),
              }
            : null,
      );

      // Save to database
      final advertisementProvider = Provider.of<AdvertisementProvider>(
        context,
        listen: false,
      );

      // Check if editing existing advertisement
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
      final isEditing = args != null && args['editAdvertisement'] != null;

      if (isEditing) {
        // Update existing advertisement
        final existingAd = args['editAdvertisement'] as AdvertisementModel;
        await advertisementProvider.updateAdvertisement(
          existingAd.id,
          advertisement.toMap(),
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Advertisement updated successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      } else {
        // Create new advertisement
        await advertisementProvider.createAdvertisement(advertisement);

        if (mounted) {
          // Update last creation time for cooldown
          _lastAdCreationTime = DateTime.now();

          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Advertisement created successfully!'),
              backgroundColor: Colors.green,
            ),
          );
          Navigator.pop(context);
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating advertisement: $e'),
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

  // Payment processing removed - handled by DemoPaymentWidget

  // Business Advertisement UI Methods
  Widget _buildBusinessAdToggle() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.green[300]!),
      ),
      child: Row(
        children: [
          const Icon(Icons.business, color: Color(0xFF4CAF50)),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Business Advertisement',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'All advertisements require a LKR 599 advertising fee to be published',
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ),
          const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
        ],
      ),
    );
  }

  Widget _buildBusinessInformationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Business Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Business Type
        DropdownButtonFormField<String>(
          initialValue: _selectedBusinessType,
          decoration: const InputDecoration(
            labelText: 'Business Type',
            border: OutlineInputBorder(),
          ),
          items: ['restaurant', 'hotel', 'supermarket', 'other']
              .map(
                (type) => DropdownMenuItem(
                  value: type,
                  child: Text(type.toUpperCase()),
                ),
              )
              .toList(),
          onChanged: (value) {
            setState(() {
              _selectedBusinessType = value!;
            });
          },
        ),
        const SizedBox(height: 16),

        // Business Name
        TextFormField(
          controller: _businessNameController,
          decoration: const InputDecoration(
            labelText: 'Business Name',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (_isBusinessAd && (value == null || value.trim().isEmpty)) {
              return 'Please enter business name';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Business Address
        TextFormField(
          controller: _businessAddressController,
          decoration: const InputDecoration(
            labelText: 'Business Address',
            border: OutlineInputBorder(),
          ),
          validator: (value) {
            if (_isBusinessAd && (value == null || value.trim().isEmpty)) {
              return 'Please enter business address';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Business Phone
        TextFormField(
          controller: _businessPhoneController,
          decoration: const InputDecoration(
            labelText: 'Business Phone',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),

        // Business Email
        TextFormField(
          controller: _businessEmailController,
          decoration: const InputDecoration(
            labelText: 'Business Email',
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }

  Widget _buildOfferInformationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Offer Information',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Offer Type
        DropdownButtonFormField<String>(
          initialValue: _selectedOfferType,
          decoration: const InputDecoration(
            labelText: 'Offer Type',
            border: OutlineInputBorder(),
          ),
          items: _offerTypes.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(_getOfferTypeDisplayName(type)),
            );
          }).toList(),
          onChanged: (value) {
            setState(() {
              _selectedOfferType = value!;
            });
          },
        ),
        const SizedBox(height: 16),

        // Offer Description
        TextFormField(
          controller: _offerDescriptionController,
          decoration: const InputDecoration(
            labelText: 'Offer Description',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 16),

        // Original Price and Discount
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _originalPriceController,
                decoration: const InputDecoration(
                  labelText: 'Original Price',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _discountPercentageController,
                decoration: const InputDecoration(
                  labelText: 'Discount %',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
            ),
          ],
        ),
      ],
    );
  }

  String _getOfferTypeDisplayName(String type) {
    switch (type) {
      case 'discount':
        return 'Discount';
      case 'free_delivery':
        return 'Free Delivery';
      case 'buy_one_get_one':
        return 'Buy One Get One';
      case 'time_limited':
        return 'Time Limited';
      case 'happy_hour':
        return 'Happy Hour';
      case 'lunch_special':
        return 'Lunch Special';
      default:
        return type.toUpperCase();
    }
  }

  Widget _buildBasicInformationFields() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Advertisement Details',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Title
        TextFormField(
          controller: _titleController,
          decoration: const InputDecoration(
            labelText: 'Advertisement Title',
            border: OutlineInputBorder(),
            hintText: 'Enter a catchy title for your advertisement',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a title';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Description
        TextFormField(
          controller: _descriptionController,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Description',
            border: OutlineInputBorder(),
            hintText: 'Describe your food offering in detail',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter a description';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Location
        TextFormField(
          controller: _locationController,
          decoration: const InputDecoration(
            labelText: 'Location',
            border: OutlineInputBorder(),
            hintText: 'Enter your location',
          ),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Please enter location';
            }
            return null;
          },
        ),
        const SizedBox(height: 16),

        // Image Upload
        const Text(
          'Advertisement Image',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        ImageUploadWidget(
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
        ),
      ],
    );
  }

  // Pricing section removed - all advertisements have fixed LKR 599 fee

  // Image section removed - not needed for fixed fee ads

  Widget _buildCategoryAndTagsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Category & Tags',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Category
        DropdownButtonFormField<String>(
          initialValue: _selectedCategory,
          decoration: const InputDecoration(
            labelText: 'Category',
            border: OutlineInputBorder(),
          ),
          items:
              [
                    'Cooked Meals',
                    'Fresh Produce',
                    'Baked Goods',
                    'Beverages',
                    'Snacks',
                    'Other',
                  ]
                  .map(
                    (category) => DropdownMenuItem(
                      value: category,
                      child: Text(category),
                    ),
                  )
                  .toList(),
          onChanged: (value) {
            setState(() {
              _selectedCategory = value!;
            });
          },
        ),
        const SizedBox(height: 16),

        // Tags
        TextFormField(
          controller: _tagsController,
          decoration: const InputDecoration(
            labelText: 'Tags (comma separated)',
            border: OutlineInputBorder(),
            hintText: 'healthy, organic, fresh',
          ),
        ),
      ],
    );
  }

  Widget _buildExpiryDateSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Expiry Date',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        InkWell(
          onTap: () async {
            final date = await showDatePicker(
              context: context,
              initialDate: _expiryDate,
              firstDate: DateTime.now(),
              lastDate: DateTime.now().add(const Duration(days: 365)),
            );
            if (date != null) {
              setState(() {
                _expiryDate = date;
              });
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today),
                const SizedBox(width: 12),
                Text(
                  '${_expiryDate.day}/${_expiryDate.month}/${_expiryDate.year}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Payment section for advertising fee (LKR 599)
  Widget _buildPaymentSectionForAll() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Advertising Fee Payment',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),

        // Advertising Fee Information
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.blue[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.blue[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.campaign, color: Colors.blue[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Advertisement Fee Required',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                'To publish your advertisement on MealMates, you need to pay a small advertising fee. This helps us maintain the platform and reach more people.',
                style: TextStyle(fontSize: 14, color: Colors.blue[700]),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[300]!),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Advertising Fee:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.blue[700],
                      ),
                    ),
                    Text(
                      'LKR 599',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.blue[700],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Card Payment Information
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.green[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.credit_card, color: Colors.green[700]),
                  const SizedBox(width: 8),
                  Text(
                    'Card Payment Required',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.green[700],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Please pay the LKR 599 advertising fee using your credit or debit card to publish your advertisement.',
                style: TextStyle(fontSize: 12, color: Colors.green[700]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),

        // Payment Widget for LKR 599
        if (!_isPaid)
          DemoPaymentWidget(
            amount: 599.0, // Fixed advertising fee
            currency: 'LKR',
            onPaymentComplete: (success, paymentDetails) {
              setState(() {
                _isPaid = success;
                _paymentStatus = success ? 'completed' : 'failed';
              });

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Advertising fee paid successfully! Your advertisement will be published.',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.green[600],
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: const Text(
                      'Payment failed. Please try again.',
                      style: TextStyle(color: Colors.white),
                    ),
                    backgroundColor: Colors.red[600],
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                );
              }
            },
          )
        else
          // Payment Success State
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Colors.green, Colors.greenAccent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: Colors.green.withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Payment Successful!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'LKR 599 advertising fee paid',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.verified,
                  color: Colors.white.withValues(alpha: 0.8),
                  size: 24,
                ),
              ],
            ),
          ),
      ],
    );
  }

  // Payment icon method removed - not needed

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Advertisement'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Business Advertisement Toggle
              _buildBusinessAdToggle(),
              const SizedBox(height: 24),

              // Basic Information
              _buildBasicInformationFields(),
              const SizedBox(height: 24),

              // Business Information (if business ad)
              if (_isBusinessAd) ...[
                _buildBusinessInformationSection(),
                const SizedBox(height: 24),
                _buildOfferInformationSection(),
                const SizedBox(height: 24),
              ],

              // Pricing removed - fixed LKR 599 fee for all ads

              // Payment Section
              _buildPaymentSectionForAll(),
              const SizedBox(height: 24),

              // Category and Tags
              _buildCategoryAndTagsSection(),
              const SizedBox(height: 24),

              // Expiry Date
              _buildExpiryDateSection(),
              const SizedBox(height: 32),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _submitAdvertisement,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Create Advertisement',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
