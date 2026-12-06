import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../services/data_bus.dart';
import '../theme.dart';
import '../utils.dart';

// ------------------------------------------------------------------ Dasar
class AppLogo extends StatelessWidget {
  final double size;
  const AppLogo({super.key, this.size = 80});

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/images/logo.png', height: size, fit: BoxFit.contain);
}

void snack(BuildContext context, String msg, {bool error = false}) {
  final m = ScaffoldMessenger.maybeOf(context);
  if (m == null) return;
  m.hideCurrentSnackBar();
  m.showSnackBar(SnackBar(
    content: Text(msg),
    backgroundColor: error ? AppColors.red : AppColors.navy,
    behavior: SnackBarBehavior.floating,
  ));
}

Future<bool> confirmDialog(BuildContext context,
    {required String title, required String message, String yes = 'Ya', bool danger = false}) async {
  final r = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Batal')),
        TextButton(
          onPressed: () => Navigator.pop(ctx, true),
          child: Text(yes, style: TextStyle(color: danger ? AppColors.red : AppColors.blue)),
        ),
      ],
    ),
  );
  return r ?? false;
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  final Color? color;
  const PrimaryButton(
      {super.key,
      required this.label,
      required this.onPressed,
      this.loading = false,
      this.icon,
      this.color});

  @override
  Widget build(BuildContext context) {
    final child = loading
        ? const SizedBox(
            height: 22,
            width: 22,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
        : Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 18), const SizedBox(width: 8)],
            Text(label),
          ]);
    return ElevatedButton(
      onPressed: loading ? null : onPressed,
      style: color == null ? null : ElevatedButton.styleFrom(backgroundColor: color),
      child: child,
    );
  }
}

class AppTextField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final IconData? icon;
  final bool obscure;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool enabled;
  final TextInputAction? action;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool autofocus;
  const AppTextField({
    super.key,
    required this.controller,
    required this.hint,
    this.icon,
    this.obscure = false,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.enabled = true,
    this.action,
    this.onChanged,
    this.onSubmitted,
    this.autofocus = false,
  });

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _hidden,
      keyboardType: widget.keyboardType,
      validator: widget.validator,
      maxLines: widget.obscure ? 1 : widget.maxLines,
      enabled: widget.enabled,
      textInputAction: widget.action,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      autofocus: widget.autofocus,
      decoration: InputDecoration(
        hintText: widget.hint,
        prefixIcon: widget.icon == null ? null : Icon(widget.icon, color: AppColors.navy, size: 20),
        suffixIcon: widget.obscure
            ? IconButton(
                icon: Icon(_hidden ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                    size: 20, color: AppColors.muted),
                onPressed: () => setState(() => _hidden = !_hidden),
              )
            : null,
      ),
    );
  }
}

/// Label tebal kecil di atas isian, seperti pada desain formulir.
class Labeled extends StatelessWidget {
  final String label;
  final Widget child;
  const Labeled({super.key, required this.label, required this.child});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 6, left: 2),
            child: Text(label,
                style: const TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
          ),
          child,
        ]),
      );
}

/// Menampilkan daftar pilihan di bottom sheet (opsional dengan pencarian).
Future<T?> showPickerSheet<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T) labelOf,
  bool searchable = false,
  String Function(T)? subtitleOf,
}) {
  var query = '';
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) {
      return StatefulBuilder(builder: (ctx, setSt) {
        final filtered = options
            .where((o) => labelOf(o).toLowerCase().contains(query.toLowerCase()))
            .toList();
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.6,
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(title,
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800))),
              ),
              if (searchable)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: TextField(
                    decoration: const InputDecoration(
                        hintText: 'Cari...', prefixIcon: Icon(Icons.search)),
                    onChanged: (v) => setSt(() => query = v),
                  ),
                ),
              Expanded(
                child: filtered.isEmpty
                    ? const Center(child: Text('Tidak ada pilihan'))
                    : ListView.builder(
                        itemCount: filtered.length,
                        itemBuilder: (_, i) => ListTile(
                          title: Text(labelOf(filtered[i])),
                          subtitle: subtitleOf == null ? null : Text(subtitleOf(filtered[i])),
                          onTap: () => Navigator.pop(ctx, filtered[i]),
                        ),
                      ),
              ),
            ]),
          ),
        );
      });
    },
  );
}

class PickerField<T> extends StatelessWidget {
  final String hint;
  final T? value;
  final List<T> options;
  final String Function(T) labelOf;
  final String Function(T)? subtitleOf;
  final ValueChanged<T> onChanged;
  final String title;
  final bool searchable;
  final IconData? icon;
  const PickerField({
    super.key,
    required this.hint,
    required this.value,
    required this.options,
    required this.labelOf,
    required this.onChanged,
    required this.title,
    this.searchable = false,
    this.subtitleOf,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final r = await showPickerSheet<T>(context,
            title: title,
            options: options,
            labelOf: labelOf,
            searchable: searchable,
            subtitleOf: subtitleOf);
        if (r != null) onChanged(r);
      },
      child: InputDecorator(
        decoration: InputDecoration(
          prefixIcon: icon == null ? null : Icon(icon, color: AppColors.navy, size: 20),
          suffixIcon: const Icon(Icons.keyboard_arrow_down, color: AppColors.muted),
        ),
        child: Text(
          value == null ? hint : labelOf(value as T),
          style: TextStyle(
              fontSize: 14, color: value == null ? AppColors.muted : AppColors.text),
        ),
      ),
    );
  }
}

