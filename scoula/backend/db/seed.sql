-- 대출 상품과 금리 예시 데이터 (2026년 7월 수집 기준). schema.sql 다음에 실행한다.
USE scoula_db;

INSERT INTO jeonse_product
    (product_name, bank_name, max_loan_limit, detail_url, max_preferential_rate)
VALUES
    ('KB 주택전세자금대출 (은행재원 협약보증)',
     'KB국민은행',
     444000000,
     'https://obank.kbstar.com/quics?page=C103507&cc=b104363:b104516&isNew=N&prcode=LN20000026&QSL=F',
     1.40);

SET @jeonse_product_id = LAST_INSERT_ID();

INSERT INTO jeonse_rate_option (product_id, rate_type, base_rate, spread_rate) VALUES
    (@jeonse_product_id, '신규COFIX6개월',   3.05, 2.16),
    (@jeonse_product_id, '신규COFIX12개월',  3.05, 2.27),
    (@jeonse_product_id, '잔액COFIX6개월',   2.94, 2.34),
    (@jeonse_product_id, '잔액COFIX12개월',  2.94, 2.34),
    (@jeonse_product_id, '신잔액COFIX6개월', 2.54, 2.99),
    (@jeonse_product_id, '신잔액COFIX12개월',2.54, 2.96);

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('KB국민카드(신용) 이용실적 우대', '결제계좌를 KB국민은행으로 지정하고 최근 3개월간 30만원 이상 이용실적이 있는 경우', 0.1);
SET @jpi1 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('KB국민카드(신용) 이용실적 우대', '결제계좌를 KB국민은행으로 지정하고 최근 3개월간 60만원 이상 이용실적이 있는 경우', 0.2);
SET @jpi2 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('KB국민카드(신용) 이용실적 우대', '결제계좌를 KB국민은행으로 지정하고 최근 3개월간 90만원 이상 이용실적이 있는 경우', 0.3);
SET @jpi3 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('급여(연금)이체 실적 우대', '연 0.1%p ~ 연 0.3%p', 0.3);
SET @jpi4 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('자동이체 거래실적 우대(3건 이상)', '아파트관리비/지로/금융결제원 CMS/펌뱅킹', 0.1);
SET @jpi5 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('적립식예금 30만원 이상 계좌 보유 우대', '연 0.1%p', 0.1);
SET @jpi6 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('KB스타뱅킹 이용실적 우대', 'KB스타뱅킹을 통한 이체실적이 있는 경우', 0.1);
SET @jpi7 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('부동산 전자계약 우대', '연 0.2%p', 0.2);
SET @jpi8 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_item (condition_name, condition_detail, preferential_rate)
VALUES ('주택자금대출에 대한 취약차주 우대', '연 0.3%p', 0.3);
SET @jpi9 = LAST_INSERT_ID();

INSERT INTO jeonse_preferential_condition (product_id, preferential_item_id) VALUES
    (@jeonse_product_id, @jpi1),
    (@jeonse_product_id, @jpi2),
    (@jeonse_product_id, @jpi3),
    (@jeonse_product_id, @jpi4),
    (@jeonse_product_id, @jpi5),
    (@jeonse_product_id, @jpi6),
    (@jeonse_product_id, @jpi7),
    (@jeonse_product_id, @jpi8),
    (@jeonse_product_id, @jpi9);

INSERT INTO jeonse_eligibility_question (question_text)
VALUES ('현재 민법상 성년인 세대주 또는 세대주 이신가요?');
SET @jeq1 = LAST_INSERT_ID();

INSERT INTO jeonse_eligibility_question (question_text)
VALUES ('주택금융신용보증서 발급이 가능하신가요?');
SET @jeq2 = LAST_INSERT_ID();

INSERT INTO jeonse_eligibility_question (question_text)
VALUES ('전세보증금이 수도권 7억원(그 외 지역 5억원) 이하인 임대차계약을 체결하여 보증금의 5% 이상을 지급하셨나요?');
SET @jeq3 = LAST_INSERT_ID();

