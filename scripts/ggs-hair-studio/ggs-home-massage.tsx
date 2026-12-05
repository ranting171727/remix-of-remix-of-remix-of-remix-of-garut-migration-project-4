import pricelistWanita from './pricelist-wanita.json';
import { useGgsLive } from './ggs-cms-live';
import { openGgsOrder } from './ggs-order-sheet';
import { HOME_MASSAGE, hargaMassage } from './ggs-home-massage-data';

const DESC: Record<string, string> = {
  Massage: 'Pijat seluruh badan, 60 menit',
  Reflexy: 'Pijat refleksi titik kaki',
  'Totok Wajah': 'Totok wajah + masker',
  'Scrub masker': 'Lulur scrub + masker badan',
  Lulur: 'Lulur scrub badan',
  Kerok: 'Kerokan tradisional',
  Bekam: 'Bekam full body',
};

export function GgsHomeMassage() {
  const list = useGgsLive('layanan', { pria: [], wanita: pricelistWanita }).wanita as { title: string; items: string[][] }[];
  const pesan = (item?: string, price?: string) => openGgsOrder({ kind: 'home-service', studio: 'wanita', item: item ? `${item} (Home Service)` : undefined, category: 'Home Service Massage', price: price || undefined, homeService: true } as Parameters<typeof openGgsOrder>[0]);
  return (
    <section className="ggs-hm" aria-labelledby="ggs-hm-title" data-testid="section-home-massage">
      <div className="ggs-hm__visual">
        <img src="/ggs-hair-studio/women-massage-service.jpg" alt="Terapis GGS memijat pelanggan di rumah" loading="lazy" width="800" height="1000" />
        <div className="ggs-hm__overlay">
          <p className="ggs-hm__kicker">HOME SERVICE · MASSAGE</p>
          <h2 id="ggs-hm-title">Rileks tanpa<br /><em>keluar rumah.</em></h2>
          <p className="ggs-hm__lead">Tim Terapis GGS datang ke rumahmu dengan perlengkapan lengkap.</p>
          <button type="button" className="ggs-hm__cta" onClick={() => pesan()} data-testid="button-home-massage-cta">Panggil Terapis <span aria-hidden="true">→</span></button>
        </div>
      </div>
      <div className="ggs-hm__body">
        <ul className="ggs-hm__facts">
          <li><span aria-hidden="true">✦</span><div><strong>Tim Terapis</strong><small>Terlatih & ramah</small></div></li>
          <li><span aria-hidden="true">✦</span><div><strong>Harga normal</strong><small>Sesuai pricelist</small></div></li>
          <li><span aria-hidden="true">✦</span><div><strong>Ongkos</strong><small>Menyesuaikan jarak</small></div></li>
        </ul>
        <div className="ggs-hm__list">
          {HOME_MASSAGE.map((s, i) => {
            const price = hargaMassage(list, s.match);
            return (
              <button key={s.name} type="button" className="ggs-hm__item" data-testid={`button-home-massage-${s.name}`} onClick={() => pesan(s.name, price)}>
                <span className="ggs-hm__no">{String(i + 1).padStart(2, '0')}</span>
                <span className="ggs-hm__text"><span className="ggs-hm__name">{s.name}</span><span className="ggs-hm__desc">{DESC[s.name]}</span></span>
                <span className="ggs-hm__price">{price ? `Rp ${price}` : 'Tanya admin'}</span>
                <span className="ggs-hm__arrow" aria-hidden="true">→</span>
              </button>
            );
          })}
        </div>
        <p className="ggs-hm__note">Ketuk layanan untuk booking. Ongkos kunjungan dikonfirmasi admin sesuai alamat.</p>
      </div>
    </section>
  );
}
