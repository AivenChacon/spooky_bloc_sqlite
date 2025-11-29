import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:spooky_bloc/blocs/settings_bloc.dart';
import 'package:spooky_bloc/events/settings_events.dart';
import 'package:spooky_bloc/states/settings_states.dart';

class SettingsSheet extends StatelessWidget {
  final VoidCallback? onAddSongPressed;
  
  const SettingsSheet({Key? key, this.onAddSongPressed}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsBloc, SettingsState>(
      builder: (context, state) {
        if (state is SettingsLoaded) {
          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 30.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Título
                  Text(
                    'Configuración',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 30),

                  // Control de Volumen
                  Text(
                    'Volumen',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.volume_down,
                        color: Color(0xffda1cd2),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderThemeData(
                            thumbColor: const Color(0xffda1cd2),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            activeTrackColor: const Color(0xffda1cd2),
                            inactiveTrackColor: Colors.grey[600],
                            overlayColor: const Color(0xffda1cd2)
                                .withOpacity(0.2),
                            trackHeight: 4.0,
                          ),
                          child: Slider(
                            value: state.volume,
                            min: 0.0,
                            max: 1.0,
                            divisions: 100,
                            onChanged: (value) {
                              context.read<SettingsBloc>().add(
                                    ChangeVolumeEvent(volume: value),
                                  );
                            },
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.volume_up,
                        color: Color(0xffda1cd2),
                      ),
                    ],
                  ),
                  Text(
                    '${(state.volume * 100).toStringAsFixed(0)}%',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 30),

                  // Control de Pitch
                  Text(
                    'Velocidad (Pitch)',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.speed,
                        color: Color(0xffda1cd2),
                      ),
                      Expanded(
                        child: SliderTheme(
                          data: SliderThemeData(
                            thumbColor: const Color(0xffda1cd2),
                            thumbShape: const RoundSliderThumbShape(
                              enabledThumbRadius: 8,
                            ),
                            activeTrackColor: const Color(0xffda1cd2),
                            inactiveTrackColor: Colors.grey[600],
                            overlayColor: const Color(0xffda1cd2)
                                .withOpacity(0.2),
                            trackHeight: 4.0,
                          ),
                          child: Slider(
                            value: state.pitch,
                            min: 0.5,
                            max: 2.0,
                            divisions: 30,
                            onChanged: (value) {
                              context.read<SettingsBloc>().add(
                                    ChangePitchEvent(pitch: value),
                                  );
                            },
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.speed,
                        color: Color(0xffda1cd2),
                      ),
                    ],
                  ),
                  Text(
                    '${state.pitch.toStringAsFixed(2)}x',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 30),

                  // Botón de Agregar Canción
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: const Color(0xff6a1b9a),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () {
                          if (onAddSongPressed != null) {
                            onAddSongPressed!();
                          }
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add_circle_outline, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Agregar canción desde internet',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Botón de Reset
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: const Color(0xffda1cd2),
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        onTap: () {
                          context.read<SettingsBloc>().add(
                                const ResetSettingsEvent(),
                              );
                        },
                        borderRadius: BorderRadius.circular(8),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12.0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.restore, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Restablecer',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        return const Center(child: CircularProgressIndicator());
      },
    );
  }
}
