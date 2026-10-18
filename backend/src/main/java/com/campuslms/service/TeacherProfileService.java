package com.campuslms.service;

import com.campuslms.dto.teacher.TeacherProfileResponse;
import com.campuslms.entity.TeacherProfile;
import com.campuslms.repository.TeacherProfileRepository;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.NoSuchElementException;

@Service
public class TeacherProfileService {

    private final TeacherProfileRepository teacherProfileRepository;

    public TeacherProfileService(TeacherProfileRepository teacherProfileRepository) {
        this.teacherProfileRepository = teacherProfileRepository;
    }

    @Transactional(readOnly = true)
    public TeacherProfileResponse getProfileByUserId(Long userId) {
        if (userId == null) {
            throw new IllegalArgumentException("User ID must not be null");
        }

        TeacherProfile profile = teacherProfileRepository.findByUserIdWithDetails(userId)
                .or(() -> teacherProfileRepository.findByUserId(userId))
                .orElseThrow(() -> new NoSuchElementException("Teacher profile not found for user ID: " + userId));

        return TeacherProfileResponse.fromEntity(profile);
    }
}
