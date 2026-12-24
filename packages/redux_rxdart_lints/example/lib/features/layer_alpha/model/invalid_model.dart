// expect_lint: feature_layer_boundaries
import '../repo/alpha_repo.dart';

class InvalidModel {
  final AlphaRepo repo = AlphaRepo();
}
