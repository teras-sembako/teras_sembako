// Server Teras Sembako — Node.js 18+ dan sql.js untuk database SQLite lokal.
const http=require('http'),fs=require('fs'),path=require('path'),crypto=require('crypto');
const {openDatabase}=require('./database');
const PORT=process.env.PORT||3000;
const DEFAULT_DATA_DIR=path.join(__dirname,'data');
const DATA_DIR=path.resolve(process.env.TERAS_DATA_DIR||DEFAULT_DATA_DIR);
const DB=path.join(DATA_DIR,'teras-sembako.sqlite');
const LEGACY_DB=path.join(DEFAULT_DATA_DIR,'teras-sembako.sqlite');
const CATALOG_DB=path.join(DEFAULT_DATA_DIR,'catalog.json');
const LEGACY_CUSTOMERS_DB=path.join(__dirname,'customers.json');
const CATALOG_UPLOADS=path.join(DATA_DIR,'uploads','content');
const LEGACY_CATALOG_UPLOADS=path.join(DEFAULT_DATA_DIR,'uploads','content');
const TESTIMONIALS_DB=path.join(__dirname,'testimonials.json');
const defaultCatalog={
 products:[
  {id:'beras',name:'Beras',category:'Beras',unit:'1 Kg',price:17000,stock:100,img:'https://img.magnific.com/foto-premium/setumpuk-karung-goni-berisi-beras_758367-156430.jpg?w=360'},
  {id:'minyak-goreng',name:'Minyak Goreng',category:'Minyak Goreng',unit:'2 Liter',price:43000,stock:100,img:'https://www.static-src.com/wcsstore/Indraprastha/images/catalog/full/catalog-image/100/MTA-185007761/kunci_mas_full02_ed73875b.webp'},
  {id:'telur-ayam',name:'Telur Ayam',category:'Telur',unit:'1 Kg',price:25000,stock:100,img:'https://cms.disway.id/uploads/90be99c2232658af6b57960af250817b.png'},
  {id:'gula-pasir',name:'Gula Pasir',category:'Gula Pasir',unit:'1 Kg',price:19000,stock:100,img:'https://img.lazcdn.com/g/p/0d75b1a2a75c726b23da603dcd2c8194.jpg_720x720q80.jpg'},
  {id:'terigu',name:'Terigu',category:'Terigu',unit:'1 Kg',price:9000,stock:100,img:'https://img.lazcdn.com/g/ff/kf/S51f36cb150354896b775f0a268b65196B.jpg_960x960q80.jpg_.webp'}
 ],
 promotion:{title:'Promo spesial',caption:'',img:'/assets/promo.jpg'}
};
let database,users=[],catalog=defaultCatalog,testimonials=[];
const adminSessions=new Map();
const sessions=new Map(); // token -> id pelanggan
const send=(res,code,obj,h={})=>{res.writeHead(code,{'Content-Type':'application/json; charset=utf-8',...h});res.end(JSON.stringify(obj))};
const pub=u=>({fullName:u.fullName,username:u.username,email:u.email,phone:u.phone});
const publicTestimonial=t=>({name:t.name,rating:t.rating,message:t.message,createdAt:t.createdAt});
const normPhone=p=>{p=(p||'').replace(/[^\d+]/g,'');if(p.startsWith('+62'))p='0'+p.slice(3);else if(p.startsWith('62'))p='0'+p.slice(2);return p};
const hash=(pw,salt=crypto.randomBytes(16).toString('hex'))=>salt+':'+crypto.scryptSync(pw,salt,64).toString('hex');
const check=(pw,s)=>{const[salt,h]=s.split(':');const a=Buffer.from(hash(pw,salt).split(':')[1],'hex'),b=Buffer.from(h,'hex');return a.length===b.length&&crypto.timingSafeEqual(a,b)};
const cookie=req=>Object.fromEntries((req.headers.cookie||'').split(';').map(c=>c.trim().split('=')).filter(c=>c[0]));
const body=req=>new Promise(r=>{let d='';req.on('data',c=>{d+=c;if(d.length>1e5)req.destroy()});req.on('end',()=>{try{r(JSON.parse(d||'{}'))}catch(e){r({})}})});
const login=(res,u)=>{const t=crypto.randomBytes(32).toString('hex');sessions.set(t,u.id);
 send(res,200,{customer:pub(u)},{'Set-Cookie':`sid=${t}; HttpOnly; SameSite=Lax; Path=/; Max-Age=2592000`})};
