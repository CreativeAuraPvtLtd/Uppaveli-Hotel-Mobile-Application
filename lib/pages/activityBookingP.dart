import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/providers/theme_provider.dart';
import '../core/models/activity_model.dart';
import '../core/providers/auth_provider.dart';
import 'bookingSuccessP.dart';
import '../core/widgets/top_notification.dart';

class ActivityBookingPage extends ConsumerStatefulWidget {
  final ActivityModel activity;

  const ActivityBookingPage({
    super.key,
    required this.activity,
  });

  @override
  ConsumerState<ActivityBookingPage> createState() =>
      _ActivityBookingPageState();
}

class _ActivityBookingPageState extends ConsumerState<ActivityBookingPage> {
  DateTime? selectedDate;
  String? selectedTime;
  int numberOfGuests = 1;

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final specialRequestsController = TextEditingController();

  late List<String> availableTimes;

  @override
  void initState() {
    super.initState();
    availableTimes = widget.activity.availableTimes;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(currentUserProvider);
      if (user != null) {
        setState(() {
          nameController.text = user.displayName ?? '';
          emailController.text = user.email ?? '';
        });

        _fetchUserProfile();
      }
    });
  }

  Future<void> _fetchUserProfile() async {
    final user = ref.read(currentUserProvider);
    if (user != null) {
      try {
        final doc = await FirebaseFirestore.instance
            .collection('users')
            .doc(user.uid)
            .get();
        if (doc.exists) {
          final data = doc.data();
          if (data != null && mounted) {
            setState(() {
              if (nameController.text.isEmpty)
                nameController.text = data['displayName'] ?? '';
              if (emailController.text.isEmpty)
                emailController.text = data['email'] ?? '';
              if (phoneController.text.isEmpty)
                phoneController.text = data['phoneNumber'] ?? '';
            });
          }
        }
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    specialRequestsController.dispose();
    super.dispose();
  }

  double get activityPrice => widget.activity.price.toDouble();
  double get subtotal => activityPrice * numberOfGuests;
  double get serviceCharge => subtotal * 0.10;
  double get vat => subtotal * 0.15;
  double get totalAmount => subtotal + serviceCharge + vat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Book Activity',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        backgroundColor: AppColors.gold,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.only(bottom: 90),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                _buildActivitySummary(),
                const SizedBox(height: 16),
                _buildSectionHeader('Select Date'),
                _buildDatePicker(),
                const SizedBox(height: 16),
                _buildSectionHeader('Select Time'),
                _buildTimeSlots(),
                const SizedBox(height: 16),
                _buildGuestCounter(),
                const SizedBox(height: 16),
                _buildSectionHeader('Special Requests', subtitle: 'Optional'),
                _buildSpecialRequests(),
                const SizedBox(height: 16),
                _buildSectionHeader('Contact Information'),
                _buildContactForm(),
                const SizedBox(height: 16),
                _buildPriceBreakdown(),
                const SizedBox(height: 24),
              ],
            ),
          ),
          _buildBottomBar(),
        ],
      ),
    );
  }

  Widget _buildActivitySummary() {
    final activity = widget.activity;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: activity.imageUrl.startsWith('http')
                ? CachedNetworkImage(
                    imageUrl: activity.imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[200],
                      child: const Center(
                        child: CircularProgressIndicator(
                            color: AppColors.gold, strokeWidth: 2),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  )
                : Image.asset(
                    activity.imageUrl,
                    width: 80,
                    height: 80,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 80,
                      height: 80,
                      color: Colors.grey[300],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  '${activity.duration} | ${activity.difficulty}',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGray,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'USD ${activity.price.toStringAsFixed(0)}/${activity.priceUnit}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.gold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, {String? subtitle}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(width: 8),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textGray,
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDatePicker() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: InkWell(
        onTap: () async {
          final date = await showDatePicker(
            context: context,
            initialDate: DateTime.now(),
            firstDate: DateTime.now(),
            lastDate: DateTime.now().add(const Duration(days: 90)),
            builder: (context, child) {
              return Theme(
                data: Theme.of(context).copyWith(
                  colorScheme: const ColorScheme.light(
                    primary: AppColors.gold,
                    onPrimary: Colors.white,
                    onSurface: AppColors.charcoal,
                  ),
                ),
                child: child!,
              );
            },
          );
          if (date != null) {
            setState(() {
              selectedDate = date;
            });
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              selectedDate == null
                  ? 'Choose your preferred date'
                  : _formatDate(selectedDate!),
              style: TextStyle(
                fontSize: 14,
                color: selectedDate == null
                    ? AppColors.textGray
                    : AppColors.charcoal,
              ),
            ),
            const Icon(Icons.calendar_today, color: AppColors.gold, size: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildTimeSlots() {
    if (availableTimes.isEmpty) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE0E0E0)),
        ),
        child: const Text(
          'No available time slots',
          style: TextStyle(fontSize: 13, color: AppColors.textGray),
        ),
      );
    }

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: availableTimes.map((time) {
          final isSelected = selectedTime == time;
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedTime = time;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected ? AppColors.gold : Colors.white,
                border: Border.all(
                  color: isSelected ? AppColors.gold : const Color(0xFFE0E0E0),
                  width: 1.5,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                time,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: isSelected ? Colors.white : AppColors.charcoal,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildGuestCounter() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text(
            'Number of Guests',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.charcoal,
              fontWeight: FontWeight.w600,
            ),
          ),
          Row(
            children: [
              IconButton(
                icon: Icon(
                  Icons.remove_circle_outline,
                  color: numberOfGuests > 1 ? AppColors.gold : Colors.grey[300],
                ),
                onPressed: numberOfGuests > 1
                    ? () {
                        setState(() {
                          numberOfGuests--;
                        });
                      }
                    : null,
              ),
              Container(
                width: 40,
                alignment: Alignment.center,
                child: Text(
                  '$numberOfGuests',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.charcoal,
                  ),
                ),
              ),
              IconButton(
                icon: Icon(
                  Icons.add_circle_outline,
                  color:
                      numberOfGuests < 10 ? AppColors.gold : Colors.grey[300],
                ),
                onPressed: numberOfGuests < 10
                    ? () {
                        setState(() {
                          numberOfGuests++;
                        });
                      }
                    : null,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSpecialRequests() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: specialRequestsController,
        maxLines: 3,
        maxLength: 300,
        decoration: InputDecoration(
          hintText:
              'Any dietary restrictions, preferences, or special requirements...',
          hintStyle: const TextStyle(fontSize: 13, color: AppColors.textGray),
          border: InputBorder.none,
          counterStyle:
              const TextStyle(fontSize: 11, color: AppColors.textGray),
        ),
        style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
      ),
    );
  }

  Widget _buildContactForm() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          _buildTextField(
            controller: nameController,
            label: 'Full Name',
            icon: Icons.person,
            hint: 'John Doe',
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: emailController,
            label: 'Email',
            icon: Icons.email,
            hint: 'john.doe@example.com',
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: phoneController,
            label: 'Phone Number',
            icon: Icons.phone,
            hint: '+94 77 123 4567',
            keyboardType: TextInputType.phone,
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          icon: Icon(icon, color: AppColors.textGray, size: 20),
          labelText: label,
          labelStyle: const TextStyle(fontSize: 13, color: AppColors.textGray),
          hintText: hint,
          hintStyle: const TextStyle(fontSize: 13, color: Color(0xFFCCCCCC)),
          border: InputBorder.none,
        ),
        style: const TextStyle(fontSize: 14, color: AppColors.charcoal),
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Breakdown',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.charcoal,
            ),
          ),
          const SizedBox(height: 16),
          _buildPriceRow(
              'Activity (USD ${activityPrice.toStringAsFixed(0)} × $numberOfGuests ${numberOfGuests == 1 ? 'guest' : 'guests'})',
              subtotal),
          const SizedBox(height: 8),
          _buildPriceRow('Service Charge (10%)', serviceCharge),
          const SizedBox(height: 8),
          _buildPriceRow('VAT (15%)', vat),
          const SizedBox(height: 12),
          const Divider(color: Color(0xFFE0E0E0)),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Amount',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.gold,
                ),
              ),
              Text(
                'USD ${totalAmount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.charcoal,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 13, color: AppColors.textGray),
        ),
        Text(
          'USD ${amount.toStringAsFixed(0)}',
          style: const TextStyle(fontSize: 13, color: AppColors.charcoal),
        ),
      ],
    );
  }

  Widget _buildBottomBar() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Total (inc. taxes)',
                    style: TextStyle(fontSize: 11, color: AppColors.textGray),
                  ),
                  Text(
                    'USD ${totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.gold,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitBooking,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.gold,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Confirm Booking',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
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

  Future<void> _submitBooking() async {
    if (selectedDate == null) {
      _showError('Please select a date');
      return;
    }
    if (selectedTime == null) {
      _showError('Please select a time slot');
      return;
    }
    if (nameController.text.trim().isEmpty) {
      _showError('Please enter your name');
      return;
    }
    if (!_isValidEmail(emailController.text.trim())) {
      _showError('Please enter a valid email address');
      return;
    }
    if (phoneController.text.trim().isEmpty) {
      _showError('Please enter your phone number');
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(color: AppColors.gold),
      ),
    );

    try {
      await _saveBookingToFirebase();

      if (mounted) Navigator.pop(context);

      if (mounted) {
        final displayDate = selectedDate ?? DateTime.now();
        final formattedDate =
            '${displayDate.day}/${displayDate.month}/${displayDate.year}';

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookingSuccessPage(
              totalPaid: totalAmount,
              bookingType: 'Activity',
              bookingName: widget.activity.name,
              bookingDate: formattedDate,
              bookingTime: selectedTime ?? 'Not selected',
              guestCount: numberOfGuests,
            ),
          ),
        );
      }
    } catch (_) {
      if (mounted) Navigator.pop(context);
      _showError('Failed to create booking. Please try again.');
    }
  }

  Future<void> _saveBookingToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? 'guest';

    if (selectedDate == null || selectedTime == null) {
      throw Exception('Date and time must be selected');
    }

    final nameParts = nameController.text.trim().split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : '';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final bookingData = {
      'userId': userId,
      'activityId': widget.activity.id,
      'activityName': widget.activity.name,
      'imageUrl': widget.activity.imageUrl,
      'date': Timestamp.fromDate(selectedDate ?? DateTime.now()),
      'time': selectedTime ?? '',
      'guests': numberOfGuests,
      'totalAmount': totalAmount,
      'status': 'pending',
      'guestInfo': {
        'firstName': firstName,
        'lastName': lastName,
        'email': emailController.text.trim(),
        'phone': phoneController.text.trim(),
      },
      'specialRequests': specialRequestsController.text.trim().isNotEmpty
          ? specialRequestsController.text.trim()
          : null,
      'createdAt': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('activity_bookings')
        .add(bookingData);
  }

  void _showError(String message) {
    showTopNotification(context, message, isError: true);
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }

  String _formatDate(DateTime date) {
    const weekdays = [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday'
    ];
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];

    final weekday = weekdays[date.weekday - 1];
    final month = months[date.month - 1];
    return '$weekday, $month ${date.day}';
  }
}
