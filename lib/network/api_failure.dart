import 'package:karrgo_core/core/show_msg.dart';
import 'package:karrgo_admin_f/core/lan/lan_keys.dart';

class ApiFailure implements Exception {
  const ApiFailure({
    this.messageKey = LanKeys.serviceUnavailable,
    this.message,
  });
  final String messageKey;
  final RMsg? message;

  static ApiFailure fromEnvelope(Object? body) {
    if (body
        case {
          'err': {
            'msg': String text,
            'showAs': String show,
            'msgType': String type,
          },
        }
        when text.trim().isNotEmpty) {
      return ApiFailure(
        message: RMsg(
          msg: text,
          displayOn: switch (show) {
            'DG' => DisplayOn.dialog,
            'BS' => DisplayOn.bottomSheet,
            'scrn' => DisplayOn.screen,
            _ => DisplayOn.snackbar,
          },
          msgType: switch (type) {
            'Warn' => MsgType.warning,
            'Info' => MsgType.info,
            _ => MsgType.error,
          },
        ),
      );
    }
    return const ApiFailure();
  }
}
