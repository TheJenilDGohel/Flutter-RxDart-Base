import '../../../networking/api_base_helper.dart';
import 'package:dio/dio.dart';
import '../model/alpha_model.dart';

class AlphaRepo {
  final ApiBaseHelper api = ApiBaseHelper();
  final CancelToken token = CancelToken();
  final AlphaModel model = AlphaModel();
}
