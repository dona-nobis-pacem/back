# ⚙️ Dona Nobis Pacem · API

룰마스터 중심 24시간 보드게임카페 앱의 **백엔드 서버**입니다.
웹(PWA)과 이후 앱이 함께 쓰는 공용 API를 제공합니다.

> 📖 기획서와 설계 문서는 [documents](https://github.com/dona-nobis-pacem/documents)를 참고하세요.

## 역할

- 회원가입·로그인 (전화번호 인증)
- 보드게임 DB, 룰마(등급·마스터 게임) 관리
- 방 생성·참여, 실시간 채팅(WebSocket/STOMP)
- QR 체크인과 이용 시간 기록

## 기술 스택

Spring Boot · PostgreSQL(Supabase) · WebSocket(STOMP) · Spring Batch(예정) · Docker

## 실행 방법

```bash
# 1. 환경변수 준비
cp .env.example .env      # 값은 직접 채우세요 (.env는 커밋 금지)

# 2. 실행
./gradlew bootRun         # Maven이면 ./mvnw spring-boot:run
```

## 환경변수 (`.env.example`)

```
DB_URL=
DB_USERNAME=
DB_PASSWORD=
```

> 🔒 비밀번호·키는 코드에 직접 쓰지 말고 환경변수로 관리합니다.

## 상태

🌱 **MVP 준비 중**

**다음 할 일**
- [ ] 프로젝트 기본 설정과 DB 연결
- [ ] 회원 / 인증 API
- [ ] 보드게임 목록·등록 API
