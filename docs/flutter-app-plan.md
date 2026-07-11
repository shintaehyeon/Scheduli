# 스캐줄리 Flutter 앱 개발 계획

스캐줄리는 Flutter-first 앱으로 개발하고, 같은 코드베이스에서 Flutter Web 배포까지 가능하게 설계합니다.

## 개발 원칙

- 제품 앱은 Flutter/Dart로 구현합니다.
- iOS/Android 모바일 앱을 우선합니다.
- 웹 배포는 Flutter Web으로 처리합니다.
- 발표용 HTML 슬라이드와 실제 제품 앱은 분리합니다.
- 플랫폼별 기능은 직접 화면 코드에 섞지 않고 서비스 레이어로 분리합니다.

## 추천 프로젝트 구조

```text
lib/
  main.dart
  app/
    scheduli_app.dart
    theme.dart
    router.dart
  features/
    onboarding/
    group_create/
    calendar_connect/
    availability/
    result/
    booking/
  shared/
    widgets/
    models/
    services/
    design_tokens/
```

## 핵심 화면

1. 온보딩
   - 서비스 한 줄 소개
   - 보라색 브랜드 화면
   - "링크 만들기" CTA

2. 모임 생성
   - 약속 이름
   - 원하는 날짜 범위
   - 약속 길이
   - 참여자 링크 생성

3. 캘린더 연동
   - Google/Apple 캘린더 연동 안내
   - 개인정보 불안감을 낮추는 설명
   - MVP 단계에서는 수동 시간 입력도 허용

4. 추천 결과
   - 모두 가능한 시간 카드
   - 한 명만 조율하면 가능한 플랜 B 카드
   - 참가자별 가능 여부 표시

5. 약속 확정
   - 최종 시간 확인
   - 공유 링크
   - 추후 장소 추천/예약 연결

## MVP 범위

처음부터 모든 캘린더 API를 붙이지 않고, Flutter UI와 수동 입력 기반 MVP를 먼저 만듭니다.

- 모임 생성
- 참여자 추가
- 가능한 시간 수동 입력
- 공통 가능 시간 계산
- 플랜 B 카드 표시
- 결과 공유 화면

## 나중에 붙일 기능

- Google Calendar OAuth
- Apple Calendar 연동
- 카카오톡 공유
- 장소 추천
- 예약 제휴 연결
- 푸시 알림

## Flutter Web 고려사항

- 반응형 레이아웃을 기본으로 설계합니다.
- 모바일에서는 한 화면 한 작업, 웹에서는 좌우 패널 구조를 사용할 수 있습니다.
- `dart:io` 의존 패키지는 피합니다.
- 웹 미지원 플러그인은 서비스 인터페이스 뒤로 숨깁니다.
- 배포는 Firebase Hosting, Vercel 정적 호스팅, GitHub Pages 중 하나를 고려합니다.

## 디자인 토큰

```dart
class ScheduliColors {
  static const mainPurple = Color(0xFF7C3AED);
  static const deepPurple = Color(0xFF4C1D95);
  static const softPurple = Color(0xFFF5F3FF);
  static const lavender = Color(0xFFEDE9FE);
  static const mintPoint = Color(0xFF2DD4BF);
  static const textDark = Color(0xFF171717);
  static const textGray = Color(0xFF6B7280);
}
```

## Codex에게 앱 제작을 요청할 때

```text
스캐줄리(Scheduli)를 Flutter 앱으로 만들어줘.

모바일 앱 우선으로 구현하되 Flutter Web에서도 배포 가능하게 반응형 구조로 만들어줘.

MVP 범위는 모임 생성, 참여자 시간 입력, 모두 가능한 시간 추천, 플랜 B 추천, 약속 확정 화면이야.

브랜드 컬러는 보라색 기반이고 Main Purple #7C3AED, Deep Purple #4C1D95, Mint Point #2DD4BF를 사용해줘.

캘린더 연동은 지금은 실제 API 없이 mock/service interface로 만들고, 나중에 Google Calendar와 Apple Calendar를 붙일 수 있게 구조를 분리해줘.
```
