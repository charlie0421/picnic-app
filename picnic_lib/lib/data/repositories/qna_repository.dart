// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/foundation.dart';
import 'package:mime/mime.dart';
import 'package:uuid/uuid.dart';
import 'package:picnic_lib/core/services/auth/auth_owner.dart';
import 'package:picnic_lib/data/models/qna/qna_message.dart';
import 'package:picnic_lib/data/models/qna/qna_category.dart';
import 'package:picnic_lib/data/models/qna/qna_attachment.dart';
import 'package:picnic_lib/data/models/qna/qna_thread.dart';
import 'package:picnic_lib/data/repositories/qna_repository_helper.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:picnic_lib/l10n.dart';

class QnaRepository {
  final SupabaseClient _client;

  QnaRepository({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  void _logDebug(String message) {
    if (kDebugMode) {
      debugPrint('[QNA-I18N] $message');
    }
  }

  /// Q&A 스레드 목록 조회
  Future<List<QnaThread>> getQaThreadList({
    required String userId,
    int? lastId,
    DateTime? lastCreatedAt,
    int limit = 20,
  }) async {
    try {
      var query = _client.from('qna_threads').select().eq('user_id', userId);

      if (lastId != null) {
        var cursorCreatedAt = lastCreatedAt?.toUtc().toIso8601String();
        if (cursorCreatedAt == null) {
          final lastItemResponse = await _client
              .from('qna_threads')
              .select('created_at')
              .eq('id', lastId)
              .single();
          cursorCreatedAt = lastItemResponse['created_at'] as String;
        }

        query = query.or(
          'created_at.lt.$cursorCreatedAt,and(created_at.eq.$cursorCreatedAt,id.lt.$lastId)',
        );
      }

      final response = await query
          .order('created_at', ascending: false)
          .order('id', ascending: false)
          .limit(limit);

      return (response).map((item) {
        final map = Map<String, dynamic>.from(item as Map);
        map['status'] = QnaRepositoryHelper.normalizeThreadStatus(
          map['status'] as String?,
        );
        return QnaThread.fromJson(map);
      }).toList();
    } catch (e) {
      throw Exception('Q&A 스레드 목록 조회 실패: $e');
    }
  }

  /// 스레드 행 하나만 읽는다. 메시지와 분류 이름은 읽지 않는다.
  ///
  /// [accessToken] 을 주면 그 토큰을 요청에 직접 싣는다. 한 로그인이 시작한 읽기가
  /// 다른 로그인의 토큰으로 나가지 않게 할 때 쓴다(PICNIC-3353). SDK 는 요청을 보내기
  /// 직전에 "지금 세션"의 토큰을 고르므로, 토큰 갱신을 기다리는 사이 로그인이 바뀌면
  /// 다른 계정의 토큰이 실린다. 주지 않으면 SDK 가 고른다.
  Future<QnaThread> getQaThread(int threadId, {String? accessToken}) async {
    try {
      final query = _client
          .from('qna_threads')
          .select()
          .eq('id', threadId)
          .single();
      final row = await (accessToken == null
          ? query
          : query.setHeader('Authorization', 'Bearer $accessToken'));
      return QnaThread.fromJson(row);
    } catch (e) {
      throw Exception('Q&A 스레드 조회 실패: $e');
    }
  }

  /// 특정 Q&A 스레드 및 메시지 조회
  ///
  /// 읽기는 두 번 또는 세 번이고(분류가 있으면 세 번) 차례로 보낸다. SDK 는 요청을
  /// 보낼 때의 로그인의 토큰을 싣는다. 읽기를 기다리는 사이 로그인이 바뀌면(로그아웃,
  /// 다른 계정, 같은 계정의 새 로그인) 뒤 읽기를 보내지 않고, 읽은 결과도 돌려주지
  /// 않고 실패로 끝낸다(PICNIC-3353). 뒤 읽기를 보내면 앞 로그인의 문의를 다음
  /// 로그인의 토큰으로 묻는다. 결과를 돌려주면 앞 로그인의 문의가 다음 화면에 그려진다.
  Future<QaThreadWithMessages> getQaThreadById(int threadId) async {
    try {
      final startedBy = liveAuthLogin();
      void stopIfLoginChanged() {
        if (!isSameAuthLogin(liveAuthLogin(), startedBy)) {
          throw StateError('the login changed while the thread was read');
        }
      }

      final threadResponse = await _client
          .from('qna_threads')
          .select()
          .eq('id', threadId)
          .single();

      stopIfLoginChanged();
      final messagesResponse = await _client
          .from('qna_messages')
          .select('*, qna_attachments(*)')
          .eq('thread_id', threadId)
          .order('created_at', ascending: true);

      final thread = QnaThread.fromJson(threadResponse);
      final messages = (messagesResponse as List<dynamic>)
          .map((item) => QnaMessage.fromJson(item as Map<String, dynamic>))
          .toList();

      String? categoryLabel;
      final categoryCode = threadResponse['category_code'] as String?;
      if (categoryCode != null && categoryCode.isNotEmpty) {
        stopIfLoginChanged();
        categoryLabel = await _getCategoryLabelByCode(categoryCode);
      }

      stopIfLoginChanged();
      return QaThreadWithMessages(
        thread: thread,
        messages: messages,
        categoryLabel: categoryLabel,
      );
    } catch (e) {
      throw Exception('Q&A 스레드 조회 실패: $e');
    }
  }

  // 기존 _resolveLocalized는 더 이상 사용하지 않고, 공통 유틸(getLocaleTextFromJson)을 사용합니다.

  Future<String?> _getCategoryLabelByCode(String code) async {
    try {
      final row = await _client
          .from('qna_categories')
          .select('label')
          .eq('code', code)
          .maybeSingle();
      if (row == null) return null;
      return QnaRepositoryHelper.resolveCategoryLabel(
        row['label'],
        getLocaleTextFromJson,
      );
    } catch (e) {
      _logDebug('error fetching label for code=$code: $e');
      return null;
    }
  }

  /// Q&A 스레드 생성
  Future<QnaThread> createQaThread({
    required String userId,
    required String title,
    required String initialMessage,
    String? categoryCode,
    List<File>? attachments,
  }) async {
    try {
      // 1. 스레드 생성
      final insertData = <String, dynamic>{'user_id': userId, 'title': title};
      if (categoryCode != null) {
        insertData['category_code'] = categoryCode;
      }

      final threadResponse = await _client
          .from('qna_threads')
          .insert(insertData)
          .select()
          .single();

      final newThread = QnaThread.fromJson(threadResponse);

      // 2. 첫 번째 메시지 생성 (첨부파일과 함께)
      await createQaMessage(
        threadId: newThread.id,
        userId: userId,
        content: initialMessage,
        attachments: attachments,
      );

      return newThread;
    } catch (e) {
      throw Exception('Q&A 스레드 생성 실패: $e');
    }
  }

  /// Q&A 카테고리 목록 조회
  Future<List<QnaCategory>> getCategories() async {
    try {
      final response = await _client
          .from('qna_categories')
          .select(
            'code,label,question_template,answer_template,order_number,active',
          )
          .eq('active', true)
          .order('order_number', ascending: true);

      final list = (response as List<dynamic>).map((raw) {
        final Map<String, dynamic> row = raw as Map<String, dynamic>;
        final parsed = QnaRepositoryHelper.parseCategoryRow(
          row,
          getLocaleTextFromJson,
        );

        if (kDebugMode &&
            ui.PlatformDispatcher.instance.locale.languageCode.toLowerCase() ==
                'en') {
          _logDebug(
            'code=${row['code']} label="${parsed.label}" qTmplPreview="${(parsed.questionTemplate ?? '').toString().substring(0, (parsed.questionTemplate ?? '').length.clamp(0, 30))}"',
          );
        }

        return QnaCategory(
          code: row['code'] as String,
          label: parsed.label,
          questionTemplate: parsed.questionTemplate,
          answerTemplate: parsed.answerTemplate,
        );
      }).toList();

      return list;
    } catch (e) {
      throw Exception('Q&A 카테고리 조회 실패: $e');
    }
  }

  /// Q&A 메시지 생성
  Future<QnaMessage> createQaMessage({
    required int threadId,
    required String userId,
    required String content,
    List<File>? attachments,
  }) async {
    try {
      final messageResponse = await _client
          .from('qna_messages')
          .insert({
            'thread_id': threadId,
            'user_id': userId,
            'content': content,
          })
          .select()
          .single();

      final newMessage = QnaMessage.fromJson(messageResponse);

      // 첨부파일이 있는 경우
      if (attachments != null && attachments.isNotEmpty) {
        final List<Map<String, dynamic>> attachmentRecords = [];

        for (final file in attachments) {
          final safeName = _generateUuidName(p.extension(file.path));
          final filePath = QnaRepositoryHelper.buildAttachmentPath(
            userId,
            newMessage.id,
            safeName,
          );

          await _client.storage
              .from('qna_attachments')
              .upload(
                filePath,
                file,
                fileOptions: FileOptions(
                  cacheControl: '3600',
                  upsert: false,
                  contentType: lookupMimeType(file.path),
                ),
              );

          attachmentRecords.add(
            QnaRepositoryHelper.buildAttachmentRecord(
              messageId: newMessage.id,
              fileName: safeName,
              filePath: filePath,
              fileType: lookupMimeType(file.path),
              fileSize: await file.length(),
            ),
          );
        }
        await _client.from('qna_attachments').insert(attachmentRecords);
      }

      // 완성된 메시지 다시 조회 (첨부파일 포함)
      final finalMessage = await _client
          .from('qna_messages')
          .select('*, qna_attachments(*)')
          .eq('id', newMessage.id)
          .single();

      return QnaMessage.fromJson(finalMessage);
    } catch (e) {
      throw Exception('Q&A 메시지 생성 실패: $e');
    }
  }

  String _generateUuidName(String extension) {
    final uuid = const Uuid().v4();
    return QnaRepositoryHelper.generateUuidName(uuid, extension);
  }

  /// 스토리지 파일의 공개 URL 가져오기
  String getPublicUrl(String path) {
    try {
      final response = _client.storage
          .from('qna_attachments')
          .getPublicUrl(path);
      return response;
    } catch (e) {
      throw Exception('공개 URL 가져오기 실패: $e');
    }
  }

  /// 특정 스레드에서 가장 처음(오래된) 첨부파일 1개 조회
  Future<QnaAttachment?> getFirstAttachmentForThread(int threadId) async {
    try {
      final List<dynamic> rows = await _client
          .from('qna_attachments')
          .select('*, qna_messages!inner(thread_id)')
          .eq('qna_messages.thread_id', threadId)
          .order('created_at', ascending: true)
          .limit(1);

      if (rows.isEmpty) return null;
      final Map<String, dynamic> row = rows.first as Map<String, dynamic>;
      return QnaAttachment.fromJson(row);
    } catch (e) {
      throw Exception('첫 첨부파일 조회 실패: $e');
    }
  }
}

/// 특정 Q&A 스레드와 메시지 목록을 함께 반환하기 위한 헬퍼 클래스
class QaThreadWithMessages {
  final QnaThread thread;
  final List<QnaMessage> messages;
  final String? categoryLabel;

  QaThreadWithMessages({
    required this.thread,
    required this.messages,
    this.categoryLabel,
  });
}
