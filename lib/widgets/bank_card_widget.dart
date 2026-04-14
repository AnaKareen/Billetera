import 'dart:io';
import 'package:flutter/material.dart';
import '../models/card_model.dart';

class BankCardWidget extends StatelessWidget {
  final CardModel card;
  final bool showBack;

  const BankCardWidget({super.key, required this.card, this.showBack = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: _buildGradient(),
        boxShadow: [BoxShadow(color: Color(card.primaryColor).withOpacity(0.5), blurRadius: 20, offset: const Offset(0, 10))],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            _buildCircleDecor(top: -40, right: -30, size: 160),
            _buildCircleDecor(bottom: -50, left: -20, size: 130),
            Padding(
              padding: const EdgeInsets.all(22),
              child: _buildCardContent(),
            ),
          ],
        ),
      ),
    );
  }

  LinearGradient _buildGradient() {
    final Map<String, List<Color>> gradients = {
      'Nu':       [const Color(0xFF820AD1), const Color(0xFF6600b3)],
      'Plata':    [const Color(0xFF1a1a2e), const Color(0xFF0f3460)],
      'Banorte':  [const Color(0xFFc8102e), const Color(0xFF800a1d)],
      'BBVA':     [const Color(0xFF004481), const Color(0xFF0073CF)],
      'Licencia': [const Color(0xFF1b4332), const Color(0xFF40916c)],
      'Gasolina': [const Color(0xFFf77f00), const Color(0xFFd62828)],
    };
    final colors = gradients[card.bankName] ?? [Color(card.primaryColor), Color(card.secondaryColor)];
    return LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: colors);
  }

  Widget _buildCircleDecor({double? top, double? bottom, double? left, double? right, required double size}) {
    return Positioned(
      top: top, bottom: bottom, left: left, right: right,
      child: Container(
        width: size, height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(0.08),
        ),
      ),
    );
  }

  Widget _buildCardContent() {
    if (card.displayMode == DisplayMode.qr) return _buildQrContent();
    if (card.type == CardType.license) return _buildLicenseContent();
    return _buildBankContent();
  }

  Widget _buildBankContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(card.bankName, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            _buildNetworkLogo(),
          ],
        ),
        const Spacer(),
        _buildChip(),
        const SizedBox(height: 12),
        Text(
          card.cardNumber.isEmpty ? '•••• •••• •••• ••••' : _formatCardNumber(card.cardNumber),
          style: const TextStyle(color: Colors.white, fontSize: 16, letterSpacing: 3, fontFamily: 'Courier'),
        ),
        const SizedBox(height: 10),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('TITULAR', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, letterSpacing: 1)),
              Text(card.holderName.isEmpty ? 'Tu Nombre' : card.holderName,
                  style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
            ]),
            if (card.expiryDate.isNotEmpty)
              Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text('VENCE', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, letterSpacing: 1)),
                Text(card.expiryDate, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
              ]),
          ],
        ),
      ],
    );
  }

  Widget _buildQrContent() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(card.name, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              if (card.customField1Value.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(card.customField1Label, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 10)),
                Text(card.customField1Value, style: const TextStyle(color: Colors.white, fontSize: 13)),
              ],
            ],
          ),
        ),
        Container(
          width: 100, height: 100,
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(10)),
          child: card.qrImagePath != null
              ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.file(File(card.qrImagePath!), fit: BoxFit.cover))
              : const Center(child: Icon(Icons.qr_code_2, size: 60, color: Colors.black87)),
        ),
      ],
    );
  }

  Widget _buildLicenseContent() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('LICENCIA', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 9, letterSpacing: 1.5)),
              Text(card.customField1Value.isEmpty ? 'Estado' : card.customField1Value,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
              const Spacer(),
              if (card.holderName.isNotEmpty) ...[
                Text('NOMBRE', style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 9, letterSpacing: 1)),
                Text(card.holderName, style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w500)),
              ],
              if (card.expiryDate.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text('VENCE: ${card.expiryDate}', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
              ],
              if (card.cardNumber.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text('CLAVE: ${card.cardNumber}', style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 11)),
              ],
            ],
          ),
        ),
        if (card.frontImagePath != null)
          Container(
            width: 60, height: 80,
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
            child: ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.file(File(card.frontImagePath!), fit: BoxFit.cover)),
          )
        else
          Container(
            width: 60, height: 80,
            decoration: BoxDecoration(color: Colors.white.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: const Center(child: Icon(Icons.person, color: Colors.white54, size: 36)),
          ),
      ],
    );
  }

  Widget _buildChip() {
    return Container(
      width: 36, height: 28,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(5),
        gradient: const LinearGradient(colors: [Color(0xFFe8c97a), Color(0xFFb8972a)]),
        border: Border.all(color: const Color(0xFFd4aa50), width: 0.5),
      ),
    );
  }

  Widget _buildNetworkLogo() {
    final Map<String, Widget> logos = {
      'Nu':       const Text('VISA', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 1)),
      'Plata':    const Text('MC', style: TextStyle(color: Color(0xFFe94560), fontSize: 16, fontWeight: FontWeight.w900)),
      'Banorte':  const Text('VISA', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
      'BBVA':     const Text('VISA', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
    };
    return logos[card.bankName] ?? const SizedBox.shrink();
  }

  String _formatCardNumber(String number) {
    final clean = number.replaceAll(' ', '');
    final buffer = StringBuffer();
    for (int i = 0; i < clean.length; i++) {
      if (i > 0 && i % 4 == 0) buffer.write(' ');
      buffer.write(clean[i]);
    }
    return buffer.toString();
  }
}