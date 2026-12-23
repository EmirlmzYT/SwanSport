import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { resolve, dirname } from 'node:path';

/** Build the offline SS-P0-004 gallery from its screenshot index. */
function main() {
  const root = resolve('docs/qa/phase-0-full-acceptance');
  const rows = JSON.parse(readFileSync(resolve(root, 'SCREENSHOT_INDEX.json'), 'utf8')).screenshots;
  const markdown = ['# SS-P0-004 gerçek ekran galerisi', '',
    `${rows.length} görüntü; 21 rota kısmi, 17 rota yönetici rolünde yetki engelli, 162 rota test edilmedi. Açılış görüntüsü ana işlemin kabulü anlamına gelmez. [Etkileşimli galeri](gallery/index.html).`, ''];
  for (const item of rows) {
    markdown.push(`## ${item.screenshot_id} · ${item.route_id} · ${item.state}`, '',
      `[![${item.screen_name}](${item.file_path})](${item.file_path})`, '',
      `${item.application} · ${item.role} · ${item.viewport} · ${item.verification_result}`, '');
  }
  writeFileSync(resolve(root, 'GALLERY.md'), markdown.join('\n'));
  const data = JSON.stringify(rows).replaceAll('</script>', '<\\/script>');
  const template = readFileSync(resolve('tools/visual-qa/full_gallery_template.html'), 'utf8');
  const output = resolve(root, 'gallery/index.html');
  mkdirSync(dirname(output), { recursive: true });
  writeFileSync(output, template.replace('__DATA__', data));
  console.log(`SS-P0-004 gallery: ${rows.length} images`);
}

main();
