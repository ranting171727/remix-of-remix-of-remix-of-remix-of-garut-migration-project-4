import { expect, it } from "vitest";
import { HOME_MASSAGE, hargaMassage } from "../../scripts/ggs-hair-studio/ggs-home-massage-data";
import wanita from "../../scripts/ggs-hair-studio/pricelist-wanita.json";
it("home massage uses the normal pricelist price", () => {
  const p = Object.fromEntries(HOME_MASSAGE.map((s) => [s.name, hargaMassage(wanita as never, s.match)]));
  expect(p).toMatchObject({ Massage: "90.000", Reflexy: "95.000", "Totok Wajah": "65.000", "Scrub masker": "120.000", Lulur: "80.000", Bekam: "140.000", Kerok: "" });
});
