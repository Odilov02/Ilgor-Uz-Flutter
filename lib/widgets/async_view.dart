import 'package:material_ui/material_ui.dart';

import '../core/api_exception.dart';
import 'common.dart';

/// Ma'lumotni yuklaydi va uch holatni ko'rsatadi: yuklanmoqda, xatolik (qayta urinish bilan), tayyor.
///
/// Tayyor holatda tarkib pastga tortib yangilanadi. Tashqaridan yangilash uchun
/// `GlobalKey<AsyncViewState>` orqali [AsyncViewState.reload] chaqiriladi.
class AsyncView<T> extends StatefulWidget {
  const AsyncView({super.key, required this.load, required this.builder, this.refreshable = true, this.refreshOn});

  final Future<T> Function() load;

  /// Aylantiriladigan (scrollable) vidjet qaytarishi kerak — pastga tortib yangilash shunga tayanadi.
  final Widget Function(BuildContext context, T data) builder;

  /// Pastga tortib yangilash. Kiritish oynalarida o'chiriladi: yangilansa, tanlangan qiymatlar yo'qoladi.
  final bool refreshable;

  /// Shu xabar berganda ma'lumot qayta yuklanadi (masalan, boshqa ekranda biror narsa saqlanganda).
  final Listenable? refreshOn;

  @override
  State<AsyncView<T>> createState() => AsyncViewState<T>();
}

class AsyncViewState<T> extends State<AsyncView<T>> {
  T? _data;
  Object? _error;
  bool _loading = true;

  /// Har bir yuklashning tartib raqami: eskirgan javob yangisining ustiga yozilmasligi uchun.
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    widget.refreshOn?.addListener(reload);
    reload();
  }

  @override
  void didUpdateWidget(AsyncView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshOn != widget.refreshOn) {
      oldWidget.refreshOn?.removeListener(reload);
      widget.refreshOn?.addListener(reload);
    }
  }

  @override
  void dispose() {
    widget.refreshOn?.removeListener(reload);
    super.dispose();
  }

  /// Ma'lumotni qayta yuklaydi. [reset] — eski ma'lumot o'rniga yuklanish belgisi ko'rsatiladi
  /// (so'rov shartlari o'zgarganda, masalan filtr almashganda).
  Future<void> reload({bool reset = false}) async {
    final generation = ++_generation;
    if (reset && mounted) {
      setState(() {
        _data = null;
        _loading = true;
      });
    }
    try {
      final data = await widget.load();
      if (!mounted || generation != _generation) return;
      setState(() {
        _data = data;
        _error = null;
        _loading = false;
      });
    } catch (error) {
      // Exception'dan tashqari xatolar ham (masalan, kutilmagan javob shakli) ekranda ko'rinishi kerak
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
      });
      // eski ma'lumot ekranda qoladi — u yangilanmaganini aytish kerak
      if (_data != null) showMessage(context, errorText(error), isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    if (data != null) {
      final content = widget.builder(context, data);
      return widget.refreshable ? RefreshIndicator(onRefresh: reload, child: content) : content;
    }

    final fallback = _loading
        ? const Center(child: CircularProgressIndicator())
        : ErrorState(message: errorText(_error!), onRetry: () => reload(reset: true));
    // Butun ekran o'rnida turgan bo'lsa (ichidagi Scaffold hali chizilmagan), orqaga qaytish tugmasi bo'lsin
    return Scaffold.maybeOf(context) != null ? fallback : Scaffold(appBar: AppBar(), body: fallback);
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
          OutlinedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Qayta urinish')),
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
