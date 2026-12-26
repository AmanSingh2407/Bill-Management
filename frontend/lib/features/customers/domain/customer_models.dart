import 'dart:convert';

class CustomerAddressModel {
  const CustomerAddressModel({
    required this.line1,
    this.line2,
    this.city,
    this.stateName,
    this.stateCode,
    this.pincode,
    this.country = 'India',
  });

  final String line1;
  final String? line2;
  final String? city;
  final String? stateName;
  final String? stateCode;
  final String? pincode;
  final String country;

  factory CustomerAddressModel.fromJson(Map<String, dynamic> json) =>
      CustomerAddressModel(
        line1: (json['line1'] as String?) ?? '',
        line2: json['line2'] as String?,
        city: json['city'] as String?,
        stateName: (json['stateName'] ?? json['state_name']) as String?,
        stateCode: (json['stateCode'] ?? json['state_code']) as String?,
        pincode: json['pincode'] as String?,
        country: (json['country'] as String?) ?? 'India',
      );

  Map<String, dynamic> toJson() => {
        'line1': line1,
        if (line2 != null && line2!.isNotEmpty) 'line2': line2,
        if (city != null && city!.isNotEmpty) 'city': city,
        if (stateName != null && stateName!.isNotEmpty) 'stateName': stateName,
        if (stateCode != null && stateCode!.isNotEmpty) 'stateCode': stateCode,
        if (pincode != null && pincode!.isNotEmpty) 'pincode': pincode,
        'country': country,
      };
}

class CustomerModel {
  const CustomerModel({
    required this.id,
    required this.businessId,
    required this.name,
    this.customerType = 'INDIVIDUAL',
    this.companyName,
    this.phone,
    this.email,
    this.gstin,
    this.openingBalancePaise = 0,
    this.currentBalancePaise = 0,
    this.notes,
    this.city,
    this.stateName,
    this.stateCode,
    this.billingAddress,
    this.shippingAddress,
    this.isActive = true,
    this.version = 1,
    this.syncStatus = 'SYNCED',
    this.totalInvoices = 0,
    this.totalBilledPaise = 0,
    this.totalPaidPaise = 0,
    this.outstandingPaise = 0,
  });

  final String id;
  final String businessId;
  final String name;
  final String customerType;
  final String? companyName;
  final String? phone;
  final String? email;
  final String? gstin;
  final int openingBalancePaise;
  final int currentBalancePaise;
  final String? notes;
  final String? city;
  final String? stateName;
  final String? stateCode;
  final CustomerAddressModel? billingAddress;
  final CustomerAddressModel? shippingAddress;
  final bool isActive;
  final int version;
  final String syncStatus;
  final int totalInvoices;
  final int totalBilledPaise;
  final int totalPaidPaise;
  final int outstandingPaise;

  factory CustomerModel.fromJson(Map<String, dynamic> json) {
    final summary = json['summary'] as Map<String, dynamic>?;
    final bRaw = json['billingAddress'];
    final sRaw = json['shippingAddress'];
    return CustomerModel(
      id: json['id'] as String,
      businessId: (json['businessId'] ?? json['business_id'] ?? '') as String,
      name: (json['name'] as String?) ?? '',
      customerType: (json['customerType'] ?? json['customer_type'] ?? 'INDIVIDUAL') as String,
      companyName: (json['companyName'] ?? json['company_name']) as String?,
      phone: json['phone'] as String?,
      email: json['email'] as String?,
      gstin: json['gstin'] as String?,
      openingBalancePaise: ((json['openingBalancePaise'] ?? 0) as num).toInt(),
      currentBalancePaise: ((json['currentBalancePaise'] ?? 0) as num).toInt(),
      notes: json['notes'] as String?,
      city: json['city'] as String?,
      stateName: json['stateName'] as String?,
      stateCode: json['stateCode'] as String?,
      billingAddress: bRaw is Map<String, dynamic> ? CustomerAddressModel.fromJson(bRaw) : null,
      shippingAddress: sRaw is Map<String, dynamic> ? CustomerAddressModel.fromJson(sRaw) : null,
      isActive: (json['isActive'] as bool?) ?? true,
      version: ((json['version'] ?? 1) as num).toInt(),
      syncStatus: (json['syncStatus'] as String?) ?? 'SYNCED',
      totalInvoices: ((summary?['totalInvoices'] ?? 0) as num).toInt(),
      totalBilledPaise: ((summary?['totalBilledPaise'] ?? 0) as num).toInt(),
      totalPaidPaise: ((summary?['totalPaidPaise'] ?? 0) as num).toInt(),
      outstandingPaise: ((summary?['outstandingPaise'] ?? json['currentBalancePaise'] ?? 0) as num).toInt(),
    );
  }

  static CustomerAddressModel? decodeAddress(String? rawJson) {
    if (rawJson == null || rawJson.isEmpty) return null;
    try {
      return CustomerAddressModel.fromJson(jsonDecode(rawJson) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }
}

class CustomerLedgerEntry {
  const CustomerLedgerEntry({
    required this.id,
    required this.entryType,
    this.referenceNumber,
    this.description,
    required this.debitPaise,
    required this.creditPaise,
    required this.runningBalancePaise,
    required this.entryDate,
  });

  final String id;
  final String entryType;
  final String? referenceNumber;
  final String? description;
  final int debitPaise;
  final int creditPaise;
  final int runningBalancePaise;
  final String entryDate;

  factory CustomerLedgerEntry.fromJson(Map<String, dynamic> json) =>
      CustomerLedgerEntry(
        id: json['id'] as String,
        entryType: (json['entry_type'] as String?) ?? '',
        referenceNumber: json['reference_number'] as String?,
        description: json['description'] as String?,
        debitPaise: ((json['debit_paise'] ?? 0) as num).toInt(),
        creditPaise: ((json['credit_paise'] ?? 0) as num).toInt(),
        runningBalancePaise: ((json['running_balance_paise'] ?? 0) as num).toInt(),
        entryDate: (json['entry_date'] ?? '').toString(),
      );
}
