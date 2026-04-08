import 'package:flutter/cupertino.dart';

abstract class UiColors{
  static LinearGradient appBarGradient(Color startColor, Color endColor,
      {Alignment begin = Alignment.topLeft, Alignment end = Alignment.bottomRight}) {
    return LinearGradient(
      colors: [startColor, endColor],
      begin: begin,
      end: end,
    );
  }

}