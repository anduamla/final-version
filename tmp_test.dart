import 'package:ethiopian_datetime/ethiopian_datetime.dart';

void main() {
  final now = DateTime.now().convertToEthiopian();
  print('Ethiopian Date: $now');
}
