import 'dart:typed_data';

import 'package:chicken_thoughts_notifications/data/app_data.dart';
import 'package:chicken_thoughts_notifications/data/vibrate.dart';
import 'package:chicken_thoughts_notifications/net/database_manager.dart';
import 'package:flutter/material.dart';
import 'package:shimmer_animation/shimmer_animation.dart';

class ChickendexBanner extends StatefulWidget {
  final AppData appData;
  final void Function(int) changePage;
  const ChickendexBanner(this.appData, this.changePage, {super.key});

  @override
  State<ChickendexBanner> createState() => _ChickendexBannerState();
}

class _ChickendexBannerState extends State<ChickendexBanner> {
  late final Future<Uint8List> _future;
  
  @override
  void initState() {
    _future = DatabaseManager.getImageFromPath(widget.appData.chickendexBannerImage!);
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Align(
        alignment: AlignmentGeometry.centerLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: AspectRatio(
            aspectRatio: 1440/512,
            child: FutureBuilder(
              future: _future,
              builder: (context, snapshot) {
                if (!snapshot.hasData || snapshot.data == null) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Shimmer(
                      child: Container(
                        color: Theme.of(context).colorScheme.onInverseSurface,
                      )
                    ),
                  );
                }
            
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: Image.memory(
                          snapshot.data!,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned.fill(
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () {
                              Vibrate.tap();
                              List<String> args = widget.appData.chickendexBannerOnTap!.split(" ");
                              if (args[0] == "setTab") {
                                widget.changePage(int.parse(args[1]));
                              } else if (args[0] == "pushNamed") {
                                Navigator.pushNamed(context, args[1]);
                              } else if (args[0] == "pushReplacementNamed") {
                                Navigator.pushReplacementNamed(context, args[1]);
                              }
                            },
                          ),
                        )
                      ),
                    ],
                  ),
                );
              }
            ),
          ),
        ),
      ),
    );
  }
}