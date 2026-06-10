import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  static const String _baseUrl = 'https://ipbeaybvjpjhjzwejlhy.supabase.co/rest/v1/rpc';
  static const String _apiKey = 'sb_publishable_Z-G9-w11JVfrBuCSd-pX8w_Qyelq3Ld';

  Future<Map<String, dynamic>> sendOtp({
    required String mobileNumber,
  }) async {
    final url = Uri.parse('$_baseUrl/generate_and_store_otp?apikey=$_apiKey');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'p_mobile': mobileNumber,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        // Handle error response from Supabase
        try {
          final errorData = jsonDecode(response.body);
          return {
            'status': 'FAILED',
            'message': errorData['message'] ?? 'Failed to send OTP',
          };
        } catch (_) {
          return {
            'status': 'FAILED',
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {
        'status': 'FAILED',
        'message': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> validateOtp({
    required String mobileNumber,
    required String otp,
  }) async {
    final url = Uri.parse('$_baseUrl/validate_otp?apikey=$_apiKey');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'p_mobile': mobileNumber,
          'p_otp': otp,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          return data[0] as Map<String, dynamic>;
        } else {
          return {
            'status': 'FAILED',
            'message': 'Invalid OTP or user not found',
          };
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return {
            'status': 'FAILED',
            'message': errorData['message'] ?? 'Failed to verify OTP',
          };
        } catch (_) {
          return {
            'status': 'FAILED',
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {
        'status': 'FAILED',
        'message': 'Connection error: $e',
      };
    }
  }

  Future<Map<String, dynamic>> insertPatient({
    required String fullName,
    required int age,
    required String gender,
    required String mobileNumber,
    required String address,
    required String referringDoctor,
    required String insertedBy,
  }) async {
    final url = Uri.parse('$_baseUrl/insert_patient?apikey=$_apiKey');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "p_full_name": fullName,
          "p_age": age,
          "p_gender": gender,
          "p_mobile_number": mobileNumber,
          "p_address": address,
          "p_referring_doctor": referringDoctor,
          "p_inserted_by": insertedBy,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          return data[0] as Map<String, dynamic>;
        } else {
          return {
            'status': 'FAILED',
            'message': 'No response data from server',
          };
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return {
            'status': 'FAILED',
            'message': errorData['message'] ?? 'Failed to register patient',
          };
        } catch (_) {
          return {
            'status': 'FAILED',
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {
        'status': 'FAILED',
        'message': 'Connection error: $e',
      };
    }
  }

  Future<List<Map<String, dynamic>>> getAllPatients() async {
    final url = Uri.parse('$_baseUrl/get_all_patients?apikey=$_apiKey');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<List<Map<String, dynamic>>> getAllAppointments() async {
    final url = Uri.parse('$_baseUrl/get_all_appointments?apikey=$_apiKey');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }


  Future<List<Map<String, dynamic>>> getDoctorDetails() async {
    var _baseUrl;
    var _apiKey;
    final url = Uri.parse('$_baseUrl/get_doctor_details?apikey=$_apiKey');

    try {
      final response = await http.get(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = jsonDecode(response.body);
        return data.cast<Map<String, dynamic>>();
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>> bookAppointment({
    required int patientId,
    required String fullName,
    required String gender,
    required String age,
    required String doctorName,
    required String appointmentDate,
    required String timeSlot,
    required String serviceType,
    required String mode,
    required String duration,
    required String fees,
    required String description,
    required String symptoms,
  }) async {
    var _baseUrl;
    var _apiKey;
    final url = Uri.parse('$_baseUrl/book_appointment?apikey=$_apiKey');

    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          "p_patient_id": patientId,
          "p_full_name": fullName,
          "p_gender": gender,
          "p_age": age,
          "p_doctor_name": doctorName,
          "p_appointment_date": appointmentDate,
          "p_time_slot": timeSlot,
          "p_service_type": serviceType,
          "p_mode": mode,
          "p_duration": duration,
          "p_fees": fees,
          "p_description": description,
          "p_symptoms": symptoms,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final List<dynamic> data = jsonDecode(response.body);
        if (data.isNotEmpty) {
          return data[0] as Map<String, dynamic>;
        } else {
          return {
            'status': 'failed',
            'message': 'No response data from server',
          };
        }
      } else {
        try {
          final errorData = jsonDecode(response.body);
          return {
            'status': 'failed',
            'message': errorData['message'] ?? 'Failed to book appointment',
          };
        } catch (_) {
          return {
            'status': 'failed',
            'message': 'Server error: ${response.statusCode}',
          };
        }
      }
    } catch (e) {
      return {
        'status': 'failed',
        'message': 'Connection error: $e',
      };
    }
  }
}

