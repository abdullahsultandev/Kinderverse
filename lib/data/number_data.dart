import '../models/number_model.dart';

final List<NumberModel> numbers = List.generate(50, (index) {
  final numStr = (index + 1).toString();
  return NumberModel(id: numStr);
});
