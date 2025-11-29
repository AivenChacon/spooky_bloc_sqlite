import 'package:flutter/material.dart';

class ProgressSlider extends StatelessWidget {
  final Duration position, duration;
  final Function(Duration) seek;
  final Color color;

  const ProgressSlider({
    Key? key,
    required this.position,
    required this.duration,
    required this.seek,
    required this.color,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final int durationSeconds = duration.inSeconds;
    final int positionSeconds = position.inSeconds;
    
    if (durationSeconds <= 0) {
      return SizedBox(
        width: MediaQuery.of(context).size.width * .75,
        child: SliderTheme(
          data: SliderThemeData(
            thumbColor: color,
            thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
            activeTrackColor: color,
            inactiveTrackColor: Colors.grey[200],
            overlayColor: Colors.transparent,
          ),
          child: Slider(
            value: 0.0,
            max: 1.0,
            min: 0.0,
            onChanged: null,
          ),
        ),
      );
    }
    
    final double maxValue = durationSeconds.toDouble();
    final double currentValue = positionSeconds.toDouble();
    final double safeValue = currentValue > maxValue ? maxValue : (currentValue < 0 ? 0 : currentValue);
    
    return SizedBox(
      width: MediaQuery.of(context).size.width * .75,
      child: SliderTheme(
        data: SliderThemeData(
          thumbColor: color,
          thumbShape: RoundSliderThumbShape(enabledThumbRadius: 10),
          activeTrackColor: color,
          inactiveTrackColor: Colors.grey[200],
          overlayColor: Colors.transparent,
        ),
        child: Slider(
          value: safeValue,
          max: maxValue,
          min: 0.0,
          onChanged: (value) {
            seek(Duration(seconds: value.toInt()));
          },
        ),
      ),
    );
  }
}
