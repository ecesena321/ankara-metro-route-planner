import {readFileSync,writeFileSync,readdirSync,statSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {join} from 'node:path';

function scan(path) {
  const info = statSync(path);
  if (info.isDirectory()) return readdirSync(path).sort().flatMap(name => scan(join(path,name)));
  if (info.size > 25*1024*1024) throw Error('Dosya boyutunu kontrol edin. '+path);
  return [path];
}
const output = 'build/web';
const files = [output,'lib','web','ui','tools/ui.mjs','tools/viewport_test.mjs','pubspec.lock','pubspec.yaml'].flatMap(scan);
const hash = createHash('sha256');
for (const path of files) {
  const name = path.replaceAll('\\','/');
  const bytes = readFileSync(path);
  hash.update(name+'\0').update(/\.(dart|html|json|yaml|lock)$|_headers$/.test(name) && !name.startsWith(output+'/') ? bytes.toString().replaceAll('\r\n','\n') : bytes);
}
for (const name of ['index.html','flutter_bootstrap.js','main.dart.js','canvaskit/canvaskit.wasm','manifest.json','_headers','metro-ui.js','metro-viewport.js','metro-licenses.txt']) {
  if (!statSync(join(output,name)).size) throw Error(name);
}
const digest = hash.digest('hex');
if(process.argv.includes('--record')) writeFileSync('release.sha256',digest+'\n');
else if(readFileSync('release.sha256','utf8').trim()!==digest) {
  throw Error('Kaynak veya yayın dosyaları değişmiş. npm run build çalıştırın.');
}
console.log('Flutter Web dosyaları doğrulandı.');
