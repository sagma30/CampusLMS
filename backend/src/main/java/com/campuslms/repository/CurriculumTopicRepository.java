package com.campuslms.repository;

import com.campuslms.entity.CurriculumTopic;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface CurriculumTopicRepository extends JpaRepository<CurriculumTopic, Long> {

    List<CurriculumTopic> findByUnitIdOrderBySequenceOrderAscTopicCodeAsc(Long unitId);

    Optional<CurriculumTopic> findByUnitIdAndTopicCode(Long unitId, String topicCode);

    boolean existsByUnitIdAndTopicCode(Long unitId, String topicCode);

    long countByUnitId(Long unitId);
}
