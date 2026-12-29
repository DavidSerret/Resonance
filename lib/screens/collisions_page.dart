import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../models/collision.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';
import '../widgets/common.dart';
import '../widgets/segmented_selector.dart';
import 'collision_detail_page.dart';

part 'collisions_page_state.dart';

class CollisionsPage extends StatefulWidget {
  final List<Collision> collisions;
  final VoidCallback onProfile;

  const CollisionsPage({
    super.key,
    required this.collisions,
    required this.onProfile,
  });

  @override
  State<CollisionsPage> createState() => _CollisionsPageState();
}
