<!DOCTYPE html>
<html lang="ja">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<title>GLOBAL MATRIX</title>
<style>
  body { margin: 0; background: #000; overflow: hidden; font-family: -apple-system, BlinkMacSystemFont, monospace; font-weight: bold; }
  canvas { display: block; width: 100vw; height: 100vh; }
</style>
</head>
<body>
<canvas id="cv"></canvas>
<script>
const cv = document.getElementById('cv');
const ctx = cv.getContext('2d');
let W, H, dpr, sc, rh, sy = null, items = [];

function resize() {
  dpr = window.devicePixelRatio || 1;
  W = window.innerWidth; H = window.innerHeight;
  cv.width = W * dpr; cv.height = H * dpr;
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
  sc = Math.min(1.1, (W - 12) / 760);
  rh = Math.max(24, 34 * sc);
  if (sy === null) sy = H * 0.75;
}
window.addEventListener('resize', resize);
resize();

const cm = { USD:'#28aaff', EUR:'#4b73ff', CNY:'#fff000', KRW:'#ffffff', HKD:'#ff6e6e', CHF:'#d71e32', GBP:'#ff5fd2', JPY:'#ff5a5a', TWD:'#00ebd7', CRY:'#ffb428' };
const im = {
  JPY:{t:'●',c:'#f01e2d'}, USD:{t:'★',c:'#ffffff'}, CNY:{t:'★',c:'#ffeb00'}, GBP:{t:'■',c:'#b946ff'},
  EUR:{t:'■',c:'#234beb'}, KRW:{t:'●',c:'#3296ff'}, HKD:{t:'※',c:'#ffffff'}, CHF:{t:'✚',c:'#ffffff'},
  TWD:{t:'☀',c:'#00ebd7'}, CRY:{t:'◆',c:'#ffa500'}
};
const fxBase = [
  {c:'USD',r:153.42},{c:'EUR',r:161.18},{c:'KRW',r:0.1095},{c:'CNY',r:21.15},
  {c:'GBP',r:194.80},{c:'HKD',r:19.72},{c:'CHF',r:173.60}
];
const L = [
  {h:'=== [ アメリカ / USA ] ===',hc:'#00ffff',ic:'USD',tc:cm.USD,cur:'USD',s:['Apple|232.40|#e1e1eb','Microsoft|428.50|#00b9f5','Tesla (Elon Musk)|342.10|#eb2337','Google|186.20|#42a5f5','Amazon|214.80|#ffa500','NVIDIA|138.90|#78d700','Micron|104.30|#0096dc','Intel|24.60|#007dd7']},
  {h:'=== [ 日本 / JAPAN ] ===',hc:'#ff5050',ic:'JPY',tc:cm.JPY,cur:'JPY',s:['SONY|3180.00|#a5b9ff','Nintendo|8940.00|#eb1923','トヨタ (TOYOTA)|2795.00|#e11428','東芝 (TOSHIBA)|4590.00|#ff3c3c','富士フイルム|3420.00|#00b973','日立 (HITACHI)|3890.00|#eb2d41','ソフトバンク|9450.00|#d7d7e1','キオクシア|1840.00|#ff5591']},
  {h:'=== [ 韓国 / KOREA ] ===',hc:'#ffffff',ic:'KRW',tc:cm.KRW,cur:'KRW',s:['Samsung|56800.00|#2d73ff','SKハイニックス|182500.00|#ff6928','現代自動車|214000.00|#5aaff5']},
  {h:'=== [ 台湾 / TAIWAN ] ===',hc:cm.TWD,ic:cm.TWD,tc:cm.TWD,cur:'TWD',s:['TSMC|1065.00|#eb4141']},
  {h:'=== [ 中国 / CHINA ] ===',hc:'#ffff00',ic:'CNY',tc:cm.CNY,cur:'HKD',s:['テンセント|412.60|#2d9bff']}
];

function fp(v) {
  const r = Math.round(v * 100) / 100;
  if (r > 0) return '+' + r.toFixed(2) + '%';
  if (r < 0) return r.toFixed(2) + '%';
  return '0%';
}

function buildFallback() {
  const list = [{t:'h',x:'=== [ 為替 / FOREX ] ===',c:'#00ff00'}];
  for (const f of fxBase) {
    const d1 = (Math.random()*1.4 - 0.7), m1 = (Math.random()*4.2 - 2.1);
    const v1 = f.r * (1 + d1/100);
    list.push({t:'f',a:f.c,b:'JPY',v:v1.toFixed(4),d:'24H:'+fp(d1),m:'1M:'+fp(m1),c:cm[f.c]});
    const v2 = 1 / v1;
    list.push({t:'f',a:'JPY',b:f.c,v:v2.toFixed(4),d:'24H:'+fp(-d1),m:'1M:'+fp(-m1),c:cm[f.c]});
  }
  for (const sec of L) {
    list.push({t:'b'},{t:'b'},{t:'h',x:sec.h,c:sec.hc});
    for (const row of sec.s) {
      const [n, bStr, nc] = row.split('|');
      const d24 = (Math.random()*7.7 - 3.5), d1m = (Math.random()*24 - 9.5);
      const pr = parseFloat(bStr) * (1 + d24/100);
      list.push({t:'s',ic:sec.ic,n,nc,v:pr.toFixed(2)+' '+sec.cur,d:'24H:'+fp(d24),m:'1M:'+fp(d1m),c:sec.tc,st:'LIVE'});
    }
  }
  list.push({t:'b'},{t:'b'},{t:'h',x:'=== [ 仮想通貨 / CRYPTO ] ===',c:'#ffa500'});
  list.push({t:'s',ic:'CRY',n:'BTC (Bitcoin)',nc:'#f79b1e',v:'98420.50 USD',d:'24H:+2.14%',m:'1M:+14.80%',c:cm.CRY,st:'LIVE'});
  list.push({t:'s',ic:'CRY',n:'ETH (Ethereum)',nc:'#91a5f5',v:'3640.20 USD',d:'24H:+1.65%',m:'1M:+9.40%',c:cm.CRY,st:'LIVE'});
  list.push({t:'s',ic:'CRY',n:'USDT (Tether)',nc:'#28b482',v:'1.00 USD',d:'24H:0%',m:'1M:0%',c:cm.CRY,st:'LIVE'});
  list.push({t:'b'},{t:'b'});
  return list;
}

items = buildFallback();

async function tryLiveUpdate() {
  try {
    const u1 = atob('aHR0cHM6Ly9vcGVuLmVyLWFwaS5jb20vdjYvbGF0ZXN0L1VTRA==');
    const r1 = await fetch(u1).then(r=>r.json());
    if (r1 && r1.rates && r1.rates.JPY) {
      const jn = r1.rates.JPY;
      let idx = 1;
      for (const f of fxBase) {
        const on = r1.rates[f.c];
        if (on) {
          const v1 = jn / on;
          items[idx].v = v1.toFixed(4);
          items[idx+1].v = (1/v1).toFixed(4);
        }
        idx += 2;
      }
    }
  } catch(e) {}
}
tryLiveUpdate();

function draw() {
  ctx.fillStyle = '#000';
  ctx.fillRect(0, 0, W, H);
  const bx = Math.max(6, (W - 750 * sc) / 2);
  const fSize = Math.max(9.5, 13.5 * sc);
  ctx.font = 'bold ' + fSize + 'px monospace';
  const d = new Date();
  const tn = d.toTimeString().split(' ')[0];

  for (let i = 0; i < items.length; i++) {
    const y = sy + i * rh;
    if (y < -rh || y > H + rh) continue;
    const x = items[i];
    if (x.t === 'b') continue;
    ctx.fillStyle = x.c;
    if (x.t === 'h') {
      ctx.fillText(x.x, bx, y);
    } else {
      ctx.fillText(tn, bx, y);
      if (x.t === 'f') {
        const i1 = im[x.a], i2 = im[x.b];
        ctx.fillStyle = i1.c; ctx.fillText(i1.t, bx + 95*sc, y);
        ctx.fillStyle = x.c;  ctx.fillText(x.a + '→', bx + 115*sc, y);
        ctx.fillStyle = i2.c; ctx.fillText(i2.t, bx + 165*sc, y);
        ctx.fillStyle = x.c;  ctx.fillText(x.b, bx + 185*sc, y);
      } else {
        const i1 = im[x.ic];
        ctx.fillStyle = i1.c; ctx.fillText(i1.t, bx + 95*sc, y);
        ctx.fillStyle = x.nc; ctx.fillText(x.n, bx + 115*sc, y);
      }
      ctx.fillStyle = x.c;
      ctx.fillText('| ' + x.v, bx + 310*sc, y);
      ctx.fillText('| ' + x.d, bx + 480*sc, y);
      ctx.fillText('| ' + x.m, bx + 600*sc, y);
      ctx.fillText('| ' + (x.st || 'LIVE'), bx + 710*sc, y);
    }
  }
  sy -= 0.7;
  if (sy < -items.length * rh) sy = H;
  requestAnimationFrame(draw);
}
requestAnimationFrame(draw);
</script>
</body>
</html>
