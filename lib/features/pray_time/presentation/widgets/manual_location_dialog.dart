import 'package:material_ui/material_ui.dart';
import 'package:geocoding/geocoding.dart';

class ManualLocationSelection {
  const ManualLocationSelection(this.latitude, this.longitude, this.city);
  final double latitude;
  final double longitude;
  final String city;
}

class ManualLocationDialog extends StatefulWidget {
  const ManualLocationDialog({super.key});

  @override
  State<ManualLocationDialog> createState() => _ManualLocationDialogState();
}

class _ManualLocationDialogState extends State<ManualLocationDialog> {
  final _form = GlobalKey<FormState>();
  final _city = TextEditingController();
  final _latitude = TextEditingController();
  final _longitude = TextEditingController();
  bool _searching = false;
  String? _error;

  @override
  void dispose() {
    _city.dispose();
    _latitude.dispose();
    _longitude.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    if (_city.text.trim().isEmpty) {
      setState(() => _error = 'أدخل اسم المدينة والدولة للبحث.');
      return;
    }
    setState(() {
      _searching = true;
      _error = null;
    });
    try {
      final locations = await locationFromAddress(
        _city.text.trim(),
      ).timeout(const Duration(seconds: 10));
      if (!mounted) return;
      if (locations.isEmpty) throw StateError('No matching city');
      // Show the coordinates for review before the user confirms the city.
      _latitude.text = locations.first.latitude.toString();
      _longitude.text = locations.first.longitude.toString();
    } catch (_) {
      if (mounted) {
        setState(
          () => _error =
              'تعذر البحث عن المدينة. تحقق من الاتصال أو أدخل الإحداثيات دون إنترنت.',
        );
      }
    } finally {
      if (mounted) {
        setState(() => _searching = false);
      }
    }
  }

  String? _validate(String? value, double limit) {
    final number = double.tryParse((value ?? '').trim().replaceAll(',', '.'));
    return number == null || !number.isFinite || number.abs() > limit
        ? 'أدخل رقمًا بين -$limit و$limit'
        : null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('تحديد المدينة يدويًا'),
      content: SingleChildScrollView(
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'ابحث باسم المدينة والدولة، أو أدخل إحداثياتها دون إنترنت. راجع الإحداثيات قبل الحفظ.',
              ),
              TextFormField(
                controller: _city,
                enabled: !_searching,
                decoration: const InputDecoration(labelText: 'المدينة والدولة'),
              ),
              TextButton.icon(
                onPressed: _searching ? null : _search,
                icon: const Icon(Icons.search),
                label: Text(_searching ? 'جاري البحث...' : 'البحث عن المدينة'),
              ),
              TextFormField(
                controller: _latitude,
                enabled: !_searching,
                textDirection: TextDirection.ltr,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'خط العرض'),
                validator: (value) => _validate(value, 90),
              ),
              TextFormField(
                controller: _longitude,
                enabled: !_searching,
                textDirection: TextDirection.ltr,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                  signed: true,
                ),
                decoration: const InputDecoration(labelText: 'خط الطول'),
                validator: (value) => _validate(value, 180),
              ),
              if (_error != null)
                Text(
                  _error!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('إلغاء'),
        ),
        FilledButton(
          onPressed: _searching
              ? null
              : () {
                  if (!_form.currentState!.validate()) return;
                  Navigator.pop(
                    context,
                    ManualLocationSelection(
                      double.parse(_latitude.text.trim().replaceAll(',', '.')),
                      double.parse(_longitude.text.trim().replaceAll(',', '.')),
                      _city.text.trim().isEmpty
                          ? 'موقع يدوي'
                          : _city.text.trim(),
                    ),
                  );
                },
          child: const Text('حفظ الموقع'),
        ),
      ],
    );
  }
}
