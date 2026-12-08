import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../configs/app_constants.dart';
import '../configs/formatters.dart';
import '../controllers/auth_controller.dart';
import '../controllers/cart_controller.dart';
import '../controllers/order_controller.dart';
import 'payment_view.dart';
import 'widgets/county_picker.dart';
import 'widgets/guests_picker.dart';

class CheckoutView extends StatefulWidget {
  const CheckoutView({super.key});

  @override
  State<CheckoutView> createState() => _CheckoutViewState();
}

class _CheckoutViewState extends State<CheckoutView> {
  final _formKey = GlobalKey<FormState>();
  final _dateCtrl = TextEditingController();
  final _venueCtrl = TextEditingController();
  final _countyCtrl = TextEditingController();
  DateTime? _date;
  String? _county;
  bool _submitting = false;

  double get _transport {
    if (_county == null || _county == AppConstants.homeCounty) return 0;
    return AppConstants.transportFee;
  }

  @override
  void dispose() {
    _dateCtrl.dispose();
    _venueCtrl.dispose();
    _countyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final tomorrow = DateTime(
      now.year,
      now.month,
      now.day,
    ).add(const Duration(days: 1));
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? tomorrow,
      firstDate: tomorrow,
      lastDate: tomorrow.add(const Duration(days: 730)),
      helpText: 'Select event date',
    );
    if (picked != null) {
      setState(() {
        _date = picked;
        _dateCtrl.text = formatDate(picked);
      });
    }
  }

  Future<void> _pickCounty() async {
    final picked = await showCountyPicker(context, _county);
    if (picked != null) {
      setState(() {
        _county = picked;
        _countyCtrl.text = picked;
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final user = context.read<AuthController>().user;
    if (user == null) return;

    final cart = context.read<CartController>();
    final items = cart.orderItems;
    final guests = cart.guests;
    final total = cart.total + _transport;

    setState(() => _submitting = true);
    final orders = context.read<OrderController>();
    final error = await orders.placeOrder(
      userId: user.id,
      eventDate: toApiDate(_date!),
      venue: _venueCtrl.text.trim(),
      county: _county!,
      guests: guests,
      items: items,
    );
    if (!mounted) return;
    setState(() => _submitting = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final orderId = orders.lastOrderId;
    if (orderId == null) return;
    cart.clear();

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => PaymentView(orderId: orderId, total: total),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartController>();
    final grandTotal = cart.total + _transport;

    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Event details',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _dateCtrl,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Event date',
                  prefixIcon: Icon(Icons.event_outlined),
                  suffixIcon: Icon(Icons.arrow_drop_down),
                ),
                validator: (_) =>
                    _date == null ? 'Choose the event date' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _countyCtrl,
                readOnly: true,
                onTap: _pickCounty,
                decoration: InputDecoration(
                  labelText: 'County',
                  helperText:
                      'Free in ${AppConstants.homeCounty}. ${formatKes(AppConstants.transportFee)} transport anywhere else.',
                  prefixIcon: const Icon(Icons.map_outlined),
                  suffixIcon: const Icon(Icons.arrow_drop_down),
                ),
                validator: (_) =>
                    _county == null ? 'Choose the event county' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _venueCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Venue',
                  hintText: 'e.g. Karen Country Club',
                  prefixIcon: Icon(Icons.location_on_outlined),
                ),
                validator: (v) {
                  if ((v?.trim().length ?? 0) < 3) {
                    return 'Enter the event venue';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              const Text(
                'Number of guests',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              GuestsPicker(
                value: cart.guests,
                min: cart.minGuests,
                onChanged: (v) => context.read<CartController>().setGuests(v),
              ),
              const SizedBox(height: 28),
              const Text(
                'Order summary',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    for (final line in cart.lines)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    line.dish.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    line.dish.isCake
                                        ? line.optionsLabel
                                        : '${formatKes(line.unitPrice)} / plate'
                                              '${line.addons.isEmpty ? '' : ' (+ ${line.addons.join(', ')})'}',
                                    style: const TextStyle(
                                      color: AppColors.grey,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              formatKes(line.costFor(cart.guests)),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    const Divider(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          _county == null
                              ? 'Transport'
                              : 'Transport ($_county)',
                          style: const TextStyle(color: AppColors.grey),
                        ),
                        Text(
                          _county == null
                              ? 'Pick a county'
                              : (_transport == 0
                                    ? 'Free'
                                    : formatKes(_transport)),
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          formatKes(grandTotal),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppColors.orange,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'You will pay with M-Pesa on the next screen.',
                style: TextStyle(color: AppColors.grey, fontSize: 13),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: ElevatedButton(
            onPressed: (_submitting || cart.isEmpty) ? null : _submit,
            child: _submitting
                ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : Text('Place Order  -  ${formatKes(grandTotal)}'),
          ),
        ),
      ),
    );
  }
}