const types={'.html':'text/html; charset=utf-8','.css':'text/css','.js':'text/javascript','.png':'image/png','.jpg':'image/jpeg','.jpeg':'image/jpeg','.gif':'image/gif','.svg':'image/svg+xml','.ico':'image/x-icon','.webp':'image/webp'};
const adminCookieName='contentAdmin';
const adminSessionLifetime=8*60*60*1000;
const readJsonBody=(req,limit=6*1024*1024)=>new Promise((resolve,reject)=>{
 const chunks=[];let size=0,finished=false;
 req.on('data',chunk=>{
  size+=chunk.length;
  if(size>limit&&!finished){finished=true;reject(Object.assign(new Error('Ukuran data terlalu besar.'),{status:413}));req.resume();return}
  if(!finished)chunks.push(chunk);
 });
 req.on('error',error=>{if(!finished){finished=true;reject(error)}});
 req.on('end',()=>{
  if(finished)return;
  try{
   const parsed=JSON.parse(Buffer.concat(chunks).toString('utf8')||'{}');
   if(!parsed||typeof parsed!=='object'||Array.isArray(parsed))throw Object.assign(new Error('Format data JSON tidak valid.'),{status:400});
   resolve(parsed);
  }
  catch(error){reject(Object.assign(new Error('Format data JSON tidak valid.'),{status:400}))}
 });
});
const saveCatalog=next=>{
 database.saveCatalog(next);
 catalog=next;
};
const requireAdmin=(req,res)=>{
 const token=cookie(req)[adminCookieName],session=adminSessions.get(token);
 if(!session||session.expiresAt<Date.now()){
  if(token)adminSessions.delete(token);
  send(res,401,{error:'Sesi admin berakhir. Silakan masuk kembali.'});
  return false;
 }
 return true;
};
const imageTypeFromBuffer=(buffer,mime)=>{
 if(mime==='image/jpeg'&&buffer.length>=3&&buffer[0]===0xff&&buffer[1]===0xd8&&buffer[2]===0xff)return 'jpg';
 if(mime==='image/png'&&buffer.subarray(0,8).equals(Buffer.from([137,80,78,71,13,10,26,10])))return 'png';
 if(mime==='image/gif'&&['GIF87a','GIF89a'].includes(buffer.subarray(0,6).toString('ascii')))return 'gif';
 if(mime==='image/webp'&&buffer.subarray(0,4).toString('ascii')==='RIFF'&&buffer.subarray(8,12).toString('ascii')==='WEBP')return 'webp';
 return '';
};
const saveUploadedImage=dataUrl=>{
 if(typeof dataUrl!=='string')throw Object.assign(new Error('Pilih gambar terlebih dahulu.'),{status:400});
 const match=/^data:(image\/(?:jpeg|png|webp|gif));base64,([A-Za-z0-9+/]+={0,2})$/.exec(dataUrl);
 if(!match)throw Object.assign(new Error('Format gambar tidak valid.'),{status:400});
 const buffer=Buffer.from(match[2],'base64');
 if(buffer.length===0||buffer.length>4*1024*1024)throw Object.assign(new Error('Ukuran gambar maksimal 4 MB.'),{status:413});
 const extension=imageTypeFromBuffer(buffer,match[1]);
 if(!extension)throw Object.assign(new Error('Isi file tidak sesuai dengan format gambar.'),{status:400});
 fs.mkdirSync(CATALOG_UPLOADS,{recursive:true});
 const filename=`${crypto.randomUUID()}.${extension}`;
 const fullPath=path.join(CATALOG_UPLOADS,filename);
 fs.writeFileSync(fullPath,buffer,{flag:'wx'});
 return {url:`/data/uploads/content/${filename}`,fullPath};
};
const migrateLegacyUploads=()=>{
 if(path.resolve(CATALOG_UPLOADS)===path.resolve(LEGACY_CATALOG_UPLOADS)||!fs.existsSync(LEGACY_CATALOG_UPLOADS))return;
 fs.mkdirSync(CATALOG_UPLOADS,{recursive:true});
 for(const filename of fs.readdirSync(LEGACY_CATALOG_UPLOADS)){
  const source=path.join(LEGACY_CATALOG_UPLOADS,filename),destination=path.join(CATALOG_UPLOADS,filename);
  if(fs.statSync(source).isFile()&&!fs.existsSync(destination))fs.copyFileSync(source,destination,fs.constants.COPYFILE_EXCL);
 }
};
const server=http.createServer(async(req,res)=>{
 let url;
 try{
  url=decodeURIComponent(req.url.split('?')[0]);
 }catch(error){
  return send(res,400,{error:'URL tidak valid.'});
 }
 if(url==='/api/catalog'&&req.method==='GET'){
  return send(res,200,catalog,{ 'Cache-Control':'no-store' });
 }
 if(url==='/api/content-admin/session'&&req.method==='GET'){
  const token=cookie(req)[adminCookieName],session=adminSessions.get(token);
  const authenticated=Boolean(session&&session.expiresAt>Date.now());
  if(token&&!authenticated)adminSessions.delete(token);
  return send(res,200,{authenticated},{'Cache-Control':'no-store'});
 }
 if(url==='/api/content-admin/login'&&req.method==='POST'){
  try{
   const credentials=await readJsonBody(req,2048),configuredPassword=process.env.CHAT_ADMIN_PASSWORD,password=String(credentials.password||'');
   if(!configuredPassword)return send(res,503,{error:'Password admin belum dikonfigurasi di server.'});
   const supplied=Buffer.from(password),expected=Buffer.from(configuredPassword);
   if(supplied.length!==expected.length||!crypto.timingSafeEqual(supplied,expected))return send(res,401,{error:'Password admin tidak sesuai.'});
   const token=crypto.randomBytes(32).toString('hex');
   adminSessions.set(token,{expiresAt:Date.now()+adminSessionLifetime});
   const secure=process.env.NODE_ENV==='production'?'; Secure':'';
   return send(res,200,{ok:true},{'Set-Cookie':`${adminCookieName}=${token}; HttpOnly; SameSite=Lax; Path=/; Max-Age=28800${secure}`,'Cache-Control':'no-store'});
  }catch(error){
   return send(res,error.status||500,{error:error.status?error.message:'Login admin gagal.'});
  }
 }
 if(url==='/api/content-admin/logout'&&req.method==='POST'){
  adminSessions.delete(cookie(req)[adminCookieName]);
  return send(res,200,{ok:true},{'Set-Cookie':`${adminCookieName}=; HttpOnly; SameSite=Lax; Path=/; Max-Age=0`,'Cache-Control':'no-store'});
 }
 if(url.startsWith('/api/content-admin/')){
  if(!requireAdmin(req,res))return;
  if(url==='/api/content-admin/catalog'&&req.method==='GET'){
   return send(res,200,catalog,{'Cache-Control':'no-store'});
  }
  try{
   if(url==='/api/content-admin/products'&&req.method==='POST'){
    const input=await readJsonBody(req);
    const name=String(input.name||'').trim(),category=String(input.category||'').trim(),unit=String(input.unit||'').trim(),price=Number(input.price),stock=Number(input.stock);
    if(!name||name.length>80||!category||category.length>40||!unit||unit.length>30||!Number.isSafeInteger(price)||price<1||price>1000000000||!Number.isSafeInteger(stock)||stock<0||stock>1000000000)return send(res,400,{error:'Nama, kategori, satuan, harga, atau stok produk tidak valid.'});
    const uploaded=saveUploadedImage(input.imageData);
    const product={id:crypto.randomUUID(),name,category,unit,price,stock,img:uploaded.url};
    try{
     saveCatalog({...catalog,products:[...catalog.products,product]});
    }catch(error){
     fs.unlinkSync(uploaded.fullPath);
     throw error;
    }
    return send(res,201,{product},{'Cache-Control':'no-store'});
   }
   const productMatch=/^\/api\/content-admin\/products\/([A-Za-z0-9-]+)$/.exec(url);
   if(productMatch&&req.method==='PUT'){
    const index=catalog.products.findIndex(product=>product.id===productMatch[1]);
    if(index<0)return send(res,404,{error:'Produk tidak ditemukan.'});
    const input=await readJsonBody(req),existing=catalog.products[index];
    const name=String(input.name||'').trim(),category=String(input.category||'').trim(),unit=String(input.unit||'').trim(),price=Number(input.price),stock=Number(input.stock);
    if(!name||name.length>80||!category||category.length>40||!unit||unit.length>30||!Number.isSafeInteger(price)||price<1||price>1000000000||!Number.isSafeInteger(stock)||stock<0||stock>1000000000)return send(res,400,{error:'Nama, kategori, satuan, harga, atau stok produk tidak valid.'});
    let uploaded=null;
    if(input.imageData)uploaded=saveUploadedImage(input.imageData);
    const product={...existing,name,category,unit,price,stock,img:uploaded?uploaded.url:existing.img};
    try{
     const products=catalog.products.slice();products[index]=product;
     saveCatalog({...catalog,products});
    }catch(error){
     if(uploaded)fs.unlinkSync(uploaded.fullPath);
     throw error;
    }
    return send(res,200,{product},{'Cache-Control':'no-store'});
   }
   if(productMatch&&req.method==='DELETE'){
    const product=catalog.products.find(item=>item.id===productMatch[1]);
    if(!product)return send(res,404,{error:'Produk tidak ditemukan.'});
    saveCatalog({...catalog,products:catalog.products.filter(item=>item.id!==productMatch[1])});
    return send(res,200,{ok:true},{'Cache-Control':'no-store'});
   }
   if(url==='/api/content-admin/promotion'&&req.method==='PUT'){
    const input=await readJsonBody(req),title=String(input.title||'').trim(),caption=String(input.caption||'').trim();
    if(!title||title.length>100||caption.length>180)return send(res,400,{error:'Judul wajib diisi; panjang judul atau deskripsi promosi tidak valid.'});
    let uploaded=null;
    if(input.imageData)uploaded=saveUploadedImage(input.imageData);
    const promotion={title,caption,img:uploaded?uploaded.url:catalog.promotion.img};
    try{
     saveCatalog({...catalog,promotion});
    }catch(error){
     if(uploaded)fs.unlinkSync(uploaded.fullPath);
     throw error;
    }
    return send(res,200,{promotion},{'Cache-Control':'no-store'});
   }
   return send(res,404,{error:'Endpoint admin konten tidak ditemukan.'});
  }catch(error){
   console.error('Perubahan konten admin gagal disimpan:',error);
   return send(res,error.status||500,{error:error.status?error.message:'Konten gagal disimpan. Silakan coba kembali.'});
  }
 }
 if(url==='/api/testimonials'){
  if(req.method==='GET')return send(res,200,{testimonials:testimonials.slice(0,30).map(publicTestimonial)});
  if(req.method!=='POST')return send(res,405,{error:'Metode permintaan tidak didukung.'},{Allow:'GET, POST'});
  const uid=sessions.get(cookie(req).sid),me=users.find(u=>u.id===uid);
  if(!me)return send(res,401,{error:'Login diperlukan untuk mengirim testimoni.'});
  const b=await body(req),rating=Number(b.rating),message=String(b.message||'').trim();
  if(!Number.isInteger(rating)||rating<1||rating>5)return send(res,400,{error:'Pilih penilaian antara 1 sampai 5 bintang.'});
  if(!message||message.length>1000)return send(res,400,{error:'Pesan wajib diisi dan maksimal 1000 karakter.'});
  const testimonial={
   id:crypto.randomUUID(),
   customerId:me.id,
   name:String(me.fullName||'').trim().slice(0,100),
   rating,
   message,
   createdAt:new Date().toISOString()
  };
  try{
   database.insertTestimonial(testimonial);
   testimonials=[testimonial,...testimonials].slice(0,200);
  }catch(error){
   console.error('Testimoni pelanggan gagal disimpan:',error);
   return send(res,500,{error:'Testimoni gagal disimpan. Silakan coba kembali.'});
  }
  return send(res,201,{testimonial:publicTestimonial(testimonial)});
 }
 if(url.startsWith('/api/customer/')){
  const act=url.slice(14),b=req.method==='POST'?await body(req):{};
  const uid=sessions.get(cookie(req).sid),me=users.find(u=>u.id===uid);
  if(act==='session')return send(res,200,me?{authenticated:true,customer:pub(me)}:{authenticated:false});
  if(act==='logout'){sessions.delete(cookie(req).sid);return send(res,200,{ok:true},{'Set-Cookie':'sid=; Max-Age=0; Path=/'})}
  if(act==='register'){
   const fullName=String(b.fullName||'').trim().slice(0,100),email=String(b.email||'').trim().toLowerCase(),phone=normPhone(b.phone),pw=String(b.password||'');
   if(!fullName)return send(res,400,{error:'Nama lengkap wajib diisi.'});
   if(!email&&!phone)return send(res,400,{error:'Isi email atau nomor HP.'});
   if(email&&!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email))return send(res,400,{error:'Format email tidak valid.'});
   if(phone&&!/^\+?\d{9,15}$/.test(phone))return send(res,400,{error:'Format nomor HP tidak valid.'});
   if(pw.length<6||pw.length>128||!/[a-z]/.test(pw)||!/[A-Z]/.test(pw)||!/[0-9]/.test(pw)){
    return send(res,400,{error:'Password minimal 6 karakter dan harus memuat huruf besar, huruf kecil, serta angka.'});
   }
   if(users.some(u=>(email&&u.email===email)||(phone&&u.phone===phone)))return send(res,409,{error:'Email atau nomor HP sudah terdaftar. Silakan login.'});
   let base=fullName.toLowerCase().replace(/[^a-z0-9]/g,'').slice(0,12)||'pelanggan',username=base;
   while(users.some(u=>u.username===username))username=base+Math.floor(Math.random()*9000+1000);
   const u={id:crypto.randomUUID(),fullName,username,email,phone,password:hash(pw),createdAt:new Date().toISOString()};
   try{
    database.insertCustomer(u);
   }catch(error){
    if(/unique constraint failed/i.test(error.message))return send(res,409,{error:'Email atau nomor HP sudah terdaftar. Silakan login.'});
    console.error('Akun pelanggan gagal disimpan:',error);
    return send(res,500,{error:'Akun gagal disimpan. Silakan coba kembali.'});
   }
   users.push(u);return login(res,u);
  }
  if(act==='login'){
   const id=String(b.identifier||'').trim().toLowerCase(),ph=normPhone(id);
   const u=users.find(x=>x.username===id||(x.email&&x.email===id)||(x.phone&&x.phone===ph));
   if(!u||!check(String(b.password||''),u.password))return send(res,401,{error:'Akun atau password salah.'});
   return login(res,u);
  }
  return send(res,404,{error:'Endpoint tidak ditemukan.'});
 }
 // file statis (hanya index.html dan aset publik)
 let f=url==='/'?'index.html':url.replace(/^\/+/,'');
 const uploadedImage=/^\/data\/uploads\/content\/([a-f0-9-]+\.(?:jpg|jpeg|png|gif|webp))$/i.exec(url);
 const full=uploadedImage
  ?path.resolve(CATALOG_UPLOADS,uploadedImage[1])
  :path.resolve(__dirname,f);
 const relative=uploadedImage
  ?path.relative(CATALOG_UPLOADS,full)
  :path.relative(__dirname,full);
 if(relative==='..'||relative.startsWith('..'+path.sep)||path.isAbsolute(relative)||(!uploadedImage&&/server\.js|customers\.json|testimonials\.json|catalog\.json|package\.json|\.sqlite(?:-journal)?$|\.db(?:-journal)?$/i.test(f))||path.basename(full).startsWith('.'))return send(res,404,{error:'Tidak ditemukan.'});
 fs.readFile(full,(e,d)=>{if(e)return send(res,404,{error:'Tidak ditemukan.'});res.writeHead(200,{'Content-Type':types[path.extname(full)]||'application/octet-stream'});res.end(d)});
});

openDatabase({
 databasePath:DB,
 legacyPaths:{
  database:LEGACY_DB,
  customers:LEGACY_CUSTOMERS_DB,
  dataCustomers:path.join(__dirname,'data','customers.json'),
  catalog:CATALOG_DB,
  testimonials:TESTIMONIALS_DB
 },
 defaultCatalog
}).then(db=>{
 migrateLegacyUploads();
 database=db;
 users=database.loadCustomers();
 catalog=database.loadCatalog();
 testimonials=database.loadTestimonials();
 server.listen(PORT,()=>console.log('Teras Sembako berjalan di http://localhost:'+PORT));
}).catch(error=>{
 console.error('Database lokal gagal disiapkan:',error);
 process.exitCode=1;
});
