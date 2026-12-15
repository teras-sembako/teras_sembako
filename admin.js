const $=s=>document.querySelector(s);
let rows=[];
let autosaveTimer=null;
let isDirty=false;
let isSaving=false;
const months=['','Januari','Februari','Maret','April','Mei','Juni','Juli','Agustus','September','Oktober','November','Desember'];
const n=v=>Number(v||0);
const fmt=v=>new Intl.NumberFormat('id-ID',{maximumFractionDigits:3}).format(v);
function calc(p){let total=n(p.opening);for(const d of Object.values(p.days||{}))total+=n(d.in)-n(d.out);return total;}
function makeHeader(){
 let h='<tr><th class="fixed no" rowspan="2">NO</th><th class="fixed name" rowspan="2">NAMA BARANG</th><th class="fixed unit" rowspan="2">SATUAN</th><th class="fixed weight" rowspan="2">BERAT</th><th class="fixed open" rowspan="2">STOK AWAL</th>';
 for(let d=1;d<=31;d++)h+=`<th colspan="2">${d}</th>`;
 h+='<th rowspan="2">STOK AKHIR</th><th rowspan="2">STATUS</th><th rowspan="2">KETERANGAN</th></tr><tr>';
 for(let d=1;d<=31;d++)h+='<th>IN</th><th>OUT</th>';h+='</tr>';$('#tableHead').innerHTML=h;
}
function updateExportLinks(){
 // Versi ekspor terbaru memakai tombol aksi, bukan tautan unduhan.
 // Elemen lama mungkin tidak ada jika file PHP/JS dari versi berbeda tercampur.
 const daily=document.getElementById('downloadDaily');
 const monthly=document.getElementById('downloadMonthly');
 const query=`year=${encodeURIComponent($('#year')?.value||'')}&month=${encodeURIComponent($('#month')?.value||'')}`;
 if(daily) daily.href=`export-stock.php?type=daily&${query}`;
 if(monthly) monthly.href=`export-stock.php?type=monthly&${query}`;
}
function render(){
 updateExportLinks();
 let body='';let available=0,empty=0;
 rows.forEach((p,i)=>{
  const end=calc(p),isEmpty=end<=0;if(isEmpty)empty++;else available++;
  body+=`<tr data-id="${p.id}" class="${isEmpty?'out-stock':'in-stock'}"><td class="fixed no">${i+1}</td><td class="fixed name"><input class="product-name" value="${esc(p.name)}" aria-label="Nama barang"></td><td class="fixed unit">${esc(p.unit||'')}</td><td class="fixed weight">${fmt(n(p.weight))}</td><td class="fixed open"><input class="opening" type="number" min="0" step="any" value="${p.opening??0}"></td>`;
  for(let d=1;d<=31;d++){const v=p.days[d]||{};body+=`<td><input class="movement" data-day="${d}" data-kind="in" type="number" min="0" step="any" value="${v.in??''}" aria-label="Tanggal ${d} IN ${esc(p.name)}"></td><td><input class="movement" data-day="${d}" data-kind="out" type="number" min="0" step="any" value="${v.out??''}" aria-label="Tanggal ${d} OUT ${esc(p.name)}"></td>`;}
  body+=`<td class="end">${fmt(end)}</td><td><span class="status-pill">${isEmpty?'STOK HABIS':'TERSEDIA'}</span></td><td class="note"><input class="note-input" value="${esc(p.note||'')}" placeholder="Keterangan..."></td></tr>`;
 });
 $('#tableBody').innerHTML=body||'<tr><td colspan="70">Belum ada data untuk periode ini.</td></tr>';
 $('#totalProducts').textContent=rows.length;$('#availableCount').textContent=available;$('#emptyCount').textContent=empty;
 $('#periodLabel').textContent=months[Number($('#month').value)]+' '+$('#year').value;updateExportLinks();
}
function esc(s){return String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
async function load({silent=false}={}){
 if(!silent) $('#status').textContent='Memuat data...';
 const month=$('#month').value,year=$('#year').value;
 try{
  const r=await fetch(`stock-api.php?year=${year}&month=${month}`,{cache:'no-store'}),data=await r.json();
  if(!data.ok)throw new Error(data.message||'Gagal memuat');
  rows=data.items;render();if(!silent) $('#status').textContent='Data periode berhasil dimuat.';
 }catch(e){$('#status').textContent='Gagal memuat data: '+e.message;}
}

function scheduleAutosave(){
 isDirty=true;
 if(autosaveTimer) clearTimeout(autosaveTimer);
 $('#status').textContent='Perubahan terdeteksi — menyimpan otomatis...';
 autosaveTimer=setTimeout(()=>saveRows(true),900);
}
async function saveRows(automatic=false){
 if(isSaving)return;
 if(autosaveTimer){clearTimeout(autosaveTimer);autosaveTimer=null;}
 isSaving=true;
 const saveButton=$('#saveBtn');
 if(saveButton)saveButton.disabled=true;
 if(!automatic)$('#status').textContent='Menyimpan perubahan...';
 try{
  const payload={year:Number($('#year').value),month:Number($('#month').value),items:rows.map(p=>({id:p.id,opening:p.opening,note:p.note,days:p.days}))};
  const r=await fetch('stock-save.php',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(payload)});
  const data=await r.json();if(!data.ok)throw new Error(data.message||'Gagal menyimpan');
  isDirty=false;
  $('#status').textContent='✓ Tersimpan '+(automatic?'otomatis':'')+' pada '+new Date().toLocaleTimeString('id-ID');
 }catch(e){
  isDirty=true;
  $('#status').textContent='Gagal menyimpan'+(automatic?' otomatis':'')+': '+e.message;
 }finally{
  isSaving=false;
  if(saveButton)saveButton.disabled=false;
 }
}
$('#tableBody').addEventListener('input',ev=>{
 const tr=ev.target.closest('tr');if(!tr)return;
 const p=rows.find(x=>String(x.id)===tr.dataset.id);if(!p)return;
 if(ev.target.classList.contains('opening'))p.opening=ev.target.value===''?0:n(ev.target.value);
 if(ev.target.classList.contains('movement')){const d=ev.target.dataset.day,k=ev.target.dataset.kind;p.days[d]=p.days[d]||{in:null,out:null};p.days[d][k]=ev.target.value===''?null:n(ev.target.value);}
 if(ev.target.classList.contains('note-input'))p.note=ev.target.value;
 if(ev.target.classList.contains('product-name'))p.name=ev.target.value;
 const end=calc(p),empty=end<=0;tr.classList.toggle('out-stock',empty);tr.classList.toggle('in-stock',!empty);
 tr.querySelector('.end').textContent=fmt(end);tr.querySelector('.status-pill').textContent=empty?'STOK HABIS':'TERSEDIA';
 updateStats();
 scheduleAutosave();
});
function updateStats(){let a=0,z=0;rows.forEach(p=>calc(p)<=0?z++:a++);$('#availableCount').textContent=a;$('#emptyCount').textContent=z;}
$('#loadBtn').addEventListener('click',load);
$('#month').addEventListener('change',load);
$('#saveBtn').addEventListener('click',()=>saveRows(false));
$('#addProduct').addEventListener('click',()=>alert('Untuk menambah produk baru, tambahkan dahulu ke tabel products dan monthly_stock pada database. Produk dari lembar Excel sudah tersedia di sini.'));

