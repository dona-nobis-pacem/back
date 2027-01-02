# Dona Nobis Pacem API

룰마스터 중심 보드게임카페의 웹과 앱에서 사용하는 Spring Boot API 서버입니다.

## 기술 구성

- Java 17, Spring Boot, Gradle
- Spring Data JPA, PostgreSQL
- 향후 WebSocket/STOMP와 Spring Batch 기능을 추가할 예정입니다.

## 로컬 실행

Java 17과 Docker Compose가 필요합니다. 저장소 루트에서 실행합니다.

```bash
cp .env.example .env
docker compose up -d
./gradlew bootRun
```

`.env`는 Spring Boot와 Docker Compose가 읽습니다. 로컬 DB 값을 변경할 때는 `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`를 함께 확인하세요. 외부 PostgreSQL을 사용한다면 해당 연결 값으로 설정하고 Compose 단계는 생략합니다.

서버 실행 후 `GET http://localhost:8080/api/v1/health`로 애플리케이션 응답을 확인할 수 있습니다. 로컬 DB를 중지하려면 `docker compose down`을 실행합니다. 데이터 볼륨은 유지됩니다.

## 설정

| 변수 | 설명 |
| --- | --- |
| `DB_URL` | PostgreSQL JDBC URL |
| `DB_USERNAME` | DB 사용자 이름 |
| `DB_PASSWORD` | DB 비밀번호 |
| `SPRING_PROFILES_ACTIVE` | 로컬 실행 예시는 `local` |

공통 설정은 `src/main/resources/application.yml`에 있습니다. `application-local.yml`은 로컬 SQL 출력을 설정합니다. `.env`는 Git에서 제외되며 예시 파일만 저장소에 포함합니다.

## 공통 코드

- `BaseEntity`는 UTC 기준 생성, 수정, 논리 삭제 시각을 제공합니다. JPA 엔터티에서 상속합니다.
- `JpaAuditingConfig`는 생성과 수정 시각에 UTC를 사용합니다.
- `ApiResponse`와 `GlobalExceptionHandler`는 API 응답 형식을 제공합니다.

### 공통 구성 설명

- 시각은 UTC로 통일합니다. `LocalDateTime`은 시간대 정보를 담지 않으므로 저장된 값을 UTC로 해석해야 합니다. 생성·수정 시각은 `JpaAuditingConfig`, 삭제 시각은 `softDelete()`에서 UTC로 기록합니다. 화면에서 표시할 때는 필요한 시간대로 변환합니다.
- `gradle/wrapper/gradle-wrapper.jar`와 `gradle-wrapper.properties`는 `gradlew`, `gradlew.bat`와 함께 Git에 포함합니다. 개발자와 CI가 지정된 Gradle 버전을 사용할 수 있도록 합니다.
- `ApiError`는 오류 코드와 사용자에게 전달할 메시지, 선택적인 필드별 오류를 담습니다. `fields`가 없으면 JSON에서 생략합니다. 예를 들어 입력값 검증 실패 시 필드 이름과 오류 메시지를 전달할 수 있습니다.
- `HealthController`의 `/api/v1/health`는 앱이 HTTP 요청에 응답하는지 확인하는 용도입니다. 프론트의 연결 확인이나 배포 환경의 상태 확인에 사용할 수 있습니다. DB 연결 상태까지 검사하지는 않습니다.
- 현재 공통 클래스는 Java의 `record`와 직접 작성한 getter를 사용하므로 Lombok 의존성이 필요하지 않습니다. 이후 엔터티에서 Lombok을 쓰기로 하면 Gradle에 의존성과 annotation processor를 함께 추가합니다.

현재 데이터 모델은 [ERD 초안](docs/erd/mvp-erd-draft.md)과 [테이블 명세서](docs/database/mvp-table-spec.md)를 참고합니다. 스키마 생성과 마이그레이션은 후속 작업에서 구성합니다.
