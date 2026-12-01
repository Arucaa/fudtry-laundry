import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/format.dart';
import '../../core/routes.dart';
import '../../core/theme.dart';
import '../../data/app_state.dart';
import '../../widgets/app_text_field.dart';
import '../../widgets/blue_notice.dart';
import '../../widgets/choice_group.dart';
import '../../widgets/picker_field.dart';
import '../../widgets/pill_option.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/quantity_stepper.dart';
import '../../widgets/sub_scaffold.dart';
import 'antar_jemput_banner.dart';
import 'price_estimate_row.dart';

class CreateOrderScreen extends StatefulWidget {
  const CreateOrderScreen({super.key});

  @override
  State<CreateOrderScreen> createState() => _CreateOrderScreenState();
}

class _CreateOrderScreenState extends State<CreateOrderScreen> {
  final _form = GlobalKey<FormState>();
  final _address = TextEditingController();
  final _weight = TextEditingController(text: '1');
  final _note = TextEditingController();

  int _service = 0;
  bool _express = false;
  String _separation = 'Digabung Semua';
  int _koli = 1;
  DateTime? _date;
  TimeOfDay? _time;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    _ready = true;
    final s = context.read<AppState>();
    _address.text = s.user?.address ?? '';
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is String) {
      final i = s.services.indexWhere((e) => e.name == arg);
      if (i >= 0) _service = i;
    }
  }

  @override
  void dispose() {
    _address.dispose();
    _weight.dispose();
    _note.dispose();
    super.dispose();
  }

  double get _qty => double.tryParse(_weight.text.trim().replaceAll(',', '.')) ?? 0;

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final d = await showDatePicker(
      context: context,
      initialDate: _date ?? now,
      firstDate: now,
      lastDate: now.add(const Duration(days: 60)),
    );
    if (d != null && mounted) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (t != null && mounted) setState(() => _time = t);
  }

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_date == null || _time == null) {
      _snack('Pilih tanggal dan jam jemput');
      return;
    }
    final pickup = DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);
    if (!pickup.isAfter(DateTime.now())) {
      _snack('Jadwal jemput harus setelah waktu sekarang');
      return;
    }
    final s = context.read<AppState>();
    final (order, err) = await s.createOrder(
      service: s.services[_service],
      express: _express,
      pemisahan: _separation == 'Pisahkan Warna' ? 'pisahkan_warna' : 'digabung',
      koli: _koli,
      qty: _qty,
      address: _address.text.trim(),
      pickup: pickup,
      note: _note.text.trim(),
    );
    if (!mounted) return;
    if (order == null) {
      _snack(err ?? 'Gagal membuat pesanan');
      return;
    }
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.orderStatus,
      ModalRoute.withName(AppRoutes.shell),
      arguments: order.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final services = state.services;

    if (services.isEmpty) {
      return SubScaffold(
        title: 'Buat Pesanan',
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Daftar layanan belum dimuat.',
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: state.refresh,
                child: const Text('Muat ulang'),
              ),
            ],
          ),
        ),
      );
    }
    if (_service >= services.length) _service = 0;
    final svc = services[_service];
    final unitPrice = _express ? svc.expressPrice : svc.regulerPrice;
    final estimate = (unitPrice * _qty).round();
    final isKg = svc.unit == 'kg';

    return SubScaffold(
      title: 'Buat Pesanan',
      child: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const AntarJemputBanner(),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Alamat Penjemputan',
              controller: _address,
              maxLines: 3,
              fillColor: Colors.white,
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Wajib diisi' : null,
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: PickerField(
                    label: 'Tanggal Jemput',
                    hint: 'Pilih tanggal',
                    icon: Icons.calendar_today_outlined,
                    value: _date == null ? null : dateText(_date!),
                    onTap: _pickDate,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: PickerField(
                    label: 'Jam Jemput',
                    hint: 'Pilih jam',
                    icon: Icons.access_time,
                    value: _time == null ? null : timeText(_time!.hour, _time!.minute),
                    onTap: _pickTime,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ChoiceGroup(
              label: 'Layanan',
              children: [
                for (var i = 0; i < services.length; i++)
                  PillOption(
                    label: services[i].name,
                    selected: _service == i,
                    onTap: () => setState(() => _service = i),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            ChoiceGroup(
              label: 'Kecepatan Layanan',
              children: [
                PillOption(
                  label: 'Reguler',
                  sub: '1-3 Hari',
                  selected: !_express,
                  onTap: () => setState(() => _express = false),
                ),
                PillOption(
                  label: 'Express',
                  sub: '6-24 Jam',
                  selected: _express,
                  onTap: () => setState(() => _express = true),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ChoiceGroup(
              label: 'Pemisahan Cucian',
              children: [
                PillOption(
                  label: 'Digabung Semua',
                  selected: _separation == 'Digabung Semua',
                  onTap: () => setState(() => _separation = 'Digabung Semua'),
                ),
                PillOption(
                  label: 'Pisahkan Warna',
                  sub: 'Putih dan Berwarna',
                  selected: _separation == 'Pisahkan Warna',
                  onTap: () => setState(() => _separation = 'Pisahkan Warna'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Jumlah Koli',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text,
                        ),
                      ),
                      const SizedBox(height: 6),
                      QuantityStepper(
                        value: _koli,
                        onChanged: (v) => setState(() => _koli = v),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: AppTextField(
                    label: isKg ? 'Perkiraan Berat' : 'Perkiraan Jumlah',
                    controller: _weight,
                    fillColor: Colors.white,
                    suffixText: svc.unit,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => _qty <= 0 ? 'Isi angka > 0' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            PriceEstimateRow(price: estimate),
            const SizedBox(height: 16),
            AppTextField(
              label: 'Catatan',
              optional: true,
              controller: _note,
              hint: 'Instruksi khusus untuk kurir',
              maxLines: 3,
              fillColor: Colors.white,
            ),
            const SizedBox(height: 16),
            const BlueNotice(text: 'Harga dihitung setelah ditimbang'),
            const SizedBox(height: 16),
            PrimaryButton(
              label: 'Pesan Jemput',
              icon: Icons.local_shipping_outlined,
              pink: true,
              onPressed: _submit,
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
