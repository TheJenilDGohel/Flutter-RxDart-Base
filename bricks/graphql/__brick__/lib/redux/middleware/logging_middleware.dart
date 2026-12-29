import 'package:redux/redux.dart';
import 'package:snap_logger/snap_logger.dart';
import 'package:{{project_name}}/redux/app_state.dart';

/// Logs every dispatched action and the resulting state using [snapLog].
void loggingMiddleware(
  Store<AppState> store,
  dynamic action,
  NextDispatcher next,
) {
  snapLog('Redux Action: ${action.runtimeType}', logType: LogType.info);
  next(action);
  snapLog('Redux State: ${store.state}', logType: LogType.info);
}
