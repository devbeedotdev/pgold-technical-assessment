import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

import '../core/services/exceptions.dart';
import '../core/services/wallet_service.dart';
import '../data/models/report_reason.dart';
import '../stores/pin_store.dart';
import '../widgets/pin_bottom_sheet.dart';

part 'report_store.g.dart';

// ignore: library_private_types_in_public_api
class ReportStore = _ReportStore with _$ReportStore;

abstract class _ReportStore with Store {
  final WalletService _walletService;
  final PinStore _pinStore;

  _ReportStore(this._walletService, this._pinStore);

  @observable
  ReportReason? selectedReason;

  @observable
  String description = '';

  @observable
  bool isSubmitting = false;

  @observable
  String? errorMessage;

  @observable
  bool submitSucceeded = false;

  @computed
  bool get isDescriptionValid =>
      description.length >= 20 && description.length <= 250;

  @computed
  bool get isFormValid => selectedReason != null && isDescriptionValid;

  @action
  void setReason(ReportReason reason) {
    selectedReason = reason;
  }

  @action
  void setDescription(String value) {
    description = value;
  }

  @action
  void reset() {
    selectedReason = null;
    description = '';
    isSubmitting = false;
    errorMessage = null;
    submitSucceeded = false;
  }

  @action
  Future<void> submit(BuildContext context, String transactionId) async {
    if (isSubmitting) {
      return;
    }

    if (_pinStore.isBlocked) {
      errorMessage = 'Too many PIN attempts. Please try again later.';
      return;
    }

    isSubmitting = true;
    errorMessage = null;

    try {
      final pinVerified = await showPinBottomSheet(context);
      _pinStore.clearPin();

      if (!pinVerified) {
        if (_pinStore.isBlocked) {
          errorMessage = 'Too many PIN attempts. Please try again later.';
        }
        return;
      }

      await _walletService.submitTransactionReport(
        transactionId,
        selectedReason!,
        description,
      );

      submitSucceeded = true;
    } on DuplicateReportException catch (error) {
      errorMessage = error.message;
    } on ServerException catch (error) {
      errorMessage = error.message;
    } catch (_) {
      errorMessage = 'Something went wrong. Please try again.';
    } finally {
      isSubmitting = false;
      _pinStore.clearPin();
    }
  }
}
