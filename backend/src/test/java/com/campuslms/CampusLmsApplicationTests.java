package com.campuslms;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;

@SpringBootTest(properties = {"spring.autoconfigure.exclude="})
@org.springframework.test.context.ActiveProfiles("test")
class CampusLmsApplicationTests {

    @Test
    void contextLoads() {
    }
}
