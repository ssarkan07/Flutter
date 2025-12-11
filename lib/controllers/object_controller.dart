import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/object_model.dart';
import '../services/api_service.dart';

class ObjectController extends GetxController {
  final ApiService _apiService = ApiService();
  final RxList<ObjectModel> objects = <ObjectModel>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isLoadingMore = false.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchObjects();
  }

  void _handleApiError(dynamic error, String title) {
    String message = error.toString();

    Get.snackbar(
      title,
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: Duration(seconds: 3),
      margin: EdgeInsets.all(16),
    );
  }

  Future<void> fetchObjects({bool refresh = false}) async {
    if (refresh) {
      currentPage.value = 1;
      hasMore.value = true;
    }

    isLoading.value = !refresh;

    try {
      final newObjects = await _apiService.getObjects(page: currentPage.value);

      if (refresh) objects.clear(); // Clear now that we have new data

      if (newObjects.isEmpty) {
        hasMore.value = false;
      } else {
        objects.addAll(newObjects);
        currentPage.value++;
      }
    } catch (e) {
      _handleApiError(e, 'Failed to fetch data');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadMore() async {
    if (isLoadingMore.value || !hasMore.value) return;

    isLoadingMore.value = true;

    try {
      final newObjects = await _apiService.getObjects(page: currentPage.value);

      if (newObjects.isEmpty) {
        hasMore.value = false;
      } else {
        objects.addAll(newObjects);
        currentPage.value++;
      }
    } catch (e) {
      _handleApiError(e, 'Failed to load more');
    } finally {
      isLoadingMore.value = false;
    }
  }

  Future<void> createObject(ObjectModel object) async {
    isLoading.value = true;
    ObjectModel? newObject;

    // 1. Handle API Exception Separately
    try {
      newObject = await _apiService.createObject(object);
    } catch (e) {
      isLoading.value = false;
      _handleApiError(e, 'Creation Failed');
      return;
    }
    // 2. Update Local State (Only if API succeeded)
    try {
      objects.insert(0, object);

      Get.back();
      Get.snackbar(
          'Success', 'Object created successfully',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white
      );
    } catch (e) {
      Get.snackbar('Error', 'Data sync error: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> updateObject(String id, ObjectModel object) async {
    isLoading.value = true;

    ObjectModel updatedObject;

    // --- PART 1: API Call ---
    try {
      updatedObject = await _apiService.updateObject(id, object);
    } catch (e) {
      isLoading.value = false;
      _handleApiError(e, 'Update Failed');
      // return;
    }

    // --- PART 2: Local State Update ---
    try {
      final index = objects.indexWhere((obj) => obj.id == id);
      if (index != -1) {
        objects[index] = object;
      }

      Get.back();
      Get.snackbar(
          'Success', 'Object updated successfully',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white
      );
    } catch (e) {
      print(e);
      Get.snackbar(
          'Error', 'Local update error: ${e.toString()}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white
      );
    } finally {
      // Ensures loading stops after Step finishes (success or failure)
      isLoading.value = false;
    }
  }

  Future<void> deleteObject(String id) async {
    // 1. Optimistic Update Setup
    final index = objects.indexWhere((obj) => obj.id == id);
    ObjectModel? deletedObject;

    if (index != -1) {
      deletedObject = objects[index];
      objects.removeAt(index);
    }

    // 2. Handle API Exception Separately
    try {
      await _apiService.deleteObject(id);

      Get.snackbar(
          'Success', 'Object deleted',
          snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.green, colorText: Colors.white
      );

    } catch (e) {
      if (e.toString().contains('404')) {
        Get.snackbar(
            'Sync Updated', 'Item was already deleted on server',
            snackPosition: SnackPosition.BOTTOM, backgroundColor: Colors.orange, colorText: Colors.white
        );

        return;
      }

      if (deletedObject != null && index != -1) {
        objects.insert(index, deletedObject);
      }
      _handleApiError(e, 'Delete Failed');
    }
  }
}