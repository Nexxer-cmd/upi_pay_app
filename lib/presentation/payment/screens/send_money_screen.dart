import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:upi_pay_app/core/constants/app_colors.dart';
import 'package:upi_pay_app/core/constants/app_strings.dart';
import 'package:upi_pay_app/core/constants/app_constants.dart';
import 'package:upi_pay_app/core/utils/validators.dart';
import 'package:upi_pay_app/core/utils/formatters.dart';
import 'package:upi_pay_app/core/router/app_router.dart';

/// Send Money screen — UPI ID / Phone / Contacts tabs with custom numpad.
class SendMoneyScreen extends StatefulWidget {
  const SendMoneyScreen({super.key});

  @override
  State<SendMoneyScreen> createState() => _SendMoneyScreenState();
}

class _SendMoneyScreenState extends State<SendMoneyScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _vpaController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();
  String _amount = '';
  String? _vpaError;
  String? _recipientName;
  bool _isValidating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _vpaController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _onNumpadTap(String digit) {
    HapticFeedback.lightImpact();
    if (digit == '⌫') {
      if (_amount.isNotEmpty) {
        setState(() => _amount = _amount.substring(0, _amount.length - 1));
      }
    } else if (digit == '.') {
      if (!_amount.contains('.') && _amount.isNotEmpty) {
        setState(() => _amount = '$_amount.');
      }
    } else {
      // Don't allow amounts > ₹1,00,000
      final test = _amount + digit;
      final val = double.tryParse(test);
      if (val != null && val <= AppConstants.maxTxnAmount) {
        // Max 2 decimal places
        if (_amount.contains('.')) {
          final parts = _amount.split('.');
          if (parts.length > 1 && parts[1].length >= 2) return;
        }
        setState(() => _amount += digit);
      }
    }
  }

  void _validateVpa() {
    final vpa = _vpaController.text.trim();
    final error = Validators.validateVpa(vpa);
    if (error != null) {
      setState(() {
        _vpaError = error;
        _recipientName = null;
      });
      return;
    }

    setState(() {
      _isValidating = true;
      _vpaError = null;
    });

    // Simulate VPA validation API call
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) {
        setState(() {
          _isValidating = false;
          _recipientName = 'Mock User (${vpa.split('@').first})';
        });
      }
    });
  }

  void _proceedToPin() {
    final amountVal = double.tryParse(_amount);
    if (amountVal == null || amountVal < AppConstants.minTxnAmount) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a valid amount (min ₹1)')),
      );
      return;
    }

    String receiverVpa;
    String receiverName;

    if (_tabController.index == 0) {
      if (_recipientName == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Validate UPI ID first')),
        );
        return;
      }
      receiverVpa = _vpaController.text.trim();
      receiverName = _recipientName!;
    } else {
      receiverVpa = '${_phoneController.text.trim()}@upi';
      receiverName = 'Phone User';
    }

    HapticFeedback.mediumImpact();

    context.pushNamed(AppRouter.upiPin, extra: {
      'amount': amountVal,
      'receiverVpa': receiverVpa,
      'receiverName': receiverName,
      'note': _noteController.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        title: const Text(AppStrings.sendMoney),
        backgroundColor: AppColors.bgPrimary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Column(
        children: [
          // Tab bar
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            decoration: BoxDecoration(
              color: AppColors.bgCard,
              borderRadius: BorderRadius.circular(14),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                color: AppColors.accent1,
                borderRadius: BorderRadius.circular(12),
              ),
              labelColor: Colors.white,
              unselectedLabelColor: AppColors.textSecondary,
              indicatorSize: TabBarIndicatorSize.tab,
              dividerHeight: 0,
              tabs: const [
                Tab(text: AppStrings.byUpiId),
                Tab(text: AppStrings.byPhone),
                Tab(text: AppStrings.byContacts),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Tab content
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  // Input field based on tab
                  _buildInputField(),
                  const SizedBox(height: 24),

                  // Amount display
                  Center(
                    child: Text(
                      _amount.isEmpty
                          ? '₹0'
                          : '₹${Formatters.formatCurrency(double.tryParse(_amount) ?? 0, showSymbol: false)}',
                      style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontSize: 48,
                        fontWeight: FontWeight.w700,
                        color: _amount.isEmpty
                            ? AppColors.textTertiary
                            : AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Note field
                  TextField(
                    controller: _noteController,
                    textAlign: TextAlign.center,
                    maxLength: AppConstants.maxNoteLength,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                    decoration: const InputDecoration(
                      hintText: AppStrings.addNote,
                      counterText: '',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: AppColors.textHint),
                    ),
                  ),

                  const Spacer(),

                  // Numpad
                  _buildNumpad(),
                  const SizedBox(height: 16),

                  // Pay button
                  _buildPayButton(),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputField() {
    if (_tabController.index == 2) {
      // Recent contacts
      final contacts = [
        {'name': 'Rahul S', 'vpa': 'rahul@oksbi'},
        {'name': 'Priya P', 'vpa': 'priya@okaxis'},
        {'name': 'Amit K', 'vpa': 'amit@ybl'},
        {'name': 'Swiggy', 'vpa': 'swiggy@paytm'},
      ];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Recent',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: AppColors.textTertiary)),
          const SizedBox(height: 12),
          ...contacts.map((c) => GestureDetector(
                onTap: () {
                  HapticFeedback.lightImpact();
                  _vpaController.text = c['vpa']!;
                  _recipientName = c['name'];
                  _tabController.animateTo(0);
                  setState(() {});
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.bgCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.accent1.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Text(c['name']![0],
                              style: const TextStyle(
                                  color: AppColors.accent1,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 16)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(c['name']!,
                              style: Theme.of(context).textTheme.titleMedium),
                          Text(c['vpa']!,
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.textTertiary)),
                        ],
                      ),
                    ],
                  ),
                ),
              )),
        ],
      );
    }

    return Column(
      children: [
        TextField(
          controller: _tabController.index == 0 ? _vpaController : _phoneController,
          keyboardType: _tabController.index == 0
              ? TextInputType.emailAddress
              : TextInputType.phone,
          style: const TextStyle(color: AppColors.textPrimary),
          decoration: InputDecoration(
            hintText: _tabController.index == 0
                ? AppStrings.enterUpiId
                : AppStrings.enterPhone,
            errorText: _vpaError,
            suffixIcon: _tabController.index == 0
                ? _isValidating
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.accent1,
                          ),
                        ),
                      )
                    : IconButton(
                        icon: const Icon(Icons.check_circle_outline),
                        color: AppColors.accent1,
                        onPressed: _validateVpa,
                      )
                : null,
          ),
          onEditingComplete: _tabController.index == 0 ? _validateVpa : null,
        ),
        if (_recipientName != null) ...[
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.success, size: 16),
              const SizedBox(width: 6),
              Text(
                _recipientName!,
                style: const TextStyle(color: AppColors.success, fontSize: 13),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildNumpad() {
    const keys = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['.', '0', '⌫'],
    ];

    return Column(
      children: keys.map((row) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: row.map((key) {
            return GestureDetector(
              onTap: () => _onNumpadTap(key),
              child: Container(
                width: 72,
                height: 56,
                margin: const EdgeInsets.symmetric(vertical: 4),
                decoration: BoxDecoration(
                  color: key == '⌫'
                      ? Colors.transparent
                      : AppColors.bgCard,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: key == '⌫'
                      ? const Icon(Icons.backspace_outlined,
                          color: AppColors.textSecondary, size: 22)
                      : Text(
                          key,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                ),
              ),
            );
          }).toList(),
        );
      }).toList(),
    );
  }

  Widget _buildPayButton() {
    final hasAmount = _amount.isNotEmpty && (double.tryParse(_amount) ?? 0) >= 1;

    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: hasAmount ? AppColors.primaryGradient : null,
        color: hasAmount ? null : AppColors.bgElevated,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ElevatedButton(
        onPressed: hasAmount ? _proceedToPin : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Text(
          _amount.isEmpty
              ? AppStrings.enterAmount
              : '${AppStrings.pay} ₹${Formatters.formatCurrency(double.tryParse(_amount) ?? 0, showSymbol: false)}',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: hasAmount ? Colors.white : AppColors.textTertiary,
          ),
        ),
      ),
    );
  }
}
