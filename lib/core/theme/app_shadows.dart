import 'package:flutter/material.dart';

abstract final class AppShadows {
  static const card = <BoxShadow>[
    BoxShadow(color: Color(0x0F0B1F3A), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const floating = <BoxShadow>[
    BoxShadow(color: Color(0x33000000), blurRadius: 20, offset: Offset(0, -4)),
  ];

  static const scanButton = <BoxShadow>[
    BoxShadow(color: Color(0x40000000), blurRadius: 14, offset: Offset(0, 4)),
  ];

  static const darkCard = <BoxShadow>[
    BoxShadow(color: Color(0x44000000), blurRadius: 18, offset: Offset(0, 8)),
  ];
}