function startLiveClock(){
 const timeEl=document.getElementById('liveTime');
 const dateEl=document.getElementById('liveDate');
 if(!timeEl||!dateEl)return;
 const timeFormatter=new Intl.DateTimeFormat('id-ID',{
  timeZone:'Asia/Jakarta',hour:'2-digit',minute:'2-digit',second:'2-digit',hour12:false
 });
 const dateFormatter=new Intl.DateTimeFormat('id-ID',{
  timeZone:'Asia/Jakarta',weekday:'long',day:'2-digit',month:'long',year:'numeric'
 });
 function tick(){
  const now=new Date();
  timeEl.textContent=timeFormatter.format(now);
  dateEl.textContent=dateFormatter.format(now);
 }
 tick();
 setInterval(tick,1000);
}
function init(){
 makeHeader();startLiveClock();load();
 // Sinkronisasi lintas tab/perangkat: periksa perubahan database setiap 8 detik.
 setInterval(()=>{
  const focusedInTable=document.activeElement && document.getElementById('stockTable')?.contains(document.activeElement);
  if(!isDirty&&!isSaving&&!focusedInTable)load({silent:true});
 },8000);
}
init();

// Export laporan PDF, Excel, JPG, dan PNG.
async function getReportData(){
 const type=$('#reportType').value,year=$('#year').value,month=$('#month').value;
 const response=await fetch(`report-data.php?type=${type}&year=${encodeURIComponent(year)}&month=${encodeURIComponent(month)}`,{cache:'no-store'});
 const data=await response.json();if(!data.ok)throw new Error(data.message||'Laporan gagal dimuat');return data;
}
function reportRows(data){
 const out=[];
 if(data.type==='daily'){
  data.items.forEach((p,i)=>p.days.forEach(d=>out.push([i+1,p.name,p.unit||'',p.weight??'',p.opening,d.day,d.in,d.out,d.running,p.note||''])));
  return {headers:['NO','NAMA BARANG','SATUAN','BERAT','STOK AWAL','TANGGAL','IN','OUT','STOK BERJALAN','KETERANGAN'],rows:out};
 }
 data.items.forEach((p,i)=>out.push([i+1,p.name,p.unit||'',p.weight??'',p.opening,p.total_in,p.total_out,p.ending,p.status,p.note||'']));
 return {headers:['NO','NAMA BARANG','SATUAN','BERAT','STOK AWAL','TOTAL IN','TOTAL OUT','STOK AKHIR','STATUS','KETERANGAN'],rows:out};
}
function reportFileBase(data){return `stock-opname-${data.type}-${data.year}-${String(data.month).padStart(2,'0')}`;}
function escapeReport(v){return String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));}
function downloadBlob(blob,name){const url=URL.createObjectURL(blob),a=document.createElement('a');a.href=url;a.download=name;document.body.appendChild(a);a.click();a.remove();setTimeout(()=>URL.revokeObjectURL(url),1500);}
function exportExcel(data){
 const t=reportRows(data);
 const table=`<table border="1"><caption>TERAS SEMBAKO - ${data.type==='daily'?'STOCK OPNAME HARIAN':'REKAP STOCK OPNAME BULANAN'} - ${data.period}</caption><thead><tr>${t.headers.map(x=>`<th>${escapeReport(x)}</th>`).join('')}</tr></thead><tbody>${t.rows.map(row=>`<tr>${row.map(v=>`<td>${escapeReport(v)}</td>`).join('')}</tr>`).join('')}</tbody></table>`;
 const html=`<html><head><meta charset="utf-8"></head><body>${table}</body></html>`;
 downloadBlob(new Blob(['\ufeff',html],{type:'application/vnd.ms-excel;charset=utf-8'}),reportFileBase(data)+'.xls');
}
function exportPdf(data,w){
 const t=reportRows(data);if(!w)throw new Error('Popup diblokir browser. Izinkan popup untuk mencetak PDF.');
 const rows=t.rows.map(row=>`<tr>${row.map(v=>`<td>${escapeReport(v)}</td>`).join('')}</tr>`).join('');
 w.document.write(`<!doctype html><html><head><meta charset="utf-8"><title>${reportFileBase(data)}</title><style>
 @page{size:A4 landscape;margin:12mm}body{font:10px Arial;color:#222}header{display:flex;align-items:center;gap:15px;border-bottom:2px solid #17482b;padding-bottom:10px;margin-bottom:12px}header img{width:90px;height:90px;object-fit:contain}h1{font-size:18px;margin:0 0 5px;color:#17482b}p{margin:0}table{border-collapse:collapse;width:100%;font-size:8px}th,td{border:1px solid #bbb;padding:4px;text-align:left}th{background:#e8f1e9}tr:nth-child(even){background:#f7f9f7}@media print{thead{display:table-header-group}tr{break-inside:avoid}}
 </style></head><body><header><img src="logo-teras-sembako.webp"><div><h1>TERAS SEMBAKO</h1><b>${data.type==='daily'?'LAPORAN STOCK OPNAME HARIAN':'REKAP STOCK OPNAME BULANAN'}</b><p>Periode: ${data.period}</p></div></header><table><thead><tr>${t.headers.map(x=>`<th>${escapeReport(x)}</th>`).join('')}</tr></thead><tbody>${rows}</tbody></table><script>window.onload=()=>setTimeout(()=>window.print(),500)<\/script></body></html>`);
 w.document.close();
}
async function exportImage(format){
 const data=await getReportData(),t=reportRows(data),cols=t.headers.length;
 const width=1800,rowH=32,headerH=165,height=headerH+(t.rows.length+1)*rowH+50;
 const canvas=document.createElement('canvas');canvas.width=width;canvas.height=height;
 const ctx=canvas.getContext('2d');if(!ctx)throw new Error('Browser tidak mendukung ekspor gambar.');
 const logo=new Image();logo.src='logo-teras-sembako.webp';
 await new Promise((resolve,reject)=>{logo.onload=resolve;logo.onerror=()=>reject(new Error('Logo toko gagal dimuat untuk laporan.'));});
 ctx.fillStyle='#fff';ctx.fillRect(0,0,width,height);
 ctx.fillStyle='#16472a';ctx.fillRect(0,0,width,headerH-12);
 ctx.drawImage(logo,28,18,126,126);
 ctx.fillStyle='#fff';ctx.font='bold 34px Arial';ctx.fillText('TERAS SEMBAKO',180,55);
 ctx.font='bold 24px Arial';ctx.fillText(data.type==='daily'?'STOCK OPNAME HARIAN':'REKAP STOCK OPNAME BULANAN',180,92);
 ctx.font='18px Arial';ctx.fillText('Periode: '+data.period,180,123);
 const widths=Array(cols).fill(width/cols);if(cols===10){widths[1]=250;widths[9]=250;const remain=width-widths[1]-widths[9];for(let i=0;i<cols;i++)if(i!==1&&i!==9)widths[i]=remain/8;}
 let y=headerH,x=0;
 t.headers.forEach((h,i)=>{ctx.fillStyle='#e7f0e8';ctx.fillRect(x,y,widths[i],rowH);ctx.strokeStyle='#b7c8ba';ctx.strokeRect(x,y,widths[i],rowH);ctx.fillStyle='#183d25';ctx.font='bold 13px Arial';ctx.fillText(String(h),x+6,y+21);x+=widths[i];});
 y+=rowH;
 t.rows.forEach((row,ri)=>{x=0;row.forEach((v,i)=>{ctx.fillStyle=ri%2?'#f7faf7':'#fff';ctx.fillRect(x,y,widths[i],rowH);ctx.strokeStyle='#d4ddd5';ctx.strokeRect(x,y,widths[i],rowH);ctx.fillStyle='#222';ctx.font='12px Arial';let val=String(v??'');const max=Math.max(5,Math.floor(widths[i]/7));if(val.length>max)val=val.slice(0,max-1)+'…';ctx.fillText(val,x+5,y+20);x+=widths[i];});y+=rowH;});
 const mime=format==='jpg'?'image/jpeg':'image/png';canvas.toBlob(blob=>{if(blob)downloadBlob(blob,reportFileBase(data)+'.'+format);else alert('Gagal membuat gambar laporan.');},mime,.94);
}
async function runExport(fn){try{$('#status').textContent='Menyiapkan laporan...';await fn();$('#status').textContent='Laporan berhasil disiapkan.';}catch(e){$('#status').textContent='Ekspor gagal: '+e.message;}}
document.getElementById('exportExcel')?.addEventListener('click',()=>runExport(async()=>exportExcel(await getReportData())));
document.getElementById('exportPdf')?.addEventListener('click',()=>{
 const w=window.open('','_blank');
 runExport(async()=>exportPdf(await getReportData(),w));
});
document.getElementById('exportJpg')?.addEventListener('click',()=>runExport(()=>exportImage('jpg')));
document.getElementById('exportPng')?.addEventListener('click',()=>runExport(()=>exportImage('png')));
