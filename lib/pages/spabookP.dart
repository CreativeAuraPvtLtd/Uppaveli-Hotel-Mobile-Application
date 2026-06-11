import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/providers/theme_provider.dart';
import '../core/models/spa_model.dart';
import 'bookingSuccessP.dart';
import '../core/widgets/top_notification.dart';

class SpaBookingPage extends StatefulWidget {
  const SpaBookingPage({
    super.key,
    required this.service,
  });

  final SpaModel service;

  @override
  State<SpaBookingPage> createState() => _SpaBookingPageState();
}

class _SpaBookingPageState extends State<SpaBookingPage> {
  static const Color kBorder = Color(0xFFE7D7B2);

  late DateTime _month;
  DateTime? _selectedDate;

  String? _selectedTime;
  late List<String> _timeSlots;

  String _therapistOption = "assigned";
  String? _selectedTherapist;

  int _selectedPackageIndex = 0;

  final TextEditingController _specialReq = TextEditingController();

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _month = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);

    _timeSlots = const [
      "09:00 AM",
      "10:00 AM",
      "11:00 AM",
      "12:00 PM",
      "01:00 PM",
      "02:00 PM",
      "03:00 PM",
      "04:00 PM",
      "05:00 PM",
      "06:00 PM",
      "07:00 PM",
    ];
  }

  @override
  void dispose() {
    _specialReq.dispose();
    super.dispose();
  }

  SpaPricingModel get _selectedPackage {
    if (widget.service.pricing.isEmpty) {
      return SpaPricingModel(
        duration: widget.service.duration,
        price: widget.service.price,
        currency: widget.service.priceUnit,
      );
    }
    return widget.service.pricing[_selectedPackageIndex];
  }

  double get _total => _selectedPackage.price; // No tax

  String _money(double v) => "\$${v.toStringAsFixed(0)}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _topBar(context),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.service.name,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      "Select Package",
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 10),
                    _packageSelection(),
                    const SizedBox(height: 16),
                    const Text(
                      "Select Date",
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _calendarCard(),
                    const SizedBox(height: 16),
                    const Text(
                      "Select Time",
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _timeGrid(),
                    const SizedBox(height: 18),
                    const Text(
                      "Special Requests",
                      style: TextStyle(
                          fontSize: 12.5, fontWeight: FontWeight.w900),
                    ),
                    const SizedBox(height: 8),
                    _specialRequestsField(),
                    const SizedBox(height: 20),
                    _priceSummary(),
                  ],
                ),
              ),
            ),
            _bottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 10),
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, size: 28),
            onPressed: () => Navigator.maybePop(context),
          ),
          const SizedBox(width: 4),
          const Text(
            "Book Your Spa",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }


  Widget _calendarCard() {
    final days = _daysForMonth(_month);
    final firstWeekday =
        DateTime(_month.year, _month.month, 1).weekday; // Mon=1..Sun=7

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month - 1);
                }),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Center(
                  child: Text(
                    "${_monthName(_month.month)}  ${_month.year}",
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
              IconButton(
                onPressed: () => setState(() {
                  _month = DateTime(_month.year, _month.month + 1);
                }),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              _CalLabel("Sun"),
              _CalLabel("Mon"),
              _CalLabel("Tue"),
              _CalLabel("Wed"),
              _CalLabel("Thu"),
              _CalLabel("Fri"),
              _CalLabel("Sat"),
            ],
          ),

          const SizedBox(height: 8),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 42,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemBuilder: (context, index) {
              final dayIndex =
                  index - (firstWeekday % 7); // shift: Sunday start

              if (dayIndex < 0 || dayIndex >= days.length) {
                return const SizedBox();
              }

              final date = DateTime(_month.year, _month.month, days[dayIndex]);
              final selected = _selectedDate != null &&
                  date.year == (_selectedDate?.year ?? 0) &&
                  date.month == (_selectedDate?.month ?? 0) &&
                  date.day == (_selectedDate?.day ?? 0);

              final isPast = date
                  .isBefore(DateTime.now().subtract(const Duration(days: 1)));

              return InkWell(
                onTap: isPast
                    ? null
                    : () => setState(() {
                          _selectedDate = date;
                        }),
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? Colors.black : const Color(0xFFEDEDED),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    "${days[dayIndex]}",
                    style: TextStyle(
                      color: selected ? Colors.white : Colors.black87,
                      fontWeight: FontWeight.w900,
                      fontSize: 11.5,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  List<int> _daysForMonth(DateTime d) {
    final lastDay = DateTime(d.year, d.month + 1, 0).day;
    return List.generate(lastDay, (i) => i + 1);
  }

  String _monthName(int m) {
    const months = [
      "January",
      "February",
      "March",
      "April",
      "May",
      "June",
      "July",
      "August",
      "September",
      "October",
      "November",
      "December",
    ];
    return months[m - 1];
  }

  Widget _packageSelection() {
    final packages = widget.service.pricing.isNotEmpty
        ? widget.service.pricing
        : [
            SpaPricingModel(
              duration: widget.service.duration,
              price: widget.service.price,
              currency: widget.service.priceUnit,
            )
          ];

    return Column(
      children: List.generate(packages.length, (index) {
        final pkg = packages[index];
        final selected = _selectedPackageIndex == index;

        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => setState(() => _selectedPackageIndex = index),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: selected
                    ? AppColors.gold.withValues(alpha: 0.12)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: selected ? AppColors.gold : kBorder,
                  width: selected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Radio<int>(
                    value: index,
                    groupValue: _selectedPackageIndex,
                    activeColor: AppColors.gold,
                    onChanged: (v) =>
                        setState(() => _selectedPackageIndex = v!),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      pkg.duration,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color:
                            selected ? AppColors.gold : const Color(0xFF2C3E50),
                      ),
                    ),
                  ),
                  Text(
                    "\$${pkg.price.toStringAsFixed(0)}",
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: selected ? AppColors.gold : Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _timeGrid() {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _timeSlots.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        childAspectRatio: 2.5,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
      ),
      itemBuilder: (context, index) {
        final slot = _timeSlots[index];
        final selected = _selectedTime == slot;

        return InkWell(
          onTap: () => setState(() => _selectedTime = slot),
          borderRadius: BorderRadius.circular(10),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected
                  ? AppColors.gold.withValues(alpha: 0.18)
                  : Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? AppColors.gold : kBorder,
                width: selected ? 1.6 : 1.0,
              ),
            ),
            child: Text(
              slot,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 12,
                color: selected ? AppColors.gold : Colors.black87,
              ),
            ),
          ),
        );
      },
    );
  }



  Widget _specialRequestsField() {
    return TextField(
      controller: _specialReq,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: "Any preferences or allergies?",
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.all(12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
      ),
    );
  }

  Widget _priceSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.3)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "${widget.service.name} (${_selectedPackage.duration})",
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ),
              Text(
                _money(_selectedPackage.price),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            height: 1,
            color: Colors.grey.shade200,
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Total",
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 16,
                    color: Color(0xFF2C3E50),
                  ),
                ),
              ),
              Text(
                _money(_total),
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                  color: AppColors.gold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }


  Widget _bottomButton() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.10),
            blurRadius: 18,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 48,
          width: double.infinity,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF8AAEB0),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: _canContinue ? _onContinue : null,
            child: const Text(
              "Continue to Confirmation",
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ),
      ),
    );
  }

  bool get _canContinue => _selectedDate != null && _selectedTime != null;

  Future<void> _onContinue() async {
    if (!_canContinue) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date and time")),
      );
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
      await _saveSpaAppointmentToFirebase();

      if (mounted) Navigator.pop(context);

      if (mounted) {
        showTopNotification(
          context,
          'Spa appointment booked successfully!',
          isSuccess: true,
        );
      }

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => BookingSuccessPage(
              totalPaid: _total,
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) Navigator.pop(context);

      if (mounted) {
        showTopNotification(
          context,
          'Failed to book appointment. Please try again.',
          isError: true,
        );
      }
    }
  }

  Future<void> _saveSpaAppointmentToFirebase() async {
    final user = FirebaseAuth.instance.currentUser;
    final userId = user?.uid ?? 'guest';

    if (_selectedDate == null || _selectedTime == null) {
      throw Exception('Date and time must be selected');
    }

    final nameParts = (user?.displayName ?? '').split(' ');
    final firstName = nameParts.isNotEmpty ? nameParts.first : 'Guest';
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

    final appointmentData = {
      'userId': userId,
      'serviceId': widget.service.id,
      'serviceName': widget.service.name,
      'imageUrl': widget.service.imageUrl,
      'duration': widget.service.duration,
      'date': Timestamp.fromDate(_selectedDate ?? DateTime.now()),
      'time': _selectedTime ?? '',
      'therapistPreference':
          _therapistOption == 'choose' && _selectedTherapist != null
              ? _selectedTherapist!
              : 'No Preference',
      'totalAmount': _total,
      'status': 'pending',
      'guestInfo': {
        'firstName': firstName,
        'lastName': lastName,
        'email': user?.email ?? 'guest@example.com',
        'phone': user?.phoneNumber ?? 'N/A',
      },
      'specialRequests':
          _specialReq.text.trim().isNotEmpty ? _specialReq.text.trim() : null,
      'selectedPackage': {
        'duration': _selectedPackage.duration,
        'price': _selectedPackage.price,
        'currency': _selectedPackage.currency,
      },
      'createdAt': FieldValue.serverTimestamp(),
    };

    await FirebaseFirestore.instance
        .collection('spa_appointments')
        .add(appointmentData);
  }
}

class _CalLabel extends StatelessWidget {
  const _CalLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 34,
      child: Center(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 10.5,
            color: Colors.black45,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
