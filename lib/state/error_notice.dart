import 'package:flutter_riverpod/flutter_riverpod.dart';

/// What the user tried that could not be saved.
enum ErrorNotice { completion, redeem, archive, restore, habitSave }

/// One failure to tell the user about. A new one is a new instance, so the
/// same failure twice is shown twice.
class ErrorMessage {
  ErrorMessage(this.notice);

  final ErrorNotice notice;
}

/// The failure on screen, if any: the latest one.
class ErrorNoticeController extends Notifier<ErrorMessage?> {
  @override
  ErrorMessage? build() => null;

  void show(ErrorNotice notice) => state = ErrorMessage(notice);

  void dismiss() => state = null;
}

final errorNoticeProvider =
    NotifierProvider<ErrorNoticeController, ErrorMessage?>(
      ErrorNoticeController.new,
    );
