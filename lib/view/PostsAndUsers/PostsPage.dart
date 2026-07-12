import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:awesome_dialog/awesome_dialog.dart';

import 'package:dio/dio.dart';
import '../../Controller/GroupTeacher/cubit.dart';
import '../../Controller/posts/PostCubit.dart';
import '../../Controller/posts/PostStates.dart';
import '../../Controller/groups/Cubit/cubit.dart';
import '../../Controller/profile/cubit.dart';
import '../../Controller/unreadcupit/Cubit.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/PostsModel.dart';
import '../../Core/Constant/links.dart';
import '../../main.dart';
import 'AddPost.dart';
import 'comments.dart';
import 'componentPosts/alert.dart';
import 'widgets/post_card.dart';

class Psots extends StatefulWidget {
  Psots({
    super.key,
    this.groupName,
    this.groupid,
    this.postStatus = 1,
    this.commentStatus = 1,
    this.needApprove = 0,
  });
  int? groupid;
  String? groupName;
  int postStatus;
  int commentStatus;
  int needApprove;

  @override
  State<Psots> createState() => _PsotsState();
}

class _PsotsState extends State<Psots> {
  bool _isSearching = false;
  final _searchController = TextEditingController();
  late List<PostsModel> posts;
  bool? _isTeacher;

