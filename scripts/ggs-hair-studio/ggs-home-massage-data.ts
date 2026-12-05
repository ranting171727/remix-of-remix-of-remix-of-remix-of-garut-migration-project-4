// Home Service Massage on the GGS home page: each offered service points at a pricelist
// row (by name, case-insensitive) so the shown price is the normal price list price.
export const HOME_MASSAGE = [
  { name: 'Massage', match: 'Full body massage 60 menit' },
  { name: 'Reflexy', match: 'Reflexion 60 menit' },
  { name: 'Totok Wajah', match: 'Totok wajah + masker 45 menit' },
  { name: 'Scrub masker', match: 'Lulur + masker' },
  { name: 'Lulur', match: 'Lulur scrub badan' },
  { name: 'Kerok', match: 'Kerok' },
  { name: 'Bekam', match: 'Bekam full body' },
];
type Section = { title: string; items: string[][] };
/** Price label from the (live) women's price list, or '' when the list has no such row. */
export function hargaMassage(list: Section[], match: string) {
  const m = match.toLowerCase();
  for (const s of list) for (const [n, p] of s.items) if (n?.trim().toLowerCase() === m) return p ?? '';
  return '';
}
