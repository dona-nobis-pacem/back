package com.donanobispacem.backend.common;

import com.donanobispacem.backend.common.response.ApiResponse;
import java.util.Map;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

/** 애플리케이션의 HTTP 응답 여부를 확인합니다. DB 상태는 검사하지 않습니다. */
@RestController
public class HealthController {

    @GetMapping("/api/v1/health")
    public ApiResponse<Map<String, String>> health() {
        return ApiResponse.success(Map.of("status", "UP"));
    }
}
