import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import 'home_screen.dart';

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});
  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  final _pinController = TextEditingController();
  String _enteredPin = '';
  String _errorMsg = '';
  bool _showPinSetup = false;
  String _newPin = '';

  @override
  void initState() {
    super.initState();
    _tryBiometrics();
  }

  Future<void> _tryBiometrics() async {
    final canUse = await AuthService.canUseBiometrics();
    if (!canUse) return;
    final hasPin = await AuthService.hasPin();
    if (!hasPin) {
      setState(() => _showPinSetup = true);
      return;
    }
    final authenticated = await AuthService.authenticateWithBiometrics();
    if (authenticated && mounted) _goHome();
  }

  void _goHome() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _onPinTap(String digit) {
    if (_enteredPin.length >= 6) return;
    setState(() => _enteredPin += digit);
    if (_enteredPin.length == 6) _checkPin();
  }

  void _onDelete() {
    if (_enteredPin.isEmpty) return;
    setState(() => _enteredPin = _enteredPin.substring(0, _enteredPin.length - 1));
  }

  Future<void> _checkPin() async {
    if (_showPinSetup) {
      if (_newPin.isEmpty) {
        setState(() { _newPin = _enteredPin; _enteredPin = ''; _errorMsg = 'Confirma tu PIN'; });
      } else if (_newPin == _enteredPin) {
        await AuthService.savePin(_newPin);
        _goHome();
      } else {
        setState(() { _enteredPin = ''; _newPin = ''; _errorMsg = 'Los PINs no coinciden. Intenta de nuevo'; });
      }
      return;
    }
    final ok = await AuthService.verifyPin(_enteredPin);
    if (ok) {
      _goHome();
    } else {
      setState(() { _enteredPin = ''; _errorMsg = 'PIN incorrecto'; });
    }
  }

  Widget _buildDots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(6, (i) => AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        width: 14, height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i < _enteredPin.length
              ? Colors.white
              : Colors.white.withOpacity(0.3),
        ),
      )),
    );
  }

  Widget _buildKey(String label, {VoidCallback? onTap, bool isDelete = false}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 70, height: 70,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withOpacity(isDelete ? 0.05 : 0.15),
        ),
        child: Center(
          child: isDelete
              ? const Icon(Icons.backspace_outlined, color: Colors.white, size: 22)
              : Text(label, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w400)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1a1a2e), Color(0xFF16213e), Color(0xFF0f3460)],
          ),
        ),
        child: SafeArea(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.account_balance_wallet_rounded, size: 64, color: Colors.white),
              const SizedBox(height: 12),
              const Text('Mi Billetera', style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(
                _showPinSetup
                    ? (_newPin.isEmpty ? 'Crea tu PIN de 6 dígitos' : 'Confirma tu PIN')
                    : 'Ingresa tu PIN',
                style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 14),
              ),
              const SizedBox(height: 40),
              _buildDots(),
              if (_errorMsg.isNotEmpty) ...[
                const SizedBox(height: 16),
                Text(_errorMsg, style: const TextStyle(color: Color(0xFFe94560), fontSize: 13)),
              ],
              const SizedBox(height: 40),
              for (var row in [['1','2','3'],['4','5','6'],['7','8','9']])
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: row.map((d) => Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildKey(d, onTap: () => _onPinTap(d)),
                    )).toList(),
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildKey('', onTap: _tryBiometrics,
                      isDelete: false,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildKey('0', onTap: () => _onPinTap('0')),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _buildKey('', onTap: _onDelete, isDelete: true),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              TextButton.icon(
                onPressed: _tryBiometrics,
                icon: const Icon(Icons.fingerprint, color: Colors.white70, size: 28),
                label: const Text('Usar huella', style: TextStyle(color: Colors.white70)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}