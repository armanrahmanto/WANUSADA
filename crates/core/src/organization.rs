use crate::identity::new_id;
use sqlx::PgPool;
use uuid::Uuid;

pub struct OrganizationInput<'a> {
    pub village_id: Uuid,
    pub parent_id: Option<Uuid>,
    pub code: &'a str,
    pub name: &'a str,
}

pub async fn create_organization(
    pool: &PgPool,
    input: OrganizationInput<'_>,
    actor: Option<Uuid>,
) -> Result<Uuid, sqlx::Error> {
    let mut tx = pool.begin().await?;
    if let Some(parent) = input.parent_id {
        sqlx::query(
            "SELECT id FROM organizations WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE",
        )
        .bind(parent)
        .bind(input.village_id)
        .fetch_one(&mut *tx)
        .await?;
    }
    let id = new_id();
    sqlx::query("INSERT INTO organizations (id,village_id,parent_id,code,name,created_by,updated_by) VALUES ($1,$2,$3,$4,$5,$6,$6)")
        .bind(id).bind(input.village_id).bind(input.parent_id).bind(input.code).bind(input.name).bind(actor)
        .execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(id)
}

pub async fn create_position(
    pool: &PgPool,
    organization_id: Uuid,
    code: &str,
    name: &str,
    actor: Option<Uuid>,
) -> Result<Uuid, sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM organizations WHERE id=$1 AND is_active FOR UPDATE")
        .bind(organization_id)
        .fetch_one(&mut *tx)
        .await?;
    let id = new_id();
    sqlx::query("INSERT INTO organization_positions (id,organization_id,code,name,created_by,updated_by) VALUES ($1,$2,$3,$4,$5,$5)")
        .bind(id).bind(organization_id).bind(code).bind(name).bind(actor)
        .execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(id)
}

pub async fn update_organization(
    pool: &PgPool,
    id: Uuid,
    input: OrganizationInput<'_>,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM village_profile WHERE id=$1 FOR UPDATE")
        .bind(input.village_id)
        .fetch_one(&mut *tx)
        .await?;
    if let Some(parent) = input.parent_id {
        sqlx::query(
            "SELECT id FROM organizations WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE",
        )
        .bind(parent)
        .bind(input.village_id)
        .fetch_one(&mut *tx)
        .await?;
        let cycle: bool = sqlx::query_scalar("WITH RECURSIVE ancestors AS (SELECT id,parent_id FROM organizations WHERE id=$1 UNION SELECT o.id,o.parent_id FROM organizations o JOIN ancestors a ON o.id=a.parent_id) SELECT EXISTS(SELECT 1 FROM ancestors WHERE id=$2)")
            .bind(parent).bind(id).fetch_one(&mut *tx).await?;
        if cycle {
            return Err(sqlx::Error::Protocol("Organization hierarchy cycle".into()));
        }
    }
    sqlx::query("UPDATE organizations SET parent_id=$3,code=$4,name=$5,updated_at=now(),updated_by=$6 WHERE id=$1 AND village_id=$2 AND is_active RETURNING id")
        .bind(id).bind(input.village_id).bind(input.parent_id).bind(input.code).bind(input.name).bind(actor)
        .fetch_one(&mut *tx).await?;
    tx.commit().await?;
    Ok(())
}

pub async fn update_position(
    pool: &PgPool,
    id: Uuid,
    code: &str,
    name: &str,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    sqlx::query("UPDATE organization_positions SET code=$2,name=$3,updated_at=now(),updated_by=$4 WHERE id=$1 AND is_active RETURNING id")
        .bind(id).bind(code).bind(name).bind(actor).fetch_one(pool).await?;
    Ok(())
}

pub async fn deactivate_organization(
    pool: &PgPool,
    village_id: Uuid,
    id: Uuid,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM village_profile WHERE id=$1 FOR UPDATE")
        .bind(village_id)
        .fetch_one(&mut *tx)
        .await?;
    sqlx::query(
        "SELECT id FROM organizations WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE",
    )
    .bind(id)
    .bind(village_id)
    .fetch_one(&mut *tx)
    .await?;
    let occupied: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM organizations WHERE parent_id=$1 AND is_active) OR EXISTS(SELECT 1 FROM organization_positions WHERE organization_id=$1 AND is_active)")
        .bind(id).fetch_one(&mut *tx).await?;
    if occupied {
        return Err(sqlx::Error::Protocol(
            "Active organization dependents".into(),
        ));
    }
    sqlx::query(
        "UPDATE organizations SET is_active=false,updated_at=now(),updated_by=$2 WHERE id=$1",
    )
    .bind(id)
    .bind(actor)
    .execute(&mut *tx)
    .await?;
    tx.commit().await?;
    Ok(())
}

