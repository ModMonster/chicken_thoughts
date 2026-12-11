import 'package:chicken_thoughts_notifications/data/holiday.dart';
import 'package:chicken_thoughts_notifications/data/season.dart';
import 'package:chicken_thoughts_notifications/widgets/chickendex_grid_image.dart';
import 'package:chicken_thoughts_notifications/widgets/chickendex_locked.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

class ChickendexSeasonView extends StatefulWidget {
  final Season season;
  final List<Season> seasons;
  final List<Holiday> holidays;
  final Widget? banner;
  const ChickendexSeasonView(this.season, {required this.seasons, required this.holidays, this.banner, super.key});

  @override
  State<ChickendexSeasonView> createState() => _ChickendexSeasonViewState();
}

class _ChickendexSeasonViewState extends State<ChickendexSeasonView> {
  int getUnlockedCount(String? prefix) {
    int count = 0;
    final Box box = Hive.box("chickendex");
    for (String id in box.keys) {
      List<String> split = id.split(".");
      if ((split.length == 1 && prefix == null) || (split.length >= 2 && split[1] == prefix)) {
        count++;
      }
    }
    return count;
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimationLimiter(
      child: CustomScrollView(
        slivers: [
          if (widget.banner != null) SliverToBoxAdapter(child: widget.banner),
          SliverToBoxAdapter(
            child: ListTile(
              title: Text(widget.season.displayName ?? "Normal"),
              subtitle: Text(
                "${getUnlockedCount(widget.season.imagePrefix)}/${widget.season.imageCount} unlocked"
              ),
            ),
          ),
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final double availableWidth = constraints.crossAxisExtent;
              const double size = 96.0;
              final int crossAxisCount = (availableWidth / size).floor();
          
              return SliverPadding(
                padding: const EdgeInsets.all(8.0),
                sliver: SliverGrid.builder(
                  itemCount: widget.season.imageCount,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8
                  ),
                  itemBuilder: (context, inp) {
                    int index = inp + 1;
                    String imageId = "${widget.season.imagePrefix != null ? ("season.${widget.season.imagePrefix}.") : ""}$index";
                    bool locked = !Hive.box("chickendex").containsKey(imageId);
                          
                    // We haven't seen it yet; locked!
                    if (locked) {
                      return AnimationConfiguration.staggeredGrid(
                        position: inp,
                        duration: const Duration(milliseconds: 375),
                        columnCount: crossAxisCount,
                        child: ScaleAnimation(
                          child: FadeInAnimation(
                            child: ChickendexLocked(id: index.toString())
                          )
                        )
                      );
                    }
                    
                    // We have seen it; show it!
                    return AnimationConfiguration.staggeredGrid(
                      position: inp,
                      duration: const Duration(milliseconds: 375),
                      columnCount: crossAxisCount,
                      child: ScaleAnimation(
                        child: FadeInAnimation(
                          child: ChickendexGridImage(
                            imageId,
                            displayName: index.toString(),
                            seasons: widget.seasons,
                            holidays: widget.holidays,
                          )
                        )
                      )
                    );
                  }
                ),
              );
            }
          ),
        ],
      ),
    );
  }
}