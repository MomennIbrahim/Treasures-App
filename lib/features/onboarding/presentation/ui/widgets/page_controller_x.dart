import 'package:flutter/widgets.dart';

extension PageControllerX on PageController {
  /// Fractional page that is safe to read before the first layout.
  double get currentPage {
    if (hasClients && position.haveDimensions) {
      return page ?? initialPage.toDouble();
    }
    return initialPage.toDouble();
  }
}