pub async fn deactivate_position(
    pool: &PgPool,
    id: Uuid,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM organization_positions WHERE id=$1 AND is_active FOR UPDATE")
        .bind(id)
        .fetch_one(&mut *tx)
        .await?;
    let occupied: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM position_assignments WHERE position_id=$1 AND (ends_on IS NULL OR ends_on >= CURRENT_DATE))")
        .bind(id).fetch_one(&mut *tx).await?;
    if occupied {
        return Err(sqlx::Error::Protocol(
            "Active or future assignments exist".into(),
        ));
    }
    sqlx::query("UPDATE organization_positions SET is_active=false,updated_at=now(),updated_by=$2 WHERE id=$1")
        .bind(id).bind(actor).execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(())
}

pub struct AssignmentInput<'a> {
    pub position_id: Uuid,
    pub holder_name: &'a str,
    pub starts_on: &'a str,
    pub ends_on: Option<&'a str>,
    pub appointment_reference: Option<&'a str>,
}

pub async fn appoint(
    pool: &PgPool,
    input: AssignmentInput<'_>,
    actor: Option<Uuid>,
) -> Result<Uuid, sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM organization_positions WHERE id=$1 AND is_active FOR UPDATE")
        .bind(input.position_id)
        .fetch_one(&mut *tx)
        .await?;
    let id = new_id();
    sqlx::query("INSERT INTO position_assignments (id,position_id,holder_name,starts_on,ends_on,appointment_reference,created_by,updated_by) VALUES ($1,$2,$3,$4::text::date,$5::text::date,$6,$7,$7)")
        .bind(id).bind(input.position_id).bind(input.holder_name).bind(input.starts_on).bind(input.ends_on).bind(input.appointment_reference).bind(actor)
        .execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(id)
}

pub async fn terminate_assignment(
    pool: &PgPool,
    id: Uuid,
    ends_on: &str,
    reference: Option<&str>,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    sqlx::query("UPDATE position_assignments SET ends_on=$2::text::date,termination_reference=$3,updated_at=now(),updated_by=$4 WHERE id=$1 AND termination_reference IS NULL AND (ends_on IS NULL OR ends_on >= $2::text::date) RETURNING id")
        .bind(id).bind(ends_on).bind(reference).bind(actor).fetch_one(pool).await?;
    Ok(())
}

#[derive(sqlx::FromRow)]
pub struct OrganizationSummary {
    pub id: Uuid,
    pub parent_id: Option<Uuid>,
    pub code: String,
    pub name: String,
    pub is_active: bool,
}

pub async fn list_organizations(
    pool: &PgPool,
    village_id: Uuid,
    include_inactive: bool,
) -> Result<Vec<OrganizationSummary>, sqlx::Error> {
    sqlx::query_as("SELECT id,parent_id,code,name,is_active FROM organizations WHERE village_id=$1 AND ($2 OR is_active) ORDER BY code,id")
        .bind(village_id).bind(include_inactive).fetch_all(pool).await
}

#[derive(sqlx::FromRow)]
pub struct PositionSummary {
    pub id: Uuid,
    pub code: String,
    pub name: String,
    pub is_active: bool,
}

pub async fn list_positions(
    pool: &PgPool,
    organization_id: Uuid,
    include_inactive: bool,
) -> Result<Vec<PositionSummary>, sqlx::Error> {
    sqlx::query_as("SELECT id,code,name,is_active FROM organization_positions WHERE organization_id=$1 AND ($2 OR is_active) ORDER BY code,id")
        .bind(organization_id).bind(include_inactive).fetch_all(pool).await
}

#[derive(sqlx::FromRow)]
pub struct AssignmentSummary {
    pub id: Uuid,
    pub holder_name: String,
    pub starts_on: String,
    pub ends_on: Option<String>,
    pub appointment_reference: Option<String>,
    pub termination_reference: Option<String>,
}

pub async fn list_assignments(
    pool: &PgPool,
    position_id: Uuid,
    limit: i64,
    offset: i64,
) -> Result<Vec<AssignmentSummary>, sqlx::Error> {
    sqlx::query_as("SELECT id,holder_name,starts_on::text AS starts_on,ends_on::text AS ends_on,appointment_reference,termination_reference FROM position_assignments WHERE position_id=$1 ORDER BY starts_on DESC,id DESC LIMIT $2 OFFSET $3")
        .bind(position_id).bind(limit.clamp(1,100)).bind(offset.max(0)).fetch_all(pool).await
}