  @override
  void initState() {
    super.initState();
    _isTeacher = prefs?.getBool('ist');
    final postsCubit = context.read<postCubit>();
    postsCubit.posts = [];
    if (widget.groupid != null) {
      postsCubit.fetchgroupPosts(widget.groupid!);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _startSearch() {
    ModalRoute.of(context)!
        .addLocalHistoryEntry(LocalHistoryEntry(onRemove: _stopSearching));
    setState(() => _isSearching = true);
  }

  void _stopSearching() {
    _clearSearch();
    setState(() => _isSearching = false);
  }

  void _clearSearch() {
    if (_searchController.text.isNotEmpty) {
      _searchController.clear();
      context.read<postCubit>().fetchgroupPosts(widget.groupid!);
    }
  }

  void _onSearch(String query) {
    if (widget.groupid != null) {
      context.read<postCubit>().fetchgroupPosts(widget.groupid!, query);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.groupid == null) {
      return Scaffold(
        body: AppEmptyState(
          message: 'المجموعة غير موجودة',
          icon: Icons.error_outline_rounded,
        ),
      );
    }

    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: _buildAppBar(theme),
      floatingActionButton: (_isTeacher == true || widget.postStatus == 1)
          ? FloatingActionButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => AddPost(groupid: widget.groupid),
                ),
              ),
              backgroundColor: AppColors.primary,
              child: const Icon(Icons.add_rounded, color: Colors.white),
            )
          : null,
      body: BlocConsumer<postCubit, postStates>(
        listener: _handlePostState,
        builder: (context, state) {
          if (state is deletePostSuccess) {
            context.read<postCubit>().fetchgroupPosts(widget.groupid!);
            if (_isTeacher == false && prefs?.getInt('stid') != null) {
              context
                  .read<getUserCubit>()
                  .fetchStudentPosts(prefs!.getInt('stid')!);
            }
          }

          if (state is PostSucceslState) {
            posts = state.posts;
            return _PostsList(
              posts: posts,
              groupid: widget.groupid!,
              groupName: widget.groupName,
              isSearching: _isSearching,
              isTeacher: _isTeacher ?? false,
              commentStatus: widget.commentStatus,
              needApprove: widget.needApprove,
              onRefresh: () =>
                  context.read<postCubit>().fetchgroupPosts(widget.groupid!),
              onLoadMore: () =>
                  context.read<postCubit>().loadMorePosts(widget.groupid),
              hasMoreData: context.read<postCubit>().hasMoreData,
              isLoadingMore: context.read<postCubit>().isLoadingMore,
            );
          } else if (state is PostfailuerState) {
            return AppErrorState(
              message: state.error,
              onRetry: () =>
                  context.read<postCubit>().fetchgroupPosts(widget.groupid!),
            );
          }

          // Loading skeleton
          return ListView.builder(
            itemCount: 4,
            padding: const EdgeInsets.only(top: AppSizes.md),
            itemBuilder: (_, __) => const PostCardSkeleton(),
          );
        },
      ),
    );
  }

  void _handlePostState(BuildContext context, postStates state) {
    if (state is PostSucceslState) {
      context.read<groupCubit>().fetchgroups();
      context.read<unreadCubit>().fetchUnreadnotif();
      context.read<groupTeacherCubit>().fetchgroupsTeacher();
    }
    if (state is deletePostSuccess) {
      showAppSnackBar(context, message: 'تم حذف المنشور', isSuccess: true);
    }
  }

  AppBar _buildAppBar(ThemeData theme) {
    return AppBar(
      backgroundColor: theme.appBarTheme.backgroundColor,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.arrow_back_rounded,
            color: theme.colorScheme.onSurface),
        onPressed: () => Navigator.pop(context),
      ),
      title: _isSearching
          ? _SearchField(
              controller: _searchController,
              onSubmitted: _onSearch,
            )
          : Text(
              widget.groupName ?? 'المنشورات',
              style: GoogleFonts.cairo(
                fontSize: AppSizes.fontLg,
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
      actions: [
        if (_isSearching)
          IconButton(
            icon: Icon(Icons.close_rounded,
                color: theme.colorScheme.onSurface),
            onPressed: () {
              _clearSearch();
              Navigator.pop(context);
            },
          )
        else
          IconButton(
            icon: Icon(Icons.search_rounded,
                color: theme.colorScheme.onSurface),
            onPressed: _startSearch,
          ),
      ],
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Search Field
// ──────────────────────────────────────────────────────────────────────────────
class _SearchField extends StatelessWidget {
  const _SearchField({
    required this.controller,
    required this.onSubmitted,
  });

  final TextEditingController controller;
  final void Function(String) onSubmitted;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 42,
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .onSurface
            .withOpacity(0.06),
        borderRadius: BorderRadius.circular(AppSizes.radiusMd),
      ),
      child: TextField(
        controller: controller,
        textDirection: TextDirection.rtl,
        onSubmitted: onSubmitted,
        style: GoogleFonts.cairo(fontSize: AppSizes.fontSm),
        decoration: InputDecoration(
          hintText: 'بحث في المنشورات...',
          hintStyle: GoogleFonts.cairo(fontSize: AppSizes.fontSm),
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: AppSizes.md),
          prefixIcon: Icon(
            Icons.search_rounded,
            size: AppSizes.iconSm,
            color: Theme.of(context)
                .colorScheme
                .onSurface
                .withOpacity(0.4),
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Posts List
// ──────────────────────────────────────────────────────────────────────────────
class _PostsList extends StatelessWidget {
  const _PostsList({
    required this.posts,
    required this.groupid,
    required this.groupName,
    required this.isSearching,
    required this.isTeacher,
    required this.commentStatus,
    required this.needApprove,
    required this.onRefresh,
    required this.onLoadMore,
    required this.hasMoreData,
    required this.isLoadingMore,
  });

  final List<PostsModel> posts;
  final int groupid;
  final String? groupName;
  final bool isSearching;
  final bool isTeacher;
  final int commentStatus;
  final int needApprove;
  final VoidCallback onRefresh;
  final VoidCallback onLoadMore;
  final bool hasMoreData;
  final bool isLoadingMore;

  @override
  Widget build(BuildContext context) {
    if (posts.isEmpty) {
      return AppEmptyState(
        message: isSearching ? 'لا توجد نتائج بحث' : 'لا توجد منشورات بعد',
        icon: isSearching ? Icons.search_off_rounded : Icons.post_add_rounded,
      );
    }

    return NotificationListener<ScrollNotification>(
      onNotification: (scrollInfo) {
        if (scrollInfo.metrics.pixels >=
            scrollInfo.metrics.maxScrollExtent - 100) {
          if (hasMoreData && !isLoadingMore) onLoadMore();
        }
        return false;
      },
      child: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async => onRefresh(),
        child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          padding: const EdgeInsets.only(top: AppSizes.sm, bottom: 80),
          itemCount: posts.length + 1,
          itemBuilder: (context, index) {
            if (index == posts.length) {
              return _LoadMoreIndicator(
                isLoadingMore: isLoadingMore,
                hasMoreData: hasMoreData,
                onLoadMore: onLoadMore,
              );
            }

            final post = posts[index];
            final canManage = _canManagePost(post);

            return _PostApprovalCard(
              post: post,
              groupid: groupid,
              isTeacher: isTeacher,
              needApprove: needApprove,
              canManage: canManage,
              commentStatus: commentStatus,
              onManage: () => _showPostActions(context, post),
              onRefresh: onRefresh,
            );
          },
        ),
      ),
    );
  }

  bool _canManagePost(PostsModel post) {
    if (isTeacher) return true;
    if (post.studentdata != null) {
      final prefs2 = prefs;
      return prefs2?.getInt('stid') == post.studentdata!.stId;
    }
    return false;
  }

  void _showPostActions(BuildContext context, PostsModel post) {
    final bool isOwner = (isTeacher && post.isteacher == 1) ||
        (post.studentdata != null &&
            prefs?.getInt('stid') == post.studentdata!.stId);
    final bool isTeacherDeletingStudentPost =
        isTeacher && post.isteacher == 0;

    showDialog(
      context: context,
      builder: (_) => CustomActionoptin(
        contenDelte: 'هل أنت متأكد أنك تريد حذف المنشور؟',
        contenttitleDelete: 'حذف المنشور',
        titleDelete: 'حذف المنشور',
        titleEdit: isOwner ? 'تعديل المنشور' : null,
        onDeleteConfirmed: () {
          context.read<postCubit>().deletePost(post.id!);
        },
        onEdit: isOwner
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AddPost(
                      bookbage: post.bookpage,
                      content: post.content,
                      image: post.image,
                      postid: post.id,
                      qunm: post.qnum,
                      selectedbook:
                          post.bookName != null ? post.bookName!.id : null,
                      groupidpost: post.groupid,
                      groupid: groupid,
                    ),
                  ),
                );
              }
            : null,
      ),
    );
  }
}


