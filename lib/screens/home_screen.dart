import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/object_controller.dart';
import '../models/object_model.dart';

class HomeScreen extends StatelessWidget {
  final AuthController authController = Get.find();
  final ObjectController objectController = Get.find();

  // 1. Local state to manage the visual limit
  final RxInt displayLimit = 10.obs;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Colors.deepPurple;
    final backgroundColor = Colors.grey[100];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: primaryColor,
        centerTitle: true, // Generally looks better on web too
        title: Text(
            'Dashboard',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.white)
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.logout_rounded, color: Colors.white70),
            tooltip: 'Sign Out',
            onPressed: () => authController.signOut(),
          ),
        ],
      ),
      body: Obx(() {
        if (objectController.isLoading.value && objectController.objects.isEmpty) {
          return Center(child: CircularProgressIndicator(color: primaryColor));
        }

        if (objectController.objects.isEmpty) {
          return _buildEmptyState();
        }

        // 2. Calculate items to render
        int visibleCount = objectController.objects.length < displayLimit.value
            ? objectController.objects.length
            : displayLimit.value;

        // 3. Check for "View More"
        bool hasMoreHidden = objectController.objects.length > displayLimit.value;

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: 800), // Prevents wide stretching on Web
            child: Scrollbar( // Adds a visible scrollbar for Desktop/Web users
              thumbVisibility: true,
              child: RefreshIndicator(
                color: primaryColor,
                onRefresh: () async {
                  displayLimit.value = 10;
                  await objectController.fetchObjects(refresh: true);
                },
                child: ListView.builder(
                  padding: EdgeInsets.fromLTRB(16, 20, 16, 80),
                  // Add +1 count for View More button
                  itemCount: visibleCount + (hasMoreHidden ? 1 : 0),
                  itemBuilder: (context, index) {
                    if (index == visibleCount) {
                      return _buildViewMoreButton(
                          remainingCount: objectController.objects.length - visibleCount
                      );
                    }

                    final object = objectController.objects[index];
                    return _buildObjectCard(object, context);
                  },
                ),
              ),
            ),
          ),
        );
      }),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed('/create'),
        backgroundColor: primaryColor,
        elevation: 4,
        icon: Icon(Icons.add_rounded, color: Colors.white),
        label: Text('Create New', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  // --- Widgets ---

  Widget _buildViewMoreButton({required int remainingCount}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10),
      child: Center( // Center the button itself
        child: Column(
          children: [
            Text(
              '+ $remainingCount more objects',
              style: TextStyle(color: Colors.grey[500], fontSize: 12),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                // Show next 10 items
                // You can change this to show ALL if preferred: displayLimit.value = objectController.objects.length;
                displayLimit.value += 10;
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurple,
                elevation: 0,
                side: BorderSide(color: Colors.deepPurple.withOpacity(0.3)),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('View More'),
                  SizedBox(width: 8),
                  Icon(Icons.expand_more_rounded, size: 18),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildObjectCard(ObjectModel object, BuildContext context) {
    final dataSummary = object.data.entries
        .take(2)
        .map((e) => "${e.key}: ${e.value}")
        .join('  •  ');

    return Container(
      margin: EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            spreadRadius: 2,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          hoverColor: Colors.deepPurple.withOpacity(0.05), // Hover effect for Web Mouse
          onTap: () => Get.toNamed('/detail', arguments: object),
          child: Padding(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Colors.deepPurple.shade50,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Center(
                    child: Text(
                      object.name.isNotEmpty ? object.name[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: Colors.deepPurple,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              object.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: Colors.grey[800],
                              ),
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.grey[100],
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                            child: Text(
                              '#${object.id}',
                              style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Text(
                        dataSummary.isEmpty ? 'No additional data' : dataSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[300]),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 5))
              ],
            ),
            child: Icon(Icons.inbox_rounded, size: 60, color: Colors.deepPurple.shade200),
          ),
          SizedBox(height: 20),
          Text(
            'No objects found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }
}