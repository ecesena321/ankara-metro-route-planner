import { build } from 'esbuild';
import { readFileSync,writeFileSync } from 'node:fs';
const version=JSON.parse(readFileSync('package.json','utf8')).version;
const flutterVersion=readFileSync('pubspec.yaml','utf8').match(/^version:\s*([^+\s]+)/m)?.[1];
if(version!==flutterVersion) throw new Error('Package and Flutter versions must match');
writeFileSync('lib/app_version.dart',`// Generated from package.json by tools/ui.mjs.\nconst appVersion = '${version}';\n`);
await build({entryPoints:['ui/navigation.jsx'],bundle:true,minify:true,legalComments:'inline',
  define:{'process.env.NODE_ENV':'"production"'},outfile:'web/metro-ui.js',target:['es2020']});
const notices=['glisse','react','react-dom','scheduler'].map(name=>name+'\n'+readFileSync('node_modules/'+name+'/LICENSE','utf8'));
writeFileSync('web/metro-licenses.txt',notices.join('\n\n'));
