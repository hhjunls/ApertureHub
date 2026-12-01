-- 光圈集 ApertureHub 实验一：演示数据（依赖 01-schema.sql 已建表）
-- 仅用于空库首次初始化，只执行一次；重复执行会因主键/唯一键冲突而中止。
-- 教学账号密码统一为 123456（BCrypt cost=10），仅限本地教学，不可用于真实部署。
-- 执行顺序：先跑 01-schema.sql，再跑本文件；两条命令都作用于 3307 的 ApertureHub。

SET NAMES utf8mb4 COLLATE utf8mb4_0900_ai_ci;
SET SESSION time_zone = '+08:00';
USE ApertureHub;

START TRANSACTION;

-- 1. 教学账号：alice / bob 为普通用户，admin 为管理员，frozen 为禁用账号。
INSERT INTO store_user
    (id, username, password_hash, display_name, role, status, email, phone)
VALUES
    (1, 'alice', '$2b$10$oifAcKWer1ZVyh3lBBDMvu4YMwJ/B0Ka1PalnfDr8ZY14Sht7qJru', '林知夏', 'CUSTOMER', 'ENABLED', 'alice@aperture.test', '13800000001'),
    (2, 'bob',   '$2b$10$oifAcKWer1ZVyh3lBBDMvu4YMwJ/B0Ka1PalnfDr8ZY14Sht7qJru', '陈屿',   'CUSTOMER', 'ENABLED', 'bob@aperture.test',   '13800000002'),
    (3, 'admin', '$2b$10$oifAcKWer1ZVyh3lBBDMvu4YMwJ/B0Ka1PalnfDr8ZY14Sht7qJru', '光圈集管理员', 'ADMIN', 'ENABLED', 'admin@aperture.test', NULL),
    (4, 'frozen','$2b$10$oifAcKWer1ZVyh3lBBDMvu4YMwJ/B0Ka1PalnfDr8ZY14Sht7qJru', '禁用教学账号', 'CUSTOMER', 'DISABLED', 'frozen@aperture.test', NULL);

-- 2. 四个一级分类。
INSERT INTO category (id, code, parent_id, name, sort_order) VALUES
    (1, 'CAME',    NULL, '相机机身',   10),
    (2, 'LENS',    NULL, '镜头',       20),
    (3, 'SUPPORT', NULL, '支撑与收纳', 30),
    (4, 'LIGHT',   NULL, '灯光与存储', 40);

-- 3. 每个一级下三个二级分类。
INSERT INTO category (id, code, parent_id, name, sort_order) VALUES
    (101, 'MIRRORLESS',  1, '微单相机',   10),
    (102, 'DSLR',        1, '单反相机',   20),
    (103, 'RANGEFINDER', 1, '旁轴与便携', 30),
    (201, 'PRIME', 2, '定焦镜头',   10),
    (202, 'ZOOM',  2, '变焦镜头',   20),
    (203, 'CINE',  2, '电影镜头',   30),
    (301, 'TRIPOD', 3, '三脚架',     10),
    (302, 'BAG',    3, '摄影包',     20),
    (303, 'HEAD',   3, '云台与稳定器', 30),
    (401, 'FILL',  4, '补光灯',      10),
    (402, 'CARD',  4, '存储卡',      20),
    (403, 'POWER', 4, '电池与电源',  30);

-- 4. 19 个器材商品：覆盖上架/下架、有库存/售罄、低库存、参数完整/缺项。
INSERT INTO product
    (id, sku, category_id, name, summary, description, cover_image, price, stock, status, sort_order,
     brand, mount, focal_length, max_aperture, sensor_format, weight_g, warranty_months, version)
