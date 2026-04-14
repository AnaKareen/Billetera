import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../widgets/bank_card_widget.dart';
import 'add_edit_card_screen.dart';
import 'dart:io' as dart_io;

class CardDetailScreen extends StatefulWidget {
  final CardModel card;
  const CardDetailScreen({super.key, required this.card});
  @override
  State<CardDetailScreen> createState() => _CardDetailScreenState();
}

class _CardDetailScreenState extends State<CardDetailScreen> {
  late CardModel _card;

  @override
  void initState() {
    super.initState();
    _card = widget.card;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1a),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.pop(context, _card),
        ),
        title: Text(
          _card.name,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
            onPressed: () async {
              final updated = await Navigator.push<CardModel>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddEditCardScreen(card: _card),
                ),
              );
              if (updated != null) setState(() => _card = updated);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            BankCardWidget(card: _card),
            const SizedBox(height: 30),
            if (_card.displayMode == DisplayMode.info) _buildInfoSection(),
            if (_card.displayMode == DisplayMode.qr) _buildQrSection(),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          if (_card.holderName.isNotEmpty)
            _infoRow('Titular', _card.holderName),
          if (_card.cardNumber.isNotEmpty) _infoRow('Número', _card.cardNumber),
          if (_card.expiryDate.isNotEmpty)
            _infoRow('Vencimiento', _card.expiryDate),
          if (_card.customField1Label.isNotEmpty)
            _infoRow(_card.customField1Label, _card.customField1Value),
          if (_card.customField2Label.isNotEmpty)
            _infoRow(_card.customField2Label, _card.customField2Value),
        ],
      ),
    );
  }

  Widget _buildQrSection() {
    if (_card.qrImagePath == null) return const SizedBox.shrink();
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Image.file(
          dart_io.File(_card.qrImagePath!),
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
