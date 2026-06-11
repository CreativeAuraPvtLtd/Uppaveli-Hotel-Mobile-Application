import 'package:flutter/material.dart';
import '../core/providers/theme_provider.dart';
import 'revconP.dart';

class ArrivingPage extends StatefulWidget {
  const ArrivingPage({super.key});

  @override
  State<ArrivingPage> createState() => _ArrivingPageState();
}

class _ArrivingPageState extends State<ArrivingPage> {
  String? _arrivalTime;
  bool _lateArrival = false;

  final TextEditingController _requestsCtrl = TextEditingController();

  final List<String> _times = const [
    "10:00 AM",
    "11:00 AM",
    "12:00 PM",
    "1:00 PM",
    "2:00 PM",
    "3:00 PM",
    "4:00 PM",
    "5:00 PM",
    "6:00 PM",
    "7:00 PM",
    "8:00 PM",
    "9:00 PM",
    "10:00 PM",
    "11:00 PM",
    "After 11:00 PM",
  ];

  @override
  void dispose() {
    _requestsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 14, 18, 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),

                    _stepIndicator(),
                    const SizedBox(height: 18),

                    const Text(
                      "When are you arriving?",
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 18),

                    const Text(
                      "Arrival Time",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    _arrivalDropdown(),
                    const SizedBox(height: 18),

                    const Text(
                      "Special Requests",
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    _specialRequestsBox(),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Checkbox(
                          value: _lateArrival,
                          activeColor: AppColors.gold,
                          onChanged: (val) => setState(() => _lateArrival = val ?? false),
                        ),
                        const SizedBox(width: 6),
                        const Expanded(
                          child: Text(
                            "Late arrival (arriving after 11:00 PM)",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.info_outline, size: 18, color: AppColors.orange),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.06),
                    blurRadius: 12,
                    offset: const Offset(0, -6),
                  ),
                ],
              ),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const RevConPage()),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonSecondary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    "Next Step →",
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stepIndicator() {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            _StepDot(isActive: true),
            SizedBox(width: 26),
            _StepDot(isActive: true),
            SizedBox(width: 26),
            _StepDot(isActive: false),
          ],
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            "Step 2 of 3",
            style: TextStyle(fontSize: 11.5, color: Colors.black45, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _arrivalDropdown() {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.fieldBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: _arrivalTime,
          isExpanded: true,
          icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black54),
          hint: const Text(
            "-- Select time --",
            style: TextStyle(fontSize: 13, color: Colors.black45, fontWeight: FontWeight.w600),
          ),
          items: _times
              .map(
                (t) => DropdownMenuItem(
                  value: t,
                  child: Text(
                    t,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) => setState(() => _arrivalTime = val),
        ),
      ),
    );
  }

  Widget _specialRequestsBox() {
    return Container(
      height: 115,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.fieldBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: TextField(
        controller: _requestsCtrl,
        maxLines: null,
        expands: true,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        decoration: const InputDecoration(
          border: InputBorder.none,
          hintText: "Any special requests? (early arrival, high floor, etc.)",
          hintStyle: TextStyle(fontSize: 12.5, color: Colors.black38, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}

class _StepDot extends StatelessWidget {
  const _StepDot({required this.isActive});

  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: isActive ? AppColors.gold : Colors.white,
        border: Border.all(
          color: isActive ? AppColors.gold : Colors.black26,
          width: 1.2,
        ),
      ),
    );
  }
}
