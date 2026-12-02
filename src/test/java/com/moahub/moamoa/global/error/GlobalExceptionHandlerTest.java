package com.moahub.moamoa.global.error;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.moahub.moamoa.domain.trip.exception.TripErrorCode;
import jakarta.validation.Valid;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.Positive;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

class GlobalExceptionHandlerTest {

    private MockMvc mockMvc;

    @BeforeEach
    void setUp() {
        mockMvc = MockMvcBuilders
                .standaloneSetup(new TestController())
                .setControllerAdvice(new GlobalExceptionHandler())
                .build();
    }

    @RestController
    static class TestController {

        @GetMapping("/test/business-exception")
        public void throwBusinessException() {
            throw BusinessException.of(TripErrorCode.TRIP_NOT_FOUND);
        }

        @GetMapping("/test/internal-error")
        public void throwInternalError() {
            throw new RuntimeException("unexpected error");
        }

        @PostMapping("/test/validation")
        public ResponseEntity<Void> validate(@Valid @RequestBody TestRequest request) {
            return ResponseEntity.ok().build();
        }

        record TestRequest(
                @NotBlank(message = "제목은 필수입니다.") String title,
                @Positive(message = "예산은 0보다 커야 합니다.") Long budget
        ) {
        }
    }

    @Test
    @DisplayName("BusinessException 발생 시 도메인 ErrorCode에 맞는 응답을 반환한다")
    void handleBusinessException_도메인_ErrorCode_응답_반환() throws Exception {
        mockMvc.perform(get("/test/business-exception"))
                .andExpect(status().isNotFound())
                .andExpect(jsonPath("$.code").value("TRIP_NOT_FOUND"))
                .andExpect(jsonPath("$.message").value("여행을 찾을 수 없습니다."))
                .andExpect(jsonPath("$.httpStatus").value(404));
    }

    @Test
    @DisplayName("Bean Validation 실패 시 fieldErrors와 함께 400 응답을 반환한다")
    void handleValidationException_fieldErrors_포함_400_반환() throws Exception {
        mockMvc.perform(post("/test/validation")
                        .contentType(MediaType.APPLICATION_JSON)
                        .content("{\"title\": \"\", \"budget\": -1}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.code").value("COMMON_INVALID_INPUT"))
                .andExpect(jsonPath("$.fieldErrors").isArray())
                .andExpect(jsonPath("$.fieldErrors.length()").value(2));
    }

    @Test
    @DisplayName("예상하지 못한 예외 발생 시 500 응답을 반환한다")
    void handleException_500_반환() throws Exception {
        mockMvc.perform(get("/test/internal-error"))
                .andExpect(status().isInternalServerError())
                .andExpect(jsonPath("$.code").value("COMMON_INTERNAL_ERROR"))
                .andExpect(jsonPath("$.httpStatus").value(500));
    }
}