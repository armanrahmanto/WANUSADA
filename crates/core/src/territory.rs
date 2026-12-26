use crate::identity::new_id;
use sqlx::PgPool;
use uuid::Uuid;

pub struct VillageInput<'a> {
    pub official_code: &'a str,
    pub name: &'a str,
    pub district: &'a str,
    pub regency: &'a str,
    pub province: &'a str,
}

pub async fn create_village(
    pool: &PgPool,
    input: VillageInput<'_>,
    actor: Option<Uuid>,
) -> Result<Uuid, sqlx::Error> {
    let id = new_id();
    sqlx::query("INSERT INTO village_profile (id, official_code, name, district_name, regency_name, province_name, created_by, updated_by) VALUES ($1,$2,$3,$4,$5,$6,$7,$7)")
        .bind(id).bind(input.official_code).bind(input.name).bind(input.district)
        .bind(input.regency).bind(input.province).bind(actor).execute(pool).await?;
    Ok(id)
}

pub struct UnitInput<'a> {
    pub village_id: Uuid,
    pub parent_id: Option<Uuid>,
    pub type_code: &'a str,
    pub code: &'a str,
    pub name: &'a str,
}

pub async fn create_unit(
    pool: &PgPool,
    input: UnitInput<'_>,
    actor: Option<Uuid>,
) -> Result<Uuid, sqlx::Error> {
    let id = new_id();
    let mut tx = pool.begin().await?;
    if let Some(parent) = input.parent_id {
        sqlx::query("SELECT id FROM territorial_units WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE")
            .bind(parent).bind(input.village_id).fetch_one(&mut *tx).await?;
    }
    sqlx::query("INSERT INTO territorial_units (id,village_id,parent_id,type_code,code,name,created_by,updated_by) VALUES ($1,$2,$3,$4,$5,$6,$7,$7)")
        .bind(id).bind(input.village_id).bind(input.parent_id).bind(input.type_code)
        .bind(input.code).bind(input.name).bind(actor).execute(&mut *tx).await?;
    sqlx::query("INSERT INTO territorial_unit_history (id,unit_id,snapshot,recorded_by) SELECT $1,id,to_jsonb(u),$3 FROM territorial_units u WHERE id=$2")
        .bind(new_id()).bind(id).bind(actor).execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(id)
}

pub async fn update_unit(
    pool: &PgPool,
    id: Uuid,
    input: UnitInput<'_>,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM village_profile WHERE id=$1 FOR UPDATE")
        .bind(input.village_id).fetch_one(&mut *tx).await?;
    if let Some(parent) = input.parent_id {
        sqlx::query("SELECT id FROM territorial_units WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE")
            .bind(parent).bind(input.village_id).fetch_one(&mut *tx).await?;
        let cycle: bool = sqlx::query_scalar("WITH RECURSIVE ancestors AS (SELECT id,parent_id FROM territorial_units WHERE id=$1 UNION SELECT u.id,u.parent_id FROM territorial_units u JOIN ancestors a ON u.id=a.parent_id) SELECT EXISTS(SELECT 1 FROM ancestors WHERE id=$2)")
            .bind(parent).bind(id).fetch_one(&mut *tx).await?;
        if cycle {
            return Err(sqlx::Error::Protocol("Territorial hierarchy cycle".into()));
        }
    }
    sqlx::query("UPDATE territorial_units SET parent_id=$1,type_code=$2,code=$3,name=$4,updated_at=now(),updated_by=$5 WHERE id=$6 AND village_id=$7 AND is_active RETURNING id")
        .bind(input.parent_id).bind(input.type_code).bind(input.code).bind(input.name)
        .bind(actor).bind(id).bind(input.village_id).fetch_one(&mut *tx).await?;
    sqlx::query("INSERT INTO territorial_unit_history (id,unit_id,snapshot,recorded_by) SELECT $1,id,to_jsonb(u),$3 FROM territorial_units u WHERE id=$2")
        .bind(new_id()).bind(id).bind(actor).execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(())
}

pub async fn deactivate_unit(
    pool: &PgPool,
    village_id: Uuid,
    id: Uuid,
    actor: Option<Uuid>,
) -> Result<(), sqlx::Error> {
    let mut tx = pool.begin().await?;
    sqlx::query("SELECT id FROM village_profile WHERE id=$1 FOR UPDATE")
        .bind(village_id).fetch_one(&mut *tx).await?;
    sqlx::query("SELECT id FROM territorial_units WHERE id=$1 AND village_id=$2 AND is_active FOR UPDATE")
        .bind(id).bind(village_id).fetch_one(&mut *tx).await?;
    let children: bool = sqlx::query_scalar("SELECT EXISTS(SELECT 1 FROM territorial_units WHERE parent_id=$1 AND is_active)")
        .bind(id).fetch_one(&mut *tx).await?;
    if children {
        return Err(sqlx::Error::Protocol("Active child territories exist".into()));
    }
    sqlx::query("UPDATE territorial_units SET is_active=false,updated_at=now(),updated_by=$2 WHERE id=$1")
        .bind(id).bind(actor).execute(&mut *tx).await?;
    sqlx::query("INSERT INTO territorial_unit_history (id,unit_id,snapshot,recorded_by) SELECT $1,id,to_jsonb(u),$3 FROM territorial_units u WHERE id=$2")
        .bind(new_id()).bind(id).bind(actor).execute(&mut *tx).await?;
    tx.commit().await?;
    Ok(())
}
