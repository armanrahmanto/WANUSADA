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
        sqlx::query("SELECT id FROM organizations WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE")
            .bind(parent).bind(input.village_id).fetch_one(&mut *tx).await?;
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
