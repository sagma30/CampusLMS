package com.campuslms.service;

import com.campuslms.dto.student.StudentProfileResponse;
import com.campuslms.entity.StudentProfile;
import com.campuslms.repository.StudentProfileRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.NoSuchElementException;

@Service
public class StudentProfileService {

    private final StudentProfileRepository studentProfileRepository;

    public StudentProfileService(StudentProfileRepository studentProfileRepository) {
        this.studentProfileRepository = studentProfileRepository;
    }

    @Transactional(readOnly = true)
    public StudentProfileResponse getProfileByUserId(Long userId) {
        if (userId == null) {
            throw new IllegalArgumentException("User ID must not be null");
        }

        StudentProfile profile = studentProfileRepository.findByUserIdWithDetails(userId)
                .or(() -> studentProfileRepository.findByUserId(userId))
                .orElseThrow(() -> new NoSuchElementException("Student profile not found for user ID: " + userId));

        return StudentProfileResponse.fromEntity(profile);
    }
}
