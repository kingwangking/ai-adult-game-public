// Narrow regression for prototype storage only. No Godot save files or browser profiles.
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');
const source = fs.readFileSync(require('node:path').join(__dirname, 'app.js'), 'utf8');
function fixture(raw, failArchive = false) {
  const data = new Map(raw === null ? [] : [['frm-product-prototype-v1', raw]]);
  const element = () => ({append() {}, style: {}, firstChild: {}, textContent: '', innerHTML: ''});
  const ctx = vm.createContext({console, structuredClone,
    document: {getElementById: element, createElement: element, addEventListener() {}},
    localStorage: {
      getItem: key => data.get(key) ?? null,
      setItem: (key, value) => {
        if (failArchive && key.includes('-recovery-')) throw new Error('quota');
        data.set(key, value);
      }
    }
  });
  vm.runInContext(source, ctx);
  vm.runInContext("render=()=>{}; state=fresh(); state.phase='field'; screen='field';", ctx);
  return {data, run: script => vm.runInContext(script, ctx)};
}
for (const raw of ['{broken', '{"version":99,"important":"future-record"}']) {
  const f = fixture(raw);
  assert.equal(f.run('save()'), true);
  assert.ok([...f.data].some(([key, value]) => key.includes('-recovery-') && value === raw));
  assert.equal(f.run('read(SLOT).revision'), 1);
}
const quota = fixture('{only-recoverable-record', true);
assert.equal(quota.run('save()'), false);
assert.equal(quota.data.get('frm-product-prototype-v1'), '{only-recoverable-record');
const normal = fixture(null);
assert.equal(normal.run('save()'), true);
assert.equal(normal.run('save()'), true);
assert.equal(normal.run('read(BACKUP).revision'), 1);
const before = normal.data.get('frm-product-prototype-v1');
normal.run("replay=true");
assert.equal(normal.run('save()'), false);
assert.equal(normal.data.get('frm-product-prototype-v1'), before);
console.log('PASS: malformed/future original retained; archive failure prevents overwrite; backup revision retained; replay cannot save.');