VALUES
    (1, 'SONY-A7M4', 101, '索尼 A7M4 全画幅微单',
     '3300 万像素全画幅，支持 4K 60p，适合人像与视频双修。',
     '索尼 A7M4 是 Alpha 系列的全画幅微单，搭载 3300 万像素背照式 CMOS 与 BIONZ XR 影像处理器。本商品仅用于课程教学演示，价格与库存不代表真实行情。',
     'images/products/SONY-A7M4/1.jpg', 15999.00, 8, 'ON_SALE', 10,
     '索尼', 'SONY_E', NULL, NULL, 'FULL_FRAME', 658, 24, 0),
    (2, 'CANON-R6M2', 101, '佳能 EOS R6 Mark II 微单',
     '2420 万像素，40 张/秒连拍，动物与人物眼部对焦。',
     '佳能 EOS R6 Mark II 面向进阶摄影爱好者，支持 6K 超采样 4K 视频。教学演示商品，不表示真实售价。',
     'images/products/CANON-R6M2/1.jpg', 13799.00, 6, 'ON_SALE', 20,
     '佳能', 'CANON_RF', NULL, NULL, 'FULL_FRAME', 670, 24, 0),
    (3, 'NIKON-D850', 102, '尼康 D850 单反机身',
     '4575 万像素全画幅单反，低感画质优秀，库存紧张。',
     '尼康 D850 是经典高像素单反，适合风光与棚拍。当前库存较低，可用于库存预警与库存不足场景演示。',
     'images/products/NIKON-D850/1.jpg', 11800.00, 3, 'ON_SALE', 30,
     '尼康', 'NIKON_F', NULL, NULL, 'FULL_FRAME', 1005, 24, 0),
    (4, 'FUJI-X100VI', 103, '富士 X100VI 便携相机',
     '4020 万像素 APS-C 固定镜头相机，胶片模拟直出。',
     '富士 X100VI 采用 23mm 固定镜头与光电混合取景器。当前零库存，用于售罄状态与不可加购演示。',
     'images/products/FUJI-X100VI/1.jpg', 9999.00, 0, 'ON_SALE', 40,
     '富士', 'OTHER', '23mm', 'f/2', 'APS_C', 521, 12, 0),
    (5, 'SONY-50F18', 201, '索尼 FE 50mm F1.8 定焦镜头',
     '轻量人像定焦，F1.8 大光圈，入门首选。',
     '索尼 FE 50mm F1.8 是 E 卡口全画幅定焦镜头，重量仅 186g，适合日常挂机与人像拍摄。',
     'images/products/SONY-50F18/1.jpg', 1699.00, 30, 'ON_SALE', 50,
     '索尼', 'SONY_E', '50mm', 'f/1.8', NULL, 186, 12, 0),
    (6, 'CANON-RF85F2', 201, '佳能 RF 85mm F2 MACRO 镜头',
     '中长焦人像镜头，兼顾 1:2 微距。',
     '佳能 RF 85mm F2 MACRO IS STM 适合人像与静物特写，支持 5 级防抖。',
     'images/products/CANON-RF85F2/1.jpg', 3999.00, 12, 'ON_SALE', 60,
     '佳能', 'CANON_RF', '85mm', 'f/2', NULL, 700, 12, 0),
    (7, 'SONY-2470GM2', 202, '索尼 FE 24-70mm F2.8 GM II',
     '二代 G 大师标准变焦，轻量化设计。',
     '索尼 FE 24-70mm F2.8 GM II 覆盖常用焦段，适合婚礼、活动与旅行拍摄。',
     'images/products/SONY-2470GM2/1.jpg', 15999.00, 5, 'ON_SALE', 70,
     '索尼', 'SONY_E', '24-70mm', 'f/2.8', NULL, 695, 12, 0),
    (8, 'NIKON-Z24120', 202, '尼康 Z 24-120mm f/4 S',
     '一镜走天下的 Z 卡口标准变焦，仅剩 1 件。',
     '尼康 Z 24-120mm f/4 S 覆盖广角到中长焦，适合旅行与风光。库存仅 1 件，可用于库存不足演示。',
     'images/products/NIKON-Z24120/1.jpg', 7499.00, 1, 'ON_SALE', 80,
     '尼康', 'NIKON_Z', '24-120mm', 'f/4', NULL, 630, 12, 0),
    (9, 'SIGMA-1835T2', 203, '适马 18-35mm T2 电影镜头',
     '大光圈电影镜头，适合低成本视频创作。',
     '适马 18-35mm T2 电影镜头提供均匀的齿轮环与 T2.0 通光量，适合课程视频拍摄演示。',
     'images/products/SIGMA-1835T2/1.jpg', 8999.00, 2, 'ON_SALE', 90,
     '适马', 'CANON_EF', '18-35mm', 'T2.0', NULL, 810, 12, 0),
    (10, 'MANFROTTO-MT055', 301, '曼富图 MT055 碳纤维三脚架',
     '碳纤维脚管，承重 9kg，适合全画幅系统。',
     '曼富图 MT055 系列碳纤维三脚架，适合风光与长曝光拍摄。',
     'images/products/MANFROTTO-MT055/1.jpg', 3299.00, 6, 'ON_SALE', 100,
     '曼富图', NULL, NULL, NULL, NULL, 2500, 24, 0),
    (11, 'FOTOPRO-X4C', 301, '富图宝 X-4C 碳纤维脚架',
     '轻量旅行脚架，仅 1.1kg；本商品无相册，用于封面回退演示。',
     '富图宝 X-4C 采用碳纤维脚管，收纳长度短，适合旅行携带。无相册数据，详情页应回退到封面图。',
     'images/products/FOTOPRO-X4C/1.jpg', 899.00, 15, 'ON_SALE', 110,
     '富图宝', NULL, NULL, NULL, NULL, 1100, 12, 0),
    (12, 'PEAK-20L', 302, 'Peak Design Everyday 20L 摄影包',
     '模块化隔层，侧开快取，通勤与拍摄兼顾。',
     'Peak Design Everyday Backpack 20L 支持侧开快取与灵活隔层，适合城市扫街。',
     'images/products/PEAK-20L/1.jpg', 1899.00, 10, 'ON_SALE', 120,
     'Peak Design', NULL, NULL, NULL, NULL, 1500, 12, 0),
    (13, 'LOWEPRO-450', 302, '乐摄宝 Flipside 450 双肩包',
     '背面开合防盗设计，可容纳 15 寸笔记本。',
     '乐摄宝 Flipside 450 采用背面开合结构，适合旅行与户外拍摄。',
     'images/products/LOWEPRO-450/1.jpg', 1099.00, 4, 'ON_SALE', 130,
     '乐摄宝', NULL, NULL, NULL, NULL, 1600, 12, 0),
    (14, 'DJI-RS3MINI', 303, '大疆 RS3 Mini 稳定器',
     '2kg 承重三轴稳定器，当前售罄。',
     '大疆 RS3 Mini 适合微单与手机拍摄，支持竖拍切换。当前零库存，用于购物车失效条目演示。',
     'images/products/DJI-RS3MINI/1.jpg', 1799.00, 0, 'ON_SALE', 140,
     '大疆', NULL, NULL, NULL, NULL, 750, 12, 0),
    (15, 'GODOX-SL60W', 401, '神牛 SL60W 常亮补光灯',
     '60W 白光常亮灯，适合直播与静物。',
     '神牛 SL60W 提供 5600K 色温与 60W 功率，支持无线遥控。',
     'images/products/GODOX-SL60W/1.jpg', 899.00, 20, 'ON_SALE', 150,
     '神牛', NULL, NULL, NULL, NULL, 1400, 12, 0),
    (16, 'SONY-SFM128', 402, '索尼 SF-M 128G 存储卡',
     'UHS-II 高速卡，读写 277MB/s。',
     '索尼 SF-M 系列 128GB UHS-II 存储卡，适合 4K 视频与高速连拍。',
     'images/products/SONY-SFM128/1.jpg', 399.00, 50, 'ON_SALE', 160,
     '索尼', NULL, NULL, NULL, NULL, 10, 12, 0),
    (17, 'SANDISK-CFX128', 402, '闪迪 CFexpress Type B 128G',
     '1700MB/s 读取，适合高码率视频。',
     '闪迪 CFexpress Type B 128GB 存储卡，面向高码率视频与高速连拍场景。',
     'images/products/SANDISK-CFX128/1.jpg', 1299.00, 12, 'ON_SALE', 170,
     '闪迪', NULL, NULL, NULL, NULL, 10, 12, 0),
    (18, 'SONY-NPFZ100', 403, '索尼 NP-FZ100 原厂电池',
     '2280mAh 原厂电池，适配 A7 系列。',
     '索尼 NP-FZ100 可充电锂电池，适配 A7M4、A7S3 等机型。',
     'images/products/SONY-NPFZ100/1.jpg', 499.00, 25, 'ON_SALE', 180,
     '索尼', NULL, NULL, NULL, NULL, 85, 12, 0),
    (19, 'CANON-LPE6NH', 403, '佳能 LP-E6NH 原厂电池',
     '下架商品，用于管理端上架练习。',
     '佳能 LP-E6NH 电池，适配 R5、R6 等机型。当前为下架状态，不应出现在用户端列表。',
     'images/products/CANON-LPE6NH/1.jpg', 699.00, 8, 'DRAFT', 190,
     '佳能', NULL, NULL, NULL, NULL, 80, 12, 0);

