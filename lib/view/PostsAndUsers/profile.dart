import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../Controller/posts/PostCubit.dart';
import '../../Controller/profile/cubit.dart';
import '../../Controller/profile/states.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/app_state_widgets.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/models/PostsModel.dart';
import '../../main.dart';
import 'AddPost.dart';
import 'comments.dart';
import 'componentPosts/alert.dart';
import 'widgets/post_card.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final cubit = context.read<getUserCubit>();
    cubit.posts = [];
    cubit.fetchStudentPosts(prefs!.getInt('stid')!);
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final cubit = context.read<getUserCubit>();
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.position.pixels;
    if (maxScroll - currentScroll <= 100 &&
        !cubit.isLoadingMore &&
        cubit.hasMoreData) {
      cubit.loadMorePosts(prefs!.getInt('stid')!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: theme.appBarTheme.backgroundColor,
        elevation: 0,
        title: Text(
          'ملفي الشخصي',
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontLg,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
        actions: [
          Tooltip(
            message: 'جدول مواعيدي',
            child: IconButton(
              icon: const Icon(Icons.calendar_month_rounded,
                  color: AppColors.primary),
              onPressed: () =>
                  Navigator.pushNamed(context, 'appointments'),
            ),
          ),
          Tooltip(
            message: 'تقريري الأكاديمي',
            child: IconButton(
              icon: const Icon(Icons.analytics_rounded,
                  color: AppColors.accent),
              onPressed: () =>
                  Navigator.pushNamed(context, 'report'),
            ),
          ),
        ],
      ),
      body: BlocConsumer<getUserCubit, UserStates>(
        listener: (context, state) {
          if (state is deleteUserPostSuccess) {
   showAppSnackBar(context, message: 'تم حذف المنشور', isSuccess: true);
          }
        },
        builder: (context, state) {
          if (state is deleteUserPostSuccess) {

            context
                .read<getUserCubit>()
                .fetchStudentPosts(prefs!.getInt('stid')!);
          }

          if (state is postsUserSucceslState) {
            return _ProfileContent(
              posts: state.posts,
              scrollController: _scrollController,
              cubit: context.read<getUserCubit>(),
            );
          } else if (state is postsUserFailure) {
            return AppErrorState(
              message: state.erro,
              onRetry: () => context
                  .read<getUserCubit>()
                  .fetchStudentPosts(prefs!.getInt('stid')!),
            );
          }

          // Loading
          return SingleChildScrollView(
            child: Column(
              children: [
                const SizedBox(height: AppSizes.xl),
                AppShimmerCard(
                  height: 80,
                  width: 80,
                  borderRadius: AppSizes.radiusRound,
                ),
                const SizedBox(height: AppSizes.md),
                const AppShimmerCard(height: 20, width: 150),
                const SizedBox(height: AppSizes.xl),
                ...List.generate(3, (_) => const PostCardSkeleton()),
              ],
            ),
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Profile Content
// ──────────────────────────────────────────────────────────────────────────────
class _ProfileContent extends StatelessWidget {
  const _ProfileContent({
    required this.posts,
    required this.scrollController,
    required this.cubit,
  });

  final List<PostsModel> posts;
  final ScrollController scrollController;
  final getUserCubit cubit;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async =>
          cubit.fetchStudentPosts(prefs!.getInt('stid')!),
      child: SingleChildScrollView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        child: Column(
          children: [
            const SizedBox(height: AppSizes.lg),

            // ── Avatar ─────────────────────────────────────────────
            _ProfileHeader(),

            const SizedBox(height: AppSizes.lg),
            const Divider(indent: 40, endIndent: 40),

            // ── Posts section title ───────────────────────────────
            Padding(
              padding: const EdgeInsets.all(AppSizes.md),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.grid_view_rounded,
                      size: AppSizes.iconSm, color: AppColors.primary),
                  const SizedBox(width: AppSizes.sm),
                  Text(
                    'المنشورات',
                    style: GoogleFonts.cairo(
                      fontSize: AppSizes.fontLg,
                      fontWeight: FontWeight.w700,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),

            // ── Posts list ────────────────────────────────────────
            if (posts.isEmpty)
              const AppEmptyState(
                message: 'لا توجد منشورات بعد',
                icon: Icons.post_add_rounded,
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: posts.length + 1,
                itemBuilder: (context, index) {
                  if (index == posts.length) {
                    if (cubit.isLoadingMore) {
                      return const Padding(
                        padding: EdgeInsets.all(AppSizes.lg),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child:
                                CircularProgressIndicator(strokeWidth: 2.5),
                          ),
                        ),
                      );
                    } else if (cubit.hasMoreData) {
                      return Padding(
                        padding: const EdgeInsets.all(AppSizes.md),
                        child: Center(
                          child: TextButton(
                            onPressed: () => cubit
                                .loadMorePosts(prefs!.getInt('stid')!),
                            child: Text(
                              'تحميل المزيد...',
                              style: GoogleFonts.cairo(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                    return const SizedBox.shrink();
                  }

                  final post = posts[index];
                  return PostCard(
                    post: post,
                    showMoreButton: true,
                    onTapMore: () => _showPostActions(context, post),
                    onTapComment: () {
                      if (post.id != null) {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => comments(postid: post.id),
                          ),
                        );
                      }
                    },
                  );
                },
              ),

            const SizedBox(height: AppSizes.xxl),
          ],
        ),
      ),
    );
  }

  void _showPostActions(BuildContext context, PostsModel post) {
    showDialog(
      context: context,
      builder: (_) => CustomActionoptin(
        contenDelte: 'هل أنت متأكد أنك تريد حذف المنشور؟',
        contenttitleDelete: 'حذف المنشور',
        titleDelete: 'حذف المنشور',
        titleEdit: 'تعديل المنشور',
        onDeleteConfirmed: () {

           context.read<getUserCubit>().deletePost(post.id!); 
         

        },
        onEdit: () {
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
                groupid: post.groupid,
              ),
            ),
          );
        },
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────────────────────
// Profile Header (Avatar + Name)
// ──────────────────────────────────────────────────────────────────────────────
class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = prefs?.getString('stname');
    final profileUrl = prefs?.getString('profile');

    return Column(
      children: [
        // Large avatar with blue ring
        Container(
          padding: const EdgeInsets.all(3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: AppColors.primaryGradient,
          ),
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: theme.scaffoldBackgroundColor,
            ),
            child: AppAvatar(
              imageUrl: profileUrl,
              name: name,
              radius: AppSizes.avatarXl / 2,
            ),
          ),
        ),
        const SizedBox(height: AppSizes.md),
        Text(
          (name != null && name.isNotEmpty) ? name : 'مستخدم',
          textDirection: TextDirection.rtl,
          style: GoogleFonts.cairo(
            fontSize: AppSizes.fontXl,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
