import 'package:flutter/material.dart';
import '../super_admin_theme.dart';

class AddPriceAdminView extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController municipalityIdController;
  final bool submitting;
  final VoidCallback onSubmit;
  final VoidCallback onBack;

  const AddPriceAdminView({
    super.key,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.municipalityIdController,
    required this.submitting,
    required this.onSubmit,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
      children: [
        buildSuperAdminHeader(
          eyebrow: 'ADMIN ACCESS',
          title: 'Add Price Admin',
          subtitle: 'Send an invitation to manage crop prices',
          onBack: onBack,
        ),
        const SizedBox(height: 18),
        _field('Full name', nameController, 'Enter full name'),
        const SizedBox(height: 14),
        _field('Email address', emailController, 'name@example.com',
            type: TextInputType.emailAddress),
        const SizedBox(height: 14),
        _field('Phone number', phoneController, 'Phone number',
            type: TextInputType.phone),
        const SizedBox(height: 14),
        _field('Municipality ID', municipalityIdController, 'Municipality ID',
            type: TextInputType.number),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: SuperAdminColors.blueBg,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline_rounded,
                  size: 18, color: SuperAdminColors.blueText),
              SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Invited Price Admins can manage prices for their assigned municipality.',
                  style: TextStyle(
                    color: SuperAdminColors.blueText,
                    fontSize: 12.5,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        ElevatedButton(
          onPressed: submitting ? null : onSubmit,
          style: ElevatedButton.styleFrom(
            backgroundColor: SuperAdminColors.primaryGreen,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(48),
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          child: submitting
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                )
              : const Text(
                  'Send invite',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14.5),
                ),
        ),
      ],
    );
  }

  Widget _field(
    String label,
    TextEditingController controller,
    String hint, {
    TextInputType type = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: SuperAdminColors.textDark,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: type,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: SuperAdminColors.textMuted),
            filled: true,
            fillColor: SuperAdminColors.card,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: SuperAdminColors.borderLight),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: SuperAdminColors.primaryGreen),
            ),
          ),
        ),
      ],
    );
  }
}