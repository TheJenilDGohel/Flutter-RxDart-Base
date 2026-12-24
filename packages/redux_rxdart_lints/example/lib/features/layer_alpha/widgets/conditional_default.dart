// expect_lint: feature_layer_boundaries
import '../repo/conditional_repo.dart'
    if (dart.library.io) '../model/conditional_model.dart';

class ConditionalDefault {
  final SharedType value = SharedType();
}
