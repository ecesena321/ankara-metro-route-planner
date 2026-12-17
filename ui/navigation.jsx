import React from 'react';
import { createRoot } from 'react-dom/client';
import { TabBar } from 'glisse';

const glyph = (d, active, section) => (
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth={2}
       strokeLinecap="round" strokeLinejoin="round" aria-hidden="true">
    <path d={d} fill={active && section!=='route' ? 'currentColor' : 'none'} />
    {active && section==='route' && <g fill="currentColor" stroke="none"><circle cx="5" cy="18" r="2.5"/><circle cx="19" cy="6" r="2.5"/></g>}
    {active && section==='map' && <path d="M9 3v16M15 5v16" stroke="var(--metro-tab-surface, white)" strokeWidth="1.4"/>}
  </svg>
);

const sections = [
  ['route','Rota','Route','M7.5 18H16a3 3 0 0 0 0-6H8a3 3 0 0 1 0-6h8.5M7.5 18a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0M21.5 6a2.5 2.5 0 1 1-5 0 2.5 2.5 0 0 1 5 0'],
  ['map','Harita','Map','M3 5l6-2 6 2 6-2v16l-6 2-6-2-6 2zM9 3v16M15 5v16'],
  ['reports','Bildirim','Reports','M18 9a6 6 0 0 0-12 0c0 5-2 6-2 8h16c0-2-2-3-2-8M10 20a2.5 2.5 0 0 0 4 0'],
  ['profile','Profil','Profile','M16 7a4 4 0 1 1-8 0 4 4 0 1 1 8 0M4 21v-1a8 7 0 0 1 16 0v1z']
];
const menus = (en,current)=>sections.map((row,i)=>({value:row[0],label:row[en?2:1],icon:glyph(row[3],i===current,row[0])}));

class MetroTabs extends HTMLElement {
  static observedAttributes = ['current','lang','data-theme','slot-width','compact'];
  connectedCallback() {
    this.style.cssText = 'display:flex;align-items:center;justify-content:center;width:100%;height:100%;font-family:Roboto,Arial,sans-serif';
    this.root ??= createRoot(this, {onUncaughtError:()=>this.dispatchEvent(new Event('metro-fallback'))});
    this.paint();
  }
  disconnectedCallback() {
    queueMicrotask(()=>{ if (!this.isConnected) { this.root?.unmount(); this.root=null; } });
  }
  attributeChangedCallback(){ this.paint(); }
  paint(){
    if(!this.root) return;
    const en=this.lang==='en', dark=this.dataset.theme==='dark';
    const current=Number(this.getAttribute('current')), compact=this.getAttribute('compact')==='true';
    const items=menus(en,current);
    this.classList.toggle('metro-compact',compact);
    this.style.setProperty('--metro-tab-surface',dark?'#252525':'#ffffff');
    this.root.render(<><style>{`metro-tabs .lg-tab-label {max-height:18px;opacity:1;overflow:hidden;transition:opacity .24s,max-height .32s} metro-tabs.metro-compact .lg-tab-label {max-height:0;opacity:0} metro-tabs .lg-tab-icon>svg {transition:width .32s,height .32s} metro-tabs.metro-compact .lg-tab-icon>svg {width:21px;height:21px} metro-tabs .lg-tab-bar {transition:border-radius .42s cubic-bezier(.22,1,.36,1)} `}</style><TabBar items={items} aria-label={en?'Sections':'Bölümler'}
      style={{'--lg-tab-width':this.getAttribute('slot-width')+'px',
        '--lg-tab-height':compact?'40px':'52px',
        '--lg-tab-selected':dark?'#78a5ff':'#2859c5',
        '--lg-tab-selection':dark?'#ffffff20':'#1c68cb18',
        '--lg-foreground':dark?'#eeeeee':'#213450',
        background:dark?'#222222ed':'#ffffffc9',boxShadow:'0 3px 14px #00000017'}}
      value={items[current]?.value}
      onValueChange={value=>{
        this.dataset.next=String(items.findIndex(x=>x.value===value));
        this.dispatchEvent(new Event('metro-select'));
      }} /></>);
  }
}
customElements.define('metro-tabs',MetroTabs);

// Only the resized local photo is retained. No upload or external image URL.
window.metroPickPhoto=()=>new Promise((resolve,reject)=>{
  const input=document.createElement('input');
  input.type='file'; input.accept='image/jpeg,image/png,image/webp';
  input.hidden=true;
  document.body.appendChild(input);
  input.oncancel=()=>{input.remove();resolve('');};
  input.onchange=async()=>{
    const file=input.files[0];
    input.remove();
    if(!file) return resolve('');
    if(!['image/jpeg','image/png','image/webp'].includes(file.type)||file.size>8*1024**2) return reject(new Error('format'));
    const src=URL.createObjectURL(file);
    try {
      const image=new Image(); image.src=src; await image.decode();
      const canvas=document.createElement('canvas');
      canvas.width=canvas.height=256;
      const g=canvas.getContext('2d');
      g.fillStyle='#e7f2ff'; g.fillRect(0,0,256,256);
      const {naturalWidth:w,naturalHeight:h}=image, size=Math.min(w,h);
      g.drawImage(image,(w-size)/2,(h-size)/2,size,size,0,0,256,256);
      resolve(canvas.toDataURL('image/jpeg',0.86).split(',')[1]);
    } catch(e){reject(e)} finally { URL.revokeObjectURL(src); }
  };
  try { if(input.showPicker) input.showPicker(); else input.click(); }
  catch(e){input.remove();reject(e);}
});

window.metroPosition=()=>new Promise((resolve,reject)=>navigator.geolocation.getCurrentPosition(p=>resolve([p.coords.latitude,p.coords.longitude]),reject,{timeout:15000,maximumAge:30000}));
window.metroGeocode=async query=>{
  if(!query.trim()) throw Error('Empty address');
  const url=new URL('https://nominatim.openstreetmap.org/search');
  url.search=new URLSearchParams({q:query+', Ankara, Türkiye',format:'jsonv2',limit:'1',countrycodes:'tr',viewbox:'32.3,40.2,33.3,39.6',bounded:'1'});
  const response=await fetch(url); if(!response.ok)throw Error('Search unavailable');
  const data=await response.json(); if(!data.length)throw Error('Not found');
  return [Number(data[0].lat),Number(data[0].lon)];
};
