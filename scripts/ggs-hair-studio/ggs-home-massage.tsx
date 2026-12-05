import pricelistWanita from './pricelist-wanita.json';
import { useGgsLive } from './ggs-cms-live';
import { openGgsOrder } from './ggs-order-sheet';
import { HOME_MASSAGE, hargaMassage } from './ggs-home-massage-data';

export function GgsHomeMassage() {
  const list = useGgsLive('layanan', { pria: [], wanita: pricelistWanita }).wanita as { title: string; items: string[][] }[];
  return (
    <section className="ggs-hm" aria-labelledby="ggs-hm-title" data-testid="section-home-massage">
      <div className="ggs-hm__head">
        <p className="clearer-kicker">HOME SERVICE</p>
        <h2 id="ggs-hm-title">Massage di <em>rumahmu.</em></h2>
        <ul className="ggs-hm__facts">
          <li><strong>Tim Terapis</strong> GGS datang ke rumah</li>
          <li><strong>Harga normal</strong> sesuai pricelist</li>
          <li><strong>Ongkos</strong> menyesuaikan jarak</li>
        </ul>
      </div>
      <div className="ggs-hm__grid">
        {HOME_MASSAGE.map((s) => {
          const price = hargaMassage(list, s.match);
          return (
            <button key={s.name} type="button" className="ggs-hm__item" data-testid={`button-home-massage-${s.name}`}
              onClick={() => openGgsOrder({ kind: 'home-service', studio: 'wanita', item: `${s.name} (Home Service)`, category: 'Home Service Massage', price: price || undefined, homeService: true } as Parameters<typeof openGgsOrder>[0])}>
              <span className="ggs-hm__name">{s.name}</span>
              <span className="ggs-hm__price">{price ? `Rp ${price}` : 'Tanya admin'}</span>
            </button>
          );
        })}
      </div>
    </section>
  );
}
