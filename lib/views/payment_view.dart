import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../configs/app_colors.dart';
import '../configs/formatters.dart';
import '../controllers/auth_controller.dart';
import '../controllers/payment_controller.dart';

class PaymentView extends StatelessWidget {
  final int orderId;
  final double total;
  const PaymentView({super.key, required this.orderId, required this.total});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => PaymentController(),
      child: _PaymentBody(orderId: orderId, total: total),
    );
  }
}

class _PaymentBody extends StatefulWidget {
  final int orderId;
  final double total;
  const _PaymentBody({required this.orderId, required this.total});

  @override
  State<_PaymentBody> createState() => _PaymentBodyState();
}

class _PaymentBodyState extends State<_PaymentBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _phoneCtrl;

  @override
  void initState() {
    super.initState();
    final phone = context.read<AuthController>().user?.phone ?? '';
    _phoneCtrl = TextEditingController(text: phone);
  }

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _goHome() => Navigator.of(context).popUntil((r) => r.isFirst);

  void _pay() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<PaymentController>().pay(
      widget.orderId,
      _phoneCtrl.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pay = context.watch<PaymentController>();

    Widget content;
    switch (pay.phase) {
      case PaymentPhase.sending:
        content = _centered(const [
          CircularProgressIndicator(color: AppColors.orange),
          SizedBox(height: 16),
          Text('Contacting M-Pesa...'),
        ]);
        break;
      case PaymentPhase.waiting:
        content = _waiting(pay);
        break;
      case PaymentPhase.success:
        content = _success(pay);
        break;
      default:
        content = _form(pay);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Order #${widget.orderId}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 2),
                      const Text(
                        'Amount to pay',
                        style: TextStyle(color: AppColors.grey),
                      ),
                    ],
                  ),
                  Text(
                    formatKes(widget.total),
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.orange,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),
            content,
          ],
        ),
      ),
    );
  }

  Widget _centered(List<Widget> children) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 40),
    child: Column(children: children),
  );

  Widget _form(PaymentController pay) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pay with M-Pesa',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'We will send a payment prompt to this number.',
            style: TextStyle(color: AppColors.grey),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'M-Pesa phone number',
              prefixIcon: Icon(Icons.phone_android),
            ),
            validator: (v) {
              final value = v?.trim() ?? '';
              if (!RegExp(r'^(\+?254|0)[17]\d{8}$').hasMatch(value)) {
                return 'Enter a valid Kenyan number';
              }
              return null;
            },
          ),
          if (pay.message != null) ...[
            const SizedBox(height: 12),
            Text(pay.message!, style: const TextStyle(color: AppColors.error)),
          ],
          const SizedBox(height: 24),
          ElevatedButton.icon(
            icon: const Icon(Icons.payments_outlined),
            label: const Text('Pay with M-Pesa'),
            onPressed: _pay,
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: _goHome,
              child: const Text('Pay later'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _waiting(PaymentController pay) {
    return Column(
      children: [
        const Icon(Icons.phone_android, size: 64, color: AppColors.orange),
        const SizedBox(height: 12),
        const Text(
          'Check your phone',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          pay.message ?? '',
          textAlign: TextAlign.center,
          style: const TextStyle(color: AppColors.grey),
        ),
        const SizedBox(height: 20),
        const CircularProgressIndicator(color: AppColors.orange),
        const SizedBox(height: 32),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.orange.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              const Text(
                'Sandbox demo: Safaricom\'s test server does not complete '
                'payments. This button stands in for entering your PIN.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.charcoal),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(46),
                  foregroundColor: AppColors.orange,
                  side: const BorderSide(color: AppColors.orange),
                ),
                onPressed: () => context.read<PaymentController>().simulate(),
                child: const Text('Simulate payment (demo)'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => context.read<PaymentController>().cancel(),
          child: const Text('Cancel and try again'),
        ),
      ],
    );
  }

  Widget _success(PaymentController pay) {
    final receipt = pay.receipt ?? '';
    return Column(
      children: [
        const SizedBox(height: 16),
        const Icon(Icons.check_circle, size: 84, color: AppColors.success),
        const SizedBox(height: 12),
        const Text(
          'Payment received',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(
          'Order #${widget.orderId} is confirmed.',
          style: const TextStyle(color: AppColors.grey),
        ),
        if (receipt.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            'Receipt: $receipt',
            style: const TextStyle(color: AppColors.grey),
          ),
        ],
        if (receipt.startsWith('DEMO')) ...[
          const SizedBox(height: 4),
          const Text(
            '(Sandbox demo payment)',
            style: TextStyle(color: AppColors.grey, fontSize: 12),
          ),
        ],
        const SizedBox(height: 32),
        ElevatedButton(onPressed: _goHome, child: const Text('Back to home')),
      ],
    );
  }
}
