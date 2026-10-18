package com.campuslms.repository;

import com.campuslms.entity.LoginIdentifier;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface LoginIdentifierRepository extends JpaRepository<LoginIdentifier, Long> {

    @Query("SELECT li FROM LoginIdentifier li JOIN FETCH li.user u JOIN FETCH u.role WHERE LOWER(li.identifierValue) = LOWER(:identifierValue)")
    Optional<LoginIdentifier> findByIdentifierValueIgnoreCaseWithUserAndRole(@Param("identifierValue") String identifierValue);

    boolean existsByIdentifierValueIgnoreCase(String identifierValue);

    @org.springframework.data.jpa.repository.Modifying
    @Query("DELETE FROM LoginIdentifier li WHERE li.user.id = :userId")
    void deleteByUserId(@Param("userId") Long userId);
}
