// Hamro Bazar 2 — product-specific Facebook Open Graph preview.
// No Supabase credentials or database read are required for this preview.
// Product metadata is passed by the site's own Share button as URL query values.

const esc = (value) => String(value ?? '').replace(/[&<>"']/g, (c) => ({
  '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;'
}[c]));

const safeImage = (value) => {
  try {
    const u = new URL(String(value || ''));
    return u.protocol === 'https:' ? u.href : '';
  } catch (_) {
    return '';
  }
};

exports.handler = async (event) => {
  const q = event.queryStringParameters || {};
  const host = event.headers?.['x-forwarded-host'] || event.headers?.host || '';
  const proto = event.headers?.['x-forwarded-proto'] || 'https';
  const origin = `${proto}://${host}`;
  const id = String(q.id || '').slice(0, 160);
  const name = String(q.name || 'Hamro Bazar 2').slice(0, 250);
  const price = String(q.price || '').slice(0, 80);
  const description = String(q.description || '').slice(0, 500);
  const image = safeImage(q.image);
  const target = q.url && /^https:\/\//i.test(q.url)
    ? q.url
    : `${origin}/?product=${encodeURIComponent(id)}`;

  const title = `${name} | Hamro Bazar 2`;
  const summary = [price ? `मूल्य: ${price}` : '', description].filter(Boolean).join(' · ').slice(0, 300)
    || 'Hamro Bazar 2 — तपाईंलाई चाहिने सबै सामान, एउटै बजारमा!';
  const previewUrl = event.rawUrl || `${origin}/.netlify/functions/product-share`;
  const tags = [
    '<meta property="og:type" content="product">',
    '<meta property="og:site_name" content="Hamro Bazar 2">',
    `<meta property="og:title" content="${esc(title)}">`,
    `<meta property="og:description" content="${esc(summary)}">`,
    `<meta property="og:url" content="${esc(previewUrl)}">`,
    '<meta property="og:locale" content="ne_NP">',
    image ? `<meta property="og:image" content="${esc(image)}">` : '',
    image ? '<meta property="og:image:width" content="1200">' : '',
    image ? '<meta property="og:image:height" content="630">' : '',
    image ? `<meta property="og:image:alt" content="${esc(name)}">` : '',
    `<meta name="twitter:card" content="${image ? 'summary_large_image' : 'summary'}">`,
    `<meta name="twitter:title" content="${esc(title)}">`,
    `<meta name="twitter:description" content="${esc(summary)}">`,
    image ? `<meta name="twitter:image" content="${esc(image)}">` : ''
  ].filter(Boolean).join('\n');

  const html = `<!doctype html>
<html lang="ne"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>${esc(title)}</title>${tags}
<meta http-equiv="refresh" content="1;url=${esc(target)}">
</head><body><main><h1>${esc(name)}</h1><p>${esc(summary)}</p>
${image ? `<img src="${esc(image)}" alt="${esc(name)}" style="max-width:100%;height:auto">` : ''}
<p><a href="${esc(target)}">उत्पादन हेर्नुहोस् — Hamro Bazar 2</a></p></main>
<script>location.replace(${JSON.stringify(target)});</script></body></html>`;

  return {
    statusCode: 200,
    headers: {
      'content-type': 'text/html; charset=utf-8',
      'cache-control': 'public, max-age=300',
      'x-content-type-options': 'nosniff'
    },
    body: html
  };
};
