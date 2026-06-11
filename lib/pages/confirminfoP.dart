import 'package:flutter/material.dart';
import '../core/providers/theme_provider.dart';
import 'arrivingP.dart';

class ConfirmInfoPage extends StatefulWidget {
  const ConfirmInfoPage({super.key});

  @override
  State<ConfirmInfoPage> createState() => _ConfirmInfoPageState();
}

class _ConfirmInfoPageState extends State<ConfirmInfoPage> {
  final _firstNameCtrl = TextEditingController(text: "Sarah");
  final _lastNameCtrl = TextEditingController(text: "Johnson");
  final _emailCtrl = TextEditingController(text: "sarah.johnson@email.com");
  final _phoneCtrl = TextEditingController(text: "+1 (555) 123-4567");

  bool _isConfirmed = false;

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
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
                      "Confirm Your Information",
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w800,
                        color: AppColors.gold,
                      ),
                    ),
                    const SizedBox(height: 14),

                    _editableField(controller: _firstNameCtrl),
                    const SizedBox(height: 12),

                    _editableField(controller: _lastNameCtrl),
                    const SizedBox(height: 12),

                    _editableField(controller: _emailCtrl),
                    const SizedBox(height: 12),

                    _editableField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone),
                    const SizedBox(height: 18),

                    Row(
                      children: [
                        Checkbox(
                          value: _isConfirmed,
                          activeColor: AppColors.gold,
                          onChanged: (val) =>
                              setState(() => _isConfirmed = val ?? false),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          "Information is correct",
                          style: TextStyle(
                              fontSize: 12,
                              color: Colors.black54,
                              fontWeight: FontWeight.w600),
                        ),
                        const SizedBox(width: 4),
                        const Text(
                          "*",
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.red,
                              fontWeight: FontWeight.w800),
                        ),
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
                  onPressed: _isConfirmed
                      ? () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const ArrivingPage()),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonSecondary,
                    disabledBackgroundColor: AppColors.buttonSecondary,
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
            _StepDot(isActive: false),
            SizedBox(width: 26),
            _StepDot(isActive: false),
          ],
        ),
        const SizedBox(height: 10),
        const Center(
          child: Text(
            "Step 1 of 3",
            style: TextStyle(
                fontSize: 11.5,
                color: Colors.black45,
                fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }

  Widget _editableField({
    required TextEditingController controller,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: AppColors.fieldBackground,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.fieldBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              decoration: const InputDecoration(
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          InkWell(
            borderRadius: BorderRadius.circular(999),
            onTap: () {
              FocusScope.of(context).requestFocus(FocusNode());
              FocusScope.of(context).unfocus();
            },
            child: const Padding(
              padding: EdgeInsets.all(6),
              child: Icon(Icons.edit, size: 18, color: AppColors.gold),
            ),
          ),
        ],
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
