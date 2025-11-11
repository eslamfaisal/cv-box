import 'package:cv_box/core/di.dart';
import 'package:cv_box/core/go_route/app_routes.dart';
import 'package:cv_box/feature/user/data/models/basic_user_info_model.dart';
import 'package:cv_box/feature/user/presentation/cubit/user_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class UserListPage extends StatefulWidget {
  final String departmentId;
  final String departmentName;
  const UserListPage({
    super.key,
    required this.departmentId,
    required this.departmentName,
  });

  @override
  State<UserListPage> createState() => _UserListPageState();
}

class _UserListPageState extends State<UserListPage> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<UserCubit>()..getUserList(widget.departmentId),
      child: Scaffold(
        appBar: AppBar(title: Text('Experts in: ${widget.departmentName}')),
        body: Column(
          children: [
            Builder(
              builder: (context) {
                // الآن نحن نمرر الـ context الصحيح
                return _buildSearchBar(context);
              },
            ),
            // 2. الفلاتر والقائمة
            Expanded(
              child: BlocBuilder<UserCubit, UserState>(
                buildWhen: (previous, current) {
                  return current is UserListLoading ||
                      current is UserListLoaded ||
                      current is UserListError ||
                      current is UserInitial;
                },
                builder: (context, state) {
                  // --- حالة التحميل ---
                  if (state is UserListLoading || state is UserInitial) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  // --- حالة الخطأ ---
                  else if (state is UserListError) {
                    return _buildErrorState(
                      context,
                      state.message,
                      widget.departmentId,
                    );
                  }
                  // --- حالة النجاح وعرض البيانات ---
                  else if (state is UserListLoaded) {
                    return Column(
                      children: [
                        // 3. بناء فلتر المدينة (فقط إذا كان لدينا مدن متاحة)
                        if (state.availableCities.isNotEmpty)
                          _buildCityFilter(
                            context,
                            state.availableCities,
                            state.selectedCity,
                          ),

                        // 4. التحقق من القائمة المفلترة (هل هي فارغة؟)
                        if (state.filteredUsers.isEmpty)
                          Expanded(
                            // نستخدم Expanded لتوسيط الرسالة
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24.0),
                                child: Text(
                                  // رسالة ذكية بناءً على سبب الفراغ
                                  (state.currentSearchQuery.isNotEmpty ||
                                          state.selectedCity != null)
                                      ? 'No experts match your filters.'
                                      : 'No experts found in this department.',
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                          )
                        else
                          // 5. بناء قائمة المستخدمين
                          Expanded(
                            child: _buildExpertList(
                              context,
                              state.filteredUsers,
                            ),
                          ),
                      ],
                    );
                  }

                  // --- حالة غير متوقعة ---
                  return const SizedBox.shrink();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ودجت بناء شريط البحث
  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      // تعديل الـ padding ليناسب الفلتر الذي تحته
      padding: const EdgeInsets.fromLTRB(12.0, 12.0, 12.0, 0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Search by name or title...',
          prefixIcon: const Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12.0)),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    // استدعاء دالة الكيوبت الجديدة
                    context.read<UserCubit>().searchQueryChanged('');
                    FocusScope.of(context).unfocus(); // إخفاء الكيبورد
                  },
                )
              : null,
        ),
        onChanged: (query) {
          // لإعادة بناء الـ SuffixIcon (زر المسح)
          setState(() {});
          // استدعاء دالة الكيوبت الجديدة مع كل تغيير
          context.read<UserCubit>().searchQueryChanged(query);
        },
      ),
    );
  }

  /// ودجت بناء فلتر المدينة (القائمة المنسدلة)
  Widget _buildCityFilter(
    BuildContext context,
    List<String> cities,
    String? selectedCity,
  ) {
    // إضافة خيار "كل المدن" كخيار افتراضي
    final dropdownItems = <String>['All Cities', ...cities];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      child: DropdownButtonFormField<String>(
        value: selectedCity ?? 'All Cities', // القيمة المختارة حالياً
        decoration: InputDecoration(
          labelText: 'Filter by City',
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
        ),
        items: dropdownItems.map((city) {
          return DropdownMenuItem<String>(value: city, child: Text(city));
        }).toList(),
        onChanged: (newValue) {
          // استدعاء دالة الكيوبت عند اختيار قيمة جديدة
          if (newValue == 'All Cities') {
            context.read<UserCubit>().cityFilterChanged(null); // إلغاء الفلتر
          } else {
            context.read<UserCubit>().cityFilterChanged(newValue);
          }
        },
      ),
    );
  }

  /// ودجت بناء حالة الخطأ
  Widget _buildErrorState(
    BuildContext context,
    String message,
    String departmentId,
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
                // إعادة المحاولة
                context.read<UserCubit>().getUserList(departmentId);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  /// ودجت بناء قائمة الخبراء (المستخدمين)
  Widget _buildExpertList(
    BuildContext context,
    List<BasicUserInfoModel> users,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: users.length,
      itemBuilder: (context, index) {
        final user = users[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          elevation: 3,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: ListTile(
            leading: CircleAvatar(
              radius: 28,
              backgroundImage:
                  (user.profileImage != null && user.profileImage!.isNotEmpty)
                  ? NetworkImage(user.profileImage!)
                  : null,
              child: (user.profileImage == null || user.profileImage!.isEmpty)
                  ? Text(
                      user.name.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontSize: 20),
                    )
                  : null,
            ),
            title: Text(
              user.name,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text(
              user.jobTitle ?? 'No title provided',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () {
              context.push(
                '${AppRoutes.userDetails}/${user.userId}',
                extra: user,
              );
            },
          ),
        );
      },
    );
  }
}
