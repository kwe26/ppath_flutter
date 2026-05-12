class AppUser {
  final String id;
  final String email;
  final String name;
  final String? phone;
  final String role;
  final String? referralCode;
  AppUser({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.phone,
    this.referralCode,
  });
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    email: (j['email'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    phone: j['phone']?.toString(),
    role: (j['role'] ?? 'parent').toString(),
    referralCode: j['referral_code']?.toString(),
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'name': name,
    'phone': phone,
    'role': role,
    'referral_code': referralCode,
  };
}

class Child {
  final String id;
  final String name;
  final int? age;
  final String? childClass;
  Child({required this.id, required this.name, this.age, this.childClass});
  factory Child.fromJson(Map<String, dynamic> j) => Child(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    age: j['age'] is int ? j['age'] as int : int.tryParse('${j['age'] ?? ''}'),
    childClass: j['child_class']?.toString(),
  );
}

class ShopItem {
  final String id;
  final String name;
  final String? description;
  final double price;
  final String itemType;
  final String? imageBase64;
  final bool active;
  final double commission;
  final String? sampleUrl;
  final String? sampleImageBase64;
  final bool comingSoon;
  ShopItem({
    required this.id,
    required this.name,
    required this.price,
    required this.itemType,
    this.description,
    this.imageBase64,
    this.active = true,
    this.commission = 0,
    this.sampleUrl,
    this.sampleImageBase64,
    this.comingSoon = false,
  });
  factory ShopItem.fromJson(Map<String, dynamic> j) => ShopItem(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    name: (j['name'] ?? '').toString(),
    description: j['description']?.toString(),
    price: _toD(j['price']),
    itemType: (j['item_type'] ?? 'other').toString(),
    imageBase64: j['image_base64']?.toString(),
    active: j['active'] != false,
    commission: _toD(j['commission'] ?? 0),
    sampleUrl: j['sample_url']?.toString(),
    sampleImageBase64: j['sample_image_base64']?.toString(),
    comingSoon: j['coming_soon'] == true,
  );
}

double _toD(dynamic v) {
  if (v is num) return v.toDouble();
  return double.tryParse('${v ?? 0}') ?? 0;
}

class Payment {
  final String id;
  final double amount;
  final String status;
  final String? createdAt;
  final List<dynamic> items;
  final String? utr;
  final String? note;
  final String? adminNote;
  final String? screenshotBase64;
  Payment({
    required this.id,
    required this.amount,
    required this.status,
    required this.items,
    this.createdAt,
    this.utr,
    this.note,
    this.adminNote,
    this.screenshotBase64,
  });
  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    amount: _toD(j['amount']),
    status: (j['status'] ?? 'pending').toString(),
    items: (j['items'] as List?) ?? const [],
    createdAt: j['created_at']?.toString(),
    utr: j['utr']?.toString(),
    note: j['note']?.toString(),
    adminNote: j['admin_note']?.toString(),
    screenshotBase64: j['screenshot_base64']?.toString(),
  );
}

class AppNotification {
  final String id;
  final String title;
  final String? body;
  final String? imageBase64;
  final bool read;
  final String? createdAt;
  AppNotification({
    required this.id,
    required this.title,
    this.body,
    this.imageBase64,
    this.read = false,
    this.createdAt,
  });
  factory AppNotification.fromJson(Map<String, dynamic> j) => AppNotification(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    title: (j['title'] ?? '').toString(),
    body: j['body']?.toString(),
    imageBase64: j['image_base64']?.toString(),
    read: j['read'] == true,
    createdAt: j['created_at']?.toString(),
  );
}

class Ad {
  final String id;
  final String title;
  final String? body;
  final String? imageBase64;
  final bool active;
  Ad({
    required this.id,
    required this.title,
    this.body,
    this.imageBase64,
    this.active = true,
  });
  factory Ad.fromJson(Map<String, dynamic> j) => Ad(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    title: (j['title'] ?? '').toString(),
    body: j['body']?.toString(),
    imageBase64: j['image_base64']?.toString(),
    active: j['active'] != false,
  );
}

class VideoItem {
  final String id;
  final String title;
  final String youtubeUrl;
  final String? description;
  final String? childClass;
  final bool active;
  VideoItem({
    required this.id,
    required this.title,
    required this.youtubeUrl,
    this.description,
    this.childClass,
    this.active = true,
  });
  factory VideoItem.fromJson(Map<String, dynamic> j) => VideoItem(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    title: (j['title'] ?? '').toString(),
    youtubeUrl: (j['youtube_url'] ?? '').toString(),
    description: j['description']?.toString(),
    childClass: j['child_class']?.toString(),
    active: j['active'] != false,
  );
}

class AttendanceRecord {
  final String id;
  final String childId;
  final String date;
  final String status;
  final String? note;
  AttendanceRecord({
    required this.id,
    required this.childId,
    required this.date,
    required this.status,
    this.note,
  });
  factory AttendanceRecord.fromJson(Map<String, dynamic> j) => AttendanceRecord(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    childId: (j['child_id'] ?? '').toString(),
    date: (j['date'] ?? '').toString(),
    status: (j['status'] ?? '').toString(),
    note: j['note']?.toString(),
  );
}

class Wallet {
  final double balance;
  final List<dynamic> transactions;
  Wallet({required this.balance, required this.transactions});
  factory Wallet.fromJson(Map<String, dynamic> j) => Wallet(
    balance: _toD(j['balance']),
    transactions: (j['transactions'] as List?) ?? const [],
  );
}

class Withdrawal {
  final String id;
  final double amount;
  final String status;
  final String? upiId;
  final String? note;
  final String? adminNote;
  final String? createdAt;
  Withdrawal({
    required this.id,
    required this.amount,
    required this.status,
    this.upiId,
    this.note,
    this.adminNote,
    this.createdAt,
  });
  factory Withdrawal.fromJson(Map<String, dynamic> j) => Withdrawal(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    amount: _toD(j['amount']),
    status: (j['status'] ?? 'pending').toString(),
    upiId: j['upi_id']?.toString(),
    note: j['note']?.toString(),
    adminNote: j['admin_note']?.toString(),
    createdAt: j['created_at']?.toString(),
  );
}

class Feedback {
  final String id;
  final String type;
  final int? rating;
  final String? message;
  final String? adminReply;
  final String? createdAt;
  Feedback({
    required this.id,
    required this.type,
    this.rating,
    this.message,
    this.adminReply,
    this.createdAt,
  });
  factory Feedback.fromJson(Map<String, dynamic> j) => Feedback(
    id: (j['id'] ?? j['_id'] ?? '').toString(),
    type: (j['type'] ?? '').toString(),
    rating: j['rating'] is int
        ? j['rating'] as int
        : int.tryParse('${j['rating'] ?? ''}'),
    message: j['message']?.toString(),
    adminReply: j['admin_reply']?.toString(),
    createdAt: j['created_at']?.toString(),
  );
}

class UpiSettings {
  final String? upiId;
  final String? qrImageBase64;
  final double? feeAmount;
  final String? instructions;
  UpiSettings({
    this.upiId,
    this.qrImageBase64,
    this.feeAmount,
    this.instructions,
  });
  factory UpiSettings.fromJson(Map<String, dynamic> j) => UpiSettings(
    upiId: j['upi_id']?.toString(),
    qrImageBase64: j['qr_image_base64']?.toString(),
    feeAmount: j['fee_amount'] is num
        ? (j['fee_amount'] as num).toDouble()
        : null,
    instructions: j['instructions']?.toString(),
  );
}
