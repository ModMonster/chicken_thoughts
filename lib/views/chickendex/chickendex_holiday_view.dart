import 'package:chicken_thoughts_notifications/data/holiday.dart';
import 'package:chicken_thoughts_notifications/data/season.dart';
import 'package:chicken_thoughts_notifications/widgets/chickendex_grid_image.dart';
import 'package:chicken_thoughts_notifications/widgets/chickendex_locked.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

class ChickendexHolidayView extends StatefulWidget {
  final List<Season> seasons;
  final List<Holiday> holidays;
  final Widget? banner;
  const ChickendexHolidayView({required this.seasons, required this.holidays, this.banner, super.key});

  @override
  State<ChickendexHolidayView> createState() => _ChickendexHolidayViewState();
}

class _ChickendexHolidayViewState extends State<ChickendexHolidayView> {
  int getUnlockedCount() {
    int count = 0;
    final Box box = Hive.box("chickendex");
    for (String id in box.keys) {
      List<String> split = id.split(".");
      if (split[0] == "holiday") {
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
              title: Text("Holidays"),
              subtitle: Text(
                "${getUnlockedCount()}/${widget.holidays.length} unlocked"
              ),
            ),
          ),
          SliverLayoutBuilder(
            builder: (context, constraints) {
              final double availableWidth = constraints.crossAxisExtent;
              const double size = 128.0;
              final int crossAxisCount = (availableWidth / size).floor();
          
              return SliverPadding(
                padding: const EdgeInsetsGeometry.all(8.0),
                sliver: SliverGrid.builder(
                  itemCount: widget.holidays.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: crossAxisCount,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8
                  ),
                  itemBuilder: (context, inp) {
                    Holiday holiday = widget.holidays[inp];
                    bool locked = !Hive.box("chickendex").containsKey("holiday.${holiday.name}");
                          
                    // We haven't seen it yet; locked!
                    if (locked) {
                      return AnimationConfiguration.staggeredGrid(
                        position: inp,
                        duration: const Duration(milliseconds: 375),
                        columnCount: crossAxisCount,
                        child: ScaleAnimation(
                          child: FadeInAnimation(
                            child: ChickendexLocked(id: holiday.displayName)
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
                            "holiday.${holiday.name}",
                            displayName: holiday.displayName,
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