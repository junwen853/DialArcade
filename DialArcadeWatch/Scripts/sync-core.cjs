const fs = require('node:fs');
const path = require('node:path');
const { execFileSync } = require('node:child_process');
const project = path.resolve(__dirname, '..');
const upstream = process.argv[2] || path.resolve(project, '../DialArcade/entry/src/main/ets');
const shared = path.join(project, 'SharedCore');
const resources = path.join(project, 'DialArcade/Resources');
const catalog = path.join(project, 'DialArcade/Assets.xcassets');
function writeCatalog(folder, images) {
  fs.mkdirSync(folder, { recursive: true });
  const data = { info: { author: 'xcode', version: 1 }, images };
  fs.writeFileSync(path.join(folder, 'Contents.json'), JSON.stringify(data, null, 2) + '\n');
}
writeCatalog(catalog);
const media = path.resolve(upstream, '../resources/base/media');
const source = fs.existsSync(media) ? media : resources;
const covers = fs.readdirSync(source).filter(file => /^cover_\w+\.jpg$/.test(file));
if (covers.length !== 10) throw Error('Expected ten game covers');
for (const filename of covers) {
  const folder = path.join(catalog, path.parse(filename).name + '.imageset');
  writeCatalog(folder, [{ filename, idiom: 'universal', scale: '2x' }]);
  fs.copyFileSync(path.join(source, filename), path.join(folder, filename));
}
const icon = path.join(catalog, 'AppIcon.appiconset');
const original = path.resolve(upstream, '../../../../AppScope/resources/base/media/app_icon.png');
writeCatalog(icon, [{ filename: 'AppIcon.png', idiom: 'universal', platform: 'watchos', size: '1024x1024' }]);
if (fs.existsSync(original)) {
  execFileSync('/usr/bin/sips', ['-z', '1024', '1024', original, '--out', path.join(icon, 'AppIcon.png')]);
}
if (!fs.existsSync(path.join(icon, 'AppIcon.png'))) throw Error('Missing watch app icon');
let ts;
try { ts = require('typescript'); }
catch { ts = require('/Applications/DevEco-Studio.app/Contents/tools/hvigor/hvigor-ohos-plugin/node_modules/typescript'); }
const factories = [];
for (const group of ['game', 'graphics']) {
  const source = fs.existsSync(path.join(upstream, group)) ? path.join(upstream, group) : path.join(shared, group);
  fs.mkdirSync(path.join(shared, group), { recursive: true });
  for (const name of fs.readdirSync(source).filter(name => name.endsWith('.ets')).sort()) {
    const file = fs.readFileSync(path.join(source, name), 'utf8');
    fs.writeFileSync(path.join(shared, group, name), file);
    const result = ts.transpileModule(file, {
      compilerOptions: { module: ts.ModuleKind.CommonJS, target: ts.ScriptTarget.ES2020 },
      reportDiagnostics: true
    });
    if (result.diagnostics?.length) throw Error('Compilation failed for ' + name);
    const id = '/' + group + '/' + name.replace(/\.ets$/, '');
    factories.push(JSON.stringify(id) + ':function(require,module,exports){\n' + result.outputText + '\n}');
  }
}
const loader = `const factories={${factories.join(',\n')}};
const modules=Object.create(null);
function include(id){
  if(modules[id])return modules[id].exports;
  const module={exports:{}};modules[id]=module;
  factories[id](relative=>{
    const parts=id.split('/');parts.pop();
    for(const word of relative.split('/')){
      if(word==='..')parts.pop();else if(word!=='.')parts.push(word);
    }
    return include(parts.join('/'));
  },module,module.exports);
  return module.exports;
}
`;
fs.writeFileSync(path.join(project, 'DialArcade/Resources/GameCore.js'),
  loader + fs.readFileSync(path.join(__dirname, 'native-host.js'), 'utf8'));
console.log('Bundled', factories.length, 'shared ArkTS modules for native watchOS');
