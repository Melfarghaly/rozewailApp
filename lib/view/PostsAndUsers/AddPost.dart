import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

import '../../Controller/addcomment/cubit.dart';
import '../../Controller/addpost/addpostCubit.dart';
import '../../Controller/addpost/states.dart';
import '../../Controller/booksCubit/Cubit.dart';
import '../../Controller/booksCubit/states.dart';
import '../../Controller/posts/PostCubit.dart';
import '../../Controller/profile/cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_widgets.dart';
import '../../Core/Function/validation.dart';
import '../../data/models/BooksModel.dart';
import '../../main.dart';
import 'comments.dart';

class AddPost extends StatefulWidget {
  const AddPost({
    super.key,
    this.groupid,
    this.postid,
    this.bookbage,
    this.content,
    this.image,
    this.groupidpost,
    this.qunm,
    this.selectedbook,
  });

  final int? postid;
  final int? bookbage;
  final String? content;
  final String? image;
  final int? selectedbook;
  final String? qunm;
  final int? groupidpost;
  final int? groupid;

  @override
  State<AddPost> createState() => _AddPostState();
}

class _AddPostState extends State<AddPost> {
  final _bookPageController = TextEditingController();
  final _questionNoController = TextEditingController();
  final _contentController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  bool _isLoading = false;
  bool? _isTeacher;
  int? _selectedBook;
  File? _imageFile;

  @override
  void initState() {
    super.initState();
    _isTeacher = prefs!.getBool('ist');
    final activeGroupId = widget.postid != null ? widget.groupidpost : widget.groupid;
    if (activeGroupId != null) {
      context.read<booksCubit>().getbooks(activeGroupId);
    }

    if (widget.postid != null) {
      _selectedBook = widget.selectedbook;
      _bookPageController.text = widget.bookbage != null ? widget.bookbage.toString() : '0';
      _questionNoController.text = widget.qunm ?? '';
      _contentController.text = widget.content ?? '';
    }
  }

