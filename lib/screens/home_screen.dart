import 'package:flutter/material.dart';
import '../models/card_model.dart';
import '../services/storage_service.dart';
import '../widgets/bank_card_widget.dart';
import 'add_edit_card_screen.dart';
import 'card_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<CardModel> _cards = [];

  @override
  void initState() {
    super.initState();
    _loadCards();
  }

  Future<void> _loadCards() async {
    final cards = await StorageService.loadCards();
    setState(() => _cards = cards);
  }

  Future<void> _save() async {
    await StorageService.saveCards(_cards);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1a),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text('Mi Billetera', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 22)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: Colors.white, size: 28),
            onPressed: () async {
              final newCard = await Navigator.push<CardModel>(
                context,
                MaterialPageRoute(builder: (_) => const AddEditCardScreen()),
              );
              if (newCard != null) {
                setState(() => _cards.add(newCard));
                await _save();
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: _cards.isEmpty ? _buildEmpty() : _buildCardList(),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.credit_card_off_outlined, size: 80, color: Colors.white.withOpacity(0.2)),
          const SizedBox(height: 16),
          Text('Sin tarjetas aún', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 18)),
          const SizedBox(height: 8),
          Text('Toca + para agregar una', style: TextStyle(color: Colors.white.withOpacity(0.3), fontSize: 14)),
        ],
      ),
    );
  }

  Widget _buildCardList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      itemCount: _cards.length,
      itemBuilder: (context, i) {
        final card = _cards[i];
        return GestureDetector(
          onTap: () async {
            final updated = await Navigator.push<CardModel>(
              context,
              MaterialPageRoute(builder: (_) => CardDetailScreen(card: card)),
            );
            if (updated != null) {
              setState(() => _cards[i] = updated);
              await _save();
            }
          },
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(card.name, style: TextStyle(color: Colors.white.withOpacity(0.6), fontSize: 13)),
                ),
                BankCardWidget(card: card),
              ],
            ),
          ),
        );
      },
    );
  }
}