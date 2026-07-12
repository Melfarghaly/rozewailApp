import 'package:audioplayers/audioplayers.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_sizes.dart';
import 'fullscreen.dart';

class CommentCard extends StatefulWidget {
  const CommentCard({
    super.key,
    required this.st_name,
    required this.comment,
    required this.avatar,
    this.onLongPress,
    this.record,
    this.image,
    this.timeago,
  });

  final String? comment;
  final String? avatar;
  final String? image;
  final String? record;
  final String? timeago;
  final String? st_name;
  final VoidCallback? onLongPress;

  @override
  State<CommentCard> createState() => _CommentCardState();
}

class _CommentCardState extends State<CommentCard> {
  late AudioPlayer _audioPlayer;
  Duration audioDuration = Duration.zero;
  Duration timeprogress = Duration.zero;
  bool isplaying = false;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();

    _audioPlayer.onPlayerStateChanged.listen((PlayerState s) {
      if (mounted) {
        setState(() {
          isplaying = s == PlayerState.playing;
        });
      }
    });

    _audioPlayer.onDurationChanged.listen((Duration duration) {
      if (mounted) {
        setState(() {
          audioDuration = duration;
        });
      }
    });

    _audioPlayer.onPositionChanged.listen((Duration p) {
      if (mounted) {
        setState(() {
          timeprogress = p;
        });
      }
    });

    _audioPlayer.onPlayerComplete.listen((_) {
      if (mounted) {
        setState(() {
          isplaying = false;
          timeprogress = Duration.zero;
        });
      }
    });

    _loadAudioSourceAndDuration();
  }

  @override
  void didUpdateWidget(CommentCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.record != oldWidget.record) {
      _audioPlayer.stop();
      _loadAudioSourceAndDuration();
    }
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    super.dispose();
  }

  Future<void> playaudio() async {
    if (widget.record != null && widget.record!.isNotEmpty) {
      if (_audioPlayer.state == PlayerState.paused) {
        await _audioPlayer.resume();
      } else {
        await _audioPlayer.play(UrlSource(widget.record!));
      }
    }
  }

  Future<void> pausedaudio() async {
    await _audioPlayer.pause();
  }

  Future<void> _loadAudioSourceAndDuration() async {
    if (widget.record != null && widget.record!.isNotEmpty) {
      try {
        await _audioPlayer.setSourceUrl(widget.record!);
        final audioInfo = await _audioPlayer.getDuration();
        if (mounted) {
          setState(() {
            audioDuration = audioInfo ?? Duration.zero;
          });
        }
      } catch (_) {}
    }
  }

  void seekTosec(int sec) {
    Duration newpostion = Duration(seconds: sec);
    _audioPlayer.seek(newpostion);
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return "$minutes:$seconds";
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final cardBgColor = isDark ? AppColors.darkCard : const Color(0xFFF1F3F5);
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final textColor = theme.colorScheme.onSurface;
    final subTextColor = textColor.withOpacity(0.6);

    final hasImage = widget.image != null && widget.image!.isNotEmpty;
    final hasRecord = widget.record != null && widget.record!.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSizes.lg, AppSizes.xs, AppSizes.md, AppSizes.sm),
      child: InkWell(
        onLongPress: widget.onLongPress,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        child: Container(
          padding: const EdgeInsets.all(AppSizes.md),
          decoration: BoxDecoration(
            color: cardBgColor,
            borderRadius: BorderRadius.circular(AppSizes.radiusLg),
            border: Border.all(color: borderColor, width: 1.0),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Comment Header: avatar + name
              Row(
                textDirection: TextDirection.rtl,
                children: [
                  // Avatar
                  widget.avatar == null || widget.avatar!.isEmpty
                      ? CircleAvatar(
                          radius: 20,
                          backgroundColor: AppColors.primary.withOpacity(0.1),
                          child: Icon(Icons.person_rounded, size: 20, color: AppColors.primary),
                        )
                      : CircleAvatar(
                          radius: 20,
                          backgroundImage: NetworkImage(widget.avatar!),
                        ),
                  const SizedBox(width: AppSizes.sm),
                  // Name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          widget.st_name ?? 'مستخدم',
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1.0,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSizes.sm),

              // Comment Content text
              if (widget.comment != null && widget.comment!.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSizes.xs),
                  child: Text(
                    widget.comment!,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontSm + 0.5,
                      color: textColor.withOpacity(0.9),
                      height: 1.4,
                    ),
                  ),
                ),

              // Image attachment
              if (hasImage) ...[
                const SizedBox(height: AppSizes.sm),
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                  child: CachedNetworkImage(
                    imageUrl: widget.image!,
                    placeholder: (_, __) => Container(
                      height: 120,
                      color: theme.brightness == Brightness.dark
                          ? AppColors.darkSurface
                          : Colors.grey[200],
                      child: const Center(child: CircularProgressIndicator()),
                    ),
                    errorWidget: (_, __, ___) => Container(
                      height: 100,
                      color: AppColors.error.withOpacity(0.05),
                      child: const Center(
                        child: Icon(Icons.broken_image_rounded, color: AppColors.error),
                      ),
                    ),
                    imageBuilder: (context, imageProvider) {
                      return GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => FullScreenImagePage(
                                imageUrl: widget.image!,
                              ),
                            ),
                          );
                        },
                        child: Container(
                          height: 150,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: imageProvider,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],

              // Voice Note Recorder Player UI
              if (hasRecord) ...[
                const SizedBox(height: AppSizes.sm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: 6.0),
                  decoration: BoxDecoration(
                    color: isDark ? AppColors.darkSurface : Colors.white,
                    borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Row(
                    children: [
                      // Play/Pause button
                      IconButton(
                        padding: EdgeInsets.zero,
                        icon: Icon(
                          isplaying ? Icons.pause_circle_filled_rounded : Icons.play_circle_filled_rounded,
                          size: 40.0,
                          color: isplaying ? AppColors.error : AppColors.success,
                        ),
                        onPressed: () {
                          isplaying ? pausedaudio() : playaudio();
                        },
                      ),
                      
                      // Progress slider and timestamps
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Slider.adaptive(
                              activeColor: AppColors.primary,
                              inactiveColor: isDark ? Colors.grey[800] : Colors.grey[300],
                              min: 0.0,
                              max: audioDuration.inSeconds > 0
                                  ? audioDuration.inSeconds.toDouble()
                                  : 1.0,
                              value: timeprogress.inSeconds.toDouble().clamp(
                                    0.0,
                                    audioDuration.inSeconds > 0
                                        ? audioDuration.inSeconds.toDouble()
                                        : 1.0,
                                  ),
                              onChanged: (value) {
                                seekTosec(value.toInt());
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: AppSizes.sm),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _formatDuration(timeprogress),
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      color: subTextColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _formatDuration(audioDuration),
                                    style: GoogleFonts.cairo(
                                      fontSize: 10,
                                      color: subTextColor,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],

              // Divider and Timestamp
              const Divider(height: 16),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  widget.timeago ?? '',
                  style: GoogleFonts.cairo(
                    fontSize: 10,
                    color: subTextColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
