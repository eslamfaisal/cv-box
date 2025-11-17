import 'package:cv_box/core/di.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/presentation/cubit/user_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class UserDetailsPage extends StatelessWidget {
  final String userId;
  final BasicUserInfoModel basic_info;

  const UserDetailsPage({
    super.key,
    required this.userId,
    required this.basic_info,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final primaryColor = const Color.fromRGBO(142, 108, 239, 1);

    return BlocProvider(
      create: (context) => sl<UserCubit>()..getUserDetails(basic_info),
      child: Scaffold(
        backgroundColor: colorScheme.background,
        appBar: AppBar(
          title: Text(
            basic_info.name,
            style: TextStyle(color: colorScheme.onSurface),
          ),
          backgroundColor: colorScheme.background,
          elevation: 0,
          leading: BackButton(color: colorScheme.onSurface),

          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16.0),
              child: _buildFollowButton(context, primaryColor),
            ),
          ],
        ),
        body: BlocBuilder<UserCubit, UserState>(
          buildWhen: (previous, current) {
            return current is UserDetailsLoading ||
                current is UserDetailsLoaded ||
                current is UserDetailsError ||
                current is UserInitial;
          },
          builder: (context, state) {
            if (state is UserDetailsLoading || state is UserInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UserDetailsError) {
              return _buildErrorState(context, state.message, basic_info);
            } else if (state is UserDetailsLoaded) {
              return _buildProfileContent(context, state.user, primaryColor);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildProfileContent(
    BuildContext context,
    AllUserInfoModel user,
    Color primaryColor,
  ) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),

          _buildHeaderCard(context, user.basicInfo, primaryColor),

          if (user.summary != null && user.summary!.isNotEmpty)
            _buildSectionCard(
              context: context,
              title: 'About',
              child: _buildExpandableText(context, user.summary!),
            ),

          _buildSectionCard(
            context: context,
            title: 'Contact Info',
            child: _buildContactInfo(context, user),
          ),

          if (user.experienceHistory.isNotEmpty)
            _buildSectionCard(
              context: context,
              title: 'Experience',
              child: _buildExperienceList(context, user.experienceHistory),
            ),

          if (user.skills.isNotEmpty)
            _buildSectionCard(
              context: context,
              title: 'Skills',
              child: _buildExpandableSkills(context, user.skills),
            ),

          if (user.educationHistory.isNotEmpty)
            _buildSectionCard(
              context: context,
              title: 'Education',
              child: _buildEducationList(context, user.educationHistory),
            ),

          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildHeaderCard(
    BuildContext context,
    BasicUserInfoModel user,
    Color primaryColor,
  ) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: theme.colorScheme.surface,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              radius: 36,
              backgroundImage:
                  (user.profileImage != null && user.profileImage!.isNotEmpty)
                  ? NetworkImage(user.profileImage!)
                  : null,
              backgroundColor: theme.colorScheme.surfaceVariant,
              child: (user.profileImage == null || user.profileImage!.isEmpty)
                  ? Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.jobTitle ?? 'No title provided',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${user.city ?? 'City'}, ${user.country ?? 'Country'}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFollowButton(BuildContext context, Color primaryColor) {
    return StatefulBuilder(
      builder: (context, setButtonState) {
        bool isFollowing = false;
        return FilledButton.icon(
          onPressed: () {
            // TODO: Add follow logic
            // setButtonState(() => isFollowing = !isFollowing);
          },
          icon: Icon(
            isFollowing == true ? Icons.bookmark : Icons.bookmark,
            size: 18,
          ),
          label: Text(isFollowing == true ? 'Saved' : 'Save'),
          style: isFollowing == true
              ? FilledButton.styleFrom(
                  foregroundColor: Theme.of(
                    context,
                  ).colorScheme.onSurfaceVariant,
                )
              : FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  foregroundColor: Colors.white,
                ),
        );
      },
    );
  }

  Widget _buildExpandableText(BuildContext context, String text) {
    final theme = Theme.of(context);
    return ExpansionTile(
      title: Text(
        text,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
          height: 1.5,
        ),
      ),
      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      children: [
        Text(
          text,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildContactInfo(BuildContext context, AllUserInfoModel user) {
    final theme = Theme.of(context);

    return Column(
      children: [
        if (user.email != null && user.email!.isNotEmpty)
          ListTile(
            leading: Icon(
              Icons.email_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(user.email!, style: theme.textTheme.bodyMedium),
            onTap: () {
              // TODO: Launch mailto
            },
          ),
        if (user.phoneNumber != null && user.phoneNumber!.isNotEmpty)
          ListTile(
            leading: Icon(
              Icons.phone_outlined,
              color: theme.colorScheme.primary,
            ),
            title: Text(user.phoneNumber!, style: theme.textTheme.bodyMedium),
            onTap: () {
              // TODO: Launch tel
            },
          ),
        if ((user.email == null || user.email!.isEmpty) &&
            (user.phoneNumber == null || user.phoneNumber!.isEmpty))
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text('No contact information provided.'),
          ),
      ],
    );
  }

  Widget _buildExperienceList(
    BuildContext context,
    List<ExperienceModel> experiences,
  ) {
    return Column(
      children: List.generate(experiences.length, (index) {
        final exp = experiences[index];
        final isLast = index == experiences.length - 1;
        return Column(
          children: [
            _buildExperienceTile(context, exp),
            if (!isLast) const Divider(height: 16, indent: 16, endIndent: 16),
          ],
        );
      }),
    );
  }

  Widget _buildExperienceTile(BuildContext context, ExperienceModel exp) {
    final theme = Theme.of(context);
    final formatter = DateFormat('MMM yyyy');
    final startDate = formatter.format(exp.startDate.toDate());
    final endDate = exp.endDate == null
        ? 'Present'
        : formatter.format(exp.endDate!.toDate());

    bool hasDescription =
        exp.description != null && exp.description!.isNotEmpty;

    return ExpansionTile(
      leading: Icon(
        Icons.work_history_outlined,
        color: theme.colorScheme.primary,
      ),
      title: Text(
        exp.jobTitle,
        style: theme.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      subtitle: Text(
        "${exp.companyName}\n$startDate - $endDate",
        style: theme.textTheme.bodyMedium?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
      children: !hasDescription
          ? []
          : [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Description',
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      exp.description!,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ],
    );
  }

  Widget _buildExpandableSkills(BuildContext context, List<String> skills) {
    final theme = Theme.of(context);
    const int previewCount = 6;
    final bool isExpandable = skills.length > previewCount;

    if (!isExpandable) {
      return _buildSkillsWrap(context, skills);
    }

    bool isExpanded = false;

    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        final skillsToShow = skills.take(previewCount).toList();
        final skillsToHide = skills.sublist(previewCount);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Wrap(
                  spacing: 8.0,
                  runSpacing: 4.0,
                  children: [
                    ...skillsToShow.map((s) => _buildChip(context, s)),
                    if (isExpanded)
                      ...skillsToHide.map((s) => _buildChip(context, s)),
                  ],
                ),
              ),
            ),

            const Divider(height: 1),
            TextButton(
              style: TextButton.styleFrom(
                minimumSize: const Size(double.infinity, 44),
                foregroundColor: theme.colorScheme.primary,
              ),
              onPressed: () {
                setState(() {
                  isExpanded = !isExpanded;
                });
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    isExpanded
                        ? 'Show less'
                        : 'Show all ${skills.length} skills',
                  ),
                  const SizedBox(width: 4),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildChip(BuildContext context, String label) {
    final theme = Theme.of(context);
    return Chip(
      label: Text(label),
      backgroundColor: theme.colorScheme.surfaceVariant.withOpacity(0.5),
      labelStyle: TextStyle(
        color: theme.colorScheme.onSurfaceVariant,
        fontWeight: FontWeight.w500,
      ),
      side: BorderSide.none,
    );
  }

  Widget _buildSkillsWrap(BuildContext context, List<String> skills) {
    return Padding(
      padding: const EdgeInsets.all(8.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 4.0,
        children: skills.map((s) => _buildChip(context, s)).toList(),
      ),
    );
  }

  Widget _buildEducationList(
    BuildContext context,
    List<String> educationHistory,
  ) {
    final theme = Theme.of(context);
    return Column(
      children: List.generate(educationHistory.length, (index) {
        final edu = educationHistory[index];
        final isLast = index == educationHistory.length - 1;
        return Column(
          children: [
            ListTile(
              leading: Icon(
                Icons.school_outlined,
                color: theme.colorScheme.secondary,
              ),
              title: Text(
                edu,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            if (!isLast) const Divider(height: 1, indent: 16, endIndent: 16),
          ],
        );
      }),
    );
  }

  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required Widget child,
  }) {
    final theme = Theme.of(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: theme.colorScheme.surface,
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              title,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          child,
        ],
      ),
    );
  }

  Widget _buildErrorState(
    BuildContext context,
    String message,
    BasicUserInfoModel basicInfo,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Error: $message',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<UserCubit>().getUserDetails(basicInfo);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
