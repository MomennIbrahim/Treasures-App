import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:konoz/core/di/dependency_injection.dart';
import 'package:konoz/core/helper/app_padding.dart';
import 'package:konoz/core/theme/app_colors.dart';
import 'package:konoz/core/theme/app_radius.dart';
import 'package:konoz/core/theme/app_shimmer.dart';
import 'package:konoz/core/theme/app_text_style.dart';
import 'package:konoz/core/widgets/app_image.dart';
import 'package:konoz/core/widgets/app_toast.dart';
import 'package:konoz/core/widgets/no_internet_widget.dart';
import 'package:konoz/features/auth/presentation/ui/widgets/auth_sheet.dart';
import 'package:konoz/features/profile/data/model/profile_model.dart';
import 'package:konoz/features/profile/presentation/controllers/profile/profile_cubit.dart';
import 'package:konoz/generated/locale_keys.g.dart';
import 'package:skeletonizer/skeletonizer.dart';

class UserInfoSection extends StatelessWidget {
  const UserInfoSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return SliverToBoxAdapter(
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listenWhen: (p, c) =>
            p.status != c.status && c.isFailure && c.failure?.statusCode != 0,
        listener: (context, state) {
          AppToast.show(
            context,
            message: state.failure?.getAllError().toString() ?? '',
            type: AppToastType.error,
          );
        },
        builder: (context, state) {
          if (state.isGuest) return const _GuestCard();
          if (state.failure?.statusCode == 0) {
            return NoInternetWidget(
              onRetry: () =>
                  context.read<ProfileCubit>().getProfile(force: true),
            );
          }

          final isLoading = state.isLoading || state.isInitial;
          final profile = (isLoading || state.profile == null)
              ? ProfileModel.empty()
              : state.profile!;

          final displayName = profile.name.isNotEmpty ? profile.name : 'User';
          final subtitle = profile.email.isNotEmpty
              ? profile.email
              : profile.phone;

          return Skeletonizer(
            enabled: isLoading,
            effect: AppShimmer.effect(context),
            child: Container(
              padding: paddingSymmetric(16, 12),
              decoration: BoxDecoration(
                color: colorScheme.onSurface.withValues(alpha: 0.05),
                borderRadius: AppRadius.br12,
              ),
              child: Row(
                children: [
                  Skeleton.replace(
                    width: 50.w,
                    height: 50.w,
                    child: profile.avatarUrl.isNotEmpty
                        ? AppImage.cachedNetwork(
                            profile.avatarUrl,
                            height: 45,
                            width: 45,
                            fit: BoxFit.cover,
                            borderRadius: AppRadius.br8,
                          )
                        : CircleAvatar(
                            radius: 40.r,
                            backgroundColor: colorScheme.primary,
                            child: Text(
                              displayName[0].toUpperCase(),
                              style: AppTextStyles.text14Bold.copyWith(
                                color: AppColors.white,
                              ),
                            ),
                          ),
                  ),
                  10.horizontalSpace,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${LocaleKeys.me_hi.tr()}, $displayName',
                          style: AppTextStyles.text14Bold,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (subtitle.isNotEmpty)
                          Text(
                            subtitle,
                            style: AppTextStyles.text12Bold,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                      ],
                    ),
                  ),
                  // Container(
                  //   padding: paddingSymmetric(8, 4),
                  //   decoration: BoxDecoration(
                  //     color: colorScheme.onSurface.withValues(alpha: 0.05),
                  //     borderRadius: AppRadius.br12,
                  //   ),
                  //   child: AppRichText(
                  //     label: "${LocaleKeys.personal_data_points.tr()}: ",
                  //     value: profile.points.toString(),
                  //     normalStyle: AppTextStyles.text14Regular,
                  //     actionStyle: AppTextStyles.text14Bold.copyWith(
                  //       color: AppColors.primary,
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _GuestCard extends StatelessWidget {
  const _GuestCard();

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return InkWell(
      borderRadius: AppRadius.br12,
      onTap: () async {
        final user = await showRegisterSheet(context);
        if (user != null) getIt<ProfileCubit>().getProfile();
      },
      child: Container(
        padding: paddingSymmetric(16, 16),
        decoration: BoxDecoration(
          color: cs.onSurface.withValues(alpha: 0.05),
          borderRadius: AppRadius.br12,
        ),
        child: Row(
          children: [
            const Icon(Icons.person_outline),
            10.horizontalSpace,
            Expanded(
              child: Text(
                LocaleKeys.general_login_or_create_an_acount.tr(),
                style: AppTextStyles.text14Regular,
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14),
          ],
        ),
      ),
    );
  }
}
