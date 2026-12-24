// expect_lint: feature_layer_boundaries
part '../repo/foreign_part.dart';
part 'local_part.dart';

class PartBloc {
  final ForeignPart foreign = ForeignPart();
  final LocalPart local = LocalPart();
}
