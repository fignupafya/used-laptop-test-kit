/* Test sayfaları için ortak dil desteği (TR / EN).
   Bilerek eski sözdizimiyle yazıldı (ES3/ES5: let/const, ok fonksiyonu, ?. yok).
   Dil sırası: 1) kullanıcının seçimi (localStorage 'tt_dil'), 2) dil.js (window.TT_DIL), 3) tarayıcı dili.
   Sabit metinler HTML'de Türkçe durur ve data-i18n="anahtar" ile işaretlenir; Türkçesi sayfadan okunur,
   İngilizcesi sayfanın sözlüğünden (M.en) gelir. Nitelikler: data-i18n-title, data-i18n-placeholder, data-i18n-aria.
   Bu dosya yüklenemezse sayfalar Türkçe çalışmaya devam eder. */
(function(){
  var ANAHTAR = 'tt_dil';
  function gecerli(d){ return d === 'tr' || d === 'en'; }
  function oku(){
    try{ var d = window.localStorage ? window.localStorage.getItem(ANAHTAR) : null; if(gecerli(d)) return d; }catch(e){}
    return null;
  }
  function kaydet(d){ try{ if(window.localStorage) window.localStorage.setItem(ANAHTAR, d); }catch(e){} }
  function belirle(){
    var d = oku(); if(d) return d;
    if(gecerli(window.TT_DIL)) return window.TT_DIL;
    var n = '';
    try{ n = String(navigator.language || navigator.userLanguage || navigator.browserLanguage || ''); }catch(e){}
    return n.toLowerCase().indexOf('tr') === 0 ? 'tr' : 'en';
  }

  var api = { dil: belirle() };
  window.TTDil = api;
  try{ document.documentElement.lang = api.dil; }catch(e){}

  var NITELIK = [['data-i18n-title', 'title'], ['data-i18n-placeholder', 'placeholder'], ['data-i18n-aria', 'aria-label']];
  var CSS = '.ttdil{position:fixed;top:8px;right:8px;z-index:950;display:flex;border:1px solid #2a3544;border-radius:8px;overflow:hidden;' +
    'background:rgba(15,20,27,.85);opacity:.7;font-family:"Segoe UI",Arial,sans-serif}' +
    '.ttdil:hover{opacity:1}' +
    '.ttdil button{font:inherit;font-size:12px;font-weight:600;line-height:1;padding:5px 8px;margin:0;border:0;border-radius:0;min-width:0;width:auto;' +
    'background:transparent;color:#9aa7b4;cursor:pointer;box-shadow:none}' +
    '.ttdil button+button{border-left:1px solid #2a3544}' +
    '.ttdil button:hover{color:#fff;background:transparent}' +
    '.ttdil button.on,.ttdil button.on:hover{background:#163a5c;color:#fff}';

  var kayitlar = [], en = {}, degisince = null, kutu = null;
  var ORTAK_EN = {kapat: 'Click to close'}; // tüm sayfalarda ortak sabit metinler

  // Metin şablonu: '{ad}' yerine v.ad yazılır
  api.metin = function(M, k, v){
    var s = M[api.dil] && M[api.dil][k];
    if(s === undefined || s === null) s = M.tr[k];
    if(!v) return s;
    return String(s).replace(/\{(\w+)\}/g, function(a, b){ return Object.prototype.hasOwnProperty.call(v, b) ? String(v[b]) : a; });
  };

  function topla(){
    var els = document.querySelectorAll('[data-i18n]'), i, j, el, k;
    for(i = 0; i < els.length; i++){
      el = els[i];
      kayitlar.push({el: el, ad: null, k: el.getAttribute('data-i18n'), tr: el.tagName === 'TITLE' ? el.text : el.innerHTML});
    }
    for(j = 0; j < NITELIK.length; j++){
      els = document.querySelectorAll('[' + NITELIK[j][0] + ']');
      for(i = 0; i < els.length; i++){
        el = els[i]; k = el.getAttribute(NITELIK[j][0]);
        kayitlar.push({el: el, ad: NITELIK[j][1], k: k, tr: el.getAttribute(NITELIK[j][1])});
      }
    }
  }

  function uygula(){
    var d = api.dil, i, r, v;
    for(i = 0; i < kayitlar.length; i++){
      r = kayitlar[i];
      v = d === 'en' ? (en.hasOwnProperty(r.k) ? en[r.k] : ORTAK_EN[r.k]) : r.tr;
      if(v === undefined || v === null) continue;
      if(r.ad){ if(r.el.getAttribute(r.ad) !== v) r.el.setAttribute(r.ad, v); }
      else if(r.el.tagName === 'TITLE'){ if(document.title !== v) document.title = v; }
      else if(r.el.innerHTML !== v){ r.el.innerHTML = v; }
    }
    document.documentElement.lang = d;
    if(kutu){
      kutu.setAttribute('aria-label', d === 'en' ? 'Language' : 'Dil');
      var bs = kutu.getElementsByTagName('button');
      for(i = 0; i < bs.length; i++){
        var on = bs[i].getAttribute('data-dil') === d;
        bs[i].className = on ? 'on' : '';
        bs[i].setAttribute('aria-pressed', on ? 'true' : 'false');
      }
    }
  }

  function dugmeler(){
    var st = document.createElement('style');
    st.appendChild(document.createTextNode(CSS));
    (document.head || document.getElementsByTagName('head')[0]).appendChild(st);
    kutu = document.createElement('div');
    kutu.className = 'ttdil';
    kutu.setAttribute('role', 'group');
    var diller = [['tr', 'TR', 'Türkçe'], ['en', 'EN', 'English']];
    for(var i = 0; i < diller.length; i++){
      (function(d){
        var b = document.createElement('button');
        b.type = 'button';
        b.tabIndex = -1;
        b.setAttribute('data-dil', d[0]);
        b.setAttribute('lang', d[0]);
        b.title = d[2];
        b.appendChild(document.createTextNode(d[1]));
        // Odak almasın: klavye testinde tuşlar bu düğmeye gitmez, tıklama yine çalışır
        b.addEventListener('mousedown', function(e){ e.preventDefault(); });
        b.addEventListener('click', function(e){ e.stopPropagation(); b.blur(); api.sec(d[0]); });
        kutu.appendChild(b);
      })(diller[i]);
    }
    document.body.appendChild(kutu);
  }

  // Sayfa hazır olunca bir kez çağrılır: sözlük (M.en) ve dil değişince çalışacak işlev
  api.kur = function(sozlukEn, fn){
    en = sozlukEn || {};
    degisince = fn || null;
    try{ topla(); dugmeler(); uygula(); }catch(e){}
  };

  api.sec = function(d){
    if(!gecerli(d)) return;
    kaydet(d);
    if(d === api.dil) return;
    api.dil = d;
    uygula();
    if(degisince){
      try{ degisince(d); }catch(e){ if(window.sayfaHatasi) window.sayfaHatasi(e); }
    }
  };

  // Tam ekran test adımlarında düğmeyi gizlemek için
  api.gizle = function(evet){ if(kutu) kutu.style.display = evet ? 'none' : ''; };
})();
