import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

abstract class PerfumeRemoteDataSource {
  Future<String> fetchPerfumeDescription(String perfumeName);
  Future<Map<String, dynamic>> analyzeImage(String imagePath);
}

class PerfumeRemoteDataSourceImpl implements PerfumeRemoteDataSource {
  final Dio dio;

  PerfumeRemoteDataSourceImpl(this.dio);

  @override
  Future<String> fetchPerfumeDescription(String perfumeName) async {
    try {
      final apiKey = dotenv.env['GROQ_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('GROQ_API_KEY not found in environment variables. Please check your .env file.');
      }

      final response = await dio.post(
        'https://api.groq.com/openai/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          "model": "meta-llama/llama-4-scout-17b-16e-instruct",
          "messages": [
            {
              "role": "user",
              "content":
                  "อธิบายเกี่ยวกับน้ำหอม $perfumeName ให้หน่อยใน 3 บรรทัด รวมถึงโน้ตกลิ่นและความรู้สึกเมื่อใช้",
            },
          ],
          "temperature": 0.4,
          "max_tokens": 1024,
        },
      );

      if (response.statusCode == 200) {
        final choices = response.data['choices'] as List<dynamic>;
        if (choices.isNotEmpty) {
          final message = choices[0]['message'];
          final content = message['content'] as String;
          return content;
        }
        return 'ไม่สามารถสรุปข้อมูลได้';
      } else {
        throw Exception('Failed to load AI summary: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to fetch AI summary: $e');
    }
  }

  @override
  Future<Map<String, dynamic>> analyzeImage(String imagePath) async {
    try {
      final apiKey = dotenv.env['GROQ_API_KEY'];
      if (apiKey == null || apiKey.isEmpty) {
        throw Exception('GROQ_API_KEY not found in environment variables. Please check your .env file.');
      }

      // Read image and convert to base64
      final bytes = await File(imagePath).readAsBytes();
      final base64Image = base64Encode(bytes);

      final response = await dio.post(
        'https://api.groq.com/openai/v1/chat/completions',
        options: Options(
          headers: {
            'Authorization': 'Bearer $apiKey',
            'Content-Type': 'application/json',
          },
        ),
        data: {
          "model": "meta-llama/llama-4-scout-17b-16e-instruct",
          "messages": [
            {
              "role": "user",
              "content": [
                {
                  "type": "text",
                  "text":
                      "วิเคราะห์ขวดน้ำหอมในภาพนี้ บอกชื่อน้ำหอม แบรนด์ และโทนกลิ่น (scent notes) ตอบในรูปแบบ JSON: {\"name\": \"ชื่อน้ำหอม\", \"brand\": \"แบรนด์\", \"scentNotes\": \"โทนกลิ่น เช่น ดอกไม้ ผลไม้ วนิลา\", \"description\": \"รายละเอียดสั้นๆ\"}",
                },
                {
                  "type": "image_url",
                  "image_url": {"url": "data:image/jpeg;base64,$base64Image"},
                },
              ],
            },
          ],
          "temperature": 0.4,
          "max_tokens": 1024,
        },
      );

      if (response.statusCode == 200) {
        final choices = response.data['choices'] as List<dynamic>;
        if (choices.isNotEmpty) {
          final message = choices[0]['message'];
          final content = message['content'] as String;
          // Parse JSON from response
          final jsonMatch = RegExp(r'\{[^}]*\}').firstMatch(content);
          if (jsonMatch != null) {
            final jsonStr = jsonMatch.group(0)!;
            return jsonDecode(jsonStr) as Map<String, dynamic>;
          }
          return {'name': 'Unknown', 'description': content};
        }
        return {'name': 'Unknown', 'description': 'ไม่สามารถวิเคราะห์ได้'};
      } else {
        throw Exception('Failed to analyze image: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to analyze image: $e');
    }
  }
}
