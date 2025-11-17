import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:cv_box/core/di.dart';
import 'package:cv_box/feature/home/data/model/department_model.dart';
import 'package:cv_box/feature/profile/presentation/cubit/profile_cubit.dart';
import 'package:cv_box/feature/user/data/models/all_user_info_model.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // --- 1. اللون الرئيسي ---
  final Color primaryColor = const Color(0xff8E6CEF);

  // --- 2. Controllers (تم حذفها من هنا) ---
  // (تم نقلها إلى الـ Stateful Widgets الخاصة بكل كرت)

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<ProfileCubit>()..loadMyProfile(),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.background,
        appBar: AppBar(
          title: Text(
            'My Profile',
            style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
          ),
          backgroundColor: Theme.of(context).colorScheme.background,
          elevation: 0,
        ),
        body: BlocConsumer<ProfileCubit, ProfileState>(
          listener: (context, state) {
            // (أصبح الـ Listener للتحذيرات فقط)
            if (state.errorMessage.isNotEmpty && !state.isLoading) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            if (state.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state.user == null) {
              return Center(
                child: Text(
                  state.errorMessage.isNotEmpty
                      ? state.errorMessage
                      : 'Could not load profile.',
                ),
              );
            }

            // (تم تحميل الداتا، اعرض الصفحة)
            return Stack(
              children: [
                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      // [0] كارد اكتمال الملف (الجديد)
                      _buildCompletenessCard(
                        context,
                        state.profileCompleteness,
                      ),
                      // [1] كارد الهيدر (أصبح StatefulWidget)
                      _HeaderCard(
                        user: state.user!,
                        primaryColor: primaryColor,
                      ),
                      // [2] كارد التواصل (أصبح StatefulWidget)
                      _ContactCard(
                        user: state.user!,
                        primaryColor: primaryColor,
                      ),
                      // [3] كارد الأقسام (بقي كما هو)
                      _buildDepartmentsCard(context, state),
                      // [4] كارد النبذة (أصبح StatefulWidget)
                      _SummaryCard(user: state.user!),
                      // [5] كارد الخبرة (بقي كما هو)
                      _buildSectionCard(
                        context: context,
                        title: 'Experience',
                        actionButton: IconButton(
                          icon: Icon(Icons.add_outlined, color: primaryColor),
                          onPressed: () => _showEditExperienceModal(context),
                        ),
                        child: _buildExperienceList(
                          context,
                          state.user!.experienceHistory,
                        ),
                      ),
                      // [6] كارد المهارات (أصبح StatefulWidget)
                      _SkillsCard(
                        user: state.user!,
                        primaryColor: primaryColor,
                      ),
                      // [7] كارد التعليم (بقي كما هو)
                      _buildSectionCard(
                        context: context,
                        title: 'Education',
                        actionButton: IconButton(
                          icon: Icon(Icons.add_outlined, color: primaryColor),
                          onPressed: () => _showEditEducationModal(context),
                        ),
                        child: _buildEducationList(
                          context,
                          state.user!.educationHistory,
                        ),
                      ),
                      // [8] كارد الـ CV (بقي كما هو)
                      _buildSectionCard(
                        context: context,
                        title: 'My CV Document',
                        actionButton: IconButton(
                          icon: Icon(
                            Icons.upload_file_outlined,
                            color: primaryColor,
                          ),
                          onPressed: () {
                            /* TODO: Open File Picker */
                          },
                        ),
                        child: _buildCvTile(context, state.user!.cvFileName),
                      ),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
                if (state.isSaving)
                  Container(
                    color: Colors.black.withOpacity(0.5),
                    child: const Center(child: CircularProgressIndicator()),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ------------------------------------
  // ⭐️ 3. الودجتس المساعدة (Helper Widgets) ⭐️
  // ------------------------------------

  // (ودجت جديد لنسبة الاكتمال)
  Widget _buildCompletenessCard(BuildContext context, double completeness) {
    final theme = Theme.of(context);
    final percentage = (completeness * 100).toInt();
    return Card(
      elevation: 0,
      color: primaryColor.withOpacity(0.05),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: primaryColor.withOpacity(0.3)),
      ),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Profile Completeness: $percentage%',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: primaryColor,
              ),
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: completeness,
              backgroundColor: primaryColor.withOpacity(0.2),
              valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              borderRadius: BorderRadius.circular(4),
              minHeight: 6,
            ),
            const SizedBox(height: 8),
            if (percentage < 100)
              Text(
                'Complete your profile to increase your visibility.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: primaryColor.withOpacity(0.8),
                ),
              ),
          ],
        ),
      ),
    );
  }

  // (كارد الأقسام الديناميكي - بقي كما هو لأنه يعتمد على Modal)
  Widget _buildDepartmentsCard(BuildContext context, ProfileState state) {
    final theme = Theme.of(context);
    final user = state.user!;

    return _buildSectionCard(
      context: context,
      title: 'My Specialties',
      actionButton: IconButton(
        icon: Icon(Icons.edit_outlined, color: primaryColor),
        onPressed: () => _showEditDepartmentsModal(context),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: (user.basicInfo.departmentIds.isEmpty)
            ? const Text('Select your specialty departments.')
            : Wrap(
                spacing: 8.0,
                runSpacing: 4.0,
                children: user.basicInfo.departmentIds.map((deptId) {
                  // (ملاحظة: هذا الكود سيعمل فقط إذا تم جلب كل الأقسام في مكان ما)
                  // (يفترض أنك قمت بحل مشكلة state.allDepartments التي ناقشناها)
                  final deptName = '...'; // (TODO: استبدل هذا باللوجيك الصحيح)

                  // (حل مؤقت لعرض الـ ID)
                  // final deptName = state.allDepartments.firstWhere...

                  return Chip(
                    label: Text(deptId), // (مؤقتاً نعرض الـ ID)
                    backgroundColor: primaryColor.withOpacity(0.1),
                    labelStyle: TextStyle(
                      color: primaryColor,
                      fontWeight: FontWeight.w500,
                    ),
                    side: BorderSide.none,
                  );
                }).toList(),
              ),
      ),
    );
  }

  // (هذه الودجتس بقيت كما هي لأنها لا تدير حالة "تعديل" بنفسها)
  Widget _buildExperienceList(
    BuildContext context,
    List<ExperienceModel> experienceHistory,
  ) {
    final theme = Theme.of(context);
    final cubit = context.read<ProfileCubit>();

    if (experienceHistory.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Add your work experience.'),
      );
    }

    return Column(
      children: List.generate(experienceHistory.length, (index) {
        final exp = experienceHistory[index];
        final isLast = index == experienceHistory.length - 1;
        return Column(
          children: [
            ListTile(
              leading: Icon(Icons.work_history_outlined, color: primaryColor),
              title: Text(
                exp.jobTitle,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(
                "${exp.companyName}\n${DateFormat('MMM yyyy').format(exp.startDate.toDate())} - ${exp.endDate == null ? 'Present' : DateFormat('MMM yyyy').format(exp.endDate!.toDate())}",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () => _showEditExperienceModal(context, exp),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: () {
                      cubit.deleteExperience(exp);
                    },
                  ),
                ],
              ),
            ),
            if (!isLast) const Divider(height: 1, indent: 72),
          ],
        );
      }),
    );
  }

  Widget _buildEducationList(
    BuildContext context,
    List<String> educationHistory,
  ) {
    final theme = Theme.of(context);
    final cubit = context.read<ProfileCubit>();

    if (educationHistory.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Add your education history.'),
      );
    }
    return Column(
      children: List.generate(educationHistory.length, (index) {
        final eduString = educationHistory[index];
        final isLast = index == educationHistory.length - 1;

        String degree = eduString;
        String school = '';
        if (eduString.contains(' at ')) {
          degree = eduString.split(' at ')[0];
          school = eduString.split(' at ')[1];
        }

        return Column(
          children: [
            ListTile(
              leading: Icon(
                Icons.school_outlined,
                color: theme.colorScheme.secondary,
              ),
              title: Text(
                degree,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: school.isNotEmpty
                  ? Text(
                      school,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    )
                  : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, size: 20),
                    onPressed: () =>
                        _showEditEducationModal(context, eduString),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.delete_outline,
                      size: 20,
                      color: theme.colorScheme.error,
                    ),
                    onPressed: () {
                      cubit.deleteEducation(eduString);
                    },
                  ),
                ],
              ),
            ),
            if (!isLast) const Divider(height: 1, indent: 72),
          ],
        );
      }),
    );
  }

  Widget _buildCvTile(BuildContext context, String? cvFileName) {
    final theme = Theme.of(context);
    if (cvFileName == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Upload your CV document.'),
      );
    }
    return ListTile(
      leading: Icon(
        Icons.picture_as_pdf_outlined,
        color: theme.colorScheme.error,
      ),
      title: Text(
        cvFileName,
        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
      ),
      trailing: IconButton(
        icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
        onPressed: () {
          context.read<ProfileCubit>().deleteCvFile();
        },
      ),
    );
  }

  // (ودجت بناء الكرت العام - بقي كما هو)
  Widget _buildSectionCard({
    required BuildContext context,
    required String title,
    required Widget child,
    Widget? actionButton,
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
            padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (actionButton != null) actionButton,
              ],
            ),
          ),
          const Divider(height: 1),
          child,
        ],
      ),
    );
  }

  // (ودجت أزرار التعديل العام - بقي كما هو)
  Widget _buildEditSaveCancelButtons({
    required bool isEditing,
    required VoidCallback onEdit,
    required VoidCallback onSave,
    required VoidCallback onCancel,
    bool isAdding = false,
  }) {
    if (isEditing) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            icon: const Icon(Icons.close),
            tooltip: 'Cancel',
            color: Colors.red,
            onPressed: onCancel,
          ),
          IconButton(
            icon: const Icon(Icons.check),
            tooltip: 'Save',
            color: Colors.green,
            onPressed: onSave,
          ),
        ],
      );
    }
    return IconButton(
      icon: Icon(
        isAdding ? Icons.add_outlined : Icons.edit_outlined,
        color: primaryColor,
      ),
      tooltip: isAdding ? 'Add' : 'Edit',
      onPressed: onEdit,
    );
  }

  // (ودجت حقل الإدخال الصغير - بقي كما هو)
  Widget _buildDenseTextField(TextEditingController controller, String label) {
    return TextField(
      controller: controller,
      decoration: InputDecoration(labelText: label, isDense: true),
    );
  }

  // ------------------------------------
  // ⭐️ 4. الـ Modal Bottom Sheets ⭐️
  // (كل هذه الدوال بقيت كما هي تماماً)
  // ------------------------------------

  void _showEditExperienceModal(BuildContext context, [ExperienceModel? exp]) {
    final cubit = context.read<ProfileCubit>();
    final isEditing = exp != null;

    final titleController = TextEditingController(
      text: isEditing ? exp.jobTitle : '',
    );
    final companyController = TextEditingController(
      text: isEditing ? exp.companyName : '',
    );
    final descController = TextEditingController(
      text: isEditing ? exp.description : '',
    );

    DateTime startDate = isEditing ? exp.startDate.toDate() : DateTime.now();
    DateTime? endDate = isEditing ? exp.endDate?.toDate() : null;
    bool isCurrentJob = endDate == null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                top: 20,
                left: 20,
                right: 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? 'Edit Experience' : 'Add Experience',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Job Title',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: companyController,
                      decoration: const InputDecoration(
                        labelText: 'Company Name',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Description (Optional)',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: const Icon(
                              Icons.calendar_today_outlined,
                              size: 18,
                            ),
                            label: Text(
                              'Start: ${DateFormat('MMM yyyy').format(startDate)}',
                            ),
                            onPressed: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: startDate,
                                firstDate: DateTime(1980),
                                lastDate: DateTime.now(),
                              );
                              if (picked != null) {
                                setModalState(() => startDate = picked);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            icon: Icon(
                              isCurrentJob
                                  ? Icons.check_box_outlined
                                  : Icons.check_box_outline_blank,
                              size: 18,
                            ),
                            label: Text(
                              isCurrentJob
                                  ? 'Present'
                                  : (endDate == null
                                        ? 'End Date'
                                        : DateFormat(
                                            'MMM yyyy',
                                          ).format(endDate!)),
                            ),
                            onPressed: () async {
                              if (isCurrentJob) {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: endDate ?? DateTime.now(),
                                  firstDate: startDate,
                                  lastDate: DateTime.now(),
                                );
                                if (picked != null) {
                                  setModalState(() {
                                    endDate = picked;
                                    isCurrentJob = false;
                                  });
                                }
                              } else {
                                setModalState(() {
                                  endDate = null;
                                  isCurrentJob = true;
                                });
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            final newExp = ExperienceModel(
                              jobTitle: titleController.text,
                              companyName: companyController.text,
                              description: descController.text,
                              startDate: Timestamp.fromDate(startDate),
                              endDate: endDate == null
                                  ? null
                                  : Timestamp.fromDate(endDate!),
                            );

                            if (isEditing) {
                              cubit.updateExperience(exp!, newExp);
                            } else {
                              cubit.saveNewExperience(newExp);
                            }
                            Navigator.pop(context);
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _showEditEducationModal(BuildContext context, [String? eduString]) {
    final cubit = context.read<ProfileCubit>();
    final isEditing = eduString != null;

    String oldDegree = '';
    String oldSchool = '';
    if (isEditing && eduString!.contains(' at ')) {
      oldDegree = eduString.split(' at ')[0];
      oldSchool = eduString.split(' at ')[1];
    } else if (isEditing) {
      oldDegree = eduString;
    }

    final degreeController = TextEditingController(text: oldDegree);
    final schoolController = TextEditingController(text: oldSchool);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (modalContext) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 20,
            left: 20,
            right: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isEditing ? 'Edit Education' : 'Add Education',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 20),
              TextField(
                controller: degreeController,
                decoration: const InputDecoration(
                  labelText: 'Degree (e.g. BSc)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: schoolController,
                decoration: const InputDecoration(
                  labelText: 'School Name (e.g. AAUP)',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  ElevatedButton(
                    onPressed: () {
                      final newDegree = degreeController.text;
                      final newSchool = schoolController.text;

                      final newString = newSchool.isEmpty
                          ? newDegree
                          : '$newDegree at $newSchool';

                      if (isEditing) {
                        cubit.updateEducation(eduString!, newString);
                      } else {
                        cubit.saveNewEducation(newDegree, newSchool);
                      }
                      Navigator.pop(context);
                    },
                    child: const Text('Save'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  void _showEditDepartmentsModal(BuildContext context) {
    final cubit = context.read<ProfileCubit>();
    cubit.fetchAllCategories();

    final List<String> tempSelectedIds = List.from(
      cubit.state.user!.basicInfo.departmentIds,
    );
    String? currentlySelectedCategory;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (modalContext) {
        return BlocProvider.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.8,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Edit Specialties',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    BlocBuilder<ProfileCubit, ProfileState>(
                      buildWhen: (p, c) =>
                          p.isLoadingModalData != c.isLoadingModalData ||
                          p.allCategories != c.allCategories,
                      builder: (context, state) {
                        if (state.isLoadingModalData &&
                            state.allCategories.isEmpty) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        return DropdownButtonFormField<String>(
                          hint: const Text('1. Select a Category'),
                          value: currentlySelectedCategory,
                          isExpanded: true,
                          items: state.allCategories.map((cat) {
                            return DropdownMenuItem(
                              value: cat.id,
                              child: Text(cat.name),
                            );
                          }).toList(),
                          onChanged: (String? newCategoryId) {
                            if (newCategoryId == null) return;
                            setModalState(() {
                              currentlySelectedCategory = newCategoryId;
                            });
                            cubit.fetchDepartmentsForCategory(newCategoryId);
                          },
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      '2. Select Specialties',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    Expanded(
                      child: BlocBuilder<ProfileCubit, ProfileState>(
                        buildWhen: (p, c) =>
                            p.isLoadingModalData != c.isLoadingModalData ||
                            p.modalDepartments != c.modalDepartments,
                        builder: (context, state) {
                          if (state.isLoadingModalData) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (currentlySelectedCategory == null) {
                            return const Center(
                              child: Text('Please select a category first.'),
                            );
                          }
                          if (state.modalDepartments.isEmpty) {
                            return const Center(
                              child: Text('No departments found.'),
                            );
                          }

                          return ListView.builder(
                            itemCount: state.modalDepartments.length,
                            itemBuilder: (context, index) {
                              final dept = state.modalDepartments[index];
                              final isSelected = tempSelectedIds.contains(
                                dept.id,
                              );

                              return CheckboxListTile(
                                title: Text(dept.name),
                                value: isSelected,
                                onChanged: (bool? value) {
                                  setModalState(() {
                                    if (value == true) {
                                      tempSelectedIds.add(dept.id);
                                    } else {
                                      tempSelectedIds.remove(dept.id);
                                    }
                                  });
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                    const Divider(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            cubit.saveDepartments(tempSelectedIds);
                            Navigator.pop(context);
                          },
                          child: const Text('Save Specialties'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }
}

// -----------------------------------------------------------------
// ⭐️ 5. الـ Widgets الداخلية الجديدة (التي تدير حالتها بنفسها) ⭐️
// -----------------------------------------------------------------

// (الكلاس رقم 1: كارد الهيدر)
class _HeaderCard extends StatefulWidget {
  final AllUserInfoModel user;
  final Color primaryColor;

  const _HeaderCard({required this.user, required this.primaryColor});

  @override
  State<_HeaderCard> createState() => _HeaderCardState();
}

class _HeaderCardState extends State<_HeaderCard> {
  bool _isEditing = false;
  late TextEditingController _nameController;
  late TextEditingController _jobTitleController;
  late TextEditingController _cityController;
  late TextEditingController _countryController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _jobTitleController = TextEditingController();
    _cityController = TextEditingController();
    _countryController = TextEditingController();
    _updateControllers(widget.user.basicInfo);
  }

  @override
  void didUpdateWidget(_HeaderCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    // (نحدث الـ Controllers فقط إذا تغيرت الداتا من الخارج "ولم نكن" في وضع التعديل)
    if (oldWidget.user != widget.user && !_isEditing) {
      _updateControllers(widget.user.basicInfo);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _jobTitleController.dispose();
    _cityController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  void _updateControllers(BasicUserInfoModel basicInfo) {
    _nameController.text = basicInfo.name;
    _jobTitleController.text = basicInfo.jobTitle ?? '';
    _cityController.text = basicInfo.city ?? '';
    _countryController.text = basicInfo.country ?? '';
  }

  void _onCancel() {
    _updateControllers(widget.user.basicInfo); // (إرجاع القيم القديمة)
    setState(() => _isEditing = false);
  }

  void _onSave() {
    context.read<ProfileCubit>().saveHeader(
      _nameController.text,
      _jobTitleController.text,
      _cityController.text,
      _countryController.text,
    );
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = widget.user.basicInfo;

    // (استخدام الـ Widgets المساعدة العامة من الصفحة الأم)
    final pageState = context.findAncestorStateOfType<_ProfilePageState>()!;

    return pageState._buildSectionCard(
      context: context,
      title: 'Basic Info',
      actionButton: pageState._buildEditSaveCancelButtons(
        isEditing: _isEditing,
        onEdit: () => setState(() => _isEditing = true),
        onSave: _onSave,
        onCancel: _onCancel,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 36,
                  backgroundImage:
                      (user.profileImage != null &&
                          user.profileImage!.isNotEmpty)
                      ? NetworkImage(user.profileImage!)
                      : null,
                  backgroundColor: theme.colorScheme.surfaceVariant,
                  child:
                      (user.profileImage == null || user.profileImage!.isEmpty)
                      ? Text(
                          user.name.substring(0, 1).toUpperCase(),
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: widget.primaryColor,
                          ),
                        )
                      : null,
                ),
                Positioned(
                  bottom: -10,
                  right: -10,
                  child: IconButton(
                    icon: Icon(
                      Icons.edit_outlined,
                      size: 20,
                      color: widget.primaryColor,
                    ),
                    onPressed: () {
                      // TODO: Open image picker
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _isEditing
                  ? Column(
                      children: [
                        pageState._buildDenseTextField(_nameController, 'Name'),
                        const SizedBox(height: 8),
                        pageState._buildDenseTextField(
                          _jobTitleController,
                          'Job Title',
                        ),
                        const SizedBox(height: 8),
                        pageState._buildDenseTextField(_cityController, 'City'),
                        const SizedBox(height: 8),
                        pageState._buildDenseTextField(
                          _countryController,
                          'Country',
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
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
}

// (الكلاس رقم 2: كارد التواصل - مع لينكدان)
class _ContactCard extends StatefulWidget {
  final AllUserInfoModel user;
  final Color primaryColor;

  const _ContactCard({required this.user, required this.primaryColor});

  @override
  State<_ContactCard> createState() => _ContactCardState();
}

class _ContactCardState extends State<_ContactCard> {
  bool _isEditing = false;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _linkedInController; // (جديد)

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _linkedInController = TextEditingController();
    _updateControllers(widget.user);
  }

  @override
  void didUpdateWidget(_ContactCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user && !_isEditing) {
      _updateControllers(widget.user);
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _emailController.dispose();
    _linkedInController.dispose();
    super.dispose();
  }

  void _updateControllers(AllUserInfoModel user) {
    _phoneController.text = user.phoneNumber ?? '';
    _emailController.text = user.email ?? '';
    _linkedInController.text = user.linkedInUrl ?? ''; // (جديد)
  }

  void _onCancel() {
    _updateControllers(widget.user);
    setState(() => _isEditing = false);
  }

  void _onSave() {
    context.read<ProfileCubit>().saveContact(
      _phoneController.text,
      _emailController.text,
      _linkedInController.text, // (جديد)
    );
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = widget.user;
    final pageState = context.findAncestorStateOfType<_ProfilePageState>()!;

    return pageState._buildSectionCard(
      context: context,
      title: 'Contact Info',
      actionButton: pageState._buildEditSaveCancelButtons(
        isEditing: _isEditing,
        onEdit: () => setState(() => _isEditing = true),
        onSave: _onSave,
        onCancel: _onCancel,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isEditing
            ? Column(
                children: [
                  pageState._buildDenseTextField(
                    _phoneController,
                    'Phone Number',
                  ),
                  const SizedBox(height: 12),
                  pageState._buildDenseTextField(_emailController, 'Email'),
                  const SizedBox(height: 12),
                  pageState._buildDenseTextField(
                    _linkedInController,
                    'LinkedIn Profile URL',
                  ), // (جديد)
                ],
              )
            : Column(
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.phone_outlined,
                        color: widget.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        user.phoneNumber ?? 'Add your phone number',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Icon(
                        Icons.email_outlined,
                        color: widget.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Text(
                        user.email ?? 'Add your email',
                        style: theme.textTheme.bodyLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // (الواجهة الجديدة لـ لينكدان)
                  Row(
                    children: [
                      Icon(
                        Icons.link_outlined,
                        color: widget.primaryColor,
                        size: 20,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          user.linkedInUrl ?? 'Add LinkedIn profile',
                          style: theme.textTheme.bodyLarge,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class _SummaryCard extends StatefulWidget {
  final AllUserInfoModel user;
  const _SummaryCard({required this.user});

  @override
  State<_SummaryCard> createState() => _SummaryCardState();
}

class _SummaryCardState extends State<_SummaryCard> {
  bool _isEditing = false;
  late TextEditingController _summaryController;

  @override
  void initState() {
    super.initState();
    _summaryController = TextEditingController();
    _updateControllers(widget.user);
  }

  @override
  void didUpdateWidget(_SummaryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user && !_isEditing) {
      _updateControllers(widget.user);
    }
  }

  @override
  void dispose() {
    _summaryController.dispose();
    super.dispose();
  }

  void _updateControllers(AllUserInfoModel user) {
    _summaryController.text = user.summary ?? '';
  }

  void _onCancel() {
    _updateControllers(widget.user);
    setState(() => _isEditing = false);
  }

  void _onSave() {
    context.read<ProfileCubit>().saveSummary(_summaryController.text);
    setState(() => _isEditing = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final pageState = context.findAncestorStateOfType<_ProfilePageState>()!;

    return pageState._buildSectionCard(
      context: context,
      title: 'About',
      actionButton: pageState._buildEditSaveCancelButtons(
        isEditing: _isEditing,
        onEdit: () => setState(() => _isEditing = true),
        onSave: _onSave,
        onCancel: _onCancel,
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: _isEditing
            ? TextField(
                controller: _summaryController,
                minLines: 5,
                maxLines: 10,
                autofocus: true,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Write a summary about yourself...',
                ),
              )
            : Text(
                widget.user.summary ?? 'Add a summary about yourself.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
      ),
    );
  }
}

// (الكلاس رقم 4: كارد المهارات - بواجهة Chips)
class _SkillsCard extends StatefulWidget {
  final AllUserInfoModel user;
  final Color primaryColor;

  const _SkillsCard({required this.user, required this.primaryColor});

  @override
  State<_SkillsCard> createState() => _SkillsCardState();
}

class _SkillsCardState extends State<_SkillsCard> {
  bool _isEditing = false;
  late List<String> _tempSkills;
  late TextEditingController _skillInputController;

  @override
  void initState() {
    super.initState();
    _tempSkills = List.from(widget.user.skills);
    _skillInputController = TextEditingController();
  }

  @override
  void didUpdateWidget(_SkillsCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user != widget.user && !_isEditing) {
      _tempSkills = List.from(widget.user.skills);
    }
  }

  @override
  void dispose() {
    _skillInputController.dispose();
    super.dispose();
  }

  void _onCancel() {
    _tempSkills = List.from(widget.user.skills);
    _skillInputController.clear();
    setState(() => _isEditing = false);
  }

  void _onSave() {
    context.read<ProfileCubit>().saveSkills(_tempSkills);
    _skillInputController.clear();
    setState(() => _isEditing = false);
  }

  void _onAddSkill() {
    final skill = _skillInputController.text.trim().toLowerCase();
    if (skill.isNotEmpty && !_tempSkills.contains(skill)) {
      setState(() {
        _tempSkills.add(skill);
      });
      _skillInputController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pageState = context.findAncestorStateOfType<_ProfilePageState>()!;

    return pageState._buildSectionCard(
      context: context,
      title: 'Skills',
      actionButton: pageState._buildEditSaveCancelButtons(
        isEditing: _isEditing,
        onEdit: () => setState(() => _isEditing = true),
        onSave: _onSave,
        onCancel: _onCancel,
      ),
      child: _isEditing
          ? _buildSkillsEditView(context)
          : _buildSkillsDisplayView(context, widget.user.skills),
    );
  }

  Widget _buildSkillsDisplayView(BuildContext context, List<String> skills) {
    if (skills.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Text('Add your top skills.'),
      );
    }
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        spacing: 8.0,
        runSpacing: 4.0,
        children: skills.map((skill) {
          return Chip(
            label: Text(skill),
            backgroundColor: widget.primaryColor.withOpacity(0.1),
            labelStyle: TextStyle(
              color: widget.primaryColor,
              fontWeight: FontWeight.w500,
            ),
            side: BorderSide.none,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSkillsEditView(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // (حقل الإضافة)
          TextField(
            controller: _skillInputController,
            decoration: InputDecoration(
              labelText: 'Add a new skill',
              helperText: 'e.g. dart, flutter, firebase',
              suffixIcon: IconButton(
                icon: Icon(Icons.add, color: widget.primaryColor),
                onPressed: _onAddSkill,
              ),
            ),
            onSubmitted: (value) => _onAddSkill(),
          ),
          const SizedBox(height: 16),
          // (عرض المهارات المؤقتة)
          if (_tempSkills.isEmpty)
            const Text('No skills added yet.')
          else
            Wrap(
              spacing: 8.0,
              runSpacing: 4.0,
              children: _tempSkills.map((skill) {
                return Chip(
                  label: Text(skill),
                  backgroundColor: widget.primaryColor.withOpacity(0.1),
                  labelStyle: TextStyle(
                    color: widget.primaryColor,
                    fontWeight: FontWeight.w500,
                  ),
                  side: BorderSide.none,
                  deleteIcon: const Icon(Icons.close, size: 16),
                  onDeleted: () {
                    setState(() {
                      _tempSkills.remove(skill);
                    });
                  },
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}
