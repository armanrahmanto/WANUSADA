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
