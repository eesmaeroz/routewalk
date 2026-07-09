import 'package:flutter/material.dart';

const kBg = Color(0xFFF5F0E8);
const kCard = Color(0xFFFAF7F2);
const kGreen = Color(0xFF2D5A3D);
const kGreenLight = Color(0xFF4A7C59);
const kGreenPale = Color(0xFFE8F0EB);
const kEarth = Color(0xFF8B5E3C);
const kEarthPale = Color(0xFFF5E8D8);
const kInk = Color(0xFF1C1208);
const kMuted = Color(0xFF8A7968);
const kBorder = Color(0xFFE0D8CC);

class GreenButton extends StatelessWidget {
  final String label;
  final bool isLoading;
  final VoidCallback? onPressed;

  const GreenButton({
    super.key,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: kGreen,
          disabledBackgroundColor: kBorder,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        child: isLoading
            ? const SizedBox(height: 20, width: 20,
                child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
            : Text(label, style: const TextStyle(color: Colors.white,
                fontSize: 16, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class NatureField extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscure;

  const NatureField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscure = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      style: const TextStyle(color: kInk),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: kMuted),
        filled: true,
        fillColor: kCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: kGreen, width: 2),
        ),
        prefixIcon: Icon(icon, color: kMuted, size: 20),
      ),
    );
  }
}

class StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color color;
  final Color iconColor;

  const StatCard({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(value, style: const TextStyle(color: kInk, fontSize: 18, fontWeight: FontWeight.bold)),
          Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
        ]),
      ]),
    );
  }
}

class RouteChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const RouteChip(this.icon, this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: kBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: kBorder),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: kMuted, size: 13),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: kMuted, fontSize: 12)),
      ]),
    );
  }
}

class MetricCard extends StatelessWidget {
  final String value;
  final String label;
  final IconData icon;

  const MetricCard({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Icon(icon, color: kGreen, size: 20),
      const SizedBox(height: 4),
      Text(value, style: const TextStyle(color: kInk, fontSize: 20, fontWeight: FontWeight.bold)),
      Text(label, style: const TextStyle(color: kMuted, fontSize: 10, letterSpacing: 1)),
    ]);
  }
}

class SummaryRow extends StatelessWidget {
  final String label;
  final String value;

  const SummaryRow({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: const TextStyle(color: kMuted)),
        Text(value, style: const TextStyle(color: kInk, fontWeight: FontWeight.bold)),
      ]),
    );
  }
}