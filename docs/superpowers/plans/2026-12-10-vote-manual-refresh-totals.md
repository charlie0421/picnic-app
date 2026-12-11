# 투표 상세 수동 새로고침 득표수 조회 구현 계획 (PICNIC-3392 1단계)

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 투표 상세 화면의 당겨서 새로고침이, 후보를 받은 지 5분이 안 됐으면 득표수(`id, vote_total`)와 투표 상세만 받게 한다.

**Architecture:** `AsyncVoteItemList` 가 전체 조회 결과를 목록에 반영한 시각을 기록하고 `hasCandidatesWithin(maxAge)` 로 알려 준다. `VoteDetailPageState._handleManualRefresh` 는 그 값으로 `_refreshDetailsAndItems(reloadCandidates: ...)` 를 고른다. 득표수 경로와 대체 전체 조회는 R1 의 `refreshVoteTotalsOrFetch` 를 그대로 쓴다.

**Tech Stack:** Flutter 3.41.4, Riverpod 3.0.3 (`@riverpod` 코드 생성, 이번 변경은 build 시그니처를 바꾸지 않으므로 build_runner 불필요), package:clock, flutter_test + `test/helpers/mock_supabase.dart`.

**Spec:** `docs/superpowers/specs/2026-12-09-vote-manual-refresh-totals-design.md`

## Global Constraints

- 기준 시간: 5분. 마지막으로 후보를 받은 지 **5분 이상**이면 전체 조회, 5분 미만이면 득표수 조회.
- "후보를 받았다" = 전체 조회의 결과가 목록에 반영된 때. 득표수 요청은 시각을 바꾸지 않는다.
- 시계는 `voteDeadlineClockProvider` (`picnic_lib/lib/presentation/pages/vote/vote_deadline_refresh.dart`) 하나만 쓴다.
- `AsyncVoteItemList` 의 순서 상태(`_requestsStarted`, `_appliedRequest`, `_appliedInSync`, `_latestFetch`, `_latestBuild`, `_publishedFetch`, `_pendingFetches`, `_fetchSettled`)의 의미를 바꾸지 않는다. 새 필드만 더한다.
- 바꾸지 않는 것: 1초 득표수 폴링, 투표 시작·마감 새로고침(`_handleTimerRefresh`), 성취 투표 화면(`vote_detail_achieve_page.dart`), R1 의 join 규칙과 notBefore 규칙.
- 공개 저장소다. 코드 주석·커밋·PR 에 원자료 건수·사용자 id 를 쓰지 않는다.
- 주석 언어는 파일을 따른다. `vote_detail_provider.dart` 는 한국어, `vote_detail_page.dart` 는 영어.
- `dart format` 은 손댄 파일에만 실행한다.

## Review Focus

1. 기기 시계를 과거로 돌림: 기록 시각이 미래가 된다. 목록을 계속 새것으로 믿으면 이름·이미지 변경이 그만큼 늦게 보인다. 미래 시각은 새것으로 보지 않는다 → Task 1 테스트 `treats a load time in the future as stale`.
2. 성공한 로드 뒤 다시 받기(build)가 실패해 목록이 빔: 다음 당김은 전체 조회여야 한다 → Task 1 테스트 `a failed rebuild clears the load time`.
3. 더 늦게 시작한 조회에 밀려 버려진 전체 조회 응답: 시각을 바꾸면 안 된다 → Task 1 테스트 `a discarded full fetch response does not reset the age`.
4. 정확히 5분째의 당김: 전체 조회다(이상) → Task 2 테스트 `reloads the candidates once the list is five minutes old`.
5. 득표수 당김이 후보 불일치로 전체 조회로 넘어간 뒤: 그 조회도 "후보를 받았다"로 친다 → Task 1 테스트 `a fallback full fetch resets the age`.

---

### Task 1: 프로바이더가 마지막 후보 로드 시각을 기록한다

**Files:**
- Modify: `picnic_lib/lib/presentation/providers/vote_detail_provider.dart` (필드 선언부 :113-137, `_fetch` 의 반영 블록 :205-208, catch 블록 :229)
- Test: `picnic_lib/test/presentation/providers/vote_detail_provider_test.dart` (그룹 `AsyncVoteItemList - totals refresh result (PICNIC-3392)` :560)

**Interfaces:**
- Consumes: `voteDeadlineClockProvider` (`Provider<Clock>`).
- Produces: `bool AsyncVoteItemList.hasCandidatesWithin(Duration maxAge)` — 전체 조회 결과를 목록에 반영한 지 `maxAge` 미만이면 true. 반영한 적이 없거나, 기록 시각이 지금보다 미래거나, `maxAge` 이상 지났으면 false.

