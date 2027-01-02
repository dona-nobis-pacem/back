package com.donanobispacem.backend.common.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import java.util.Map;

/** API 오류 코드와 메시지, 선택적인 필드별 오류를 전달합니다. */
@JsonInclude(JsonInclude.Include.NON_NULL)
public record ApiError(String code, String message, Map<String, String> fields) {

    public ApiError(String code, String message) {
        this(code, message, null);
    }
}