INSERT INTO jeonse_eligibility_question (question_text)
VALUES ('본인과 배우자 합산 주택 수가 1주택 이내이신가요?');
SET @jeq4 = LAST_INSERT_ID();

INSERT INTO jeonse_eligibility_question (question_text)
VALUES ('예금이 만기되면, 만기된 예금으로 대출을 갚으실 예정인가요?');
SET @jeq5 = LAST_INSERT_ID();

INSERT INTO jeonse_eligibility_condition (product_id, eligibility_question_id) VALUES
    (@jeonse_product_id, @jeq1),
    (@jeonse_product_id, @jeq2),
    (@jeonse_product_id, @jeq3),
    (@jeonse_product_id, @jeq4),
    (@jeonse_product_id, @jeq5);

INSERT INTO credit_loan_products (product_name, loan_limit, max_discount_rate)
VALUES ('KB스타 신용대출Ⅱ(신규)', 350000000, 0.90);

SET @loan_product_id = LAST_INSERT_ID();

INSERT INTO credit_loan_grade_rate
    (loan_product_id, rate_period_months, credit_grade, base_rate, spread_rate)
VALUES
    (@loan_product_id,  3, 1, 2.89, 1.33),
    (@loan_product_id,  3, 2, 2.90, 1.59),
    (@loan_product_id,  3, 3, 2.91, 1.90),
    (@loan_product_id,  3, 4, 2.96, 1.50),
    (@loan_product_id,  6, 1, 3.26, 1.34),
    (@loan_product_id,  6, 2, 3.27, 1.60),
    (@loan_product_id,  6, 3, 3.28, 1.91),
    (@loan_product_id,  6, 4, 3.34, 1.51),
    (@loan_product_id, 12, 1, 3.74, 1.36),
    (@loan_product_id, 12, 2, 3.76, 1.63),
    (@loan_product_id, 12, 3, 3.77, 1.94),
    (@loan_product_id, 12, 4, 3.84, 1.53);

INSERT INTO credit_loan_preferential_condition_question
    (credit_loan_preferential_condition_question_name,
     credit_loan_preferential_condition_question_detail)
VALUES
    ('KB신용카드 이용실적 우대',        '최근 3개월 30만원 이상 이용'),
    ('KB신용카드 이용실적 우대',        '최근 3개월 60만원 이상 이용'),
    ('KB신용카드 이용실적 우대',        '최근 3개월 90만원 이상 이용'),
    ('급여(연금)이체 관련 실적 우대',   '최근 3개월 동안 본인 명의의 KB국민은행 계좌로 건별 50만원 이상의 급여 또는 연금을 2회 이상 받은 경우'),
    ('적립식예금(30만원 이상) 보유 우대','KB국민은행 적립식예금 계좌에 30만원 이상의 잔액을 보유한 경우'),
    ('자동이체 실적 우대',              'KB국민은행 계좌에서 아파트 관리비, 공과금, 통신비 또는 보험료 등의 자동이체 실적이 3건 이상인 경우'),
    ('KB스타뱅킹 이용 우대',            'KB스타뱅킹을 통해 월 1건 이상 이체한 실적이 있는 경우');

INSERT INTO credit_loan_preferential_rate
    (loan_product_id, credit_loan_preferential_condition_question_id, discount_rate)
VALUES
    (@loan_product_id, 1, 0.10),
    (@loan_product_id, 2, 0.20),
    (@loan_product_id, 3, 0.30),
    (@loan_product_id, 4, 0.30),
    (@loan_product_id, 5, 0.10),
    (@loan_product_id, 6, 0.10),
    (@loan_product_id, 7, 0.10);

INSERT INTO credit_loan_qualification_condition_question (question_text) VALUES
    ('건강보험 자격득실확인서로 재직 확인이 가능한 근로소득자이신가요?'),
    ('현재 직장의 재직기간이 상품에서 요구하는 기준을 충족하시나요?');

INSERT INTO credit_loan_qualification_condition
    (loan_product_id, credit_loan_qualification_condition_question_id)
VALUES
    (@loan_product_id, 1),
    (@loan_product_id, 2);
