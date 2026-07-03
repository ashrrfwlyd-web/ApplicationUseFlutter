import 'package:flutter/material.dart';
import '../models/driver_model.dart';
import '../models/order_model.dart';
import '../services/firestore_service.dart';
import '../services/order_service.dart';

class OrderProvider with ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();
  final OrderService _orderService = OrderService();

  // ── المتغيرات الحالية ──────────────────────────────────────────────
  List<DriverModel> _drivers = [];
  List<DriverModel> get drivers => _drivers;

  List<OrderModel> _userOrders = [];
  List<OrderModel> get userOrders => List.unmodifiable(_userOrders);

  List<OrderModel> _allOrders = [];
  List<OrderModel> get allOrders => List.unmodifiable(_allOrders);

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  // ── المتغيرات الجديدة (التي كانت تسبب الأخطاء) ──────────────────────
  OrderModel? _currentOrder; // لتخزين الطلب النشط حالياً
  OrderModel? get currentOrder => _currentOrder;

  double? liveLat; // إحداثيات السائق الحالية
  double? liveLng;
  double distanceToUser = 0.0; // المسافة بين السائق والمستخدم
  String estimatedArrivalTime = "جاري الحساب..."; // وقت الوصول

  // ── الدوال الحالية ────────────────────────────────────────────────
  Future<void> fetchDrivers() async {
    try {
      _drivers = await _firestoreService.getDrivers();
      notifyListeners();
    } catch (e) {
      debugPrint('fetchDrivers error: $e');
    }
  }

  // تعديل: إضافة Order إلى addOrder ليتم استدعاؤه في الشاشات
  Future<void> addOrder(OrderModel order) async {
     try {
       await _firestoreService.createOrder(order);
       _currentOrder = order; // تعيين الطلب الحالي
       notifyListeners();
     } catch (e) {
       debugPrint('addOrder error: $e');
     }
  }

  Future<OrderModel?> placeOrder({
    required String userId,
    required int quantity,
    required double price,
    required double userLat,
    required double userLng,
  }) async {
    try {
      final order = OrderModel(
        id: '', // سيتم توليده في فيرستور
        userId: userId,
        quantity: quantity,
        price: price,
        status: OrderStatus.pending,
        createdAt: DateTime.now(),
        userLat: userLat,
        userLng: userLng,
      );
      final createdOrder = await _firestoreService.createOrder(order);
      _currentOrder = createdOrder; // حفظ الطلب الحالي للتتبع
      notifyListeners();
      return createdOrder;
    } catch (e) {
      debugPrint('placeOrder error: $e');
      return null;
    }
  }

  // ── الدوال الجديدة المطلوبة لحل أخطاء التتبع ────────────────────────

  // دالة لبدء تتبع السائق (هنا تضع منطق الربط مع Firebase Realtime)
  void startTrackingDriver(String driverId) {
    debugPrint('بدء تتبع السائق: $driverId');
    // مثال: تحديث إحداثيات وهمية لتجربة الكود
    liveLat = 13.5783; 
    liveLng = 44.0139;
    distanceToUser = 1.5; 
    estimatedArrivalTime = "10 دقائق";
    notifyListeners();
  }

  // دالة لمسح الطلب الحالي عند الانتهاء أو الإلغاء
  void clearCurrentOrder() {
    _currentOrder = null;
    liveLat = null;
    liveLng = null;
    notifyListeners();
  }

  void listenToUserOrders(String userId) {
    _firestoreService.getUserOrders(userId).listen((orders) {
      _userOrders = orders;
      notifyListeners();
    });
  }

  Future<void> fetchAllOrders() async {
    _isLoading = true;
    notifyListeners();
    try {
      _allOrders = await _orderService.getAllOrders();
    } catch (e) {
      debugPrint('fetchAllOrders error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}