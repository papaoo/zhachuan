package com.scaffold.modules.order.mapper;

import com.baomidou.mybatisplus.core.mapper.BaseMapper;
import com.scaffold.modules.order.entity.Order;
import org.apache.ibatis.annotations.Mapper;

/**
 * 订单 Mapper
 *
 * @author Henfon
 */
@Mapper
public interface OrderMapper extends BaseMapper<Order> {
    @org.apache.ibatis.annotations.Insert("INSERT INTO kuri_pickup_day (pickup_date,last_no) VALUES (#{day},0) ON DUPLICATE KEY UPDATE last_no=last_no")
    void lockPickupDay(java.time.LocalDate day);

    @org.apache.ibatis.annotations.Select("SELECT GREATEST(last_no,COALESCE((SELECT MAX(CAST(SUBSTRING(pickup_no,2) AS UNSIGNED)) FROM `order` WHERE pickup_date=#{day}),0)) FROM kuri_pickup_day WHERE pickup_date=#{day} FOR UPDATE")
    long lastPickup(java.time.LocalDate day);

    @org.apache.ibatis.annotations.Update("UPDATE kuri_pickup_day SET last_no=#{number} WHERE pickup_date=#{day}")
    void recordPickup(java.time.LocalDate day, long number);

    @org.apache.ibatis.annotations.Select("SELECT id FROM `order` WHERE id=#{id} FOR UPDATE")
    Long lockOrder(Long id);
}
