import { createServer } from 'node:http';
import { readFileSync, existsSync, statSync } from 'node:fs';
import { resolve, sep, extname } from 'node:path';
import { root } from './inventory.mjs';

const base=resolve(root,'apps/swansport_app/build/qa-web-preview');
const types={'.html':'text/html','.js':'text/javascript','.json':'application/json',
  '.wasm':'application/wasm','.png':'image/png','.svg':'image/svg+xml',
  '.ttf':'font/ttf','.otf':'font/otf','.webp':'image/webp'};
createServer((req,res)=>{
  if(req.headers.host!=='127.0.0.1:60884') {res.writeHead(403);return res.end();}
  const path=resolve(base,'.'+decodeURIComponent(new URL(req.url,'http://127.0.0.1:60884').pathname));
  if(path!==base && !path.startsWith(base+sep)) {res.writeHead(403);return res.end();}
  const file=existsSync(path)&&statSync(path).isFile()?path:resolve(base,'index.html');
  if(!existsSync(file)) {res.writeHead(503);return res.end();}
  res.writeHead(200,{'Content-Type':types[extname(file)]||'application/octet-stream'});
  res.end(readFileSync(file));
}).listen(60884,'127.0.0.1',()=>console.log('QA browser preview hazır.'));
