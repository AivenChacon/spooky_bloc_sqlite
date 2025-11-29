import 'package:flutter/material.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';

class Botonera extends StatefulWidget {
  final Function() play, next, previous;
  final bool playing;
  final Duration position, duration;
  final double progressPorcent;
  final Color color;

  const Botonera({
    super.key,
    required this.play,
    required this.next,
    required this.previous,
    required this.playing,
    required this.position,
    required this.duration,
    required this.progressPorcent,
    required this.color,
  });

  @override
  State<Botonera> createState() => _BotoneraState();
}

class _BotoneraState extends State<Botonera> {
  String timeFormat(int seconds) {
    final int min = (seconds / 60).floor();
    final int res = seconds % 60;
    return "${min.toString().padLeft(2, '0')}:${res.toString().padLeft(2, '0')}";
  }

  @override
  Widget build(BuildContext context) {
    final screenW = MediaQuery.of(context).size.width;
    final double porcentaje = .08;
    
    return LayoutBuilder(
      builder: (context, constraints) {
        // Calcular radio basado en espacio disponible
        final maxWidth = constraints.maxWidth;
        final maxHeight = constraints.maxHeight;
        
        // El radio máximo debe caber en el espacio disponible
        final double adaptiveRadius = maxHeight > 200 
            ? screenW * .25 
            : (maxHeight * 0.6).clamp(60.0, screenW * .25);
        
        return SizedBox(
          width: screenW * .75,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(timeFormat(widget.position.inSeconds)),
              CircularPercentIndicator(
                progressColor: widget.color,
                backgroundColor: Colors.blueGrey,
                circularStrokeCap: CircularStrokeCap.round,
                arcType: ArcType.HALF,
                radius: adaptiveRadius,
                lineWidth: 3,
                percent: widget.progressPorcent,
            center: FittedBox(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  // Botón anterior
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.previous,
                      borderRadius: BorderRadius.circular(50),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.skip_previous_rounded,
                          size: screenW * porcentaje,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: screenW * 0.02),
                  // Botón play/pause
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: widget.color,
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: widget.play,
                        borderRadius: BorderRadius.circular(50),
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Icon(
                            !widget.playing
                                ? Icons.play_arrow_rounded
                                : Icons.pause,
                            size: screenW * porcentaje,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: screenW * 0.02),
                  // Botón siguiente
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: widget.next,
                      borderRadius: BorderRadius.circular(50),
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Icon(
                          Icons.skip_next_rounded,
                          size: screenW * porcentaje,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
              ),
              Text(timeFormat(widget.duration.inSeconds)),
            ],
          ),
        );
      },
    );
  }
}