// ──────────────────────────────────────────────────────────────────────────────
// Post Approval Card — handles approve/reject logic for teacher
// ──────────────────────────────────────────────────────────────────────────────
class _PostApprovalCard extends StatefulWidget {
  const _PostApprovalCard({
    required this.post,
    required this.groupid,
    required this.isTeacher,
    required this.needApprove,
    required this.canManage,
    required this.commentStatus,
    required this.onManage,
    required this.onRefresh,
  });

  final PostsModel post;
  final int groupid;
  final bool isTeacher;
  final int needApprove;
  final bool canManage;
  final int commentStatus;
  final VoidCallback onManage;
  final VoidCallback onRefresh;

  @override
  State<_PostApprovalCard> createState() => _PostApprovalCardState();
}

class _PostApprovalCardState extends State<_PostApprovalCard> {
  bool _isProcessing = false;

  bool get _isApprovalGroup =>
      widget.needApprove == 1 ||
      widget.post.isApproved != null;
  bool get _isPending =>
      _isApprovalGroup &&
      widget.post.isteacher != 1 &&
      widget.post.isApproved != 1;
  bool get _isApproved =>
      _isApprovalGroup &&
      widget.post.isteacher != 1 &&
      widget.post.isApproved == 1;
  bool get _isOwnPost =>
      widget.post.stid != null &&
      widget.post.stid == prefs?.getInt('stid');

  Future<void> _toggleApproval(int approved) async {
    if (_isProcessing || widget.post.id == null) return;
    setState(() => _isProcessing = true);
    try {
      final dio = Dio();
      final token = prefs?.getString('token') ?? '';
      final res = await dio.get(
        '$baseurl/student/togglePost',
        data: {'post_id': widget.post.id, 'is_approved': approved},
        options: Options(headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        }),
      );
      if (res.data['success'] == true && mounted) {
        widget.onRefresh();
        _showSnack(
          approved == 1 ? 'تم قبول المنشور' : 'تم رفض المنشور',
          success: approved == 1,
        );
      }
    } catch (_) {
      if (mounted) _showSnack('تعذّر تنفيذ العملية');
    } finally {
      if (mounted) setState(() => _isProcessing = false);
    }
  }

  void _showSnack(String msg, {bool success = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg,
            textDirection: TextDirection.rtl,
            style: GoogleFonts.cairo(fontWeight: FontWeight.w600)),
        backgroundColor: success ? AppColors.success : AppColors.error,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSizes.radiusMd)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Pending post banner for the student who posted it
    final bool showPendingBanner = _isPending && _isOwnPost && !widget.isTeacher;
    // Approve/reject bar for teachers viewing pending posts
    final bool showApprovalBar = _isPending && widget.isTeacher;

    return PostCard(
      post: widget.post,
      showMoreButton: widget.canManage,
      isPending: _isPending,
      showPendingBanner: showPendingBanner,
      isProcessing: _isProcessing,
      onApprove: showApprovalBar ? () => _toggleApproval(1) : null,
      onReject:  showApprovalBar ? () => _toggleApproval(0) : null,
      onRevoke:  (_isApproved && widget.isTeacher) ? () => _toggleApproval(0) : null,
      onTapMore: widget.onManage,
      onTapComment: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => comments(
            postid: widget.post.id,
            commentStatus: widget.isTeacher ? 1 : widget.commentStatus,
          ),
        ),
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Load More Indicator
// ──────────────────────────────────────────────────────────────────────────────
class _LoadMoreIndicator extends StatelessWidget {
  const _LoadMoreIndicator({
    required this.isLoadingMore,
    required this.hasMoreData,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final bool hasMoreData;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    if (!hasMoreData) return const SizedBox.shrink();

    if (isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.all(AppSizes.lg),
        child: Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2.5),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(AppSizes.md),
      child: Center(
        child: TextButton(
          onPressed: onLoadMore,
          child: Text(
            'تحميل المزيد...',
            style: GoogleFonts.cairo(
              color: AppColors.primary,
              fontSize: AppSizes.fontSm,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
