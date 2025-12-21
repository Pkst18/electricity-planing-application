import 'package:flutter/material.dart';

class GoalPop extends StatefulWidget {
  final double? initialRate;
  final double? initialBudget;
  final String? dialogTitle;
  final String? saveButtonText;

  const GoalPop({
    super.key,
    this.initialRate,
    this.initialBudget,
    this.dialogTitle,
    this.saveButtonText,
  });

  @override
  State<GoalPop> createState() => _GoalPopState();
}

class _GoalPopState extends State<GoalPop> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _rateController;
  late final TextEditingController _budgetController;

  @override
  void initState() {
    super.initState();
    _rateController = TextEditingController(
      text: widget.initialRate?.toStringAsFixed(2) ?? '',
    );
    _budgetController = TextEditingController(
      text: widget.initialBudget?.toStringAsFixed(2) ?? '',
    );
  }

  @override
  void dispose() {
    _rateController.dispose();
    _budgetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialRate != null || widget.initialBudget != null;
    
    return AlertDialog(
      title: Text(
        widget.dialogTitle ?? (isEditing ? 'Edit Your Goal' : 'Set Your Goal'),
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.orange,
        ),
      ),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildRateInputField(),
              const SizedBox(height: 20),
              _buildBudgetInputField(),
              const SizedBox(height: 16),
              _buildActionButtons(isEditing),
            ],
          ),
        ),
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      backgroundColor: Colors.white,
    );
  }

  Widget _buildRateInputField() {
    return TextFormField(
      controller: _rateController,
      decoration: InputDecoration(
        labelText: 'Electricity Rate',
        labelStyle: TextStyle(color: Colors.grey[700]),
        hintText: 'e.g. 3.98',
        suffixText: 'THB/kWh',
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.grey),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade400),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.orange),
        ),
        filled: true,
        fillColor: Colors.grey[50],
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter electricity rate';
        }
        final rate = double.tryParse(value);
        if (rate == null || rate <= 0) {
          return 'Please enter a valid positive number';
        }
        return null;
      },
    );
  }

  Widget _buildBudgetInputField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Monthly Electricity Budget',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _budgetController,
          decoration: InputDecoration(
            labelText: 'Budget Amount',
            labelStyle: TextStyle(color: Colors.grey[700]),
            hintText: 'e.g. 1000',
            suffixText: 'THB',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.grey),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade400),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: Colors.orange),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter your budget';
            }
            final budget = double.tryParse(value);
            if (budget == null || budget <= 0) {
              return 'Please enter a valid positive number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildActionButtons(bool isEditing) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          ),
          child: const Text(
            'Cancel',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        ElevatedButton(
          onPressed: _saveGoal,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          child: Text(
            widget.saveButtonText ?? (isEditing ? 'Update' : 'Save'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  void _saveGoal() {
    if (_formKey.currentState!.validate()) {
      final rate = double.parse(_rateController.text);
      final budget = double.parse(_budgetController.text);
      
      Navigator.pop(context, {
        'rate': rate,
        'budget': budget,
      });
    }
  }
}