-- 5. 详情相册：每个商品两张；FOTOPRO-X4C 故意不配相册，用于封面回退验收。
INSERT INTO product_image (product_id, image_path, alt_text, sort_order)
SELECT p.id, CONCAT('images/products/', p.sku, '/', n.i, '.jpg'),
       CONCAT(p.name, ' · 展示图', n.i), n.i * 10
FROM product p
JOIN (SELECT 1 AS i UNION ALL SELECT 2) n
WHERE p.sku <> 'FOTOPRO-X4C'
ORDER BY p.id, n.i;

-- 6. 十张订单：alice、bob 各五张，覆盖全部五种状态。
-- 金额先写临时值，稍后按明细重算；时间以导入时刻为基准向前推。
INSERT INTO sales_order
    (order_no, user_id, status, total_amount, receiver_name, receiver_phone, receiver_address,
     created_at, updated_at, payment_method, payment_no, paid_at, cancelled_at, shipped_at, completed_at)
VALUES
    ('DEMO-202611-AL-01', 1, 'PENDING_PAYMENT', 0.01, '林知夏', '13800000001',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 A（非真实收货地址）',
     TIMESTAMPADD(HOUR, -1, NOW()), TIMESTAMPADD(HOUR, -1, NOW()), NULL, NULL, NULL, NULL, NULL, NULL),
    ('DEMO-202611-AL-02', 1, 'PAID', 0.01, '林知夏', '13800000001',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 A（非真实收货地址）',
     TIMESTAMPADD(HOUR, -25, NOW()), TIMESTAMPADD(HOUR, -25, NOW()), 'MOCK', 'MOCK-DEMO-202611-AL-02',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -25, NOW())), NULL, NULL, NULL),
    ('DEMO-202611-AL-03', 1, 'SHIPPED', 0.01, '林知夏', '13800000001',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 A（非真实收货地址）',
     TIMESTAMPADD(HOUR, -72, NOW()), TIMESTAMPADD(HOUR, -48, NOW()), 'MOCK', 'MOCK-DEMO-202611-AL-03',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -72, NOW())), NULL,
     TIMESTAMPADD(HOUR, 24, TIMESTAMPADD(HOUR, -72, NOW())), NULL),
    ('DEMO-202611-AL-04', 1, 'COMPLETED', 0.01, '林知夏', '13800000001',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 A（非真实收货地址）',
     TIMESTAMPADD(HOUR, -168, NOW()), TIMESTAMPADD(HOUR, -96, NOW()), 'MOCK', 'MOCK-DEMO-202611-AL-04',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -168, NOW())), NULL,
     TIMESTAMPADD(HOUR, 24, TIMESTAMPADD(HOUR, -168, NOW())),
     TIMESTAMPADD(HOUR, 96, TIMESTAMPADD(HOUR, -168, NOW()))),
    ('DEMO-202611-AL-05', 1, 'CANCELLED', 0.01, '林知夏', '13800000001',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 A（非真实收货地址）',
     TIMESTAMPADD(HOUR, -48, NOW()), TIMESTAMPADD(HOUR, -48, NOW()), NULL, NULL, NULL,
     TIMESTAMPADD(MINUTE, 15, TIMESTAMPADD(HOUR, -48, NOW())), NULL, NULL),
    ('DEMO-202611-BO-01', 2, 'PENDING_PAYMENT', 0.01, '陈屿', '13800000002',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 B（非真实收货地址）',
     TIMESTAMPADD(HOUR, -2, NOW()), TIMESTAMPADD(HOUR, -2, NOW()), NULL, NULL, NULL, NULL, NULL, NULL),
    ('DEMO-202611-BO-02', 2, 'PAID', 0.01, '陈屿', '13800000002',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 B（非真实收货地址）',
     TIMESTAMPADD(HOUR, -49, NOW()), TIMESTAMPADD(HOUR, -49, NOW()), 'MOCK', 'MOCK-DEMO-202611-BO-02',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -49, NOW())), NULL, NULL, NULL),
    ('DEMO-202611-BO-03', 2, 'SHIPPED', 0.01, '陈屿', '13800000002',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 B（非真实收货地址）',
     TIMESTAMPADD(HOUR, -96, NOW()), TIMESTAMPADD(HOUR, -72, NOW()), 'MOCK', 'MOCK-DEMO-202611-BO-03',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -96, NOW())), NULL,
     TIMESTAMPADD(HOUR, 24, TIMESTAMPADD(HOUR, -96, NOW())), NULL),
    ('DEMO-202611-BO-04', 2, 'COMPLETED', 0.01, '陈屿', '13800000002',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 B（非真实收货地址）',
     TIMESTAMPADD(HOUR, -192, NOW()), TIMESTAMPADD(HOUR, -120, NOW()), 'MOCK', 'MOCK-DEMO-202611-BO-04',
     TIMESTAMPADD(MINUTE, 5, TIMESTAMPADD(HOUR, -192, NOW())), NULL,
     TIMESTAMPADD(HOUR, 24, TIMESTAMPADD(HOUR, -192, NOW())),
     TIMESTAMPADD(HOUR, 96, TIMESTAMPADD(HOUR, -192, NOW()))),
    ('DEMO-202611-BO-05', 2, 'CANCELLED', 0.01, '陈屿', '13800000002',
     '教学示例地址：湖南省长沙市岳麓区课程实验室 B（非真实收货地址）',
     TIMESTAMPADD(HOUR, -24, NOW()), TIMESTAMPADD(HOUR, -24, NOW()), NULL, NULL, NULL,
     TIMESTAMPADD(MINUTE, 15, TIMESTAMPADD(HOUR, -24, NOW())), NULL, NULL);

