import 'package:cv_box/core/di.dart';
import 'package:cv_box/feature/home/data/department_model.dart';
import 'package:cv_box/feature/home/presentation/dep_cubit/department_cubit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class DepartmentPage extends StatelessWidget {
  final String categoryId;

  const DepartmentPage({super.key, required this.categoryId});

  @override
  Widget build(BuildContext context) {
    List<DepartmentModel> departments = [];
    return BlocProvider(
      create: (context) => sl<DepartmentCubit>()..getDepartments(categoryId),
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'Departments in: ${Uri.decodeComponent(categoryId)}',
            style: const TextStyle(fontSize: 18),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        body: BlocBuilder<DepartmentCubit, DepartmentState>(
          builder: (context, state) {
            if (state is DepartmentLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is DepartmentError) {
              return _buildErrorState(context, state.message);
            } else if (state is DepartmentLoaded) {
              departments = state.departments;

              final sortedDepartments = List<DepartmentModel>.from(departments)
                ..sort((a, b) => a.priority.compareTo(b.priority));

              return _buildDepartmentList(context, sortedDepartments);
            }
            return const Center(child: Text('Something went wrong.'));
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
            Text('Error: $message', style: const TextStyle(color: Colors.red)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                context.read<DepartmentCubit>().getDepartments(categoryId);
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDepartmentList(
    BuildContext context,
    List<DepartmentModel> departments,
  ) {
    if (departments.isEmpty) {
      return const Center(
        child: Text('No departments found for this category.'),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      itemCount: departments.length,
      itemBuilder: (context, index) {
        final department = departments[index];
        return _buildDepartmentCard(context, department);
      },
    );
  }

  Widget _buildDepartmentCard(
    BuildContext context,
    DepartmentModel department,
  ) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () {
          context.goNamed(
            'userList',
            pathParameters: {
              'categoryId': categoryId,
              'departmentId': department.id,
              'departmentName': department.name,
            },
          );
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
          child: Row(
            children: [
              // Placeholder for the image/icon
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  color: Colors.grey.shade200,
                ),
                child: const Icon(
                  Icons.business_center,
                  size: 28,
                  color: Colors.blueAccent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      department.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Priority: ${department.priority}',
                      style: TextStyle(fontSize: 13, color: Colors.grey[600]),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.arrow_forward_ios, size: 16, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}
