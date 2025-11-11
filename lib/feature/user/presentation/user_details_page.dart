import 'package:cv_box/core/di.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/presentation/cubit/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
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
    return BlocProvider(
      // 3. نستخدم نفس الكيوبت
      create: (context) => sl<UserCubit>()
        // 4. نستدعي الدالة "الذكية" (تمرير الخفيف، طلب الثقيل)
        ..getUserDetails(basic_info),

      child: Scaffold(
        appBar: AppBar(
          title: const Text('Expert Profile'),
          actions: [
            IconButton(
              icon: const Icon(Icons.favorite_border), // (أيقونة المفضلة)
              onPressed: () {
                // TODO: Add to favorites logic
              },
            ),
          ],
        ),
        body: BlocBuilder<UserCubit, UserState>(
          // 5. 💡 (buildWhen يراقب حالات "التفاصيل" فقط) 💡
          buildWhen: (previous, current) {
            return current is UserDetailsLoading ||
                current is UserDetailsLoaded ||
                current is UserDetailsError ||
                current is UserInitial;
          },
          // ------------------------------------
          builder: (context, state) {
            if (state is UserDetailsLoading || state is UserInitial) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is UserDetailsError) {
              return _buildErrorState(context, state.message);
            } else if (state is UserDetailsLoaded) {
              // 6. (نعرض الموديل "الكامل" الثقيل)
              return _buildProfileContent(context, state.user);
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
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
                context.read<UserCubit>().getUserDetails(basic_info);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  // --- وجت عرض محتوى البروفايل (الكامل) ---
  Widget _buildProfileContent(BuildContext context, AllUserInfoModel user) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(
            context,
            user.basicInfo,
          ), // الهيدر (يستخدم البيانات الخفيفة)
          _buildContactButtons(context, user), // أزرار التواصل
          // --- النبذة ---
          if (user.summary != null && user.summary!.isNotEmpty)
            _buildSection(
              context,
              title: 'About',
              content: Text(
                user.summary!,
                style: const TextStyle(fontSize: 15, height: 1.5),
              ),
            ),

          // --- المهارات ---
          if (user.skills.isNotEmpty)
            _buildSection(
              context,
              title: 'Skills',
              content: Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: user.skills
                    .map(
                      (skill) => Chip(
                        label: Text(skill),
                        backgroundColor: Colors.deepPurple.withOpacity(0.1),
                        labelStyle: const TextStyle(color: Colors.deepPurple),
                      ),
                    )
                    .toList(),
              ),
            ),

          // --- الخبرات ---
          if (user.experienceHistory.isNotEmpty)
            _buildSection(
              context,
              title: 'Experience',
              content: Column(
                children: user.experienceHistory
                    .map((exp) => _buildExperienceTile(exp))
                    .toList(),
              ),
            ),

          if (user.educationHistory.isNotEmpty)
            // BUILD SIMPLE EDUCATION SECTION
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  child: Text(
                    'Education',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Divider(height: 24),
                ...user.educationHistory.map(
                  (edu) => Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 4,
                    ),
                    child: Text(edu, style: const TextStyle(fontSize: 15)),
                  ),
                ),
              ],
            ),

          // _buildSection(
          //   context,
          //   title: 'Education',
          //   content: Column(
          //     children: user.educationHistory
          //         .map((edu) => _buildEducationTile(edu))
          //         .toList(),
          //   ),
          // ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  // --- وجت الهيدر ---
  Widget _buildHeader(BuildContext context, BasicUserInfoModel expert) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 50,
            backgroundImage:
                (expert.profileImage != null && expert.profileImage!.isNotEmpty)
                ? NetworkImage(expert.profileImage!)
                : null,
            child: (expert.profileImage == null || expert.profileImage!.isEmpty)
                ? Text(
                    expert.name.substring(0, 1).toUpperCase(),
                    style: const TextStyle(fontSize: 40),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          Text(
            expert.name,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            expert.jobTitle ?? 'Job title not specified',
            style: const TextStyle(fontSize: 18, color: Colors.deepPurple),
          ),
          const SizedBox(height: 8),
          Chip(
            label: Text(
              expert.availabilityStatus ?? 'Not Available',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
            backgroundColor: (expert.availabilityStatus == 'Available')
                ? Colors.green.shade600
                : Colors.grey.shade500,
            padding: const EdgeInsets.symmetric(horizontal: 12),
          ),
        ],
      ),
    );
  }

  // --- وجت أزرار التواصل ---
  Widget _buildContactButtons(BuildContext context, AllUserInfoModel expert) {
    bool hasPhone =
        expert.phoneNumber != null && expert.phoneNumber!.isNotEmpty;
    bool hasEmail = expert.email != null && expert.email!.isNotEmpty;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          if (hasPhone)
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.call_outlined), // (أيقونة واتساب أفضل)
                label: const Text('Contact'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  // TODO: Launch WhatsApp URL (using url_launcher)
                  // final uri = Uri.parse('https://wa.me/${expert.phoneNumber}');
                  // launchUrl(uri);
                },
              ),
            ),
          if (hasPhone && hasEmail) const SizedBox(width: 10),
          if (hasEmail)
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.email_outlined),
                label: const Text('Email'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () {
                  // TODO: Launch Email (using url_launcher)
                  // final uri = Uri.parse('mailto:${expert.email}');
                  // launchUrl(uri);
                },
              ),
            ),
        ],
      ),
    );
  }

  // --- وجت القسم (لتنظيم UI) ---
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required Widget content,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const Divider(height: 24),
          content,
        ],
      ),
    );
  }

  // --- وجت لعرض الخبرة ---
  Widget _buildExperienceTile(ExperienceModel exp) {
    final formatter = DateFormat('MMM yyyy');
    final startDate = formatter.format(exp.startDate.toDate());
    final endDate = exp.endDate == null
        ? 'Present'
        : formatter.format(exp.endDate!.toDate());

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.work_history_outlined,
            color: Colors.deepPurple,
            size: 30,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  exp.jobTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(exp.companyName, style: const TextStyle(fontSize: 15)),
                Text(
                  '$startDate - $endDate',
                  style: const TextStyle(fontSize: 14, color: Colors.grey),
                ),
                if (exp.description != null && exp.description!.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(exp.description!, style: const TextStyle(fontSize: 14)),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Widget _buildEducationTile(List<String> edu) {
  //   final formatter = DateFormat('MMM yyyy');
  //   final startDate = edu.isNotEmpty
  //       ? formatter.format(DateTime.parse(edu[0]))
  //       : 'N/A';
  //    return Padding(
  //     padding: const EdgeInsets.symmetric(vertical: 8.0),
  //     child: Row(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         const Icon(Icons.school_outlined, color: Colors.blueAccent, size: 30),
  //         const SizedBox(width: 12),
  //         Expanded(
  //           child: Column(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Text(
  //                 edu.degree,
  //                 style: const TextStyle(
  //                   fontSize: 16,
  //                   fontWeight: FontWeight.bold,
  //                 ),
  //               ),
  //               Text(edu.schoolName, style: const TextStyle(fontSize: 15)),
  //               Text(
  //                 '$startDate - $endDate',
  //                 style: const TextStyle(fontSize: 14, color: Colors.grey),
  //               ),
  //             ],
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }
}
