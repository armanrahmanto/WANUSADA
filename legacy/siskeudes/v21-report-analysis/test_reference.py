"""Metadata consistency and independent synthetic arithmetic only; no SQL or RAP."""
import csv
import unittest
from collections import Counter
from decimal import Decimal as D
from pathlib import Path

HERE = Path(__file__).resolve().parent


def rows(name):
    with (HERE / name).open(encoding="utf-8", newline="") as f:
        return list(csv.DictReader(f))


def names(rs, key):
    return {s.lower() for r in rs for s in r[key].split(";") if s}


def selisih12(akun, kelompok, awal, pak):
    return pak - awal if akun == "4." or kelompok == "6.1." else awal - pak


def selisih3(akun, kelompok, awal, pak):
    # Separate contributions reflect three independent conditions in this event.
    return sum((delta for active, delta in (
        (akun == "4." or kelompok == "6.1.", pak - awal),
        (akun == "5.", awal - pak),
        (kelompok == "6.2.", pak - awal),
    ) if active), D(0))


def net_bank(debet, kredit, bunga, admin, pajak):
    return debet + bunga - kredit - admin - pajak


class Metadata(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.r = rows("rtm-inventory.csv")
        cls.x = rows("xlsx-inventory.csv")

    def test_templates(self):
        self.assertEqual(len(self.r), 129)
        self.assertEqual(len({(r["category"], r["template"]) for r in self.r}), 129)
        self.assertEqual(Counter(r["category"] for r in self.r),
                         {"Pelaporan": 51, "Penatausahaan": 35, "Anggaran": 30,
                          "Parameter": 8, "Perencanaan": 5})
        self.assertTrue(all("dbReport" in r["data_pipeline_names"].split(";") for r in self.r))

    def test_rap_counts(self):
        self.assertEqual(sum(int(r["rap_sources"]) > 0 for r in self.r), 117)
        for r in self.r:
            self.assertEqual(int(r["rap_sources"]), sum(int(r[k]) for k in
                ("oncalc", "ongettext", "other_events")))
        self.assertEqual([sum(int(r[k]) for r in self.r) for k in
            ("rap_sources", "oncalc", "ongettext", "other_events")], [1634, 809, 643, 182])

    def test_pemda(self):
        self.assertEqual(sum(int(r["sql_properties"]) for r in self.r), 51)
        self.assertTrue(all(r["sql_properties"] == r["sql_false_predicate"] for r in self.r))
        self.assertEqual(names(self.r, "sql_pemda_fields"), {
            "tahun", "kd_prov", "kd_kab", "nama_pemda", "nama_provinsi",
            "ibukota", "nm_bupati", "jbt_bupati", "logo"})

    def test_field_partition(self):
        with (HERE.parent / "2026-audit/schema/columns.csv").open(encoding="utf-8", newline="") as f:
            physical = {r["column_name"].lower() for r in csv.DictReader(f)}
        all_names = names(self.r, "datafield_names") | names(self.r, "rap_dbreport_field_names")
        match, missing = names(self.r, "name_matches_schema"), names(self.r, "names_not_in_schema")
        self.assertEqual((len(all_names), len(match), len(missing)), (318, 193, 125))
        self.assertEqual(match, all_names & physical)
        self.assertEqual(missing, all_names - physical)

    def test_neraca_output_candidates(self):
        r, = [r for r in self.r if r["template"] == "RptNeraca_Desa.rtm"]
        self.assertTrue({"jmlrealini", "jmlreallalu", "footer"} <= names([r], "datafield_names"))
        self.assertTrue({"tahun", "tglakhir", "nolap"} <= names([r], "rap_dbreport_field_names"))

    def test_xlsx(self):
        self.assertEqual(len(self.x), 9)
        self.assertEqual(sum(int(r["formula_count"]) for r in self.x), 57)
        self.assertTrue(all(int(r["sheet_count"]) == 3 for r in self.x))


class SyntheticArithmetic(unittest.TestCase):
    def test_running_cash(self):
        self.assertEqual(D(100) + D(40) - D(10), D(130))

    def test_bank_components(self):
        self.assertEqual(D(100) + net_bank(D(40), D(10), D(2), D(1), D("0.5")), D("130.5"))

    def test_cash_bank_split(self):
        records = [(1, D(20), D(3)), (2, D(10), D(4)), (3, D(999), D(0))]
        totals = [sum((d-k for t,d,k in records if t == i), D(0)) for i in (1,2)]
        self.assertEqual(totals, [D(17), D(6)])
        self.assertEqual(sum(totals), D(23))

    def test_budget_diff12(self):
        a, p = D(100), D(120)
        self.assertEqual([selisih12(k,g,a,p) for k,g in
            [("4.","4.1."),("5.","5.1."),("6.","6.1."),("6.","6.2.")]],
            [D(20),D(-20),D(20),D(-20)])

    def test_budget_diff3(self):
        a,p = D(100),D(120)
        self.assertEqual([selisih3(k,g,a,p) for k,g in
            [("4.","4.1."),("5.","5.1."),("6.","6.1."),("6.","6.2."),("1.","1.1.")]],
            [D(20),D(-20),D(20),D(20),D(0)])
        # Deliberately inconsistent grouping tests overlap, not real data.
        self.assertEqual(selisih3("4.","6.2.",a,p),D(40))

    def test_remaining_budget(self):
        self.assertEqual(sum((D(a)-D(b) for a,b in [(100,40),(60,70)])),D(50))


if __name__ == "__main__":
    unittest.main()
