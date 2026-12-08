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

  /// 특정 Q&A 스레드 및 메시지 조회
  ///
  /// 읽기는 두 번 또는 세 번이고(분류가 있고 그 읽기에 실을 토큰이 있으면 세 번) 차례로
  /// 보낸다. 읽기를 기다리는 사이 로그인이 바뀌면(로그아웃, 다른 계정, 같은 계정의 새
  /// 로그인) 뒤 읽기를 보내지 않고, 읽은 결과도 돌려주지 않고 실패로 끝낸다
  /// (PICNIC-3353). 결과를 돌려주면 앞 로그인의 문의가 다음 화면에 그려진다.
  ///
  /// 읽기마다 읽기를 시작한 로그인의 토큰을 직접 싣는다. SDK 에 맡기면, SDK 가 보내기
  /// 직전에 토큰 갱신을 기다리는 사이 로그인한 다른 계정의 토큰으로 나갈 수 있다. 직접
  /// 실은 토큰은 SDK 가 바꾸지 않으므로, SDK 가 갱신을 기다릴 토큰이면 먼저 갱신한다.
  /// 갱신하지 못했으면 같은 로그인의 그 토큰이 아직 만료 전일 때만 그 토큰으로 읽는다
  /// (SDK 가 스스로 보내는 요청과 같은 기준, [liveAccessTokenNotPastEnd]). 만료됐으면
  /// 그 읽기를 보내지 않는다. 스레드 행과 메시지의 읽기이면 실패로 끝내고, 분류의
  /// 읽기이면 분류 이름 없이 돌려준다(분류 읽기가 실패한 때와 같다).
  ///
  /// [stillWanted] 는 읽는 쪽이 아직 있고 읽어도 되는가이다. 읽기를 보내기 전마다,
  /// 그리고 결과를 돌려주기 전에 묻는다. false 이면 실패로 끝낸다. 회원 화면은 자신의
  /// mounted 와 회원 확인이 열려 있는가를 함께 준다([memberGateOpen]). 회원 확인이
  /// 닫혀도 화면은 다음 프레임에야 사라지므로 mounted 만으로는 그 사이의 읽기를 막지
  /// 못한다.
  Future<QaThreadWithMessages> getQaThreadById(
    int threadId, {
    bool Function()? stillWanted,
  }) async {
    try {
      final startedBy = liveAuthLogin();
      void stopIfNoLongerWanted() {
        if (!isSameAuthLogin(liveAuthLogin(), startedBy)) {
          throw StateError('the login changed while the thread was read');
        }
        if (stillWanted != null && !stillWanted()) {
          throw StateError('the reader of the thread is gone');
        }
      }

      // 읽기 전마다 부른다. SDK 가 갱신을 기다릴 토큰이면 먼저 갱신한다. 보내지 않을
      // 읽기를 위해 갱신하지 않도록 로그인과 읽는 쪽을 먼저 묻는다. 로그인하지 않고
      // 시작했으면 갱신하지 않는다.
      //
      // 다음 읽기에 실을 토큰이 있으면 true 다. 갱신하지 못했어도 같은 로그인의 토큰이
      // 아직 만료 전이면 true 다(그 토큰으로 읽는다). SDK 가 스스로 보내는 요청에 쓰는
      // 기준과 같다. 만료됐으면 false 다.
      //
      // 로그인이 바뀌었거나 읽는 쪽이 사라진 것은 false 로 알리지 않는다. 갱신을
      // 시작하기 전과 갱신하지 못한 뒤에 확인해 실패로 끝낸다. 갱신한 뒤의 변화는
      // 토큰을 읽을 때 확인해 실패로 끝낸다(tokenNow).
      Future<bool> tokenReady() async {
        stopIfNoLongerWanted();
        if (startedBy == null) return true;
        final usable = await refreshShortLivedAccessToken(
          timeout: _tokenRefreshTimeout,
        );
        if (usable) return true;
        stopIfNoLongerWanted();
        return liveAccessTokenNotPastEnd();
      }

      // 스레드 행과 메시지는 읽지 못하면 실패로 끝낸다.
      Future<void> freshenToken() async {
        if (!await tokenReady()) {
          throw StateError('the access token could not be refreshed');
        }
      }

      // 다음 읽기에 실을 토큰. 로그인과 읽는 쪽을 확인한 그 턴에 읽는다. 이 함수를 부른
      // 뒤 요청을 만들 때까지 await 가 없어야 한다. 로그인하지 않고 시작했으면 싣지
      // 않는다(SDK 가 고른다).
      //
      // 만든 요청을 SDK 가 곧바로 보내지 않을 때가 있다. 그때의 세션이 SDK 가 갱신을
      // 기다리는 토큰이면 SDK 는 보내기 직전에 갱신을 기다린다(갱신하지 못한 토큰,
      // 서버가 적은 수명이 짧은 토큰, 시계가 서버보다 앞선 기기, 이 코드가 본 뒤에
      // 30초 경계를 넘은 토큰). 그 사이의 변화는 여기서 다시 확인하지 않는다. 응답을
      // 받은 뒤의 확인이 뒤 읽기와 결과를 막는다.
      String? tokenNow() {
        stopIfNoLongerWanted();
        return startedBy == null ? null : liveAuthAccessToken();
      }

      await freshenToken();
      final threadResponse = await _withToken(
        _client.from('qna_threads').select().eq('id', threadId).single(),
        tokenNow(),
      );

      await freshenToken();
      final messagesResponse = await _withToken(
        _client
            .from('qna_messages')
            .select('*, qna_attachments(*)')
            .eq('thread_id', threadId)
            .order('created_at', ascending: true),
        tokenNow(),
      );

      final thread = QnaThread.fromJson(threadResponse);
      final messages = (messagesResponse as List<dynamic>)
          .map((item) => QnaMessage.fromJson(item as Map<String, dynamic>))
          .toList();

      String? categoryLabel;
      final categoryCode = threadResponse['category_code'] as String?;
      // 분류 이름은 없어도 문의를 돌려준다. 분류 읽기가 실패한 때와 같이, 그 읽기에
      // 실을 토큰이 없을 때에도 이름 없이 돌려준다.
      if (categoryCode != null &&
          categoryCode.isNotEmpty &&
          await tokenReady()) {
        categoryLabel = await _getCategoryLabelByCode(
          categoryCode,
          accessToken: tokenNow(),
        );
      }

      stopIfNoLongerWanted();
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

  /// 문의 읽기가 토큰 갱신을 기다리는 시간의 한도.
  static const _tokenRefreshTimeout = Duration(seconds: 30);

  /// [token] 이 있으면 요청에 직접 싣는다. 없으면 SDK 가 고른다.
  static PostgrestBuilder<T, S, R> _withToken<T, S, R>(
    PostgrestBuilder<T, S, R> query,
    String? token,
  ) =>
      token == null ? query : query.setHeader('Authorization', 'Bearer $token');

  Future<String?> _getCategoryLabelByCode(
    String code, {
    String? accessToken,
  }) async {
    try {
      final row = await _withToken(
        _client
            .from('qna_categories')
            .select('label')
            .eq('code', code)
            .maybeSingle(),
        accessToken,
      );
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
