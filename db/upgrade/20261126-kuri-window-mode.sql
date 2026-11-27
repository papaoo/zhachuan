SET NAMES utf8mb4;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='order' AND column_name='fulfillment_mode'), 'DO 0', 'ALTER TABLE `order` ADD COLUMN fulfillment_mode VARCHAR(32) DEFAULT ''WINDOW_PICKUP''');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='order' AND column_name='pickup_no'), 'DO 0', 'ALTER TABLE `order` ADD COLUMN pickup_no VARCHAR(16)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='order' AND column_name='pickup_date'), 'DO 0', 'ALTER TABLE `order` ADD COLUMN pickup_date DATE');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='order' AND column_name='progress_status'), 'DO 0', 'ALTER TABLE `order` ADD COLUMN progress_status VARCHAR(32) DEFAULT ''PENDING_ACCEPT''');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='order' AND column_name='flavor_snapshot'), 'DO 0', 'ALTER TABLE `order` ADD COLUMN flavor_snapshot TEXT');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish_category' AND column_name='name_en'), 'DO 0', 'ALTER TABLE `dish_category` ADD COLUMN name_en VARCHAR(100)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish' AND column_name='name_en'), 'DO 0', 'ALTER TABLE `dish` ADD COLUMN name_en VARCHAR(150)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish' AND column_name='description_en'), 'DO 0', 'ALTER TABLE `dish` ADD COLUMN description_en VARCHAR(500)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish' AND column_name='unit_label'), 'DO 0', 'ALTER TABLE `dish` ADD COLUMN unit_label VARCHAR(16)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish' AND column_name='unit_label_en'), 'DO 0', 'ALTER TABLE `dish` ADD COLUMN unit_label_en VARCHAR(20)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @ddl = IF(EXISTS(SELECT 1 FROM information_schema.columns WHERE table_schema=DATABASE() AND table_name='dish' AND column_name='is_signature'), 'DO 0', 'ALTER TABLE `dish` ADD COLUMN is_signature TINYINT NOT NULL DEFAULT 0');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
CREATE TABLE IF NOT EXISTS kuri_pickup_day (pickup_date DATE PRIMARY KEY, last_no BIGINT NOT NULL) ENGINE=InnoDB;
SET @ddl=IF(EXISTS(SELECT 1 FROM information_schema.statistics WHERE table_schema=DATABASE() AND table_name='order' AND index_name='uk_kuri_pickup'), 'DO 0','ALTER TABLE `order` ADD UNIQUE KEY uk_kuri_pickup (pickup_date,pickup_no)');
PREPARE stmt FROM @ddl; EXECUTE stmt; DEALLOCATE PREPARE stmt;
START TRANSACTION;
UPDATE `order` SET fulfillment_mode=IF(order_type=1,'DELIVERY','DINE_IN'), progress_status=NULL WHERE pickup_no IS NULL;
UPDATE dish SET status=0,deleted=1 WHERE id NOT BETWEEN 926001 AND 926033;
UPDATE dish_category SET status=0,deleted=1 WHERE id NOT BETWEEN 925001 AND 925006;
INSERT INTO dish_category (id,name,name_en,sort,status,deleted,spec_template) VALUES
(925001, '招牌狠货', 'Signature', 1, 1, 0, 0),
(925002, '肉香串串', 'Meat Skewers', 2, 1, 0, 0),
(925003, '灵魂素串', 'Crispy Veggies', 3, 1, 0, 0),
(925004, '丸肠豆品', 'Tofu & Classics', 4, 1, 0, 0),
(925005, '碳水主食', 'Carbs & Wraps', 5, 1, 0, 0),
(925006, '冰饮解腻', 'Chilled Drinks', 6, 1, 0, 0)
ON DUPLICATE KEY UPDATE name=VALUES(name), name_en=VALUES(name_en), sort=VALUES(sort), status=VALUES(status), deleted=VALUES(deleted), spec_template=VALUES(spec_template);
INSERT INTO dish (id,category_id,name,name_en,price,description,description_en,image,thumbnail,unit_label,unit_label_en,is_signature,status,deleted) VALUES
(926001, 925001, '东北炸鸡架', 'Harbin Fried Chicken Frame', 18, '啃开焦边，卤香藏在骨缝里', 'Crisp edges give way to soy-braised meat on the bone.', '/kuri/skus/sku-01-jijia.webp', '/kuri/skus/sku-01-jijia.webp', '份', 'portion', 1, 1, 0),
(926002, 925001, '酥脆炸冷面', 'Crispy Fried Cold Noodles', 10, '冷面片起泡，刷上酸甜酱', 'Blistered noodle sheets finished with tangy sweet sauce.', '/kuri/skus/sku-02-lengmian.webp', '/kuri/skus/sku-02-lengmian.webp', '份', 'portion', 1, 1, 0),
(926003, 925001, '东北炸实蛋', 'Fried Northeastern Egg Loaf', 5, '弹韧实蛋切厚片，边缘焦脆', 'Thick slices of springy egg loaf with crisp edges.', '/kuri/skus/sku-03-shidan.webp', '/kuri/skus/sku-03-shidan.webp', '串', 'skewer', 1, 1, 0),
(926004, 925002, '香酥里脊', 'Crispy Pork Tenderloin', 8, '薄衣锁住里脊肉汁', 'A thin crust seals in the tender pork juices.', '/kuri/skus/sku-04-liji.webp', '/kuri/skus/sku-04-liji.webp', '串', 'skewer', 0, 1, 0),
(926005, 925003, '手撕平菇', 'Torn Oyster Mushrooms', 6, '菇边炸出轻脆薄片', 'Hand-torn mushroom frills fry to a delicate crunch.', '/kuri/skus/sku-05-pinggu.webp', '/kuri/skus/sku-05-pinggu.webp', '串', 'skewer', 0, 1, 0),
(926006, 925002, '东北小肉串（5串）', 'Mini Pork Skewers (5 pcs)', 12, '肥瘦相间，一把五串', 'Five bite-size skewers with alternating lean and fatty pork.', '/kuri/skus/sku-06-xiaorouchuan.webp', '/kuri/skus/sku-06-xiaorouchuan.webp', '把', 'bundle', 0, 1, 0),
(926007, 925002, '焦香鸡皮', 'Crisp Chicken Skin', 5, '薄皮炸透，轻轻一碰就碎', 'Thin chicken skin fried until shatteringly crisp.', '/kuri/skus/sku-07-jipi.webp', '/kuri/skus/sku-07-jipi.webp', '串', 'skewer', 0, 1, 0),
(926008, 925002, '香脆鸡软骨', 'Crunchy Chicken Cartilage', 7, '软骨咯吱，带一点嫩肉', 'Crunchy cartilage with little bites of chicken.', '/kuri/skus/sku-08-cuigu.webp', '/kuri/skus/sku-08-cuigu.webp', '串', 'skewer', 0, 1, 0),
(926009, 925002, '卤香鸡心', 'Braised Chicken Hearts', 6, '卤水入味，紧实弹牙', 'Soy-braised hearts with a firm bite.', '/kuri/skus/sku-09-jixin.webp', '/kuri/skus/sku-09-jixin.webp', '串', 'skewer', 0, 1, 0),
(926010, 925002, '金丝鸡柳', 'Golden Chicken Strips', 7, '细长鸡柳裹上金黄脆衣', 'Tender chicken strips in a golden coating.', '/kuri/skus/sku-10-jiliu.webp', '/kuri/skus/sku-10-jiliu.webp', '串', 'skewer', 0, 1, 0),
(926011, 925004, '开花烤肠', 'Flower-Cut Sausage', 6, '刀花翻开，外焦内多汁', 'Scored sausage opens into crisp petals.', '/kuri/skus/sku-11-kaochang.webp', '/kuri/skus/sku-11-kaochang.webp', '串', 'skewer', 0, 1, 0),
(926012, 925003, '酥炸大头菜', 'Crisp Cabbage', 3, '叶脆梗甜，挂得住酱', 'Crisp leaves and sweet stems catch the sauce.', '/kuri/skus/sku-12-datoucai.webp', '/kuri/skus/sku-12-datoucai.webp', '串', 'skewer', 0, 1, 0),
(926013, 925003, '薄切土豆片', 'Thin Potato Slices', 3, '薄切土豆环边焦香', 'Thin potato rounds with golden edges.', '/kuri/skus/sku-13-tudoupian.webp', '/kuri/skus/sku-13-tudoupian.webp', '串', 'skewer', 0, 1, 0),
(926014, 925004, '东北干豆腐', 'Northeastern Tofu Sheets', 4, '层层豆皮吸满酱香', 'Folded tofu sheets soak up the sauce.', '/kuri/skus/sku-14-gandoufu.webp', '/kuri/skus/sku-14-gandoufu.webp', '串', 'skewer', 0, 1, 0),
(926015, 925003, '厚切海带', 'Thick Kelp Skewer', 4, '厚海带柔韧带鲜', 'Thick ribbons of kelp with a savory bite.', '/kuri/skus/sku-15-haidai.webp', '/kuri/skus/sku-15-haidai.webp', '串', 'skewer', 0, 1, 0),
(926016, 925003, '干香四季豆', 'Blistered Green Beans', 5, '熟透豆角带着皱皮豆香', 'Tender green beans with fragrant blistered skins.', '/kuri/skus/sku-16-sijidou.webp', '/kuri/skus/sku-16-sijidou.webp', '串', 'skewer', 0, 1, 0),
(926017, 925003, '炸茄盒', 'Stuffed Eggplant Fritters', 7, '外皮薄脆，茄肉绵软', 'A crisp shell wraps soft eggplant.', '/kuri/skus/sku-17-qiehe.webp', '/kuri/skus/sku-17-qiehe.webp', '串', 'skewer', 0, 1, 0),
(926018, 925003, '一口金针菇', 'Crispy Enoki Bunches', 5, '细菇炸成一簇酥边', 'Fine enoki stems fry into crunchy clusters.', '/kuri/skus/sku-18-jinzhengu.webp', '/kuri/skus/sku-18-jinzhengu.webp', '串', 'skewer', 0, 1, 0),
(926019, 925003, '虎皮尖椒', 'Blistered Green Pepper', 4, '椒皮起皱，微辣回甜', 'Blistered pepper with mild heat and a sweet finish.', '/kuri/skus/sku-19-jianjiao.webp', '/kuri/skus/sku-19-jianjiao.webp', '串', 'skewer', 0, 1, 0),
(926020, 925004, '孜然面筋', 'Cumin Wheat Gluten', 5, '筋道螺纹卷住孜然', 'Chewy spirals catch toasted cumin.', '/kuri/skus/sku-20-mianjin.webp', '/kuri/skus/sku-20-mianjin.webp', '串', 'skewer', 0, 1, 0),
(926021, 925005, '软糯年糕', 'Sticky Rice Cakes', 5, '外壳微脆，内里软糯', 'A light crust around chewy rice cake.', '/kuri/skus/sku-21-niangao.webp', '/kuri/skus/sku-21-niangao.webp', '串', 'skewer', 0, 1, 0),
(926022, 925004, '黄金鱼豆腐', 'Golden Fish Tofu', 5, '鱼糜豆腐煎炸出金边', 'Springy fish cake cubes with golden edges.', '/kuri/skus/sku-22-yudoufu.webp', '/kuri/skus/sku-22-yudoufu.webp', '串', 'skewer', 0, 1, 0),
(926023, 925004, '鲜香蟹柳', 'Crab-Style Surimi', 5, '轻咬散开，丝丝鲜甜', 'Sweet layers of surimi pull apart easily.', '/kuri/skus/sku-23-xieliu.webp', '/kuri/skus/sku-23-xieliu.webp', '串', 'skewer', 0, 1, 0),
(926024, 925004, '卤鹌鹑蛋', 'Braised Quail Eggs', 5, '一串小蛋，卤香透芯', 'Bite-size quail eggs steeped in spiced broth.', '/kuri/skus/sku-24-anchundan.webp', '/kuri/skus/sku-24-anchundan.webp', '串', 'skewer', 0, 1, 0),
(926025, 925005, '黄金馒头片', 'Golden Mantou Slices', 4, '麦香馒头炸出脆边', 'Steamed wheat bun slices fried crisp.', '/kuri/skus/sku-25-mantoupian.webp', '/kuri/skus/sku-25-mantoupian.webp', '串', 'skewer', 0, 1, 0),
(926026, 925005, '香酥面包片', 'Crispy Bread Slices', 4, '松软面包裹一层酥壳', 'Soft bread with a crisp outer crust.', '/kuri/skus/sku-26-mianbaopian.webp', '/kuri/skus/sku-26-mianbaopian.webp', '串', 'skewer', 0, 1, 0),
(926027, 925005, '东北冷面卷', 'Northeastern Noodle Roll', 9, '冷面卷起煎香再刷酱', 'A rolled noodle sheet brushed with savory sauce.', '/kuri/skus/sku-27-lengmianjuan.webp', '/kuri/skus/sku-27-lengmianjuan.webp', '串', 'skewer', 0, 1, 0),
(926028, 925006, '大白梨汽水', 'Pear Soda', 6, '清甜梨香，气泡细密', 'Sweet pear soda with a fine fizz.', '/kuri/skus/sku-28-dabaili.webp', '/kuri/skus/sku-28-dabaili.webp', '瓶', 'bottle', 0, 1, 0),
(926029, 925006, '老式橘子汽水', 'Old-School Orange Soda', 6, '橘香酸甜，冰镇爽口', 'Chilled citrus soda with a tart finish.', '/kuri/skus/sku-29-orange-soda.webp', '/kuri/skus/sku-29-orange-soda.webp', '瓶', 'bottle', 0, 1, 0),
(926030, 925006, '冰镇酸梅汤', 'Chilled Sour Plum Drink', 7, '乌梅酸香，收口清爽', 'Smoky sour plum with a refreshing finish.', '/kuri/skus/sku-30-suanmeitang.webp', '/kuri/skus/sku-30-suanmeitang.webp', '瓶', 'bottle', 0, 1, 0),
(926031, 925001, '卤炸鸡叉骨', 'Braised Fried Chicken Wishbones', 12, '带肉叉骨先卤后炸', 'Meaty wishbones braised before frying.', '/kuri/skus/sku-31-jichagu.webp', '/kuri/skus/sku-31-jichagu.webp', '份', 'portion', 1, 1, 0),
(926032, 925004, '东北炸臭豆腐', 'Fried Fermented Tofu', 6, '外壳焦酥，豆香浓厚', 'Crisp fermented tofu with a rich savory center.', '/kuri/skus/sku-32-choudoufu.webp', '/kuri/skus/sku-32-choudoufu.webp', '串', 'skewer', 0, 1, 0),
(926033, 925005, '脆皮炸香蕉', 'Crispy Fried Banana', 6, '薄壳包住温热软甜的蕉肉', 'Warm sweet banana inside a delicate crust.', '/kuri/skus/sku-33-xiangjiao.webp', '/kuri/skus/sku-33-xiangjiao.webp', '串', 'skewer', 0, 1, 0)
ON DUPLICATE KEY UPDATE category_id=VALUES(category_id), name=VALUES(name), name_en=VALUES(name_en), price=VALUES(price), description=VALUES(description), description_en=VALUES(description_en), image=VALUES(image), thumbnail=VALUES(thumbnail), unit_label=VALUES(unit_label), unit_label_en=VALUES(unit_label_en), is_signature=VALUES(is_signature), status=VALUES(status), deleted=VALUES(deleted);
UPDATE home_banner SET title='库里卤炸串', subtitle='KURI SKEWERS', image_url='/kuri/ui/ui-pickup-hero.webp', action_type=0,target_path=NULL WHERE deleted=0;
UPDATE sys_config SET config_value='库里卤炸串 · 门店工作台' WHERE config_key='sys.name';
COMMIT;
