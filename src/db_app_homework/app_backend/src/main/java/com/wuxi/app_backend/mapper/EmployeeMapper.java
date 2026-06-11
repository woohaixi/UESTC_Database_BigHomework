package com.wuxi.app_backend.mapper;

import com.wuxi.app_backend.vo.EmployeeLoginVO;
import org.apache.ibatis.annotations.Mapper;
import org.apache.ibatis.annotations.Param;
import org.apache.ibatis.annotations.Select;

@Mapper
public interface EmployeeMapper {

    @Select("""
            SELECT
                employee_id,
                employee_name,
                role_name
            FROM Employee
            WHERE employee_id = #{employeeId}
              AND role_name LIKE '销售%'
            LIMIT 1
            """)
    EmployeeLoginVO findSalesAdvisorById(Integer employeeId);

    @Select("""
            SELECT
                employee_id,
                employee_name,
                role_name
            FROM Employee
            WHERE username = #{username}
              AND password = #{password}
              AND role_name LIKE '销售%'
            LIMIT 1
            """)
    EmployeeLoginVO findSalesAdvisorByUsernameAndPassword(@Param("username") String username, @Param("password") String password);
}