-- 7. 订单明细：同一订单两条明细，快照字段由商品表复制，价格按成交价写入。
INSERT INTO sales_order_item
    (order_id, product_id, sku_snapshot, product_name_snapshot, cover_image_snapshot,
     spec_snapshot, unit_price, quantity, line_amount)
SELECT o.id, p.id, p.sku, p.name, p.cover_image,
       NULL, x.unit_price, x.quantity, x.unit_price * x.quantity
FROM (
    SELECT 'DEMO-202611-AL-01' AS order_no, 5 AS product_id, 1699.00 AS unit_price, 1 AS quantity
    UNION ALL SELECT 'DEMO-202611-AL-01', 16, 399.00, 2
    UNION ALL SELECT 'DEMO-202611-AL-02', 1, 15999.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-02', 18, 499.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-03', 7, 15999.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-03', 12, 1899.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-04', 10, 3299.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-04', 15, 899.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-05', 2, 13799.00, 1
    UNION ALL SELECT 'DEMO-202611-AL-05', 6, 3999.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-01', 11, 899.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-01', 18, 499.00, 2
    UNION ALL SELECT 'DEMO-202611-BO-02', 3, 11800.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-03', 6, 3999.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-03', 16, 399.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-04', 8, 7499.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-04', 18, 499.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-05', 9, 8999.00, 1
    UNION ALL SELECT 'DEMO-202611-BO-05', 15, 899.00, 1
) x
JOIN sales_order o ON o.order_no = x.order_no
JOIN product p ON p.id = x.product_id;

