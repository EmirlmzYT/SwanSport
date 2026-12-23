import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Build an offline gallery from the reviewed screenshot index. */
function main() {
  const root = resolve('docs/qa/phase-0-visual');
  const index = JSON.parse(readFileSync(resolve(root, 'SCREENSHOT_INDEX.json'), 'utf8'));
  const rows = index.screenshots;
  const escape = value => String(value ?? '').replace(/[&<>"']/g, char => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[char]);
  const markdown = [
    '# SS-P0-003 gerçek ekran galerisi', '',
    `Gerçek çalışma zamanı görüntüsü: **${rows.length}**. Yerel [etkileşimli galeri](gallery/index.html) uygulama, rol, durum ve hata filtrelerini destekler. Görüntü tek başına tam özellik kabulü değildir.`, '',
  ];
  for (const app of ['App', 'Pro', 'Console']) {
    const subset = rows.filter(row => row.application === app);
    markdown.push(`## ${app} (${subset.length})`, '');
    for (const row of subset) {
      markdown.push(`### ${escape(row.screen_name)} · ${row.route_id ?? 'giriş kapısı'}`, '',
        `[![${escape(row.screen_name)}](${row.file_path})](${row.file_path})`, '',
        `${escape(row.role)} · ${escape(row.viewport)} · ${escape(row.state)} · ${escape(row.verification_result)}`, '');
    }
  }
  writeFileSync(resolve(root, 'GALLERY.md'), markdown.join('\n'));
  const data = JSON.stringify(rows).replaceAll('</script>', '<\\/script>');
  const html = readFileSync(resolve('tools/visual-qa/gallery_template.html'), 'utf8').replace('__DATA__', data);
  const output = resolve(root, 'gallery/index.html');
  mkdirSync(dirname(output), { recursive: true });
  writeFileSync(output, html);
  console.log(`Gallery built with ${rows.length} real screenshots.`);
}
main();
