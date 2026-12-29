import '../bloc/alpha_bloc.dart';
import '../model/alpha_model.dart';
import '../../../networking/api_response.dart';

class AlphaWidget {
  final AlphaBloc bloc = AlphaBloc();
  final AlphaModel model = AlphaModel();
  final ApiResponse response = ApiResponse();
  static const documentaryText = "import '../repo/alpha_repo.dart';";
}
