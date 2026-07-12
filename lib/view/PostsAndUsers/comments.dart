import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:awesome_dialog/awesome_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:flutter_sound/public/flutter_sound_recorder.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/addcomment/cubit.dart';
import '../../Controller/addcomment/states.dart';
import '../../Controller/addpost/addpostCubit.dart';
import '../../Controller/posts/PostCubit.dart';
import '../../Controller/posts/PostStates.dart';
import '../../Controller/profile/cubit.dart';
import '../../Controller/unreadcupit/Cubit.dart';
import '../../Core/Function/validation.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/PostDatamodel.dart';
import '../../data/models/PostsModel.dart' show PostsModel;
import '../../main.dart';
import 'AddPost.dart';
import 'componentPosts/addimagewidget.dart';
import 'componentPosts/alert.dart';
import 'componentPosts/cardpost.dart';
import 'componentPosts/commentcard.dart';

class comments extends StatefulWidget {
  comments({
    Key? key,
    this.datapost,
    this.postid,
    this.commentStatus = 1,
  }) : super(key: key);

  final PostsModel? datapost;
  final int? postid;
  final int commentStatus;

  @override
  State<comments> createState() => _CommentsState();
}

class _CommentsState extends State<comments> {
  final _commentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  final _recorder = FlutterSoundRecorder();

  bool _isTeacher = false;
  bool _isRecorderInitialized = false;
  bool _isLoading = false;
  File? _imageFile;
  File? _voiceFile;

