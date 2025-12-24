# Trino Docker Compose 설정

## 개요
이 디렉토리에는 Trino 클러스터를 Docker Compose로 실행하기 위한 설정 파일들이 포함되어 있습니다. Trino Coordinator, Worker, Hive Metastore, PostgreSQL, MinIO로 구성된 완전한 Iceberg 환경을 제공합니다.

## 아키텍처
- **Trino Coordinator**: 쿼리 조정 및 Web UI (포트 8060)
- **Trino Worker**: 쿼리 실행 노드 (포트 8061)
- **Hive Metastore**: Iceberg 메타데이터 관리 (포트 9083)
- **PostgreSQL**: Hive Metastore 백엔드 데이터베이스 (포트 5432)
- **MinIO**: S3 호환 객체 스토리지 (포트 9000: API, 9001: Console)

## 설정 내용
- **Iceberg 카탈로그**: Hive Metastore 기반
- **스토리지**: MinIO (S3 호환)
- **메타데이터 저장소**: PostgreSQL
- **Trino 버전**: 479

## 실행 방법

### 1. 서비스 실행
```bash
docker-compose up -d
```

### 2. 서비스 중지
```bash
docker-compose down
```

### 3. 로그 확인
```bash
# Trino Coordinator 로그
docker-compose logs -f trino

# 모든 서비스 로그
docker-compose logs -f
```

### 4. 서비스 상태 확인
```bash
docker-compose ps
```

## 접속 정보

### Trino
- **Coordinator Web UI**: http://localhost:8060
- **Worker Web UI**: http://localhost:8061
- **인증**: 현재 설정에서는 인증 없음

### MinIO
- **API 엔드포인트**: http://localhost:9000
- **Console**: http://localhost:9001
- **사용자명**: minio
- **비밀번호**: minio123

### PostgreSQL
- **호스트**: localhost
- **포트**: 5432
- **데이터베이스**: ngods
- **사용자명**: ngods
- **비밀번호**: ngods

### Hive Metastore
- **Thrift 엔드포인트**: localhost:9083

## Iceberg 사용 예제

Trino에 접속한 후:

```sql
-- 카탈로그 확인
SHOW CATALOGS;

-- 스키마 확인
SHOW SCHEMAS IN iceberg;

-- 스키마 생성 (선택사항)
CREATE SCHEMA IF NOT EXISTS iceberg.default;

-- Iceberg 테이블 생성
CREATE TABLE iceberg.default.test_table (
    id BIGINT,
    name VARCHAR
) WITH (
    format = 'PARQUET'
);

-- 데이터 삽입
INSERT INTO iceberg.default.test_table VALUES (1, 'test');

-- 데이터 조회
SELECT * FROM iceberg.default.test_table;
```

## 설정 파일 구조
```
trino-config/
├── master_config.properties        # Trino Coordinator 설정
├── worker_config.properties        # Trino Worker 설정
├── log.properties                  # 로깅 설정
├── password-authenticator.properties  # 인증 설정 (현재 미사용)
└── catalog/
    └── iceberg.properties          # Iceberg 카탈로그 설정 (Hive Metastore)

metastore/
├── Dockerfile                      # Metastore 이미지 빌드
├── conf/
│   └── hive-site.xml              # Hive Metastore 설정 (PostgreSQL, MinIO)
└── scripts/
    └── entrypoint.sh              # Metastore 시작 스크립트
```

## 주요 설정 설명

### Iceberg 카탈로그
- **타입**: `hive_metastore`
- **Metastore URI**: `thrift://metastore:9083`
- **스토리지**: MinIO (S3 호환)
  - 엔드포인트: `http://minio:9000`
  - 버킷: `iceberg`
  - 자격증명: `minio/minio123`

### Trino 클러스터
- Coordinator와 Worker로 구성된 클러스터 모드
- 쿼리 메모리 제한: 2GB (per query), 1GB (per node)

## 문제 해결

### Iceberg 카탈로그가 보이지 않는 경우
1. `trino-config/catalog/iceberg.properties` 파일이 올바른지 확인
2. Hive Metastore가 정상 실행 중인지 확인: `docker-compose logs metastore`
3. Trino를 재시작: `docker-compose restart trino worker`

### MinIO 연결 문제
- MinIO가 정상 실행 중인지 확인: `docker-compose logs minio`
- MinIO Console에서 버킷 생성 확인: http://localhost:9001

### PostgreSQL 연결 문제
- PostgreSQL이 정상 실행 중인지 확인: `docker-compose logs postgres`
- 데이터베이스 연결 테스트: `docker-compose exec postgres psql -U ngods -d ngods`

### 데이터 지속성
모든 데이터는 `./data/` 디렉토리에 저장됩니다:
- `data/postgres/`: PostgreSQL 데이터
- `data/minio/`: MinIO 객체 스토리지 데이터
- `data/trino/applog/`: Trino 로그 및 힙 덤프

