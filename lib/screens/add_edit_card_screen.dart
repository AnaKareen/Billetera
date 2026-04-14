import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import '../models/card_model.dart';

class AddEditCardScreen extends StatefulWidget {
  final CardModel? card;
  const AddEditCardScreen({super.key, this.card});
  @override
  State<AddEditCardScreen> createState() => _AddEditCardScreenState();
}

class _AddEditCardScreenState extends State<AddEditCardScreen> {
  final _picker = ImagePicker();
  late CardModel _card;
  bool _isEdit = false;

  final _nameCtrl       = TextEditingController();
  final _holderCtrl     = TextEditingController();
  final _numberCtrl     = TextEditingController();
  final _expiryCtrl     = TextEditingController();
  final _field1LblCtrl  = TextEditingController();
  final _field1ValCtrl  = TextEditingController();
  final _field2LblCtrl  = TextEditingController();
  final _field2ValCtrl  = TextEditingController();

  final List<Map<String,dynamic>> _presets = [
    {'name':'Nu','bank':'Nu','type':CardType.bank,'mode':DisplayMode.info,'pc':0xFF820AD1,'sc':0xFF6600b3},
    {'name':'Plata','bank':'Plata','type':CardType.bank,'mode':DisplayMode.info,'pc':0xFF1a1a2e,'sc':0xFF0f3460},
    {'name':'Banorte','bank':'Banorte','type':CardType.bank,'mode':DisplayMode.info,'pc':0xFFc8102e,'sc':0xFF800a1d},
    {'name':'BBVA','bank':'BBVA','type':CardType.bank,'mode':DisplayMode.info,'pc':0xFF004481,'sc':0xFF0073CF},
    {'name':'Licencia','bank':'Licencia','type':CardType.license,'mode':DisplayMode.info,'pc':0xFF1b4332,'sc':0xFF40916c},
    {'name':'Gasolina','bank':'Gasolina','type':CardType.fuel,'mode':DisplayMode.qr,'pc':0xFFf77f00,'sc':0xFFd62828},
  ];

  @override
  void initState() {
    super.initState();
    _isEdit = widget.card != null;
    if (_isEdit) {
      _card = widget.card!;
    } else {
      final p = _presets[0];
      _card = CardModel(id: const Uuid().v4(), name: p['name'], bankName: p['bank'],
          type: p['type'], displayMode: p['mode'], primaryColor: p['pc'], secondaryColor: p['sc']);
    }
    _nameCtrl.text      = _card.name;
    _holderCtrl.text    = _card.holderName;
    _numberCtrl.text    = _card.cardNumber;
    _expiryCtrl.text    = _card.expiryDate;
    _field1LblCtrl.text = _card.customField1Label;
    _field1ValCtrl.text = _card.customField1Value;
    _field2LblCtrl.text = _card.customField2Label;
    _field2ValCtrl.text = _card.customField2Value;
  }

  Future<void> _pickImage(bool isQr) async {
    final img = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
    if (img == null) return;
    setState(() {
      if (isQr) _card.qrImagePath = img.path;
      else _card.frontImagePath = img.path;
    });
  }

  void _applyPreset(Map<String,dynamic> p) {
    setState(() {
      _card = CardModel(
        id: _card.id, name: p['name'], bankName: p['bank'],
        type: p['type'], displayMode: p['mode'],
        primaryColor: p['pc'], secondaryColor: p['sc'],
      );
      _nameCtrl.text = p['name'];
    });
  }