- [ ] **Step 1: 테스트 그룹에 시계를 넣는다**

그룹에 `late DateTime now;` 를 더한다. `setUp` 에서 `now = DateTime.utc(2026, 12, 10, 12);` 로 두고 `container = ProviderContainer(overrides: [voteDeadlineClockProvider.overrideWithValue(Clock(() => now))]);` 로 바꾼다. import 에 `package:clock/clock.dart` 와 `package:picnic_lib/presentation/pages/vote/vote_deadline_refresh.dart` 를 더한다. 기존 테스트는 시계를 쓰지 않으므로 그대로 통과해야 한다.

- [ ] **Step 2: 실패하는 테스트를 쓴다**

그룹 안에 `group('candidates age', ...)` 를 더한다. `const maxAge = Duration(minutes: 5);`

```dart
test('has no candidates before the first load', () async {
  container.listen(asyncVoteItemListProvider(voteId: 1), (_, _) {});
  final notifier = container.read(asyncVoteItemListProvider(voteId: 1).notifier);
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('a load stays fresh until the max age', () async {
  final notifier = await loaded();
  now = now.add(maxAge - const Duration(milliseconds: 1));
  expect(notifier.hasCandidatesWithin(maxAge), isTrue);
  now = now.add(const Duration(milliseconds: 1));
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('a totals request does not reset the age', () async {
  final notifier = await loaded();
  now = now.add(const Duration(minutes: 4));
  rows[1]['vote_total'] = 999;
  expect(await notifier.refreshVoteTotals(voteId: 1), isTrue);
  now = now.add(const Duration(minutes: 1));
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('a fallback full fetch resets the age', () async {
  final notifier = await loaded();
  now = now.add(maxAge);
  serve([row(10, 500), row(11, 300), row(12, 100)]);
  await notifier.refreshVoteTotalsOrFetch(voteId: 1);
  expect(fullRequests(), 1);
  expect(notifier.hasCandidatesWithin(maxAge), isTrue);
});

test('a failed first load leaves no candidates', () async {
  statusCodes['vote_item'] = 500;
  final notifier = await loaded();
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('a failed rebuild clears the load time', () async {
  final notifier = await loaded();
  statusCodes['vote_item'] = 500;
  await container.refresh(asyncVoteItemListProvider(voteId: 1).future);
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('treats a load time in the future as stale', () async {
  final notifier = await loaded();
  now = now.subtract(const Duration(minutes: 1));
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});

test('a discarded full fetch response does not reset the age', () async {
  final notifier = await loaded();
  final held = Completer<int?>();
  tableGates['vote_item'] = (index) => index == 0 ? held.future : Future.value();
  final earlier = Future.value(notifier.fetch(voteId: 1));
  await arrived(1);
  await notifier.fetch(voteId: 1); // 더 늦게 시작한 조회가 먼저 반영된다.
  now = now.add(maxAge);
  held.complete(null);
  await earlier;
  expect(notifier.hasCandidatesWithin(maxAge), isFalse);
});
```

`a failed rebuild clears the load time` 에서 `notifier` 가 refresh 뒤에도 같은 인스턴스인지 불확실하면, refresh 뒤에 `container.read(asyncVoteItemListProvider(voteId: 1).notifier)` 로 다시 읽어 확인한다. `a failed first load leaves no candidates` 에서 `loaded()` 가 빈 목록으로 끝나는지 확인한다(build 실패는 `[]` 를 돌려준다).

- [ ] **Step 3: 테스트가 실패하는지 확인한다**

Run: `cd picnic_lib && flutter test test/presentation/providers/vote_detail_provider_test.dart --plain-name "candidates age"`
Expected: 컴파일 오류 `The method 'hasCandidatesWithin' isn't defined`.

- [ ] **Step 4: `hasCandidatesWithin` 와 기록을 구현한다**

- 필드 `DateTime? _candidatesLoadedAt;` 를 순서 상태 필드 옆에 더한다(한국어 doc 주석: 전체 조회의 결과를 마지막으로 목록에 반영한 시각, 득표수 요청은 바꾸지 않음).
- `_fetch` 의 반영 블록(`state = AsyncValue.data(voteItemList); _publishedFetch = order; ...`)에서 `_candidatesLoadedAt = ref.read(voteDeadlineClockProvider).now();` 를 기록한다. 버려지는 응답(`order < _publishedFetch || _isLaterBuildPending(order)`)과 catch 의 `order != _latestFetch` 경로는 기록하지 않는다.
- catch 의 `if (isBuild) _appliedInSync = false;` 를 블록으로 바꿔 `_candidatesLoadedAt = null;` 도 함께 둔다.
- `bool hasCandidatesWithin(Duration maxAge)`: 기록이 없으면 false. `age = now - _candidatesLoadedAt` 가 음수이거나 `maxAge` 이상이면 false.
- import `package:picnic_lib/presentation/pages/vote/vote_deadline_refresh.dart`.

