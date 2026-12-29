import 'package:material_ui/material_ui.dart';
import '../services/isolate_service.dart';
import '../theme/app_theme.dart';

/// Experiment 5: Multithreading in Flutter using Dart Isolates (`compute`).
class Exp5MultithreadingScreen extends StatefulWidget {
  const Exp5MultithreadingScreen({super.key});

  @override
  State<Exp5MultithreadingScreen> createState() =>
      _Exp5MultithreadingScreenState();
}

class _Exp5MultithreadingScreenState extends State<Exp5MultithreadingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _rangeCtrl = TextEditingController(text: '200000');

  bool _running = false;
  PrimeComputationResult? _result;
  String? _error;
  int _uiTapCounter = 0;

  static const _presets = [50000, 200000, 500000, 1000000];

  @override
  void dispose() {
    _rangeCtrl.dispose();
    super.dispose();
  }

  void _showSnack(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError ? Icons.error_outline : Icons.check_circle_outline,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(child: Text(message)),
            ],
          ),
          backgroundColor: isError ? AppTheme.dangerText : AppTheme.mintText,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> _startComputation() async {
    if (_running) return;
    if (!_formKey.currentState!.validate()) return;

    final upperLimit = int.tryParse(_rangeCtrl.text.trim());
    if (upperLimit == null) {
      setState(() => _error = 'Please enter a valid whole number.');
      _showSnack('Invalid numeric input.', isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _running = true;
      _error = null;
      _result = null;
    });

    try {
      final result = await IsolateService.computePrimes(upperLimit);
      if (!mounted) return;
      setState(() => _result = result);
      _showSnack(
        'Found ${result.primeCount} primes in ${result.elapsedMs} ms!',
      );
    } catch (e) {
      if (!mounted) return;
      final message = e.toString().replaceFirst('Invalid argument(s): ', '');
      setState(() => _error = message);
      _showSnack(message, isError: true);
    } finally {
      if (mounted) setState(() => _running = false);
    }
  }

  void _reset() {
    if (_running) return;
    setState(() {
      _rangeCtrl.text = '200000';
      _result = null;
      _error = null;
      _uiTapCounter = 0;
    });
    _showSnack('Computation cleared.');
  }

  String _formatNumber(int value) {
    final s = value.toString();
    final buffer = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      final posFromEnd = s.length - i;
      buffer.write(s[i]);
      if (posFromEnd > 1 && posFromEnd % 3 == 1) {
        buffer.write(',');
      }
    }
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.bgPage,
      appBar: AppBar(
        title: const Text('Background Processing'),
        actions: [
          IconButton(
            tooltip: 'Reset',
            onPressed: _running ? null : _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildHeaderCard(),
          const SizedBox(height: 16),
          _buildInputCard(),
          const SizedBox(height: 16),
          _buildResponsivenessCard(),
          const SizedBox(height: 16),
          if (_running)
            _buildLoadingCard()
          else if (_error != null)
            _buildErrorCard(_error!)
          else if (_result != null)
            _buildResultCard(_result!),
        ],
      ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.primaryGradient,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.electricViolet.withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.memory_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'BACKGROUND PROCESSING',
                      style: AppTheme.displayStyle(
                        size: 27,
                        color: Colors.white,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Smooth non-blocking computations',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Runs a CPU-intensive prime number search inside a background Dart Isolate so the main UI thread stays smooth, animated, and interactive.',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Prime Number Computation Range',
              style: TextStyle(
                fontSize: 15.5,
                fontWeight: FontWeight.w800,
                color: AppTheme.deepIndigo,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Enter an upper limit between ${IsolateService.minRange} and 2,000,000.',
              style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _rangeCtrl,
              enabled: !_running,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Find primes up to *',
                hintText: 'e.g. 200000',
                prefixIcon: Icon(Icons.calculate_outlined),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a computation range';
                }
                final parsed = int.tryParse(value.trim());
                if (parsed == null) {
                  return 'Enter digits only (whole number)';
                }
                if (parsed < IsolateService.minRange) {
                  return 'Must be at least ${IsolateService.minRange}';
                }
                if (parsed > IsolateService.maxRange) {
                  return 'Maximum allowed value is 2,000,000';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preset in _presets)
                  ActionChip(
                    label: Text(_formatNumber(preset)),
                    backgroundColor: AppTheme.softLavender,
                    side: const BorderSide(color: AppTheme.borderSoft),
                    labelStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.deepIndigo,
                    ),
                    onPressed: _running
                        ? null
                        : () => setState(
                            () => _rangeCtrl.text = preset.toString(),
                          ),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _running ? null : _reset,
                    icon: const Icon(Icons.restart_alt_rounded, size: 18),
                    label: const Text('Reset'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _running ? null : _startComputation,
                    icon: _running
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded, size: 20),
                    label: Text(
                      _running ? 'Computing...' : 'Start Computation',
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResponsivenessCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.softLavender,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.touch_app_outlined,
            color: AppTheme.electricViolet,
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'UI Responsiveness Check',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.deepIndigo,
                  ),
                ),
                Text(
                  'Tap while computing to verify no freeze · Taps: $_uiTapCounter',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            ),
            onPressed: () => setState(() => _uiTapCounter++),
            child: const Text('Tap'),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: const Column(
        children: [
          CircularProgressIndicator(color: AppTheme.electricViolet),
          SizedBox(height: 14),
          Text(
            'Running in Background Isolate...',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepIndigo,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'Notice how the spinner animates and the Tap button still responds immediately.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: AppTheme.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(String message) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.dangerBg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.dangerText.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppTheme.dangerText),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Computation Error',
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.dangerText,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppTheme.dangerText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultCard(PrimeComputationResult result) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.bgSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppTheme.borderSoft),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.mintBg,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle_rounded,
                      size: 14,
                      color: AppTheme.mintText,
                    ),
                    SizedBox(width: 5),
                    Text(
                      'Completed',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.mintText,
                      ),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              Text(
                'Range: 2 – ${_formatNumber(result.upperLimit)}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textMuted,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Text(
            'Computation Result',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: AppTheme.deepIndigo,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _MetricTile(
                  label: 'Primes Found',
                  value: _formatNumber(result.primeCount),
                  icon: Icons.numbers_rounded,
                  bg: AppTheme.softLavender,
                  fg: AppTheme.electricViolet,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _MetricTile(
                  label: 'Execution Time',
                  value: '${result.elapsedMs} ms',
                  icon: Icons.timer_outlined,
                  bg: AppTheme.peachBg,
                  fg: AppTheme.peachText,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _MetricTile(
            label: 'Largest Prime Found',
            value: _formatNumber(result.largestPrime),
            icon: Icons.trending_up_rounded,
            bg: AppTheme.mintBg,
            fg: AppTheme.mintText,
          ),
          if (result.samplePrimes.isNotEmpty) ...[
            const SizedBox(height: 14),
            const Text(
              'Last 10 Prime Numbers',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppTheme.textSecondary,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final p in result.samplePrimes)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.bgPage,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: AppTheme.borderSoft),
                    ),
                    child: Text(
                      _formatNumber(p),
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.deepIndigo,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color bg;
  final Color fg;

  const _MetricTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: fg, size: 18),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: AppTheme.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
