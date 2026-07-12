import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_sizes.dart';
import '../../core/widgets/app_shimmer.dart';
import '../../core/widgets/app_state_widgets.dart';

import '../../Controller/Notification/Cubit.dart';
import '../../Controller/Notification/states.dart';
import '../../Controller/unreadcupit/Cubit.dart';
import '../../data/models/notification.dart';
import '../PostsAndUsers/comments.dart';
import 'widgets/notification_card.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  @override
  void initState() {
    super.initState();
    // Fetch notifications on page load
    context.read<notificationCubit>().fetchNotifications();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent, // Inherits the background color of HomePage shell
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () async {
          await context.read<notificationCubit>().fetchNotifications();
        },
        child: BlocConsumer<notificationCubit, getnotificationStates>(
          listener: (context, state) {
            if (state is notifcationSucceslState) {
              context.read<unreadCubit>().fetchUnreadnotif();
            }
          },
          builder: (context, state) {
            if (state is notifcationSucceslState) {
              return _NotificationList(notifs: state.notifs);
            } else if (state is notifcationfailuerState) {
              return AppErrorState(
                message: state.error,
                onRetry: () =>
                    context.read<notificationCubit>().fetchNotifications(),
              );
            }
            // Skeleton loading state
            return const _NotificationsLoading();
          },
        ),
      ),
    );
  }
}

class _NotificationList extends StatelessWidget {
  const _NotificationList({required this.notifs});
  final notificationModel notifs;

  @override
  Widget build(BuildContext context) {
    final list = notifs.data;
    if (list == null || list.isEmpty) {
      return const AppEmptyState(
        message: 'لا توجد إشعارات حالياً',
        icon: Icons.notifications_none_rounded,
      );
    }

    return ListView.builder(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.only(
        top: AppSizes.sm,
        bottom: AppSizes.xl,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return NotificationCard(
          title: item.title,
          message: item.body,
          timeAgo: item.timeAgo,
          imageUrl: item.image,
          postId: item.postId,
          onTap: () {
            if (item.postId != null) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => comments(
                    postid: item.postId,
                  ),
                ),
              );
            }
          },
        );
      },
    );
  }
}

class _NotificationsLoading extends StatelessWidget {
  const _NotificationsLoading();

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.symmetric(vertical: AppSizes.sm),
      itemCount: 6,
      itemBuilder: (context, index) {
        return const _NotificationSkeletonItem();
      },
    );
  }
}

class _NotificationSkeletonItem extends StatelessWidget {
  const _NotificationSkeletonItem();

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBgColor = isDark ? AppColors.darkCard : AppColors.lightSurface;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.lightBorder;

    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.md,
        vertical: AppSizes.sm,
      ),
      padding: const EdgeInsets.all(AppSizes.md),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(AppSizes.radiusLg),
        border: Border.all(color: borderColor, width: 1.0),
      ),
      child: Row(
        textDirection: TextDirection.rtl,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Circular icon shimmer indicator (on the right in RTL)
          const AppShimmerCard(
            height: 44,
            width: 44,
            borderRadius: AppSizes.radiusRound,
          ),
          const SizedBox(width: AppSizes.md),

          // Message details shimmers (on the left in RTL)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              textDirection: TextDirection.rtl,
              children: [
                const AppShimmerCard(height: 16, width: 120),
                const SizedBox(height: 8.0),
                const AppShimmerCard(height: 14, width: double.infinity),
                const SizedBox(height: 6.0),
                const AppShimmerCard(height: 14, width: 200),
                const SizedBox(height: 12.0),
                // Timeago shimmer at the bottom right
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  textDirection: TextDirection.rtl,
                  children: const [
                    AppShimmerCard(height: 10, width: 60),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
