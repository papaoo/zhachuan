-- 在本机预览库导入库里炸串目录、登录一次模拟顾客后运行。重复导入保留已有样例单。
USE `diancan_preview`;

START TRANSACTION;

SET @demo_user_id = (
    SELECT u.id FROM sys_user u
    WHERE u.username = 'diancan_local_demo_customer'
      AND u.openid = 'local:diancan-demo-customer'
      AND u.user_type = 'APP' AND u.phone IS NULL AND u.status = 1 AND u.deleted = 0
      AND NOT EXISTS (SELECT 1 FROM sys_user_role r WHERE r.user_id = u.id)
);
SET @demo_openid = _utf8mb4'local:diancan-demo-customer' COLLATE utf8mb4_general_ci;
SET @demo_table_id = 890000001;
SET @demo_session = _utf8mb4'LOCAL-DEMO-DEV01' COLLATE utf8mb4_general_ci;
SET @demo_paid_order = 890000011;
SET @demo_unpaid_order = 890000012;
SET @demo_paid_dish = 926004;
SET @demo_unpaid_dish = 926006;
SET @demo_coupon_template = 890000021;
SET @demo_paid_at = NOW() - INTERVAL 20 MINUTE;

INSERT IGNORE INTO dining_table (id, code, name, capacity, status, current_session_code)
SELECT @demo_table_id, 'DEV01', '本地演示桌', 2, 1, @demo_session
WHERE @demo_user_id IS NOT NULL;

INSERT IGNORE INTO `order`
    (id, order_no, table_id, table_code, table_session_code, original_amount, actual_amount,
     paid_amount, status, payment_mode, fulfillment_mode, remark, customer_openid, create_time)
SELECT @demo_paid_order, 'LOCAL-DEMO-001', t.id, t.code, @demo_session, d.price * 3, d.price * 3, d.price * 3,
       1, 1, 'DINE_IN', '本地演示：已结账订单', @demo_openid, @demo_paid_at
FROM dining_table t INNER JOIN dish d ON d.id = @demo_paid_dish AND d.deleted = 0
WHERE t.id = @demo_table_id AND t.code = 'DEV01' AND t.current_session_code = @demo_session AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO `order`
    (id, order_no, table_id, table_code, table_session_code, original_amount, actual_amount,
     paid_amount, status, payment_mode, fulfillment_mode, remark, customer_openid, create_time)
SELECT @demo_unpaid_order, 'LOCAL-DEMO-002', t.id, t.code, @demo_session, d.price * 3, d.price * 3, 0.00,
       0, 1, 'DINE_IN', '本地演示：待结账订单', @demo_openid, NOW() - INTERVAL 5 MINUTE
FROM dining_table t INNER JOIN dish d ON d.id = @demo_unpaid_dish AND d.deleted = 0
WHERE t.id = @demo_table_id AND t.code = 'DEV01' AND t.current_session_code = @demo_session AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO order_item
    (id, order_id, dish_id, dish_name, dish_image, price, quantity, amount, remark, status, payment_status, added_at)
SELECT 890000013, o.id, d.id, d.name, d.image, o.original_amount / 3, 3, o.original_amount, '微辣', 2, 2, o.create_time
FROM `order` o INNER JOIN dish d ON d.id = @demo_paid_dish AND d.deleted = 0
WHERE o.id = @demo_paid_order AND o.customer_openid = @demo_openid AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO order_item
    (id, order_id, dish_id, dish_name, dish_image, price, quantity, amount, remark, status, payment_status, added_at)
SELECT 890000014, o.id, d.id, d.name, d.image, o.original_amount / 3, 3, o.original_amount, '不要辣', 0, 0, o.create_time
FROM `order` o INNER JOIN dish d ON d.id = @demo_unpaid_dish AND d.deleted = 0
WHERE o.id = @demo_unpaid_order AND o.customer_openid = @demo_openid AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO payment_record
    (id, order_id, payment_no, payment_method, amount, status, payer_openid, create_time)
SELECT 890000015, o.id, 'LOCAL-DEMO-CASH-001', 2, o.actual_amount, 1, @demo_openid, o.create_time
FROM `order` o
WHERE o.id = @demo_paid_order AND o.customer_openid = @demo_openid AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO member_profile
    (id, user_id, member_no, level_id, growth_value, points_balance, total_points_earned,
     total_amount_consumed, register_source, last_consume_time)
SELECT 890000031, @demo_user_id, 'LOCAL-DEMO-CUSTOMER', l.id, FLOOR(o.actual_amount),
       104 + FLOOR(o.actual_amount), 104 + FLOOR(o.actual_amount), o.actual_amount, 'local-demo', o.create_time
FROM member_level l INNER JOIN `order` o ON o.id = @demo_paid_order AND o.customer_openid = @demo_openid
WHERE l.level_code = 'NORMAL' AND l.deleted = 0 AND @demo_user_id IS NOT NULL;

INSERT IGNORE INTO member_points_record
    (id, member_id, user_id, change_type, biz_type, biz_id, change_amount, balance_after, remark)
SELECT 890000032, id, @demo_user_id, 4, 'ADMIN_ADJUST', 890000032, 104, 104, '本地演示：开发体验积分'
FROM member_profile
WHERE member_no = 'LOCAL-DEMO-CUSTOMER' AND user_id = @demo_user_id;

INSERT IGNORE INTO member_points_record
    (id, member_id, user_id, change_type, biz_type, biz_id, change_amount, balance_after, remark)
SELECT 890000033, m.id, @demo_user_id, 1, 'ORDER_PAY', @demo_paid_order,
       FLOOR(o.actual_amount), 104 + FLOOR(o.actual_amount), '本地演示：订单奖励'
FROM member_profile m INNER JOIN `order` o ON o.id = @demo_paid_order AND o.customer_openid = @demo_openid
WHERE m.member_no = 'LOCAL-DEMO-CUSTOMER' AND m.user_id = @demo_user_id;

INSERT IGNORE INTO member_growth_record
    (id, member_id, user_id, biz_type, biz_id, change_amount, growth_after, remark)
SELECT 890000034, m.id, @demo_user_id, 'ORDER_PAY', @demo_paid_order,
       FLOOR(o.actual_amount), FLOOR(o.actual_amount), '本地演示：订单成长值'
FROM member_profile m INNER JOIN `order` o ON o.id = @demo_paid_order AND o.customer_openid = @demo_openid
WHERE m.member_no = 'LOCAL-DEMO-CUSTOMER' AND m.user_id = @demo_user_id;

INSERT IGNORE INTO coupon_template
    (id, name, type, threshold_amount, discount_amount, total_quantity, issued_quantity,
     per_user_limit, validity_type, valid_days, description)
SELECT @demo_coupon_template, '本地体验券', 1, 30.00, 5.00, 1, 1, 1, 2, 30, '本地演示顾客专用'
WHERE @demo_user_id IS NOT NULL;

INSERT IGNORE INTO user_coupon
    (id, template_id, user_id, username, nickname, coupon_name, coupon_type,
     threshold_amount, discount_amount, valid_from, valid_to)
SELECT 890000022, id, @demo_user_id, 'diancan_local_demo_customer', '本地测试顾客',
       name, type, threshold_amount, discount_amount, NOW(), NOW() + INTERVAL 30 DAY
FROM coupon_template
WHERE id = @demo_coupon_template AND name = '本地体验券' AND @demo_user_id IS NOT NULL;

COMMIT;
