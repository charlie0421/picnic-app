# 패치 적용 방식 서버 제어 설계 — 기본은 조용히, 중요 패치는 강제

- 날짜: 2026-12-11
- 브랜치: `feat/patch-update-policy`
- 출발점: Rankitten `docs/superpowers/specs/2026-06-26-patch-update-policy-design.md` (Rankitten PR #134)
- 상태: 사용자 요구 확정(2026-12-11). 기본은 조용한 OTA, 중요한 패치만 강제. 모드·중요 패치 지정은 SQL, 어드민 화면은 뒤로 미룸.

## 문제

picnic 앱은 Shorebird 패치를 받으면 항상 닫을 수 없는 창을 띄우고 앱 종료를 요구한다(`PatchRestartDialogListener`, `picnic_lib/lib/presentation/widgets/patch_restart_dialog.dart`). 사용자는 평소 패치를 조용히 받고, 중요한 패치만 강제로 적용되기를 원한다. 이 설정은 네이티브 변경 없이, 패치를 새로 내지 않고 서버에서 바꿀 수 있어야 한다.

## 조사 결과 (2026-12-11)

- Shorebird 에는 패치별 "중요" 표시나 메타데이터가 없다. 받은 패치는 다음 실행 때 적용되고, 즉시 적용하려면 앱 코드가 재시작을 유도해야 한다. 공식 문서는 강제 재시작을 긴급 수정에만 쓰라고 권한다. ([update strategies](https://docs.shorebird.dev/code-push/update-strategies/))
- Shorebird custom track(`shorebird_code_push` 2.0.4+)은 배포 대상을 나누는 기능이다. 기본 자동 업데이트(C++ auto_updater)는 track 을 바꿀 수 없고, track 으로는 어느 패치가 중요한지 알 수 없다. 그래서 쓰지 않는다. ([custom tracks](https://shorebird.dev/blog/custom-tracks))
- Expo 도 중요 업데이트를 기본 지원하지 않는다. 공식 예제는 단조 증가하는 "critical index" 를 앱이 비교한다. 중간 업데이트를 건너뛴 기기도 놓치지 않는 방식이다. ([download updates](https://docs.expo.dev/eas-update/download-updates/), [expo/UpdatesAPIDemo](https://github.com/expo/UpdatesAPIDemo))
- 패치 번호는 Shorebird 릴리스마다 새로 매겨지고, iOS 와 Android 패치는 따로 만들어 서로 다른 번호를 받는다(예: 스테이징 1.2.39+123904 의 Android #22, iOS #23).
- 강제 적용은 지금처럼 앱을 완전히 종료했다 다시 열도록 안내한다. 앱 안에서 바로 재시작하려면 네이티브 코드가 필요하다(Rankitten PR #160: 앱 내 재시작으로는 패치가 적용되지 않음). 이 작업은 네이티브를 바꾸지 않는다.

결론: Expo 예제의 방식을 패치 번호에 맞춰 쓴다. 서버가 릴리스·플랫폼별로 "이 번호 이상의 패치는 중요하다"는 최소 번호를 알려 준다. 앱은 받아 둔 패치가 그 번호에 닿았는데 지금 실행 중인 패치가 그보다 낮으면 강제로 안내한다.

## 목표

| 상황 | 동작 |
|---|---|
| 일반 패치 (기본 모드 `silent`) | 창을 띄우지 않는다. 다음 콜드 스타트에 적용된다. |
| 중요 패치 | 닫을 수 없는 창으로 앱 종료를 요구한다(지금의 강업 창). |
| 기본 모드 `soft` | 닫을 수 있는 창과 "나중에" 버튼. 띄운 뒤에는 그 프로세스에서 다시 띄우지 않는다. |
| 기본 모드 `force` | 모든 패치를 강제로 안내한다(긴급 시 전체 강제). |

## 하지 않는 것

- 어드민 화면. 처음에는 SQL로 값을 바꾼다.
- 설정 화면의 수동 업데이트 확인 버튼.
- 앱 안에서 바로 재시작(네이티브 필요).
- 운영 DB 쓰기와 배포. 이 PR은 앱 코드와 문서만 바꾼다.

## 서버 값

기존 `public.config` 행 하나를 쓴다. `key='patch_update_policy'`, `value` 는 문자열(varchar)이다.

```json
{
  "mode": "silent",
  "critical": {
    "1.3.10+131002": { "android": 4, "ios": 5 }
  }
}
```

- `mode`: `silent`·`soft`·`force`. 없으면 `silent`.
- `critical`: 키는 Shorebird 릴리스 버전(`pubspec.yaml` 전체 버전, 앱의 `version+buildNumber`), 값은 플랫폼별 최소 중요 패치 번호(양의 정수). 없으면 중요 패치 없음.
- 간단한 형태로 `silent`·`soft`·`force` 문자열만 넣어도 된다(중요 패치 없음).

## 결정

| 항목 | 결정 | 이유 |
|---|---|---|
| 행이 없음·빈 값 | 기본 정책(`silent`, 중요 패치 없음)으로 바꾸고 저장 | 사용자 요구: 기본은 조용한 OTA. |
| 형식이 틀린 값(JSON 오류, 알 수 없는 모드, 번호가 양의 정수가 아님) | 실패로 보고 마지막 저장 정책 유지, 오류 로그 | 오타가 저장된 중요 패치 규칙을 지우지 못하게 한다. |
| 조회 실패·10초 초과 | 마지막 저장 정책 유지. 저장한 값이 없으면 기본 정책 | 오프라인에서도 마지막 규칙을 따른다. |
| 중요 패치 판정 | `min = critical[release][platform]`, `next >= min` 이고 `(current ?? 0) < min` 이면 강제 | 중요 패치를 건너뛰고 더 새 패치를 받은 기기도 강제 대상이 된다. 이미 중요 패치를 실행 중이면 강제하지 않는다. |
| 중요 패치가 아님 | 기본 모드를 따른다 | |
| `UpdateStatus.restartRequired` | 다른 대기 패치와 똑같이 판정한다 | `shorebird_code_push` 2.0.5의 `checkForUpdate()` 는 받아 둔 다음 패치 번호가 현재 패치와 다를 때 이 값을 돌려준다(`shorebird_updater_io.dart:83-86`). Rankitten 설계는 이 값을 "실행 중인 패치 무효"로 보고 항상 강제했지만, 그러면 silent 에서도 강업 창이 뜬다(리뷰 F1). |
| 정책 갱신 시점 | 콜드 스타트 체크와 포그라운드 복귀 체크마다 | 운영 중 변경을 다음 복귀 때 반영한다. |
| 동시 갱신 | 가장 나중에 시작한 갱신 결과만 반영 | 리스너가 다시 마운트되면 늦게 끝난 예전 응답이 새 값을 덮을 수 있다(리뷰 F4). |
| 저장 실패 | 서버 값은 바로 반영하고, 저장은 따로 시도 | 저장소 오류가 서버 결정을 막으면 안 된다(리뷰 F2). |
| 정책 조회가 멈출 때 강제 창 지연 | 고치지 않음(최대 10초 늦게 뜸, 결과 같음) | 리뷰 F6, 2026-12-11 결정. |
| 대기 패치를 none 으로 판정함 | 그 체크를 끝내지 않고 서버 확인(`checkForUpdate()`)을 계속한다. `outdated` 이면 내려받고 새 대기 패치를 다시 판정한다 | silent 에서는 대기 패치가 있는 상태가 흔하다. 여기서 체크를 끝내면 그 프로세스에서 나온 중요 패치를 받지 못하고, 강제 창이 콜드 스타트 한 번만큼 늦어진다. SDK 2.0.5 의 `checkForUpdate()` 는 대기 패치가 있어도 서버에 새 패치가 있으면 먼저 `outdated` 를 돌려준다(`shorebird_updater_io.dart:77-80`)(리뷰 N1). |
| SharedPreferences 가 응답하지 않음 | 캐시 읽기에는 제한 시간을 두고, 저장은 기다리지 않는다 | 저장소가 멈춰도 패치 체크는 계속되어야 한다. 예전 강업 경로에는 저장소 의존이 없었다(리뷰 N2). |
| soft 창이 떠 있는 동안 중요 패치로 지정됨 | soft 창이 닫히면 같은 체크를 다시 한다. 중요 패치는 스누즈와 상관없이 강제한다 | soft 창은 모달이라 앱을 쓰려면 닫아야 한다. 창이 떠 있는 동안 복귀 체크는 건너뛴다(리뷰 N3). |

## 설계

### 1. 정책 (`picnic_lib/lib/core/utils/patch_policy.dart`)

- `enum PatchUpdateMode { force, soft, silent }`
- 불변 값 객체 `PatchUpdatePolicy { mode, critical }` 와 기본값(`silent`, 빈 규칙).
- 파서: 위 "서버 값"과 "결정" 표를 따른다. 행 없음·빈 값은 기본값, 형식 오류는 예외(갱신 실패로 처리).
- `PatchPolicy` (정적 상태)
  - `current` 의 처음 값은 기본 정책.
  - `loadCached()`: SharedPreferences 에 저장한 원문을 한 번만 읽어 파싱한다. 제한 시간을 넘거나 오류가 나면 `current` 를 유지한다.
  - `refresh(fetch, {timeout})`: 기본 제한 10초. 성공하면 `current` 를 바로 바꾸고 원문 저장은 따로 시도한다. 저장이 끝나기를 기다리지 않는다. 예외·시간 초과·형식 오류는 `current` 유지. 가장 나중에 시작한 갱신만 반영한다.
  - 세션 스누즈(soft 용): 프로세스가 살아 있는 동안 유지, 리스너가 다시 마운트돼도 유지.
- 순수 함수 `decidePatchAction(policy, {release, platform, currentPatch, nextPatch, snoozed})`: 중요 패치면 force, 아니면 기본 모드(`silent` → none, `soft` → 스누즈면 none 아니면 soft, `force` → force).
- 서버 조회는 네트워크·DB 오류를 예외로 던지고, 행이 없을 때만 `null` 을 돌려준다. 기존 `ConfigService.getConfig` 는 오류를 삼키고 Sentry 에 보고하므로 쓰지 않는다.

### 2. 리스너 (`patch_restart_dialog.dart`)

- 패치를 판단하기 전에 정책을 준비한다(프로세스에서 처음이면 캐시 읽기, 매번 서버 갱신). 실패해도 패치 체크는 계속한다.
- 릴리스 버전(`PackageInfo` 의 `version+buildNumber`)과 플랫폼(`android`·`ios`)을 판정에 넘긴다. 둘 중 하나를 알 수 없으면 중요 패치 규칙은 적용하지 않고 기본 모드를 따른다.
- 대기 패치 발견(즉시 확인·폴링), 직접 다운로드 완료, `restartRequired` 는 모두 `readCurrentPatch`·`readNextPatch` 번호로 `decidePatchAction` 을 부른다.
  - none: 창을 띄우지 않는다. 체크 시작 때 찾은 대기 패치가 none 이어도 서버 확인을 계속한다(리뷰 N1). 폴링은 이미 none 으로 판정한 번호를 다시 읽으면 계속하고, 다른 번호를 판정하면 멈춘다.
  - soft: 닫을 수 있는 창을 띄우고, 띄우는 순간 세션 스누즈를 켠다. 창이 라우트째 사라져도 다시 띄우지 않기 위해서다(리뷰 F5). 창이 닫히면 체크를 한 번 더 한다(리뷰 N3).
  - force: 지금의 강업 창.
- 다운로드(`update()`), 3초×10 폴링, 복귀 체크, `patchInfoProvider` 갱신은 그대로 둔다.
- 테스트를 위해 Shorebird updater, 정책 조회, 릴리스·플랫폼 조회를 생성자에서 바꿀 수 있게 한다(기본값은 지금 동작, `picnic_app/lib/app.dart` 변경 없음).

### 3. 창 (`PatchRestartDialog`)

- `PatchRestartDialog({bool soft = false})`.
- force: 지금과 같다. `PopScope(canPop: false)`, 버튼 없음, `barrierDismissible: false`.
- soft: `canPop: true`, `barrierDismissible: true`. 제목 `patch_update_ready_title`, 본문 `patch_update_soft_message`, 종료 방법 안내 상자, 버튼 `patch_button_later` 하나. 닫히면 세션 스누즈를 켠다.

### 4. 번역

- `patch_button_later` 를 14개 ARB 에 `482fbce83^` 의 원래 값과 메타데이터 그대로 되살린다.
- 새 키 `patch_update_soft_message` 와 `@patch_update_soft_message` 메타데이터를 14개 ARB 에 넣는다. 한국어: "새 업데이트가 준비되었습니다. 지금 앱을 완전히 종료했다 다시 열면 바로 적용되고, 계속 사용하면 다음에 앱을 열 때 적용됩니다." 영어: "A new update is ready. Close the app completely and reopen it to apply it now. If you keep using the app, the update applies the next time you open it."
- `flutter gen-l10n`, `python3 scripts/i18n/gen_longest_l10n.py` 로 생성 파일을 갱신하고 l10n 테스트에 두 키를 넣는다.

## 운영

운영 DB 쓰기는 사용자 승인 뒤에만 한다. 이 PR 이 실린 바이너리가 나가기 전에는 값을 바꿔도 앱 동작이 바뀌지 않는다.

1. 평소: 행이 없으면 기본(`silent`)이다. 명시하려면:

   ```sql
   insert into public.config (key, value)
   values ('patch_update_policy', '{"mode":"silent"}')
   on conflict (key) do update set value = excluded.value, updated_at = now();
   ```

2. 중요 패치를 낼 때:
   1. Codemagic `picnic-app-patch-ios`·`picnic-app-patch-android` 워크플로로 패치를 만든다. 로컬 `shorebird patch` 는 금지다(`picnic_app/scripts/shorebird-patch.sh` 가 막는다). 절차는 `docs/operations/app-update-flows.html` §4 를 따른다.
   2. `shorebird patches list --release-version="$APP_VERSION" --json` 으로 플랫폼별 새 패치 번호를 확인한다.
   3. 지금 값을 읽고 따로 적어 둔다. 행이 없으면 결과가 비어 있다.

      ```sql
      select value from public.config where key = 'patch_update_policy';
      ```

   4. 그 릴리스의 `critical` 항목에 플랫폼별 번호를 넣는다. 이 SQL 은 `value` 전체를 바꾸므로, 3에서 읽은 `mode` 와 다른 릴리스 항목을 그대로 함께 적는다. 행이 없어도 동작한다(`update` 만 쓰면 행이 없을 때 아무것도 바뀌지 않는다). 예:

      ```sql
      insert into public.config (key, value)
      values (
        'patch_update_policy',
        '{"mode":"silent","critical":{"1.3.10+131002":{"android":4,"ios":5}}}'
      )
      on conflict (key) do update set value = excluded.value, updated_at = now();
      ```

   5. 패치 번호는 패치를 만든 뒤에 알 수 있으므로, 번호는 패치 직후에 넣는다. 그 사이에 패치를 받은 기기는 조용히 받는다. 그 기기가 다음 포그라운드 복귀 체크 때 아직 패치를 적용하지 않았으면 강제 창이 뜬다. 그 사이 앱을 새로 열었다면 이미 적용돼 있으므로 창이 뜨지 않는다.
3. 전체를 강제해야 하는 긴급 상황: `mode` 를 `force` 로 바꾼다. 끝나면 `silent` 로 되돌린다.
4. 중요 패치가 롤백되면 그 번호를 지우거나 낮춘다. 그대로 두면 다음 패치가 그 번호에 닿을 때 강제된다.
5. 잘못된 패치는 더 높은 번호의 수정 패치를 만들고 그 번호를 중요 패치로 넣어 바로잡는다. 롤백만으로는 강제할 수 없다. 롤백 뒤 기기가 받는 패치 번호는 실행 중인 번호보다 작아서 `next >= min` 이고 `current < min` 인 `min` 이 없다. 롤백을 강제로 적용시키는 방법은 `mode=force` 뿐이며, 이 값은 모든 릴리스·플랫폼에 적용된다. 기본 릴리스까지 롤백되면 대기 패치가 없으므로(`readNextPatch()` 가 null) 어떤 값으로도 강제할 수 없다(리뷰 N4).

## 보안 메모

2026-12-12 확인(2026-12-11 기록을 바로잡음): 일반 로그인 사용자는 이 행을 바꿀 수 없다. `public.config` 는 RLS 가 꺼져 있고 `authenticated` 역할에 쓰기 권한이 있지만, `trg_guard_admin_write` 트리거가 관리자가 아닌 `authenticated`·`anon` 의 INSERT·UPDATE·DELETE 를 거부한다. `version` 테이블에도 같은 트리거가 있다. 서버 역할과 SQL 편집기의 쓰기는 이 트리거에 걸리지 않는다.

`config` 의 감사 로그는 일부 키만 기록하고 `patch_update_policy` 는 기록하지 않는다. 그래서 값을 바꾸기 전에 이전 값을 따로 적어 둔다.

## 테스트

- 파서: 행 없음·빈 값 → 기본, 문자열 모드, JSON 모드·규칙, 형식 오류 → 예외.
- `PatchPolicy`: 캐시 읽기 한 번, 갱신 성공 시 반영·저장, 저장 실패에도 반영, 예외·시간 초과·형식 오류 시 유지, 늦게 끝난 예전 갱신 무시.
- `decidePatchAction`: 중요 패치 경계(`current` null, `current < min <= next`, `current >= min`, `next < min`), 다른 릴리스·플랫폼, 릴리스 미상, 세 모드 × 스누즈.
- 리스너: 모드·중요 여부별 창 표시, `restartRequired`, 다운로드 완료, 폴링 중지, 같은 체크에서 받은 서버 값으로 판정, soft 표시 때 스누즈.
- 리스너 추가(리뷰 N1·N3·N5): none 대기 패치 뒤 서버의 중요 패치를 내려받아 강제, 포그라운드 복귀(silent 대기 패치 → 규칙 추가 → 복귀 → 강제), 창이 떠 있을 때와 체크 중일 때의 복귀, 정책 조회 실패·시간 초과 때 캐시의 중요 규칙으로 강제, force 모드의 폴링·다운로드·`restartRequired` 경로, 폴링 중 중요 패치 발견, `update()` 예외 뒤 폴링 유지, 300ms 대기 중 마운트 해제, soft 창 닫힘 뒤 재체크.
- 창: force 회귀(버튼 없음, 뒤로·바깥 탭으로 안 닫힘), soft 닫기 경로 3가지.
- 번역: l10n 테스트와 longest 체크섬 테스트.

## 배포

배포는 이 작업 범위가 아니다. main 에 #333 의 네이티브 변경이 있어 1.3.10+131002 에는 OTA 로 보낼 수 없으므로 다음 바이너리에 실린다.

## 리뷰 이력

- 2026-12-11 1차 리뷰(`claude-fable-5-2`/high): medium 3(F1 restartRequired, F2 저장 실패, F3 리스너 테스트 없음), low 3(F4 갱신 순서, F5 라우트 제거 시 스누즈, F6 강제 창 지연). F1~F5 반영, F6 은 고치지 않기로 결정.
- 2026-12-11 2차 리뷰(`claude-fable-5-2`/high): F1~F5 수정 확인, F6 기록 확인. 새 지적 medium 1(N1 none 대기 패치가 뒤의 중요 패치 다운로드를 막음), low 4(N2 저장소 정지, N3 soft 창 중 중요 지정, N4 롤백 강제 불가, N5 리스너 테스트 공백). N1·N2·N3·N5 는 코드로, N4 는 운영 절로 반영.
