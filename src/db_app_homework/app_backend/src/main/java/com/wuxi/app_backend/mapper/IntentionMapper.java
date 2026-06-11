package com.wuxi.app_backend.mapper;

import com.wuxi.app_backend.dto.IntentionCreateRequest;
import org.apache.ibatis.annotations.Insert;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Options;

@Mapper
public interface IntentionMapper {

    @Insert("""
            INSERT INTO Intention (
                intention_level,
                budget,
                remark,
                next_contact_time,
                customer_id,
                intention_model_id,
                follow_up_advisor_id
            ) VALUES (
                #{intentionLevel},
                #{budget},
                #{remark},
                #{nextContactTime},
                #{customerId},
                #{intentionModelId},
                #{followUpAdvisorId}
            )
            """)
    @Options(useGeneratedKeys = true, keyProperty = "intentionId", keyColumn = "intention_id")
    int insertIntention(IntentionCreateRequest request);
}
