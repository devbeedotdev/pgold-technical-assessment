import 'package:mobx/mobx.dart';

import '../data/models/report_reason.dart';

part 'report_store.g.dart';

// ignore: library_private_types_in_public_api
class ReportStore = _ReportStore with _$ReportStore;

abstract class _ReportStore with Store {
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
  Future<void> submit() async {}
}
