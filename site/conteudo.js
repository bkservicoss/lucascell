// Conteúdo padrão do site e ligação com o banco. O que for salvo em /admin vale no lugar daqui.
// A chave abaixo é a publicável (pública por natureza): o banco só aceita as funções lc_*.
const LC_URL = 'https://nmrxdymgxqlgrgeizgso.supabase.co', LC_CHAVE = 'sb_publishable_oomuLRswW7UKZJQoE9Bu-g_ejRtVgZO';
const LC_PADRAO = {
  textos: {
    hero_titulo: 'Seu celular quebrou? A gente conserta.',
    hero_texto: 'Manutenção de celulares e tablets em Jardim Carapina e Jardim Camburi.',
    selo1_titulo: 'Até 40 min', selo1_texto: 'para consertar*', selo2_titulo: '3 meses', selo2_texto: 'de garantia', selo3_titulo: 'Busca e entrega', selo3_texto: 'com taxa a consultar',
    hero_nota: '*O prazo pode mudar conforme o modelo e a peça.',
    serv_titulo: 'O que aconteceu com o seu celular?',
    serv_texto: 'Toque no problema para levar ao pedido de orçamento.',
    serv_mais: 'Também fazemos recondicionamento de tela original, troca de vidro, tampa traseira e carcaça.',
    banc_titulo: 'Na nossa bancada',
    banc_texto: 'Do iPhone ao Xiaomi, cada aparelho é aberto e consertado pela nossa equipe técnica.',
    orc_titulo: 'Peça seu orçamento',
    passo1_titulo: 'Escolha a loja', passo1_texto: 'Cada loja tem o próprio WhatsApp.',
    passo2_titulo: 'Conte o problema', passo2_texto: 'Marque o aparelho, o defeito e escreva o modelo.',
    passo3_titulo: 'Envie no WhatsApp', passo3_texto: 'A mensagem já sai pronta, é só tocar em enviar.',
    ace_titulo: 'Também temos acessórios de qualidade',
    ace_texto: 'Também temos fones, carregadores e cabos.',
    usa_titulo: 'Compra e venda de celulares usados',
    vender_titulo: 'Quero vender o meu', vender_texto: 'Mande o modelo, a memória e como está o aparelho.',
    comprar_titulo: 'Quero comprar um usado', comprar_texto: 'Diga o que procura e quanto quer gastar.',
    ava_titulo: 'Quem já consertou com a gente', ava_link: '',
    lojas_titulo: 'Escolha a loja mais perto de você',
    duv_titulo: 'Dúvidas frequentes',
    fim_titulo: 'Seu celular pronto para usar de novo',
    rodape: 'Manutenção de celulares e tablets', empresa: 'Lucas Cell Reparos e Vendas LTDA - ME · CNPJ 63.205.600/0001-06',
    pe_selo_titulo: 'Conserto com garantia', pe_selo_texto: 'São 3 meses de garantia.', pe_pag: 'Pix, Dinheiro, Débito, Crédito',
    pe_envio: 'Parcelamos no cartão. Buscamos e entregamos o aparelho, com taxa a consultar no WhatsApp da loja.',
    instagram: 'lucas.cell__',
  },
  lojas: [ // a primeira é a prioritária
    { id: 'carapina', nome: 'Jardim Carapina', endereco: 'Av. Porto Seguro, 207', cidade: 'Serra, ES', referencia: 'Em frente ao Banesfácil', whatsapp: '27996217117', horario: 'Segunda a sábado, 9h às 18h', info: '', fotos: ['img/fachada-carapina.webp'] },
    { id: 'camburi', nome: 'Jardim Camburi', endereco: 'Av. Judith Leão Castello Ribeiro, 320, Loja 2', cidade: 'Vitória, ES, 29090-720', referencia: '', whatsapp: '27997783892', horario: 'Segunda a sábado, 9h às 18h', info: '', fotos: ['img/fachada-camburi.webp'] },
  ],
  servicos: [
    { titulo: 'Tela quebrada', texto: 'Vidro trincado, mancha ou toque falhando.', servico: 'Troca de tela', foto: 'img/tela.webp' },
    { titulo: 'Bateria ruim', texto: 'Descarrega rápido, estufou ou desliga sozinho.', servico: 'Troca de bateria', foto: 'img/bateria.webp' },
    { titulo: 'Não carrega', texto: 'Cabo frouxo ou carga que vai e volta.', servico: 'Troca de conector de carga', foto: 'img/conector.webp' },
    { titulo: 'Tablet com defeito', texto: 'Vidro, toque ou tela do iPad e de outros tablets.', servico: 'Conserto de tablet', foto: 'img/tablet.webp' },
  ],
  acessorios: [
    { nome: 'Capinhas e películas', foto: 'img/capinhas.webp' },
    { nome: 'Caixas de som', foto: 'img/som.webp' },
    { nome: 'Smartwatches', foto: 'img/relogio.webp' },
  ],
  duvidas: [
    { pergunta: 'Quais serviços vocês fazem?', resposta: 'Troca de tela, vidro, bateria, conector de carga, tampa traseira e carcaça, além de recondicionamento de tela original e conserto de tablets.' },
    { pergunta: 'Quais marcas vocês atendem?', resposta: 'Apple, Samsung, Xiaomi, Motorola, LG, Asus e Sony.' },
    { pergunta: 'Quanto tempo demora o conserto?', resposta: 'Até 40 minutos. O prazo pode mudar conforme o modelo e a peça: mande o modelo no WhatsApp para confirmar.' },
    { pergunta: 'Qual é a garantia?', resposta: 'São 3 meses de garantia.' },
    { pergunta: 'Como posso pagar?', resposta: 'Pix, dinheiro e cartão de débito ou crédito, com parcelamento no cartão.' },
    { pergunta: 'Vocês buscam o aparelho?', resposta: 'Sim, buscamos e entregamos. Consulte a taxa no WhatsApp da loja.' },
    { pergunta: 'Qual a diferença entre tela incell e OLED?', resposta: 'A incell custa menos, mas tem cores menos vivas e toque menos sensível. A OLED fica mais próxima da original em cor e toque.' },
  ],
  avaliacoes: [], // só avaliações reais do Google; vazia, a seção não aparece
  fotos: { bancada1: 'img/bancada.webp', bancada2: 'img/placa.webp', usados: 'img/usados.webp' },
};
const lcJunta = d => ({ textos: { ...LC_PADRAO.textos, ...d?.textos }, fotos: { ...LC_PADRAO.fotos, ...d?.fotos },
  ...Object.fromEntries(['lojas', 'servicos', 'acessorios', 'duvidas', 'avaliacoes'].map(k => [k, structuredClone(Array.isArray(d?.[k]) ? d[k] : LC_PADRAO[k])])) });
