import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

import '../app/locator.dart';
import '../core/services/pin_service.dart';
import '../stores/pin_store.dart';
import 'app_spacing.dart';
import 'app_text_styles.dart';

Future<bool> showPinBottomSheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    isDismissible: !getIt<PinStore>().isVerifying,
    enableDrag: !getIt<PinStore>().isVerifying,
    builder: (context) => PinBottomSheet(
      store: getIt<PinStore>(),
      pinService: getIt<PinService>(),
    ),
  ).then((value) => value ?? false);
}

class PinBottomSheet extends StatefulWidget {
  final PinStore store;
  final PinService pinService;

  const PinBottomSheet({
    super.key,
    required this.store,
    required this.pinService,
  });

  @override
  State<PinBottomSheet> createState() => _PinBottomSheetState();
}

class _PinBottomSheetState extends State<PinBottomSheet> {
  PinStore get store => widget.store;
  PinService get pinService => widget.pinService;

  Future<void> _verifyIfComplete() async {
    if (store.enteredPin.length != 4 || store.isVerifying || store.isBlocked) {
      return;
    }

    final isCorrect = await store.verifyPin(pinService);
    if (!mounted) {
      return;
    }

    if (isCorrect) {
      Navigator.of(context).pop(true);
    }
  }

  void _onDigitPressed(String digit) {
    store.addDigit(digit);
    _verifyIfComplete();
  }

  void _onBackspacePressed() {
    store.removeDigit();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: AppSpacing.md,
          right: AppSpacing.md,
          top: AppSpacing.sm,
          bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.md,
        ),
        child: Observer(
          builder: (_) {
            return Stack(
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Enter Transaction PIN',
                      style: AppTextStyles.screenTitle(context),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _PinDots(filledCount: store.enteredPin.length),
                    const SizedBox(height: AppSpacing.sm),
                    if (store.errorMessage != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: Text(
                          store.errorMessage!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.error(context),
                        ),
                      ),
                    if (store.isBlocked)
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: AppSpacing.md,
                        ),
                        child: Text(
                          'Too many attempts. Please try again later.',
                          textAlign: TextAlign.center,
                          style: AppTextStyles.bodySecondary(context),
                        ),
                      )
                    else
                      _PinKeypad(
                        onDigitPressed: _onDigitPressed,
                        onBackspacePressed: _onBackspacePressed,
                      ),
                  ],
                ),
                if (store.isVerifying)
                  Positioned.fill(
                    child: AbsorbPointer(
                      child: ColoredBox(
                        color: Colors.black.withValues(alpha: 0.45),
                        child: const Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PinDots extends StatelessWidget {
  final int filledCount;

  const _PinDots({required this.filledCount});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(4, (index) {
        final isFilled = index < filledCount;

        return Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isFilled
                ? Theme.of(context).colorScheme.primary
                : Colors.transparent,
            border: Border.all(
              color: Theme.of(context).colorScheme.primary,
              width: 2,
            ),
          ),
        );
      }),
    );
  }
}

class _PinKeypad extends StatelessWidget {
  final ValueChanged<String> onDigitPressed;
  final VoidCallback onBackspacePressed;

  const _PinKeypad({
    required this.onDigitPressed,
    required this.onBackspacePressed,
  });

  @override
  Widget build(BuildContext context) {
    const rows = [
      ['1', '2', '3'],
      ['4', '5', '6'],
      ['7', '8', '9'],
      ['', '0', 'back'],
    ];

    return Column(
      children: rows.map((row) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs / 2),
          child: Row(
            children: row.map((key) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs / 2),
                  child: key.isEmpty
                      ? const SizedBox(height: 56)
                      : _KeypadButton(
                          label: key == 'back' ? null : key,
                          icon: key == 'back' ? Icons.backspace_outlined : null,
                          onPressed: key == 'back'
                              ? onBackspacePressed
                              : () => onDigitPressed(key),
                        ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}

class _KeypadButton extends StatelessWidget {
  final String? label;
  final IconData? icon;
  final VoidCallback onPressed;

  const _KeypadButton({
    required this.onPressed,
    this.label,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        child: icon != null ? Icon(icon) : Text(label!),
      ),
    );
  }
}