  bool _isRecording = false;
  Timer? _recordingTimer;
  Duration _recordingDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _isTeacher = prefs!.getBool('ist') ?? false;
    _initAudioRecorder();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.postid != null) {
      context.read<addcommentCubit>().getpostData(widget.postid!);
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    _recordingTimer?.cancel();
    if (_isRecorderInitialized) {
      _recorder.closeRecorder();
    }
    super.dispose();
  }

  Future<void> _initAudioRecorder() async {
    try {
      final status = await Permission.microphone.request();
      if (status.isGranted) {
        await _recorder.openRecorder();
        await _recorder.setSubscriptionDuration(const Duration(milliseconds: 500));
        _isRecorderInitialized = true;
      }
    } catch (e) {
      debugPrint("Recorder initialization failed: $e");
    }
  }

  void _startTimer() {
    _recordingDuration = Duration.zero;
    _recordingTimer?.cancel();
    _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordingDuration = Duration(seconds: timer.tick);
      });
    });
  }

  void _stopTimer() {
    _recordingTimer?.cancel();
    _recordingTimer = null;
  }

  Future<void> _startRecording() async {
    try {
      if (!_isRecorderInitialized) {
        await _initAudioRecorder();
      }
      final status = await Permission.microphone.status;
      if (!status.isGranted) {
        final theme = Theme.of(context);
        final isDark = theme.brightness == Brightness.dark;
        AwesomeDialog(
          context: context,
          dialogType: DialogType.error,
          animType: AnimType.bottomSlide,
          dialogBackgroundColor: isDark ? AppColors.darkCard : Colors.white,
          title: 'عذراً',
          desc: 'لم يتم منح إذن الميكروفون',
          btnOkText: 'حسناً',
          btnOkColor: AppColors.error,
          descTextStyle: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            color: theme.colorScheme.onSurface.withOpacity(0.7),
          ),
          titleTextStyle: GoogleFonts.cairo(
            fontSize: AppSizes.fontLg,
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
          buttonsTextStyle: GoogleFonts.cairo(
            fontSize: AppSizes.fontSm,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ).show();
        return;
      }
      
      final tempDir = await getTemporaryDirectory();
      final filePath = path.join(tempDir.path, 'audio_comment.m4a');
      
      await _recorder.startRecorder(
        toFile: filePath,
        codec: Codec.aacMP4,
      );

      setState(() {
        _isRecording = true;
      });
      _startTimer();
    } catch (e) {
      debugPrint("Error starting recorder: $e");
    }
  }

  Future<void> _stopRecording(bool keepFile) async {
    try {
      final filePath = await _recorder.stopRecorder();
      if (keepFile && filePath != null && filePath.isNotEmpty) {
        final sourceFile = File(filePath);
        if (await sourceFile.exists()) {
          final docDir = await getApplicationDocumentsDirectory();
          final newPath = path.join(docDir.path, 'audio_${DateTime.now().millisecondsSinceEpoch}.m4a');
          final savedFile = await sourceFile.copy(newPath);
          setState(() {
            _voiceFile = savedFile;
          });
        }
      } else {
        setState(() {
          _voiceFile = null;
        });
      }
    } catch (e) {
      debugPrint("Error stopping recorder: $e");
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _clearAttachments() {
    setState(() {
      _imageFile = null;
      _voiceFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          "التعليقات",
          style: GoogleFonts.cairo(fontWeight: FontWeight.bold),
        ),
      ),
      body: BlocConsumer<addcommentCubit, addcommentStates>(
        listener: _handleState,
        builder: (context, state) {
          final postModel = context.read<addcommentCubit>().postt;
          
          if (state is getpostLoadinglState && postModel == null) {
            return const Center(child: CircularProgressIndicator());
          }

          if (postModel != null && postModel.data != null && postModel.data!.post != null) {
            final post = postModel.data!.post!;
            
            final commentList = post.comments ?? [];

            return Stack(
              children: [
                RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: () async {
                    if (widget.postid != null) {
                      await context.read<addcommentCubit>().getpostData(widget.postid!);
                    }
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(parent: BouncingScrollPhysics()),
                    padding: const EdgeInsets.only(bottom: 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card Post
                        CardPost(
                          isteacher: post.isTaecher,
                          avatar: post.avatar,
                          numcomments: post.comments?.length ?? 0,
                          studenName: post.ownerName,
                          timeago: post.timeAgo,
                          content: post.content,
                          image: post.image,
                          bookpage: post.bookPage,
                          qnum: post.questionNo,
                          bookname: post.book != null ? post.book!.name : 'no book',
                          teacherreplay: post.teacherReplay,
                          onPressed: () => _showPostOptionsDialog(post),
                        ),

                        // Comments Header
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.xs),
                          child: Text(
                            "الردود والتعليقات (${commentList.length})",
                            textDirection: TextDirection.rtl,
                            style: GoogleFonts.cairo(
                              fontSize: AppSizes.fontMd,
                              fontWeight: FontWeight.bold,
                              color: theme.colorScheme.onSurface,
                            ),
                          ),
                        ),
                        const SizedBox(height: AppSizes.xs),

                        // Comments list
                        commentList.isNotEmpty
                            ? ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: commentList.length,
                                itemBuilder: (context, index) {
                                  final comment = commentList[index];
                                  return CommentCard(
                                    st_name: comment.ownerNamecomm ?? comment.st_name,
                                    comment: comment.content,
                                    image: comment.image,
                                    avatar: comment.avatar,
                                    record: comment.record,
                                    timeago: comment.timeAgo,
                                    onLongPress: () => _showCommentOptionsDialog(comment),
                                  );
                                },
                              )
                            : Padding(
                                padding: const EdgeInsets.symmetric(vertical: 40.0),
                                child: Center(
                                  child: Text(
                                    'لا توجد تعليقات بعد.',
                                    style: GoogleFonts.cairo(
                                      fontSize: AppSizes.fontMd,
                                      color: theme.colorScheme.onSurface.withOpacity(0.5),
                                    ),
                                  ),
                                ),
                              ),
                      ],
                    ),
                  ),
                ),

                // Image attachment thumb overlay
                if (_imageFile != null)
                  Positioned(
                    bottom: 84,
                    right: AppSizes.md,
                    child: Stack(
                      alignment: Alignment.topRight,
                      children: [
                        Container(
                          height: 70,
                          width: 70,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
                            border: Border.all(color: AppColors.primary, width: 1.5),
                            image: DecorationImage(
                              image: FileImage(_imageFile!),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        CircleAvatar(
                          radius: 10,
                          backgroundColor: Colors.black54,
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 10),
                            onPressed: () => setState(() => _imageFile = null),
                          ),
                        ),
                      ],
                    ),
                  ),

                // Bottom Input Control Bar
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: (!_isTeacher && widget.commentStatus == 0)
                      ? _buildCommentsDisabledBar(theme, isDark)
                      : _buildBottomInputBar(theme, isDark, post),
                ),
              ],
            );
          }

          return const Center(child: Text("لا توجد بيانات لهذا المنشور"));
        },
      ),
    );
  }

  Widget _buildCommentsDisabledBar(ThemeData theme, bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        AppSizes.md,
        AppSizes.sm,
        AppSizes.md,
        AppSizes.sm + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.comments_disabled_rounded,
                size: 18, color: AppColors.error.withOpacity(0.7)),
            const SizedBox(width: AppSizes.sm),
            Text(
              'التعليقات مغلقة من قِبَل المدرس',
              textDirection: TextDirection.rtl,
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                fontWeight: FontWeight.w600,
                color: AppColors.error.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomInputBar(ThemeData theme, bool isDark, Post post) {
    if (_isRecording) {
      return _buildRecordingOverlay(theme, isDark, post);
    }
    return Container(
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Send button
            GestureDetector(
              onTap: () => _submitComment(post.id!),
              child: CircleAvatar(
                radius: 22,
                backgroundColor: AppColors.primary,
                child: _isLoading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
            const SizedBox(width: AppSizes.sm),

            // Input card panel
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppSizes.xs),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : const Color(0xFFF1F3F5),
                  borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                  border: Border.all(
                    color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                  ),
                ),
                child: Row(
                  children: [
                    // Camera picker button
                    IconButton(
                      icon: Icon(Icons.camera_alt_rounded, color: AppColors.primary, size: 20),
                      onPressed: () => _pickImage(ImageSource.camera),
                    ),
                    // Image picker button
                    IconButton(
                      icon: Icon(Icons.image_rounded, color: AppColors.primary, size: 20),
                      onPressed: () => _pickImage(ImageSource.gallery),
                    ),

                    // Text Field
                    Expanded(
                      child: Form(
                        key: _formKey,
                        child: TextFormField(
                          controller: _commentController,
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1.0,
                            color: theme.colorScheme.onSurface,
                          ),
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'اكتب تعليقاً...',
                            hintStyle: GoogleFonts.cairo(
                              color: theme.colorScheme.onSurface.withOpacity(0.5),
                              fontSize: AppSizes.fontSm,
                            ),
                            border: InputBorder.none,
                            enabledBorder: InputBorder.none,
                            focusedBorder: InputBorder.none,
                            filled: false,
                            contentPadding: const EdgeInsets.symmetric(horizontal: AppSizes.sm, vertical: 8),
                          ),
                        ),
                      ),
                    ),

                    // Microphone/Record button
                    IconButton(
                      icon: FaIcon(FontAwesomeIcons.microphone, color: AppColors.primary, size: 18),
                      onPressed: _startRecording,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingOverlay(ThemeData theme, bool isDark, Post post) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(_recordingDuration.inMinutes.remainder(60));
    final seconds = twoDigits(_recordingDuration.inSeconds.remainder(60));

    return Container(
      padding: const EdgeInsets.all(AppSizes.sm),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          ),
        ),
      ),
      child: SafeArea(
        child: Row(
          textDirection: TextDirection.rtl,
          children: [
            const SizedBox(width: AppSizes.sm),
            // Pulse red recording indicator
            const _PulseIcon(),
            const SizedBox(width: AppSizes.sm),

            // Recording text
            Text(
              "جاري تسجيل الصوت...",
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontSm,
                fontWeight: FontWeight.w500,
                color: theme.colorScheme.onSurface,
              ),
            ),

            const Spacer(),

            // Timer
            Text(
              '$minutes:$seconds',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontMd,
                fontWeight: FontWeight.bold,
                color: AppColors.error,
              ),
            ),

            const Spacer(),

            // Action: Cancel (Delete)
            IconButton(
              icon: const Icon(Icons.delete_outline_rounded, color: AppColors.error),
              onPressed: () async {
                await _stopRecording(false);
                _stopTimer();
                setState(() {
                  _isRecording = false;
                  _recordingDuration = Duration.zero;
                });
              },
            ),
            const SizedBox(width: AppSizes.xs),

            // Action: Send
            GestureDetector(
              onTap: () async {
                await _stopRecording(true);
                _stopTimer();
                setState(() {
                  _isRecording = false;
                });
                if (_voiceFile != null && widget.postid != null) {
                  await context.read<addcommentCubit>().addRecord(widget.postid!, _voiceFile);
                  setState(() {
                    _voiceFile = null;
                    _recordingDuration = Duration.zero;
                  });
                }
              },
              child: CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.success,
                child: const Icon(Icons.send_rounded, color: Colors.white, size: 16),
              ),
            ),
            const SizedBox(width: AppSizes.sm),
          ],
        ),
      ),
    );
  }

  void _submitComment(int postid) async {
    String comment = _commentController.text.trim();
    if (_imageFile != null || comment.isNotEmpty) {
      await context.read<addcommentCubit>().addcomment(postid, comment, _imageFile);
      setState(() {
        _imageFile = null;
      });
      _commentController.clear();
    } else {
      showAppSnackBar(context, message: "ضع تعليقاً أو صورة");
    }
  }

  void _showPostOptionsDialog(Post post) {
    if (_isTeacher && post.isTaecher == 1) {
      showDialog(
        context: context,
        builder: (_) => CustomActionoptin(
          contenDelte: 'هل انت متأكد انك تريد حذف البوست؟',
          contenttitleDelete: "حذف البوست",
          titleDelete: "حذف البوست",
          titleEdit: "تعديل البوست",
          onDeleteConfirmed: () {
            context.read<postCubit>().deletePost(post.id!);
            Navigator.pop(context);
          },
          onEdit: () => _navigateToEditPost(post),
        ),
      );
    } else if (post.stid != null && prefs!.getInt("stid") == post.stid) {
      showDialog(
        context: context,
        builder: (_) => CustomActionoptin(
          contenDelte: 'هل انت متأكد انك تريد حذف البوست؟',
          contenttitleDelete: "حذف البوست",
          titleDelete: "حذف البوست",
          titleEdit: "تعديل البوست",
          onDeleteConfirmed: () {
            context.read<postCubit>().deletePost(post.id!);
            Navigator.pop(context);
          },
          onEdit: () => _navigateToEditPost(post),
        ),
      );
    } else if (_isTeacher && post.isTaecher == 0) {
      showDialog(
        context: context,
        builder: (_) => CustomActionoptin(
          contenDelte: 'هل انت متأكد انك تريد حذف البوست؟',
          contenttitleDelete: "حذف البوست",
          titleDelete: "حذف البوست",
          onDeleteConfirmed: () {
            context.read<postCubit>().deletePost(post.id!);
            Navigator.pop(context);
          },
        ),
      );
    }
  }

  void _navigateToEditPost(Post post) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddPost(
          bookbage: post.bookPage,
          content: post.content,
          image: post.image,
          postid: post.id,
          qunm: post.questionNo,
          selectedbook: post.book?.id,
          groupidpost: post.appGroupId,
        ),
      ),
    );
  }

  void _showCommentOptionsDialog(Comments comment) {
    final myStudentId = prefs!.getInt("stid");
    if (!_isTeacher && comment.stId != null && myStudentId == comment.stId) {
      showDialog(
        context: context,
        builder: (_) => CustomActionoptin(
          contenDelte: 'هل انت متأكد انك تريد حذف التعليق؟',
          contenttitleDelete: "حذف التعليق",
          titleDelete: "حذف التعليق",
          onDeleteConfirmed: () {
            context.read<addcommentCubit>().deleteComment(comment.id!);
          },
        ),
      );
    } else if (_isTeacher) {
      showDialog(
        context: context,
        builder: (_) => CustomActionoptin(
          contenDelte: 'هل انت متأكد انك تريد حذف التعليق؟',
          contenttitleDelete: "حذف التعليق",
          titleDelete: "حذف التعليق",
          onDeleteConfirmed: () {
            context.read<addcommentCubit>().deleteComment(comment.id!);
          },
        ),
      );
    }
  }

  void _handleState(BuildContext context, addcommentStates state) {
    if (state is addcommentLoading || state is deleteCommentLoading || state is addReocrdLoading) {
      setState(() => _isLoading = true);
    } else if (state is addcommentSuccess) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: "تم إضافة تعليقك بنجاح", isSuccess: true);
      if (widget.postid != null) {
        context.read<addcommentCubit>().getpostData(widget.postid!);
      }
    } else if (state is addRecordSuccess) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: "تم إرسال التسجيل بنجاح", isSuccess: true);
      if (widget.postid != null) {
        context.read<addcommentCubit>().getpostData(widget.postid!);
      }
    } else if (state is deleteCommentSuccess) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: "تم حذف التعليق بنجاح", isSuccess: true);
      if (widget.postid != null) {
        context.read<addcommentCubit>().getpostData(widget.postid!);
      }
    } else if (state is getpostSucceslState) {
      setState(() => _isLoading = false);
      context.read<unreadCubit>().fetchUnreadnotif();
    } else if (state is addcommentFailure) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: state.erro);
    } else if (state is getpostFailure) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: "فشل تحميل البيانات");
    }
  }
}

class _PulseIcon extends StatefulWidget {
  const _PulseIcon({Key? key}) : super(key: key);

  @override
  State<_PulseIcon> createState() => _PulseIconState();
}

class _PulseIconState extends State<_PulseIcon> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: Tween<double>(begin: 0.3, end: 1.0).animate(_controller),
      child: const Icon(
        Icons.fiber_manual_record_rounded,
        color: AppColors.error,
        size: 16,
      ),
    );
  }
}
