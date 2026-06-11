package com.wuxi.app_backend.common;

public final class DbStatus {

    public static final String ORDER_DEPOSIT_PAID = "\u5df2\u4ed8\u5b9a\u91d1";
    public static final String ORDER_COMPLETED = "\u5df2\u5b8c\u6210";
    public static final String ORDER_CANCELLED = "\u5df2\u53d6\u6d88";

    public static final String VEHICLE_IN_STOCK = "\u5728\u5e93";
    public static final String VEHICLE_LOCKED = "\u5df2\u9501\u5b9a";
    public static final String VEHICLE_SOLD = "\u5df2\u552e\u51fa";
    public static final String VEHICLE_IN_TRANSIT = "\u5728\u9014";

    private DbStatus() {
    }
}