class DateField extends StatelessWidget {
  final DateTime value;
  final ValueChanged<DateTime> onChanged;
  const DateField({super.key, required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: () async {
        final d = await showDatePicker(
          context: context,
          initialDate: value,
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (d != null) onChanged(d);
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          prefixIcon: Icon(Icons.calendar_today_outlined, color: AppColors.navy, size: 20),
        ),
        child: Text(fmtDate(value), style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}

// ------------------------------------------------------------ Tampilan data
class ConditionBadge extends StatelessWidget {
  final String kondisi;
  const ConditionBadge(this.kondisi, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = AppColors.kondisi(kondisi);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
          color: c.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(20)),
      child: Text(kondisi,
          style: TextStyle(color: c, fontSize: 12, fontWeight: FontWeight.w700)),
    );
  }
}

class StatTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final int value;
  final String label;
  const StatTile(
      {super.key,
      required this.icon,
      required this.color,
      required this.value,
      required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.06),
              blurRadius: 10,
              offset: const Offset(0, 3))
        ],
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
              color: color.withValues(alpha: 0.14), shape: BoxShape.circle),
          child: Icon(icon, color: color, size: 22),
        ),
        const SizedBox(height: 6),
        Text(label,
            style: const TextStyle(fontSize: 11, color: AppColors.muted),
            textAlign: TextAlign.center),
        Text('$value',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: color)),
      ]),
    );
  }
}

class ThumbImage extends StatelessWidget {
  final String? url;
  final double size;
  const ThumbImage({super.key, this.url, this.size = 52});

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
          color: AppColors.lightBlue.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(10)),
      child: const Icon(Icons.science_outlined, color: AppColors.blue),
    );
    if (url == null || url!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: Image.network(url!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => placeholder),
    );
  }
}

class DonutChart extends StatelessWidget {
  final int baik;
  final int rusak;
  final int perbaikan;
  final double size;
  final double stroke;
  const DonutChart(
      {super.key,
      required this.baik,
      required this.rusak,
      required this.perbaikan,
      this.size = 150,
      this.stroke = 18});

  @override
  Widget build(BuildContext context) {
    final total = baik + rusak + perbaikan;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(alignment: Alignment.center, children: [
        CustomPaint(
          size: Size(size, size),
          painter: DonutPainter(
              values: [baik.toDouble(), rusak.toDouble(), perbaikan.toDouble()],
              colors: const [AppColors.green, AppColors.red, AppColors.orange],
              stroke: stroke),
        ),
        Column(mainAxisSize: MainAxisSize.min, children: [
          Text('$total',
              style: const TextStyle(
                  fontSize: 28, fontWeight: FontWeight.w800, color: AppColors.text)),
          const Text('Total Barang', style: TextStyle(fontSize: 11, color: AppColors.muted)),
        ]),
      ]),
    );
  }
}

class DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  final double stroke;
  DonutPainter({required this.values, required this.colors, required this.stroke});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(stroke / 2, stroke / 2, size.width - stroke, size.height - stroke);
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) {
      paint.color = AppColors.border;
      canvas.drawArc(rect, 0, math.pi * 2, false, paint);
      return;
    }
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      if (values[i] <= 0) continue;
      final sweep = values[i] / total * math.pi * 2;
      paint.color = colors[i];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant DonutPainter old) =>
      old.values.toString() != values.toString();
}

class LegendRow extends StatelessWidget {
  final Color color;
  final String label;
  final int value;
  const LegendRow({super.key, required this.color, required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(children: [
          Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: const TextStyle(fontSize: 13))),
          Text('$value', style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700)),
        ]),
      );
}

class SectionCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const SectionCard({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  @override
  Widget build(BuildContext context) => Container(
        width: double.infinity,
        padding: padding,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.06),
                blurRadius: 10,
                offset: const Offset(0, 3))
          ],
        ),
        child: child,
      );
}

class EmptyView extends StatelessWidget {
  final String message;
  final IconData icon;
  const EmptyView(this.message, {super.key, this.icon = Icons.inbox_outlined});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Icon(icon, size: 56, color: AppColors.lightBlue),
            const SizedBox(height: 12),
            Text(message,
                textAlign: TextAlign.center, style: const TextStyle(color: AppColors.muted)),
          ]),
        ),
      );
}

class ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;
  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off_outlined, size: 56, color: AppColors.red),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Coba Lagi'),
              style: OutlinedButton.styleFrom(minimumSize: const Size(160, 44)),
            ),
          ]),
        ),
      );
}

/// Memuat data async, menampilkan loading/error, dan otomatis memuat ulang
/// ketika [DataBus] memberi sinyal bahwa data berubah.
class FutureView<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;
  const FutureView({super.key, required this.load, required this.builder});

  @override
  State<FutureView<T>> createState() => _FutureViewState<T>();
}

class _FutureViewState<T> extends State<FutureView<T>> {
  late Future<T> _future;
  T? _last;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
    DataBus.instance.addListener(_onBus);
  }

  @override
  void dispose() {
    DataBus.instance.removeListener(_onBus);
    super.dispose();
  }

  void _onBus() {
    if (mounted) _reload();
  }

  Future<void> _reload() async {
    final f = widget.load();
    setState(() => _future = f);
    try {
      await f;
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: _future,
      builder: (ctx, snap) {
        if (snap.connectionState != ConnectionState.done) {
          // tampilkan data lama selagi memuat ulang (hindari kedipan)
          final old = _last;
          if (old != null) return widget.builder(ctx, old, _reload);
          return const Center(child: CircularProgressIndicator());
        }
        if (snap.hasError) {
          return ErrorView(message: errMsg(snap.error!), onRetry: _reload);
        }
        _last = snap.data as T;
        return widget.builder(ctx, snap.data as T, _reload);
      },
    );
  }
}
