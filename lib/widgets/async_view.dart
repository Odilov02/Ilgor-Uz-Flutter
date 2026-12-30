import 'package:material_ui/material_ui.dart';

import '../core/api_exception.dart';

/// Ma'lumotni yuklaydi va uch holatni ko'rsatadi: yuklanmoqda, xatolik (qayta urinish bilan), tayyor.
///
/// Tayyor holatda tarkib pastga tortib yangilanadi. Tashqaridan yangilash uchun
/// `GlobalKey<AsyncViewState>` orqali [AsyncViewState.reload] chaqiriladi.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder});

  final Future<T> Function() load;

  /// Aylantiriladigan (scrollable) vidjet qaytarishi kerak — pastga tortib yangilash shunga tayanadi.
  final Widget Function(BuildContext context, T data) builder;

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
        _loading = false;
      });
    } on Exception catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error;
        _loading = false;
      });
    }
  }

  void _retry() {
    setState(() => _loading = true);
    reload();
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      return RefreshIndicator(onRefresh: reload, child: widget.builder(context, data));
    }
    // Material — bu vidjet butun ekran o'rnida (Scaffold'siz) turgan holat uchun
    return Material(
      child: SafeArea(
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : ErrorState(message: errorText(_error!), onRetry: _retry),
      ),
    );
  }
}

class ErrorState extends StatelessWidget {
  const ErrorState({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.cloud_off_outlined, size: 48, color: Theme.of(context).colorScheme.outline),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Qayta urinish'),
              ),
            ],
          ),
        ),
      );
}

/// Bo'sh ro'yxat. Pastga tortib yangilash ishlashi uchun aylantiriladigan qilib chizilgan.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
        builder: (context, constraints) => SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: SizedBox(
            height: constraints.maxHeight,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 48, color: Theme.of(context).colorScheme.outline),
                const SizedBox(height: 12),
                Text(text, style: TextStyle(color: Theme.of(context).colorScheme.outline)),
              ],
            ),
          ),
        ),
      );
}
