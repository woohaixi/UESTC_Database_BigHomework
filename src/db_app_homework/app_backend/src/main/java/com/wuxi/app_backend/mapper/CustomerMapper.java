package com.wuxi.app_backend.mapper;

import com.wuxi.app_backend.dto.IntentionCreateRequest;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Options;
import org.apache.ibatis.annotations.Select;

import java.util.Map;

@Mapper
public interface CustomerMapper {

    @Select("""
            SELECT
                customer_id AS customerId,
                customer_name AS customerName,
                phone,
                gender,
                id_card AS idCard,
                home_address AS homeAddress,
                customer_source AS customerSource
            FROM Customer
            WHERE phone = #{phone}
            LIMIT 1
            """)
    Map<String, Object> findByPhone(String phone);

    @Insert("""
            INSERT INTO Customer (
                customer_name,
                gender,
                phone,
                id_card,
                home_address,
                first_visit_date,
                customer_source
            ) VALUES (
                #{customerName},
                #{gender},
                #{phone},
                #{idCard},
                #{homeAddress},
                #{firstVisitDate},
                #{customerSource}
            )
            """)
    @Options(useGeneratedKeys = true, keyProperty = "customerId", keyColumn = "customer_id")
    int insertCustomer(IntentionCreateRequest request);
}
