import 'dart:developer' as developer;
import '../exceptions/matp_exceptions.dart';
import 'matp_api_client.dart';

/// Service for MATP delivery operations using the integrated MATP API client
///
/// This service demonstrates how to use the MATP API client with automatic
/// authentication integration. All requests will automatically include
/// JWT tokens from the main authentication system.
///
/// Features:
/// - Automatic token management via AuthService integration
/// - Progressive access level validation
/// - Enhanced error handling with MATP-specific exceptions
/// - Rate limiting and circuit breaker patterns
/// - Automatic retry logic with exponential backoff
class MATPDeliveryService {
  final MATPApiClient _matpClient;

  MATPDeliveryService(this._matpClient);

  /// Create a new taxi ride request
  /// Requires Level 2+ access (Enhanced user)
  Future<Map<String, dynamic>> createTaxiRide({
    required String passengerName,
    required String passengerPhone,
    required String pickupAddress,
    required double pickupLatitude,
    required double pickupLongitude,
    required String dropoffAddress,
    required double dropoffLatitude,
    required double dropoffLongitude,
    String? pickupInstructions,
    String? dropoffInstructions,
    double? estimatedFare,
    String rideType = 'standard',
    int passengerCount = 1,
  }) async {
    try {
      developer.log('Creating taxi ride for $passengerName',
          name: 'MATPDeliveryService');

      final response = await _matpClient.matpPost<Map<String, dynamic>>(
        '/taxi-rides',
        requiredLevel: 2, // Enhanced user required
        data: {
          'ride_type': rideType,
          'passenger_name': passengerName,
          'passenger_phone': passengerPhone,
          'passenger_count': passengerCount,
          'pickup_address': pickupAddress,
          'pickup_latitude': pickupLatitude,
          'pickup_longitude': pickupLongitude,
          'pickup_instructions': pickupInstructions,
          'dropoff_address': dropoffAddress,
          'dropoff_latitude': dropoffLatitude,
          'dropoff_longitude': dropoffLongitude,
          'dropoff_instructions': dropoffInstructions,
          'estimated_fare': estimatedFare,
        },
      );

      developer.log('Taxi ride created successfully: ${response['id']}',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error creating taxi ride: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } on MATPRateLimitException catch (e) {
      developer.log('Rate limit exceeded creating taxi ride: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error creating taxi ride: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Get taxi ride details by ID
  /// Requires Level 1+ access (Basic user)
  Future<Map<String, dynamic>> getTaxiRide(String rideId) async {
    try {
      developer.log('Getting taxi ride: $rideId', name: 'MATPDeliveryService');

      final response = await _matpClient.matpGet<Map<String, dynamic>>(
        '/taxi-rides/$rideId',
        requiredLevel: 1, // Basic user can view their rides
      );

      developer.log('Taxi ride retrieved successfully',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error getting taxi ride: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error getting taxi ride: $e', name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// List user's taxi rides with pagination
  /// Requires Level 1+ access (Basic user)
  Future<Map<String, dynamic>> listTaxiRides({
    int limit = 20,
    int offset = 0,
    String? status,
  }) async {
    try {
      developer.log('Listing taxi rides (limit: $limit, offset: $offset)',
          name: 'MATPDeliveryService');

      final queryParams = <String, dynamic>{
        'limit': limit,
        'offset': offset,
      };
      if (status != null) {
        queryParams['status'] = status;
      }

      final response = await _matpClient.matpGet<Map<String, dynamic>>(
        '/taxi-rides',
        requiredLevel: 1, // Basic user can list their rides
        queryParameters: queryParams,
      );

      developer.log(
          'Taxi rides listed successfully: ${response['total']} total',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error listing taxi rides: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error listing taxi rides: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Update taxi ride status
  /// Requires Level 2+ access (Enhanced user)
  Future<Map<String, dynamic>> updateTaxiRideStatus(
    String rideId,
    String status, {
    String? notes,
  }) async {
    try {
      developer.log('Updating taxi ride status: $rideId -> $status',
          name: 'MATPDeliveryService');

      final response = await _matpClient.matpPut<Map<String, dynamic>>(
        '/taxi-rides/$rideId/status',
        requiredLevel: 2, // Enhanced user required
        data: {
          'status': status,
          if (notes != null) 'notes': notes,
        },
      );

      developer.log('Taxi ride status updated successfully',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error updating taxi ride: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error updating taxi ride: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Get available drivers near a location
  /// Requires Level 2+ access (Enhanced user)
  Future<Map<String, dynamic>> getAvailableDrivers({
    required double latitude,
    required double longitude,
    double radiusKm = 5.0,
    int maxResults = 10,
  }) async {
    try {
      developer.log('Getting available drivers near ($latitude, $longitude)',
          name: 'MATPDeliveryService');

      final response = await _matpClient.matpGet<Map<String, dynamic>>(
        '/taxi-rides/drivers/available',
        requiredLevel: 2, // Enhanced user required
        queryParameters: {
          'latitude': latitude,
          'longitude': longitude,
          'radius_km': radiusKm,
          'max_results': maxResults,
        },
      );

      developer.log('Available drivers retrieved: ${response['total']} found',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error getting drivers: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error getting available drivers: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Estimate pricing for a ride
  /// Requires Level 1+ access (Basic user)
  Future<Map<String, dynamic>> estimatePricing({
    required double originLatitude,
    required double originLongitude,
    required double destinationLatitude,
    required double destinationLongitude,
    String rideType = 'standard',
    DateTime? requestedTime,
  }) async {
    try {
      developer.log('Estimating pricing for ride', name: 'MATPDeliveryService');

      final response = await _matpClient.matpPost<Map<String, dynamic>>(
        '/taxi-rides/pricing/estimate',
        requiredLevel: 1, // Basic user can get estimates
        data: {
          'origin': {
            'latitude': originLatitude,
            'longitude': originLongitude,
          },
          'destination': {
            'latitude': destinationLatitude,
            'longitude': destinationLongitude,
          },
          'ride_type': rideType,
          if (requestedTime != null)
            'requested_time': requestedTime.toIso8601String(),
        },
      );

      developer.log('Pricing estimated: \$${response['total_estimated']}',
          name: 'MATPDeliveryService');
      return response;
    } on MATPAuthException catch (e) {
      developer.log('Authentication error estimating pricing: ${e.message}',
          name: 'MATPDeliveryService');
      rethrow;
    } catch (e) {
      developer.log('Error estimating pricing: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Get current user's access level and permissions
  Future<Map<String, dynamic>> getUserPermissions() async {
    try {
      developer.log('Getting user permissions', name: 'MATPDeliveryService');

      return {
        'user_level': _matpClient.userLevel,
        'permissions': {
          'can_create_rides': _matpClient.hasAccessLevel(2),
          'can_view_rides': _matpClient.hasAccessLevel(1),
          'can_update_rides': _matpClient.hasAccessLevel(2),
          'can_access_drivers': _matpClient.hasAccessLevel(2),
          'can_get_estimates': _matpClient.hasAccessLevel(1),
        },
        'rate_limit_status': _matpClient.getRateLimitStatus(),
      };
    } catch (e) {
      developer.log('Error getting user permissions: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }

  /// Sync tokens with AuthService
  /// This can be called manually if needed, but it's done automatically
  Future<void> syncAuthentication() async {
    try {
      developer.log('Manually syncing MATP authentication',
          name: 'MATPDeliveryService');
      await _matpClient.syncWithAuthService();
      developer.log('MATP authentication synced successfully',
          name: 'MATPDeliveryService');
    } catch (e) {
      developer.log('Error syncing MATP authentication: $e',
          name: 'MATPDeliveryService');
      rethrow;
    }
  }
}
