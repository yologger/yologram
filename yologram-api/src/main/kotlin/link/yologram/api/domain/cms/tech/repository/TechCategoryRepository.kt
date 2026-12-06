package link.yologram.api.domain.cms.tech.repository

import link.yologram.api.domain.cms.tech.entity.TechCategory
import org.springframework.data.jpa.repository.JpaRepository

interface TechCategoryRepository : JpaRepository<TechCategory, Long> {
    fun findByIsActiveTrueOrderBySortOrderAsc(): List<TechCategory>

    fun countByIdInAndIsActiveTrue(ids: Collection<Long>): Long
}
