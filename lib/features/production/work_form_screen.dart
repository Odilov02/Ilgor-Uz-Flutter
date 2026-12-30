import 'package:material_ui/material_ui.dart';

import '../../core/context_ext.dart';
import '../../core/format.dart';
import '../../data/api.dart';
import '../../models/catalog.dart';
import '../../models/enums.dart';
import '../../models/staff.dart';
import '../../widgets/async_view.dart';
import '../../widgets/common.dart';
import '../../widgets/form_fields.dart';

typedef _FormData = ({List<Employee> employees, List<Product> products});

/// Ish yozish: hodim mahsulot tayyorladi (ishbay) yoki kunbay / oylik ishladi.
class WorkFormScreen extends StatefulWidget {
  const WorkFormScreen({super.key});

  @override
  State<WorkFormScreen> createState() => _WorkFormScreenState();
}

class _WorkFormScreenState extends State<WorkFormScreen> {
  final _quantity = TextEditingController(text: '1');
  final _rate = TextEditingController();
  final _title = TextEditingController();
  DateTime _date = today;
  Employee? _employee;
  Product? _product;

  @override
  void dispose() {
    _quantity.dispose();
    _rate.dispose();
    _title.dispose();
    super.dispose();
  }

  Future<_FormData> _load() async {
    final (employees, products) = await (StaffApi(context.api).employees(), CatalogApi(context.api).products()).wait;
    return (
      employees: employees.where((employee) => employee.isActive).toList(),
      products: products.where((product) => product.isActive).toList(),
    );
  }

  /// Stavkani taklif qiladi: mahsulot tanlangan bo'lsa — uning ish haqi, aks holda hodimning kunlik / oylik stavkasi.
  void _suggestRate() {
    final rate = _product?.workRate ?? (_employee?.payType == PayType.piece ? 0 : _employee?.payRate ?? 0);
    _rate.text = rate > 0 ? rate.round().toString() : '';
  }

  double get _amount => (parseNumber(_quantity.text) ?? 0) * (parseNumber(_rate.text) ?? 0);

  Future<bool> _save() => runAction(
        context,
        () => StaffApi(context.api).createWork(_date, [
          WorkLine(
            employeeId: _employee!.id,
            productId: _product?.id,
            title: _title.text.trim(),
            quantity: parseNumber(_quantity.text)!,
            rate: parseNumber(_rate.text) ?? 0,
          ),
        ]),
        success: 'Ish saqlandi',
      );

  @override
  Widget build(BuildContext context) => AsyncView<_FormData>(
        load: _load,
        builder: (context, data) => FormScaffold(
          title: 'Ish yozish',
          onSave: _save,
          children: [
            DateField(value: _date, onChanged: (date) => setState(() => _date = date)),
            PickerField<Employee>(
              label: 'Hodim',
              items: data.employees,
              value: _employee,
              labelOf: (employee) => '${employee.name} (${employee.payType.label})',
              onChanged: (employee) => setState(() {
                _employee = employee;
                _suggestRate();
              }),
            ),
            PickerField<Product?>(
              label: 'Mahsulot',
              items: [null, ...data.products],
              value: _product,
              required: false,
              labelOf: (product) => product?.name ?? '— mahsulotsiz (kunbay / oylik ish) —',
              onChanged: (product) => setState(() {
                _product = product;
                _suggestRate();
              }),
            ),
            NumberField(
              controller: _quantity,
              label: _product == null ? 'Miqdor (kun)' : 'Miqdor (${_product!.unitName})',
              onChanged: (_) => setState(() {}),
            ),
            NumberField(
              controller: _rate,
              label: 'Stavka',
              suffix: "so'm",
              allowZero: true,
              onChanged: (_) => setState(() {}),
            ),
            if (_product == null)
              TextFormField(controller: _title, decoration: const InputDecoration(labelText: 'Ish nomi (ixtiyoriy)')),
            Text(
              'Hisoblanadi: ${formatMoney(_amount)}',
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      );
}