- [ ] **Step 5: 테스트가 통과하는지 확인한다**

Run: `cd picnic_lib && flutter test test/presentation/providers/vote_detail_provider_test.dart`
Expected: 새 테스트 8개를 포함해 전부 PASS.

- [ ] **Step 6: 커밋한다**

```bash
git add picnic_lib/lib/presentation/providers/vote_detail_provider.dart picnic_lib/test/presentation/providers/vote_detail_provider_test.dart
git commit -m "feat(vote): 투표 후보를 마지막으로 받은 시각 기록 (PICNIC-3392)"
```

---

### Task 2: 수동 새로고침이 후보 나이로 조회 종류를 고른다

**Files:**
- Modify: `picnic_lib/lib/presentation/pages/vote/vote_detail_page.dart` (`_handleManualRefresh` :382-393, 파일 상단에 상수)
- Test: `picnic_lib/test/presentation/pages/vote/vote_detail_page_deadline_refresh_test.dart`

**Interfaces:**
- Consumes: `AsyncVoteItemList.hasCandidatesWithin(Duration)` (Task 1).
- Produces: 최상위 상수 `const voteCandidatesMaxAge = Duration(minutes: 5);` (`vote_detail_page.dart`, 영어 doc 주석: 수동 새로고침이 이미 받은 후보를 믿는 시간, 넘으면 후보도 다시 받아 이름·이미지 변경이 보인다).

- [ ] **Step 1: 테스트 도구에 마감 시각 인자를 더한다**

`late DateTime stopAt;` 를 더한다. `pumpPage` 에 `Duration stopIn = const Duration(seconds: 20)` 인자를 더하고 `stopAt = now.add(stopIn);` 을 `_voteRow(stopAt: stopAt)` 에 쓴다. `expire()` 는 `now = stopAt;` 으로 바꾼다. 기존 `expire` 호출은 모두 `now` 가 첫 값일 때 불리므로 동작이 같아야 한다.

- [ ] **Step 2: 새 규칙의 테스트를 쓰고 기존 테스트를 고친다**

`pull(tester)` 도우미를 둔다: `tester.widget<RefreshIndicator>(find.byType(RefreshIndicator)).onRefresh()`.

새 테스트:

| 이름 | 준비 | 기대 |
|---|---|---|
| `a manual refresh right after entry reloads only the totals` | `pumpPage`, `itemRows[0]['vote_total'] = 6000`, pull, `pump(Duration.zero)`, await | `getRequests('vote')` 1, `totalsRequests()` 1, `candidateRequests()` 비어 있음, `shownTotal` 6000 |
| `reloads the candidates once the list is five minutes old` | `pumpPage(stopIn: 10분)`. `now += voteCandidatesMaxAge - 1ms`, 요청 기록 비우고 pull → 그다음 `now += 1ms`, 기록 비우고 pull | 첫 pull: totals 1, candidates 0. 둘째 pull: candidates 1, totals 0 |
| `a manual refresh reloads the candidates when the candidate set changed` | `pumpPage`, `rawTableBodies['vote_item']` 에 후보 1·2 두 행, pull | totals 1, candidates 1, 화면 목록 길이 2 |
| `a manual refresh reloads the candidates when the first load failed` | `pumpPage(statusCodes: {'vote_item': 500})` 뒤 코드 비우기, pull | candidates 1, totals 0 |
| `a fresh manual refresh during a slow final refresh joins it` | 기존 `manual refresh during a slow final refresh ...` 와 같은 준비, 시계 이동 없음 | pull 뒤와 완료 뒤 모두: vote 1, totals 1, candidates 0 |
| `a pre-deadline totals refresh that answers late does not finish the post-deadline one` | 기존 같은 이름(“manual refresh”) 테스트의 준비를 그대로, 시계 이동 없음 | 두 요청 모두 totals. `heldBefore` 뒤 `finished` false. `heldAfter` 뒤 `shownTotal` 6000, candidates 0 |
| `late pre-deadline manual totals refresh cannot replace final totals` | 기존 `late pre-deadline manual refresh ...` 의 준비, 시계 이동 없음 | 끝난 뒤 `shownTotal` 6000, candidates 0 |

마지막 두 표 행에서 득표수 요청 수는 폴링과 재시도에 따라 달라지므로 세지 않는다. `heldBefore` 뒤의 중간 득표수(5500)도 단정하지 않는다. 마감 전 값은 1초 폴링도 보여 주는 값이다.

