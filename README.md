# 득실 <img src="docs/assets/deukshil-logo.png" width="40" alt="득실 로고" />

급하게 목돈이 필요할 때 **예금을 깨는 게 나은지, 대출을 받는 게 나은지** 원 단위로 비교해 주는 서비스입니다.

KB IT's Your Life 7기 최종 프로젝트 · 6인 팀 "쪼개미" · 2026.07 ~ 2026.08

> 팀 프로젝트를 포크한 저장소입니다. 제가 맡은 **손익 계산 로직과 결과 화면**을 중심으로 정리했습니다.
> 팀 원본: [Jys122211/PJT-29-2-](https://github.com/Jys122211/PJT-29-2-)

| 상황 입력 | 대출 자격 확인 | 비교 결과 |
|:---:|:---:|:---:|
| <img src="docs/assets/readme/01-input.png" width="240" alt="자금 필요 상황 입력 화면" /> | <img src="docs/assets/readme/02-eligibility.png" width="240" alt="신용대출 자격 확인 화면" /> | <img src="docs/assets/readme/03-result.png" width="240" alt="득실 비교 결과 화면" /> |

## 왜 계산이 필요한가

같은 조건이어도 예금을 언제 깨느냐에 따라 답이 뒤집힙니다.

예금 3,000만 원(연 3.2%, 12개월)이 있고 2,000만 원이 급한 경우입니다. 예금은 필요한 만큼만 부분 해지하고, 대출은 매달 90만 원씩 갚다가 예금 만기에 나머지를 한 번에 갚는다고 가정했습니다.

| 예금 가입 후 | 예금을 깨면 | 대출을 받으면 | 유리한 쪽 |
|:---:|---:|---:|:---|
| 1개월 | 540,030원 손해 | 839,827원 손해 | 예금 해지 (299,797원 차이) |
| 6개월 | 480,528원 손해 | 478,466원 손해 | 대출 (2,062원 차이) |
| 11개월 | 234,342원 손해 | 100,412원 손해 | 대출 (133,930원 차이) |

<sub>테스트용 대출금리(3개월 4.81%, 6개월 5.19%, 12개월 5.71%)로 계산 코드를 실행한 값입니다.</sub>

## 담당한 부분

- 손익 계산 로직 설계와 구현 (신용대출, 전세대출)
- 비교 API, 결과 저장과 재조회
- 결과 화면 (Vue)
- 계산 로직과 서비스 테스트

### 계산 구조

계산은 Spring과 DB를 모르는 순수 Java 클래스로 분리했습니다. 서버나 DB를 띄우지 않고 숫자만 넣어 검증할 수 있습니다.

```mermaid
flowchart LR
    S["ProfitLossServiceImpl<br/>DB 조회 · 저장"] --> C["ComparisonCalculator<br/>신용대출 비교 · 최종 판정"]
    S --> J["JeonseLoanCalculator<br/>전세대출 비교"]
    C --> D["DepositCalculator<br/>만기이자 · 중도해지이자"]
    J --> D
    C --> R["LoanRateResolver<br/>금리 · 상환 기간 확정"]
    C --> P["PrepaymentFeeCalculator<br/>중도상환수수료"]
    R --> L["LoanSimulator<br/>월별 상환 시뮬레이션"]
    P --> L
```

코드: [`profitLoss/service/calculator`](scoula/backend/src/main/java/org/scoula/profitLoss/service/calculator)

## 해결한 문제

### 1. 금리와 상환 기간이 서로를 물고 있는 문제

대출 금리는 금리변동주기(3·6·12개월)마다 다릅니다. 어떤 주기를 쓸지 정하려면 상환 기간을 알아야 하는데, 상환 기간은 금리가 있어야 계산됩니다.

처음에는 예금 잔여 기간 등으로 주기를 추정하고 시작했습니다. 그런데 금방 갚을 수 있는 경우에도 비싼 12개월 금리가 적용되는 일이 생겼습니다.

추정을 없애고 가장 짧은 3개월부터 대입한 뒤, 상환 기간이 주기 안에 들어올 때까지 6개월, 12개월로 올리도록 바꿨습니다.

| 500만 원을 한 달 만에 갚는 경우 | 적용 금리 | 이자 |
|---|---:|---:|
| 변경 전 (예금 잔여 7개월로 추정) | 5.71% | 23,792원 |
| 변경 후 (3개월부터 대입) | 4.81% | 20,042원 |

이 사례는 [회귀 테스트](scoula/backend/src/test/java/org/scoula/profitLoss/service/calculator/LoanRateResolverTest.java)로 남겼습니다.

### 2. 반올림이 쌓여 생기는 오차

예금 만기 전과 후로 상환 구간을 나누고 이자를 구간마다 반올림하면, 합계가 실제와 어긋날 수 있습니다. 금액은 `BigDecimal`로 계산하고, 이자 합계와 수수료 합계는 각각 마지막에 한 번만 반올림하도록 고쳤습니다.

### 3. 계산할 수 없는 것은 오류가 아니다

월 상환액이 첫 달 이자보다 적으면 대출을 끝까지 갚을 수 없습니다. 처음에는 400 오류로 응답했지만, 잘못된 요청이라기보다 사용자에게 알려야 할 계산 결과라고 판단했습니다. 200 응답에 `feasible: false`와 이유를 담아 화면에서 안내하도록 바꿨습니다.

## 테스트

손익 계산과 서비스 단위 테스트 49개가 통과합니다. 계산 명세서의 조건 8가지를 가입 1개월 차와 11개월 차에 각각 적용한 16개 사례가 여기에 포함됩니다.

```bash
cd scoula/backend
export DEPOSIT_ENC_KEY="test-key-for-unit-tests-only-123456"
./gradlew test --tests "org.scoula.profitLoss.service.*"
```

## 서비스 전체 기능

- **자산 등록**: 은행 앱 캡처 이미지에서 예금 정보 자동 인식 (Gemini)
- **손익 비교**: 신용대출·전세대출, 부분 해지와 만기 일시 상환 여부 반영
- **비교 기록**: 비교 당시의 상품과 금리를 저장해 다시 확인

## 기술 스택

| 구분 | 사용 기술 |
|---|---|
| 프론트엔드 | Vue 3, Vite, Pinia, Vue Router |
| 백엔드 | Java 17, Spring 5.3 (Legacy), MyBatis, Spring Security, JWT |
| 데이터베이스 | MySQL 8.4 |
| 데이터 수집 | 금융감독원 API, Playwright, Jsoup (수집 코드는 이 저장소에 없음) |
| 테스트 | JUnit 5, Mockito |

## 실행 방법

```bash
# 1. DB 만들기 (저장소 루트에서)
mysql -u root -p < scoula/backend/db/schema.sql
mysql -u root -p < scoula/backend/db/seed.sql

# 2. 화면 빌드. 결과물은 backend의 webapp/resources에 생긴다
cd scoula/frontend
npm install
npm run build

# 3. 서버: WAR 빌드 후 Tomcat 9의 ROOT에 배포
cd ../backend
./gradlew war
```

화면을 고치면서 볼 때는 서버를 켜 둔 채 `scoula/frontend`에서 `npm run dev`를 실행합니다.

서버 실행에는 아래 환경변수가 필요합니다. DB 접속 정보는 `application.properties`에서 설정합니다.

| 환경변수 | 용도 |
|---|---|
| `DEPOSIT_ENC_KEY` | 계좌번호 암호화 키 (32바이트 이상) |
| `GEMINI_API_KEY` | 예금 캡처 이미지 인식 |
| `MAIL_USERNAME`, `MAIL_PASSWORD` | 비밀번호 재설정 메일 발송 (선택) |

## 한계

- KB국민은행 상품만 비교할 수 있습니다.
- 신용등급별 금리는 실제 심사 금리가 아니라, 같은 은행 일반신용대출의 신용점수 구간별 평균으로 추정한 값입니다.
