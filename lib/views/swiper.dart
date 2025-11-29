import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:spooky_bloc/events/player_events.dart';
import 'package:spooky_bloc/states/player_states.dart';

import '../blocs/player_bloc.dart';
import '../models/audio_item.dart';
import '../models/audio_track.dart';

class Swiper extends StatefulWidget {
  final PageController pageController;
  final List<dynamic> audioList;
  final PlayerBloc bloc;
  final Color color;

  const Swiper({
    Key? key,
    required this.pageController,
    required this.audioList,
    required this.color,
    required this.bloc,
  }) : super(key: key);

  @override
  _SwiperState createState() => _SwiperState();
}

class _SwiperState extends State<Swiper> {
  bool _isAnimatingFromBloc = false;
  int? _targetIndex;
  
  @override
  Widget build(BuildContext context) {
    return BlocListener<PlayerBloc, PlayState>(
      listener: (context, state) {
        if (state is PlayingState && widget.pageController.hasClients) {
          final currentPage = widget.pageController.page?.round() ?? 0;
          if (currentPage != state.currentIndex) {
            print('DEBUG Swiper BlocListener: animating from page $currentPage to ${state.currentIndex}');
            _isAnimatingFromBloc = true;
            _targetIndex = state.currentIndex;
            widget.pageController.jumpToPage(state.currentIndex);
            _targetIndex = null;
            _isAnimatingFromBloc = false;
          }
        }
      },
      child: BlocBuilder<PlayerBloc, PlayState>(
        builder: (context, state) {
          return Column(
            children: <Widget>[
              SizedBox(
                width: double.infinity,
                height: MediaQuery.of(context).size.height * .3,
                child: PageView.builder(
                  controller: widget.pageController,
                  physics: const PageScrollPhysics(),
                  pageSnapping: true,
                  padEnds: false,
                  onPageChanged: (indice) {
                    if (_isAnimatingFromBloc) {
                      print('DEBUG Swiper onPageChanged: ignoring change to $indice (animation from bloc)');
                      return;
                    }
                    if (_targetIndex != null && indice != _targetIndex) {
                      print('DEBUG Swiper onPageChanged: ignoring stray change to $indice (waiting for target $_targetIndex)');
                      return;
                    }
                    if (_targetIndex != null && indice == _targetIndex) {
                      print('DEBUG Swiper onPageChanged: reached target $_targetIndex');
                      _targetIndex = null;
                    }
                    if (state is PlayingState && indice != state.currentIndex) {
                      print('DEBUG Swiper onPageChanged: page changed to $indice, current bloc index=${state.currentIndex}');
                      widget.bloc.add(LoadingEvent(index: indice));
                    }
                  },
                  itemCount: widget.audioList.length,
                  itemBuilder: (context, index) {
                    final item = widget.audioList[index];
                    String imagePath;
                    if (item is AudioItem) {
                      imagePath = item.imagePath;
                    } else if (item is AudioTrack) {
                      imagePath = item.imagePath ?? 'assets/custom/imagenOnline.png';
                    } else {
                      imagePath = 'assets/custom/imagenOnline.png';
                    }
                    
                    return Container(
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(50),
                        child: Image.asset(
                          imagePath,
                          fit: BoxFit.cover,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 15),
              SmoothPageIndicator(
                controller: widget.pageController,
                count: widget.audioList.length,
                axisDirection: Axis.horizontal,
                effect: SlideEffect(
                  spacing: 8.0,
                  radius: 4.0,
                  dotWidth: 24.0,
                  dotHeight: 16.0,
                  paintStyle: PaintingStyle.stroke,
                  strokeWidth: 1.5,
                  dotColor: Colors.grey,
                  activeDotColor: widget.color,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