  void _save() {
    _card
      ..name            = _nameCtrl.text.trim()
      ..holderName      = _holderCtrl.text.trim()
      ..cardNumber      = _numberCtrl.text.trim()
      ..expiryDate      = _expiryCtrl.text.trim()
      ..customField1Label = _field1LblCtrl.text.trim()
      ..customField1Value = _field1ValCtrl.text.trim()
      ..customField2Label = _field2LblCtrl.text.trim()
      ..customField2Value = _field2ValCtrl.text.trim();
    Navigator.pop(context, _card);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0f0f1a),
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0,
        leading: IconButton(icon: const Icon(Icons.close, color: Colors.white), onPressed: () => Navigator.pop(context)),
        title: Text(_isEdit ? 'Editar tarjeta' : 'Nueva tarjeta', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        actions: [
          TextButton(onPressed: _save, child: const Text('Guardar', style: TextStyle(color: Color(0xFF820AD1), fontWeight: FontWeight.bold, fontSize: 16))),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Tipo de tarjeta'),
            SizedBox(
              height: 44,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _presets.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final p = _presets[i];
                  final sel = _card.bankName == p['bank'];
                  return GestureDetector(
                    onTap: () => _applyPreset(p),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      decoration: BoxDecoration(
                        color: sel ? Color(p['pc']) : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(22),
                        border: sel ? null : Border.all(color: Colors.white.withOpacity(0.15)),
                      ),
                      child: Text(p['name'], style: TextStyle(color: sel ? Colors.white : Colors.white70, fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 20),
            _sectionTitle('Modo de visualización'),
            Row(children: [
              _modeChip('Información', DisplayMode.info, Icons.credit_card),
              const SizedBox(width: 10),
              _modeChip('Código QR', DisplayMode.qr, Icons.qr_code_2),
            ]),
            const SizedBox(height: 20),
            _field('Nombre de la tarjeta', _nameCtrl),
            if (_card.displayMode == DisplayMode.info) ...[
              _field('Nombre del titular', _holderCtrl),
              _field('Número de tarjeta', _numberCtrl, keyboardType: TextInputType.number),
              _field('Fecha de vencimiento (MM/AA)', _expiryCtrl),
              const SizedBox(height: 8),
              _sectionTitle('Campos extra (opcional)'),
              Row(children: [
                Expanded(child: _field('Etiqueta 1', _field1LblCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _field('Valor 1', _field1ValCtrl)),
              ]),
              Row(children: [
                Expanded(child: _field('Etiqueta 2', _field2LblCtrl)),
                const SizedBox(width: 12),
                Expanded(child: _field('Valor 2', _field2ValCtrl)),
              ]),
            ],
            if (_card.displayMode == DisplayMode.qr || _card.type == CardType.license) ...[
              const SizedBox(height: 8),
              _sectionTitle('Imagen QR'),
              _imagePicker(isQr: true, path: _card.qrImagePath),
            ],
            if (_card.type == CardType.license) ...[
              const SizedBox(height: 12),
              _sectionTitle('Foto de la licencia'),
              _imagePicker(isQr: false, path: _card.frontImagePath),
            ],
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(t, style: TextStyle(color: Colors.white.withOpacity(0.5), fontSize: 12, letterSpacing: 1, fontWeight: FontWeight.bold)),
  );

  Widget _field(String label, TextEditingController ctrl, {TextInputType? keyboardType}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: ctrl,
        keyboardType: keyboardType,
        style: const TextStyle(color: Colors.white),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
          enabledBorder: OutlineInputBorder(borderSide: BorderSide(color: Colors.white.withOpacity(0.15)), borderRadius: BorderRadius.circular(10)),
          focusedBorder: OutlineInputBorder(borderSide: const BorderSide(color: Color(0xFF820AD1)), borderRadius: BorderRadius.circular(10)),
          filled: true,
          fillColor: Colors.white.withOpacity(0.05),
        ),
      ),
    );
  }

  Widget _modeChip(String label, DisplayMode mode, IconData icon) {
    final sel = _card.displayMode == mode;
    return GestureDetector(
      onTap: () => setState(() => _card.displayMode = mode),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: sel ? const Color(0xFF820AD1).withOpacity(0.2) : Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: sel ? const Color(0xFF820AD1) : Colors.white.withOpacity(0.1)),
        ),
        child: Row(children: [
          Icon(icon, color: sel ? const Color(0xFF820AD1) : Colors.white54, size: 18),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(color: sel ? const Color(0xFF820AD1) : Colors.white70, fontWeight: sel ? FontWeight.bold : FontWeight.normal)),
        ]),
      ),
    );
  }

  Widget _imagePicker({required bool isQr, String? path}) {
    return GestureDetector(
      onTap: () => _pickImage(isQr),
      child: Container(
        height: 120, width: double.infinity,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.white.withOpacity(0.15), style: BorderStyle.solid),
        ),
        child: path != null
            ? ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.file(File(path), fit: BoxFit.contain))
            : Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(isQr ? Icons.qr_code_scanner : Icons.add_photo_alternate_outlined, color: Colors.white38, size: 36),
                const SizedBox(height: 8),
                Text(isQr ? 'Toca para agregar QR' : 'Toca para agregar foto', style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 13)),
              ]),
      ),
    );
  }
}