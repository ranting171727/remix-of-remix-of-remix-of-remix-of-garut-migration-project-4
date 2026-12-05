// Owner request: "Home Service Massage" (Tim Terapis, harga normal, ongkos menyesuaikan) placed high
// on the GGS home page, right after the hero/quick menu, above the Home Service video.
// Prices come from the live women's price list. Runs after patch-jadwal.mjs.
import fs from "node:fs";
import path from "node:path";
const app = process.argv[2];
for (const f of ["ggs-home-massage.tsx", "ggs-home-massage-data.ts"]) fs.copyFileSync(new URL(`./${f}`, import.meta.url), path.join(app, "src", f));
const file = path.join(app, "src/App.tsx");
let s = fs.readFileSync(file, "utf8");
const swap = (a, b) => { if (!s.includes(a)) throw new Error(`patch-home-massage: not found: ${a.slice(0, 60)}`); s = s.replace(a, b); };
swap("import { GgsOrderSheet, openGgsOrder } from './ggs-order-sheet';\n", "import { GgsOrderSheet, openGgsOrder } from './ggs-order-sheet';\nimport { GgsHomeMassage } from './ggs-home-massage';\n");
swap("      <GgsNailArtVideo />\n", "      <GgsHomeMassage />\n\n      <GgsNailArtVideo />\n");
fs.writeFileSync(file, s);
const css = path.join(app, "src/homepage.css");
const marker = "/* GGS home massage (patch-home-massage.mjs) */";
const c = fs.readFileSync(css, "utf8");
if (!c.includes(marker)) fs.writeFileSync(css, c + `
${marker}
.ggs-hm { display: grid; gap: 28px; border-top: 1px solid var(--clearer-line); }
.ggs-hm__head h2 { margin: 0; font: 500 44px/1.06 'Cormorant Garamond', serif; }
.ggs-hm__head h2 em { color: var(--clearer-accent); font-weight: 400; }
.ggs-hm__head .clearer-kicker { margin: 0 0 12px; color: var(--clearer-accent); }
.ggs-hm__facts { display: flex; flex-wrap: wrap; gap: 8px; margin: 18px 0 0; padding: 0; list-style: none; }
.ggs-hm__facts li { border: 1px solid var(--clearer-line); border-radius: 999px; padding: 7px 14px; font-size: 13px; color: var(--clearer-muted); }
.ggs-hm__facts strong { color: var(--clearer-ink); margin-right: 4px; }
.ggs-hm__grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(150px, 1fr)); gap: 10px; }
.ggs-hm__item { display: grid; gap: 6px; min-width: 0; text-align: left; border: 1px solid var(--clearer-line); border-radius: 8px; background: var(--clearer-paper); padding: 16px; cursor: pointer; color: var(--clearer-ink); transition: border-color .2s, transform .2s; }
.ggs-hm__item:hover { border-color: var(--clearer-accent); transform: translateY(-2px); }
.ggs-hm__name { font-weight: 700; font-size: 15px; }
.ggs-hm__price { color: var(--clearer-accent); font-size: 13px; font-weight: 600; }
@media (max-width: 699px) { .ggs-hm__head h2 { font-size: 36px; } .ggs-hm__grid { grid-template-columns: repeat(2, minmax(0, 1fr)); } }
`);
console.log("GGS home massage section");