기존 테스트 고치기:

| 기존 이름 | 바꿀 내용 |
|---|---|
| `manual refresh is immediate and consumes the pending final refresh` | 기대를 vote 1, totals 1, candidates 0 으로. 4초 뒤에도 vote 1, totals 1 (예약된 마감 새로고침이 취소됨). reason 은 `a fresh list reloads only the totals` |
| `manual refresh during a slow final refresh still reloads the candidates` | 이름 앞에 `a stale`. pull 직전에 `now = now.add(voteCandidatesMaxAge);`. 나머지 기대 그대로 |
| `a second manual refresh joins the first without duplicate requests` | `for (final stale in [false, true])` 로 두 벌. stale 은 `pumpPage(stopIn: 10분)` 뒤 `now += voteCandidatesMaxAge`. 기대: fresh 는 totals 1·candidates 0, stale 은 candidates 1·totals 0. 둘 다 vote 1 |
| `a pre-deadline manual refresh that answers late does not finish the post-deadline one` | `pumpPage(stopIn: 6분)`, `before` pull 직전에 `now += voteCandidatesMaxAge`. 나머지 그대로(두 요청 모두 전체 조회) |
| `late pre-deadline manual refresh cannot replace final totals` | `pumpPage(stopIn: 6분)`, pull 직전에 `now += voteCandidatesMaxAge`. 나머지 그대로 |

`pre-deadline refresh cannot consume the post-deadline refresh` 와 `manual refresh after the deadline replaces a pre-deadline request` 는 vote 요청 수만 보므로 고치지 않는다. 실행해서 확인한다.

- [ ] **Step 3: 테스트가 실패하는지 확인한다**

Run: `cd picnic_lib && flutter test test/presentation/pages/vote/vote_detail_page_deadline_refresh_test.dart`
Expected: `voteCandidatesMaxAge` 미정의 컴파일 오류. 상수만 먼저 더해 다시 실행하면, 새 규칙을 기대하는 테스트(진입 직후 득표수, 5분 경계의 첫 pull, 첫 로드 실패, fresh 테스트들, 고친 `consumes the pending final refresh`)가 FAIL 하고 stale 테스트는 PASS 한다.

- [ ] **Step 4: `_handleManualRefresh` 를 고친다**

`_refreshDetailsAndItems` 호출에 `reloadCandidates: !ref.read(asyncVoteItemListProvider(voteId: widget.voteId, votePortal: widget.votePortal).notifier).hasCandidatesWithin(voteCandidatesMaxAge)` 를 더한다. `notBefore`, 타이머 취소, `_refreshedDeadline`, `setState` 는 그대로 둔다. 짧은 영어 주석으로 이유(당김 부하, 5분 뒤 후보도 다시 받음)를 적는다.

- [ ] **Step 5: 테스트가 통과하는지 확인한다**

Run: `cd picnic_lib && flutter test test/presentation/pages/vote/vote_detail_page_deadline_refresh_test.dart test/presentation/providers/vote_detail_provider_test.dart`
Expected: 전부 PASS.

- [ ] **Step 6: 형식과 분석을 확인한다**

Run: `dart format <손댄 4개 파일>` 그리고 `cd picnic_lib && flutter analyze lib/presentation/pages/vote/vote_detail_page.dart lib/presentation/providers/vote_detail_provider.dart test/presentation/pages/vote/vote_detail_page_deadline_refresh_test.dart test/presentation/providers/vote_detail_provider_test.dart`
Expected: 형식 변경 없음(또는 형식만 반영), `No issues found!`.

- [ ] **Step 7: 커밋한다**

```bash
git add picnic_lib/lib/presentation/pages/vote/vote_detail_page.dart picnic_lib/test/presentation/pages/vote/vote_detail_page_deadline_refresh_test.dart
git commit -m "fix(vote): 투표 상세 수동 새로고침은 5분 안이면 득표수만 받기 (PICNIC-3392)"
```

---

### Task 3: 전체 검증

- [ ] **Step 1: 전체 테스트를 실행한다**

Run: `cd picnic_lib && flutter test`
Expected: 기존 실패 13개(골든·시각 12, `longest_app_localizations` 1)만 실패한다. 다른 실패가 있으면 이름을 적고 원인을 확인한다.

- [ ] **Step 2: 설계의 확인 방법과 대조한다**

설계 문서 "확인 방법"의 위젯 테스트 4가지(진입 직후 득표수, 5분 뒤 전체, 후보 불일치 대체, 첫 조회 실패 전체)가 Task 2 테스트에 있는지 확인한다. 배포 뒤 측정은 이 계획 밖이다.
