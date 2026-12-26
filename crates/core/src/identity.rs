use uuid::Uuid;

pub fn new_id() -> Uuid {
    Uuid::now_v7()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn generates_distinct_v7_ids() {
        let first = new_id();
        assert_eq!(first.get_version_num(), 7);
        assert_ne!(first, new_id());
    }
}
