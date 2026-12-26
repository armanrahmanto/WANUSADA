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
