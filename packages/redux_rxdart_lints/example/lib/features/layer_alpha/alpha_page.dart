// expect_lint: feature_layer_boundaries
import 'package:redux_rxdart_lints_example/features/layer_alpha/repo/alpha_repo.dart'
    as own;
// expect_lint: feature_layer_boundaries
import '../../features/layer_beta/repo/beta_repo.dart' as other;
// expect_lint: feature_layer_boundaries
import '../../networking/api_base_helper.dart';
// expect_lint: feature_layer_boundaries
import 'package:dio/dio.dart' show Dio;
import 'widgets/alpha_widget.dart';

class AlphaPage {
  final own.AlphaRepo repo = own.AlphaRepo();
  final other.BetaRepo beta = other.BetaRepo();
  final ApiBaseHelper transport = ApiBaseHelper();
  final Dio dio = Dio();
  final AlphaWidget widget = AlphaWidget();
}