  @override
  void dispose() {
    _bookPageController.dispose();
    _questionNoController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await ImagePicker().pickImage(source: source);
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _clearImage() {
    setState(() {
      _imageFile = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isUpdate = widget.postid != null;

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          isUpdate ? "تعديل المنشور" : "أضف سؤالك",
        ),
      ),
      body: BlocConsumer<addpostCubit, addpostStates>(
        listener: _handleState,
        builder: (context, state) {
          return Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.pagePaddingH,
                vertical: AppSizes.pagePaddingV,
              ),
              children: [
                Card(
                  elevation: 0,
                  color: theme.brightness == Brightness.dark ? AppColors.darkCard : Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSizes.radiusLg),
                    side: BorderSide(
                      color: theme.brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppSizes.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Book Dropdown Selection
                        Text(
                          "الكتاب",
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        _buildBooksBloc(),
                        const SizedBox(height: AppSizes.md),

                        // Page Number and Question Number (Side-by-Side in mobile/tablet)
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "رقم الصفحة",
                                    textDirection: TextDirection.rtl,
                                    style: GoogleFonts.cairo(
                                      fontSize: AppSizes.fontSm + 1,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.sm),
                                  TextFormField(
                                    controller: _bookPageController,
                                    keyboardType: TextInputType.number,
                                    textDirection: TextDirection.rtl,
                                    style: GoogleFonts.cairo(fontSize: AppSizes.fontMd),
                                    decoration: const InputDecoration(
                                      hintText: "مثال: 45",
                                      prefixIcon: Icon(Icons.chrome_reader_mode_rounded),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "رقم السؤال",
                                    textDirection: TextDirection.rtl,
                                    style: GoogleFonts.cairo(
                                      fontSize: AppSizes.fontSm + 1,
                                      fontWeight: FontWeight.bold,
                                      color: theme.colorScheme.onSurface.withOpacity(0.8),
                                    ),
                                  ),
                                  const SizedBox(height: AppSizes.sm),
                                  TextFormField(
                                    controller: _questionNoController,
                                    keyboardType: TextInputType.text,
                                    textDirection: TextDirection.rtl,
                                    style: GoogleFonts.cairo(fontSize: AppSizes.fontMd),
                                    decoration: const InputDecoration(
                                      hintText: "مثال: 5",
                                      prefixIcon: Icon(Icons.help_outline_rounded),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSizes.md),

                        // Post Content Text Input
                        Text(
                          "تفاصيل السؤال",
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        TextFormField(
                          controller: _contentController,
                          textDirection: TextDirection.rtl,
                          minLines: 3,
                          maxLines: 8,
                          keyboardType: TextInputType.multiline,
                          style: GoogleFonts.cairo(fontSize: AppSizes.fontMd),
                          decoration: const InputDecoration(
                            hintText: "اكتب تفاصيل سؤالك هنا بالتفصيل...",
                            hintTextDirection: TextDirection.rtl,
                            alignLabelWithHint: true,
                          ),
                        ),
                        const SizedBox(height: AppSizes.lg),

                        // Image attachment actions
                        Text(
                          "أرفق صورة (اختياري)",
                          textDirection: TextDirection.rtl,
                          style: GoogleFonts.cairo(
                            fontSize: AppSizes.fontSm + 1,
                            fontWeight: FontWeight.bold,
                            color: theme.colorScheme.onSurface.withOpacity(0.8),
                          ),
                        ),
                        const SizedBox(height: AppSizes.sm),
                        Row(
                          textDirection: TextDirection.rtl,
                          children: [
                            Expanded(
                              child: _buildAttachmentButton(
                                label: "الكاميرا",
                                icon: Icons.camera_alt_rounded,
                                onTap: () => _pickImage(ImageSource.camera),
                              ),
                            ),
                            const SizedBox(width: AppSizes.md),
                            Expanded(
                              child: _buildAttachmentButton(
                                label: "المعرض",
                                icon: Icons.image_rounded,
                                onTap: () => _pickImage(ImageSource.gallery),
                              ),
                            ),
                          ],
                        ),

                        // Image Preview Section
                        _buildImagePreview(theme),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.lg),

                // Submit button
                AppButton(
                  label: isUpdate ? "تحديث السؤال" : "إرسال السؤال",
                  isLoading: _isLoading,
                  onPressed: _submitPost,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBooksBloc() {
    return BlocBuilder<booksCubit, bookStates>(
      builder: (context, state) {
        if (state is BooksSuccesState) {
          final books = context.read<booksCubit>().bookss;
          return _buildDropdown(books);
        } else if (state is BookFailure) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: AppSizes.md, vertical: AppSizes.sm),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity(0.08),
              borderRadius: BorderRadius.circular(AppSizes.radiusMd),
              border: Border.all(color: AppColors.error.withOpacity(0.2)),
            ),
            child: Row(
              textDirection: TextDirection.rtl,
              children: [
                Expanded(
                  child: Text(
                    "تأكد من الاتصال بالانترنت لتحميل الكتب",
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.cairo(
                      color: AppColors.error,
                      fontSize: AppSizes.fontSm,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () {
                    final activeGroupId = widget.postid != null ? widget.groupidpost : widget.groupid;
                    if (activeGroupId != null) {
                      context.read<booksCubit>().getbooks(activeGroupId);
                    }
                  },
                  icon: const Icon(Icons.refresh_rounded, color: AppColors.error),
                ),
              ],
            ),
          );
        }
        return const SizedBox(
          height: AppSizes.inputHeight,
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }

  Widget _buildDropdown(BooksModel? books) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return DropdownButtonFormField<int>(
      decoration: const InputDecoration(
        hintText: "اختر كتاباً",
        hintTextDirection: TextDirection.rtl,
        prefixIcon: Icon(Icons.book_rounded),
      ),
      value: _selectedBook,
      dropdownColor: isDark ? AppColors.darkCard : AppColors.lightSurface,
      style: GoogleFonts.cairo(
        color: theme.colorScheme.onSurface,
        fontSize: AppSizes.fontMd,
      ),
      items: books?.data?.books?.map((book) {
        return DropdownMenuItem<int>(
          value: book.id,
          alignment: Alignment.centerRight,
          child: Text(
            "${book.name}",
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(),
          ),
        );
      }).toList(),
      onChanged: (value) {
        setState(() {
          _selectedBook = value;
        });
      },
    );
  }

  Widget _buildAttachmentButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: AppSizes.iconSm, color: AppColors.primary),
      label: Text(
        label,
        style: GoogleFonts.cairo(
          fontSize: AppSizes.fontSm + 1.0,
          fontWeight: FontWeight.bold,
          color: isDark ? AppColors.accent : AppColors.primary,
        ),
      ),
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: AppSizes.md),
        side: BorderSide(
          color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
          width: 1.5,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusMd),
        ),
      ),
    );
  }

  Widget _buildImagePreview(ThemeData theme) {
    final hasNewImage = _imageFile != null;
    final hasOldImage = widget.postid != null && widget.image != null && _imageFile == null;

    if (!hasNewImage && !hasOldImage) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: AppSizes.lg),
      child: Stack(
        alignment: Alignment.topRight,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd),
            child: Container(
              height: 220,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: theme.brightness == Brightness.dark ? AppColors.darkBorder : AppColors.lightBorder,
                ),
                image: DecorationImage(
                  image: hasNewImage
                      ? FileImage(_imageFile!)
                      : NetworkImage(widget.image!) as ImageProvider,
                  fit: BoxFit.cover,
                ),
              ),
            ),
          ),
          if (hasNewImage)
            Padding(
              padding: const EdgeInsets.all(AppSizes.sm),
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                radius: 18,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 18),
                  onPressed: _clearImage,
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handleState(BuildContext context, addpostStates state) {
    if (state is addPostLoading || state is updatePostLoading) {
      setState(() => _isLoading = true);
    } else if (state is addPostSuccess) {
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        message: state.msg.msg ?? "تم إضافة السؤال بنجاح",
        isSuccess: true,
      );
      Navigator.pop(context);
      if (widget.groupid != null) {
        context.read<postCubit>().fetchgroupPosts(widget.groupid!);
      }
      if (state.msg.postid != null) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => comments(postid: state.msg.postid),
          ),
        );
      }
    } else if (state is addPostFailure) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: state.erro);
    } else if (state is updatePostSuccess) {
      setState(() => _isLoading = false);
      showAppSnackBar(
        context,
        message: "تم تعديل السؤال بنجاح",
        isSuccess: true,
      );
      Navigator.pop(context);
      Navigator.pop(context);
      if (widget.groupidpost != null) {
        context.read<postCubit>().fetchgroupPosts(widget.groupidpost!);
      }
      if (_isTeacher == false && prefs!.getInt("stid") != null) {
        context.read<getUserCubit>().fetchStudentPosts(prefs!.getInt("stid")!);
      }
      if (widget.postid != null) {
        context.read<addcommentCubit>().getpostData(widget.postid!);
      }
    } else if (state is updatePostFailure) {
      setState(() => _isLoading = false);
      showAppSnackBar(context, message: "حدث خطأ، يرجى التأكد من البيانات والمحاولة مرة أخرى");
    }
  }

  void _submitPost() {
    FocusScope.of(context).unfocus();
    if (_formKey.currentState!.validate()) {
      final isTextEmpty = _contentController.text.trim().isEmpty;
      final isPageEmpty = _bookPageController.text.trim().isEmpty;
      final isQuestionEmpty = _questionNoController.text.trim().isEmpty;
      final hasNoNewImage = _imageFile == null;
      final hasNoOldImage = widget.image == null;

      if (isTextEmpty && isPageEmpty && isQuestionEmpty && hasNoNewImage && (widget.postid == null || hasNoOldImage)) {
        showAppSnackBar(context, message: "ضع نصاً أو أرفق صورة");
        return;
      }

      final pageText = isPageEmpty ? '0' : _bookPageController.text;
      final questionText = isQuestionEmpty ? '0' : _questionNoController.text;
      final bookVal = _selectedBook ?? 0;

      if (widget.postid != null) {
        context.read<addpostCubit>().updatpost(
              bookVal,
              pageText,
              questionText,
              _contentController.text,
              widget.postid!,
              _imageFile,
            );
      } else {
        context.read<addpostCubit>().addPosts(
              bookVal,
              pageText,
              questionText,
              _contentController.text,
              widget.groupid ?? 0,
              _imageFile,
            );
      }
    }
  }
}