-- 8. 规格快照：卡口/画幅/焦段/光圈/重量拼成可读文本，下单后不再随商品变化。
UPDATE sales_order_item i
JOIN product p ON p.id = i.product_id
SET i.spec_snapshot = CONCAT_WS(' · ',
    CASE WHEN p.mount IS NULL THEN p.brand END,
    CASE p.mount
        WHEN 'SONY_E' THEN '索尼 E 卡口'
        WHEN 'CANON_RF' THEN '佳能 RF 卡口'
        WHEN 'CANON_EF' THEN '佳能 EF 卡口'
        WHEN 'NIKON_Z' THEN '尼康 Z 卡口'
        WHEN 'NIKON_F' THEN '尼康 F 卡口'
        WHEN 'L_MOUNT' THEN '徕卡 L 卡口'
        WHEN 'M42' THEN 'M42 卡口'
        WHEN 'OTHER' THEN '固定镜头'
    END,
    CASE p.sensor_format
        WHEN 'FULL_FRAME' THEN '全画幅'
        WHEN 'APS_C' THEN 'APS-C'
        WHEN 'MEDIUM_FORMAT' THEN '中画幅'
    END,
    p.focal_length,
    p.max_aperture,
    CONCAT(p.weight_g, 'g')
);

-- 9. 订单总额由明细重算，保证 total_amount = SUM(line_amount)。
UPDATE sales_order o
JOIN (SELECT order_id, SUM(line_amount) AS amount FROM sales_order_item GROUP BY order_id) t
    ON t.order_id = o.id
