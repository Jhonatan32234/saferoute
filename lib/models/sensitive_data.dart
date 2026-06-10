class GPSLocation {
  final double latitude;
  final double longitude;
  final double speedKmh;
  final String timestamp;
  final String provider;

  GPSLocation({
    required this.latitude,
    required this.longitude,
    required this.speedKmh,
    required this.timestamp,
    required this.provider,
  });

  factory GPSLocation.fromJson(Map<String, dynamic> json) {
    return GPSLocation(
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      speedKmh: (json['speed_kmh'] as num).toDouble(),
      timestamp: json['timestamp'] as String,
      provider: json['provider'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'speed_kmh': speedKmh,
      'timestamp': timestamp,
      'provider': provider,
    };
  }
}

class BankAccount {
  final String bankName;
  final String accountNumber;
  final String clabe;
  final String accountType;

  BankAccount({
    required this.bankName,
    required this.accountNumber,
    required this.clabe,
    required this.accountType,
  });

  factory BankAccount.fromJson(Map<String, dynamic> json) {
    return BankAccount(
      bankName: json['bank_name'] as String,
      accountNumber: json['account_number'] as String,
      clabe: json['clabe'] as String,
      accountType: json['account_type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'bank_name': bankName,
      'account_number': accountNumber,
      'clabe': clabe,
      'account_type': accountType,
    };
  }
}

class RouteDetail {
  final String routeId;
  final double originLat;
  final double originLng;
  final String originAddress;
  final double destLat;
  final double destLng;
  final String destAddress;
  final double distanceKm;
  final int durationMin;
  final String riskLevel;
  final String completedAt;

  RouteDetail({
    required this.routeId,
    required this.originLat,
    required this.originLng,
    required this.originAddress,
    required this.destLat,
    required this.destLng,
    required this.destAddress,
    required this.distanceKm,
    required this.durationMin,
    required this.riskLevel,
    required this.completedAt,
  });

  factory RouteDetail.fromJson(Map<String, dynamic> json) {
    return RouteDetail(
      routeId: json['route_id'] as String,
      originLat: (json['origin_lat'] as num).toDouble(),
      originLng: (json['origin_lng'] as num).toDouble(),
      originAddress: json['origin_address'] as String,
      destLat: (json['dest_lat'] as num).toDouble(),
      destLng: (json['dest_lng'] as num).toDouble(),
      destAddress: json['dest_address'] as String,
      distanceKm: (json['distance_km'] as num).toDouble(),
      durationMin: json['duration_min'] as int,
      riskLevel: json['risk_level'] as String,
      completedAt: json['completed_at'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'route_id': routeId,
      'origin_lat': originLat,
      'origin_lng': originLng,
      'origin_address': originAddress,
      'dest_lat': destLat,
      'dest_lng': destLng,
      'dest_address': destAddress,
      'distance_km': distanceKm,
      'duration_min': durationMin,
      'risk_level': riskLevel,
      'completed_at': completedAt,
    };
  }
}

class RouteHistory {
  final int totalRoutes;
  final double totalDistanceKm;
  final RouteDetail lastRoute;
  final List<RouteDetail> frequentRoutes;
  final String timestamp;

  RouteHistory({
    required this.totalRoutes,
    required this.totalDistanceKm,
    required this.lastRoute,
    required this.frequentRoutes,
    required this.timestamp,
  });

  factory RouteHistory.fromJson(Map<String, dynamic> json) {
    return RouteHistory(
      totalRoutes: json['total_routes'] as int,
      totalDistanceKm: (json['total_distance_km'] as num).toDouble(),
      lastRoute: RouteDetail.fromJson(json['last_route']),
      frequentRoutes: (json['frequent_routes'] as List)
          .map((route) => RouteDetail.fromJson(route))
          .toList(),
      timestamp: json['timestamp'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_routes': totalRoutes,
      'total_distance_km': totalDistanceKm,
      'last_route': lastRoute.toJson(),
      'frequent_routes': frequentRoutes.map((r) => r.toJson()).toList(),
      'timestamp': timestamp,
    };
  }
}

class SensitiveData {
  final GPSLocation gpsLocation;
  final RouteHistory routeHistory;
  final String stripeToken;
  final BankAccount bankAccount;
  final String lastUpdated;

  SensitiveData({
    required this.gpsLocation,
    required this.routeHistory,
    required this.stripeToken,
    required this.bankAccount,
    required this.lastUpdated,
  });

  factory SensitiveData.fromJson(Map<String, dynamic> json) {
    return SensitiveData(
      gpsLocation: GPSLocation.fromJson(json['gps_location']),
      routeHistory: RouteHistory.fromJson(json['route_history']),
      stripeToken: json['stripe_token'] as String,
      bankAccount: BankAccount.fromJson(json['bank_account']),
      lastUpdated: json['last_updated'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'gps_location': gpsLocation.toJson(),
      'route_history': routeHistory.toJson(),
      'stripe_token': stripeToken,
      'bank_account': bankAccount.toJson(),
      'last_updated': lastUpdated,
    };
  }
}
