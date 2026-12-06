package link.yologram.api.domain.ums.repository

import link.yologram.api.domain.ums.entity.UserEmailVerification
import org.springframework.data.jpa.repository.JpaRepository
import java.util.Optional

interface UserEmailVerificationRepository : JpaRepository<UserEmailVerification, Long> {

    fun findTopByEmailOrderByCreatedAtDesc(email: String): Optional<UserEmailVerification>

    fun deleteAllByEmail(email: String)
}