async function lcApi(funcao, dados = {}) {
  const r = await fetch(`${LC_URL}/rest/v1/rpc/${funcao}`, { method: 'POST', headers: { apikey: LC_CHAVE, 'Content-Type': 'application/json', 'Content-Profile': 'public' }, body: JSON.stringify(dados), signal: AbortSignal.timeout(20000) });
  if (!r.ok) throw new Error('Sem resposta do servidor. Tente de novo.');
  const t = await r.text(); return t ? JSON.parse(t) : null;
}
// Medição: só somas, no endereço oficial, fora do aparelho de quem usa o painel e sem contar robôs. Nada identifica a pessoa.
// Origem da visita: link com ?de=canal (feito no painel), endereço de onde a pessoa veio ou aplicativo em que o site abriu.
function lcOrigem() {
  const q = new URLSearchParams(location.search), de = (q.get('de') || q.get('utm_source') || '').toLowerCase(), a = { ig: 'instagram', fb: 'facebook', wa: 'whatsapp', qr: 'cartao' }, ua = navigator.userAgent;
  const c = a[de] || de; if (/^(google|instagram|stories|facebook|whatsapp|tiktok|anuncio|cartao|panfleto)$/.test(c)) return c;
  if (q.has('gclid')) return 'anuncio';
  let h = ''; try { h = new URL(document.referrer).hostname; } catch { /* sem origem */ }
  if (/(^|\.)instagram\.com$/.test(h) || /Instagram/.test(ua)) return 'instagram'; if (/(^|\.)(facebook|fb)\.com$/.test(h) || /FBA[NV]/.test(ua)) return 'facebook';
  if (/(^|\.)tiktok\.com$/.test(h) || /musical_ly|BytedanceWebview/i.test(ua)) return 'tiktok'; if (/(^|\.)(whatsapp\.com|wa\.me)$/.test(h)) return 'whatsapp';
  if (/(^|\.)google\.(com|[a-z]{2}|com?\.[a-z]{2})$|googlequicksearchbox$/.test(h)) return 'google'; if (/(^|\.)(bing\.com|yahoo\.com|duckduckgo\.com|ecosia\.org|yandex\.\w+)$/.test(h)) return 'busca';
  return h && !/(^|\.)lucascell\.com\.br$/.test(h) ? 'outro' : 'direto';
}
function lcConta(tipo, mais = {}) {
  try {
    const ua = navigator.userAgent, s = sessionStorage;
    if (!/^(www\.)?lucascell\.com\.br$/.test(location.hostname) || localStorage.getItem('lc_token') || navigator.webdriver || /bot|crawl|spider|lighthouse|headless|preview/i.test(ua)) return;
    const d = { t: tipo, ...mais }, passos = (s.getItem('lc_passos') || '').split(','), novo = !passos.includes(tipo);
    if (!novo && ['visita', 'viu', 'comecou'].includes(tipo)) return; // cada etapa conta uma vez por visita
    if (novo) s.setItem('lc_passos', [...passos, tipo].filter(Boolean).join(','));
    if (tipo === 'visita') { const u = localStorage.getItem('lc_visita'); d.u = /^\d{4}-\d\d-\d\d$/.test(u) ? u : null; localStorage.setItem('lc_visita', new Date().toLocaleDateString('sv-SE', { timeZone: 'America/Sao_Paulo' }));
      s.setItem('lc_origem', lcOrigem()); d.d = /iPad|Tablet|Android(?!.*Mobile)/i.test(ua) ? 'tablet' : /Mobi/i.test(ua) ? 'celular' : 'computador'; }
    if (tipo === 'visita' || tipo === 'orcamento') d.o = s.getItem('lc_origem') || 'direto';
    if (tipo === 'orcamento') d.p = novo;
    fetch(`${LC_URL}/rest/v1/rpc/lc_registrar`, { method: 'POST', keepalive: true, headers: { apikey: LC_CHAVE, 'Content-Type': 'application/json', 'Content-Profile': 'public' }, body: JSON.stringify({ p: d }) }).catch(() => {});
  } catch { /* sem armazenamento no navegador: não conta */ }
}
const lcEsc = s => String(s ?? '').replace(/[&<>"']/g, c => `&#${c.charCodeAt(0)};`);
// Fotos: "img/arquivo.webp" (do site; .jpg de versões antigas vira .webp) ou "db:<id>" (enviada pelo painel).
const lcGuardadas = {};
const lcFoto = (f, raiz = '') => /^img\/[\w.-]+$/.test(f) ? `src="${raiz}${f.replace(/\.jpg$/, '.webp')}"` : /^db:[0-9a-f-]{36}$/.test(f) ? (lcGuardadas[f] ? `src="${lcGuardadas[f]}"` : `data-foto="${f}"`) : '';
function lcCarregaFotos(onde = document) {
  onde.querySelectorAll('img[data-foto]').forEach(async m => {
    const f = m.dataset.foto; m.removeAttribute('data-foto');
    try { lcGuardadas[f] ??= await lcApi('lc_foto', { p_id: f.slice(3) }); if (/^data:image\/jpeg;base64,/.test(lcGuardadas[f])) m.src = lcGuardadas[f]; } catch { /* fica sem a foto */ }
  });
}
// Telefone: guarda só dígitos com DDD. Devolve '' se não estiver completo.
const lcZap = t => { let d = String(t ?? '').replace(/\D/g, ''); if (d.length > 11 && d.startsWith('55')) d = d.slice(2); return /^\d{10,11}$/.test(d) ? d : ''; };
const lcMostraZap = t => { const d = lcZap(t); return d && `(${d.slice(0, 2)}) ${d.slice(2, -4)}-${d.slice(-4)}`; };