SET o.total_amount = t.amount;

-- 10. 非取消订单扣减库存并递增版本；取消订单表示历史上已恢复，净影响为 0。
UPDATE product p
JOIN (
    SELECT i.product_id, SUM(i.quantity) AS qty
    FROM sales_order_item i
    JOIN sales_order o ON o.id = i.order_id
    WHERE o.status <> 'CANCELLED'
    GROUP BY i.product_id
) s ON s.product_id = p.id
SET p.stock = p.stock - s.qty,
    p.version = p.version + 1;

-- 11. 购物车：alice 四条（含一条售罄商品，用于失效条目演示），bob 两条。
INSERT INTO cart_item (user_id, product_id, quantity, version) VALUES
    (1, 5, 2, 0),
    (1, 16, 1, 0),
    (1, 10, 1, 0),
    (1, 14, 1, 0),
    (2, 12, 1, 0),
    (2, 15, 1, 0);

COMMIT;

-- 初始化后自检（结果应分别为 4、16、19、36、10、19、6）。
SELECT 'store_user' AS table_name, COUNT(*) AS cnt FROM store_user
UNION ALL SELECT 'category', COUNT(*) FROM category
UNION ALL SELECT 'product', COUNT(*) FROM product
UNION ALL SELECT 'product_image', COUNT(*) FROM product_image
UNION ALL SELECT 'sales_order', COUNT(*) FROM sales_order
UNION ALL SELECT 'sales_order_item', COUNT(*) FROM sales_order_item
UNION ALL SELECT 'cart_item', COUNT(*) FROM cart_item;
