# LucasCell (site): instruções para o Claude

Site da **LucasCell**, assistência técnica de celulares e tablets com lojas em Jardim Camburi (Vitória) e Jardim Carapina (Serra). Endereço: https://lucascell.com.br/. Projeto privado da **BK Serviços & Sistemas**.

## Como o dono trabalha
- **Não instala nada no computador.** Tudo na nuvem: edições por aqui ou pelo navegador no GitHub.
- Fala português do Brasil. Textos do site, README e commits em português.
- Prefere passo a passo curto, com o caminho exato dos menus, e decisões em checklist com opções clicáveis.

## Mapa
- **Só a pasta `site/` é publicada.** Os caminhos abaixo são dentro dela, menos `supabase/` e `logo-lucascell.png` (logo do README).
- `index.html`: página do site. Textos editáveis têm `data-t="chave"`; listas são montadas por `monta()`.
- `conteudo.js`: `LC_PADRAO` (conteúdo padrão), `lcApi` (funções do banco), fotos e telefone. Usado pelo site e pelo painel.
- `admin/index.html`: Área do Administrador, pensada primeiro para celular. Menu embaixo no celular e lateral no computador. A prévia é o próprio site num quadro chamado `lcprevia`, que recebe o conteúdo por `postMessage`. O que não foi publicado fica guardado no aparelho.
- `admin/visitas.js`: tela *Visitas* do painel (`lcVisitas`): quadros fixos, calendário do ano, período de X a Y, diagnóstico, gráficos, planilha, impressão e links de divulgação.
- `supabase/001_painel.sql`, `002_usuarios.sql`, `003_mudar_usuario.sql`, `004_visitas.sql` e `005_diagnostico.sql`: tabelas e funções `lc_*` no banco da BK (projeto `nmrxdymgxqlgrgeizgso`, esquema `public`).
- `assets/`: `favicon.png`, `icone-180.png`, `og-lucascell.jpg` (prévia 1200 × 630), `montserrat.woff2` e `montserrat-italico.woff2` (peso 700, só na faixa).
- `favicon.ico`: ícone da aba, só com as duas ferramentas da logo (chave de fenda e ferro de solda). Ao trocar, aumentar o `?v=` no `index.html` e no `admin/index.html`.
- `img/`: `logo.png` (branca, fundo transparente) e fotos da loja em **WebP** (qualidade 80). `lcFoto` troca `.jpg` por `.webp`, para conteúdos salvos antes de 29/12/2026.
- `robots.txt` e `sitemap.xml`: para os buscadores. Não citar o `/admin` neles.
- Dados das lojas para o Google (schema.org): montados por `dados()` no `index.html`, a partir do conteúdo do painel.
- `_headers`: proteções do navegador. Se a página passar a carregar algo de outro endereço, liberar ali. `404.html`: página não encontrada.

## Como publicar
- Cloudflare (Workers com arquivos estáticos, projeto `lucascell`), conectado a este repositório: branch `main`. O `wrangler.jsonc` publica só a pasta `site`. Cada commit na `main` publica. O repositório deve ficar privado.
- **O dono aprova antes:** nada vai para a `main` sem o "aprovado" dele no rascunho.
  1. Fazer a mudança na branch `rascunho` e enviar a branch.
  2. Atualizar o rascunho do Claude (https://claude.ai/artifact/EUfq7Rev3NAAD9XyRYhPfC) com a mesma versão e dizer o que mudou.
  3. Só depois da aprovação dele, passar a `rascunho` para a `main`. A aprovação vale para o que está no rascunho naquele momento.
- O rascunho acompanha o site: depois de publicar, os dois ficam iguais. Ele não tem o `/admin` nem lê o banco; se o conteúdo tiver mudado pelo painel, trazer essas mudanças para o rascunho.
- O que é publicado pelo `/admin` entra direto no site: a aprovação ali é a prévia do próprio painel.

## Regras
- **Painel sem botão no site:** o acesso é só por `/admin`. Administradores principais `admin` (dono) e `iranlopes` (mesmas permissões): só eles criam, removem e geram links para outros usuários, que editam o site mas não mexem nos acessos. Primeiro acesso por link de uso único. O do dono (criado como `admin01`) é o **superadministrador** (coluna `super`): ninguém além dele troca o usuário, gera link ou remove esse acesso. Só os principais trocam nomes de usuário, então não fixar logins no código; usar as colunas `super` e `principal`.
- **Lojas:** cada uma tem o próprio WhatsApp. Jardim Carapina é a prioritária (primeira da lista). Nunca mandar o cliente de uma loja para o número da outra.
- **Avaliações:** só reais, copiadas do Google, cadastradas em *Avaliações* no painel. Sem nenhuma, a seção fica escondida. Nunca inventar nem somar nota média.
- **Medição de visitas** (`lcConta` no `conteudo.js`, `lc_contar` e `lc_numeros` no banco, área *Visitas* no painel): só somas por dia, semana, mês, semestre e ano. Nunca guardar IP, nome ou histórico de quem entra. Só conta em `lucascell.com.br`, fora dos aparelhos conectados ao painel e sem robôs.
- **Diagnóstico das visitas** (`lc_registrar`, `lc_ano` e `lc_relatorio`; tabela `lc_dia`, somas por dia): origem pelo link `?de=canal` (nomes aceitos em `lcOrigem` e em `lc_registrar`; canal novo entra nos dois e em `LC_ORIGENS`), endereço anterior ou aplicativo. Cada etapa (visita, viu, começou, enviou) conta uma vez por visita. Os conselhos só aparecem com 30 visitas ou mais e não citam médias de mercado.
- **Empresa:** Lucas Cell Reparos e Vendas LTDA - ME, CNPJ 63.205.600/0001-06 (informado pelo dono em 29/12/2026), no rodapé e editável no painel.
- **Título da aba:** `LucasCell | Conserto de celular em Serra e Vitória`.
- **Toque e leitura:** links e botões com 44 px de altura ou mais, texto com 14 px ou mais e contraste de 4,5:1.
- Texto novo no site: criar a chave em `LC_PADRAO.textos`, o `data-t` no `index.html` e o rótulo em `ROT` no painel. Tudo que vem do banco passa por `lcEsc` ou `textContent`.
- Tabelas `lc_*` com RLS e sem acesso direto; mudança no banco vira novo arquivo em `supabase/`. As chamadas levam `Content-Profile: public`, porque esse não é o esquema padrão da API.
- **Link para a BK:** só no rodapé, em "Desenvolvido por BK Serviços & Sistemas", para `https://bkservicoss.com.br/`, com `target="_blank" rel="noopener"`. Regra de todo site de cliente (28/12/2026): o link não vai na barra superior; só os sites das marcas da BK o levam no topo.
- **Link de divulgação para WhatsApp:** tags `og:`/`twitter:` escritas no `index.html`, com imagem 1200 × 630 de endereço completo. A logo e a frase "Seu celular quebrou? A gente conserta!" ficam no centro (quadrado de 630 px), porque a miniatura do WhatsApp corta os lados. Ao trocar a imagem, aumentar o `?v=`. A edição pela Área da Equipe ainda não foi incluída, por escolha do dono.
- **Só publicar o que a loja confirmou.** Confirmados pelo dono em 28/12/2026: conserto em até 40 min, 3 meses de garantia, busca e entrega com taxa, segunda a sábado das 9h às 18h, Pix, dinheiro e cartão (com parcelamento). Atendimento 24 horas segue fora. Não inventar depoimentos nem números.
- **Rodapé (padrão de todo site da BK):** a última linha é `© <ano> <nome do cliente>. Todos os direitos reservados. | Desenvolvido por BK Serviços & Sistemas`, com link para `https://bkservicoss.com.br/`. O ano se atualiza sozinho.
- **Colunas do rodapé** (modelo escolhido pelo dono em 29/12/2026): logo com selo de garantia, Ajuda, Atendimento e Pagamento e entrega; embaixo, centralizados, CNPJ, avisos e direitos. Fundo escuro, porque a logo é branca. Textos nas chaves `rodape`, `pe_*` e `empresa`; lojas e horário vêm de *Lojas*. Os atalhos de Ajuda abrem a resposta correspondente em *Dúvidas*.
- **Faixa azul de serviços:** em itálico e sempre andando, sem botão de pausa, por decisão do dono (29/12/2026). Só para quando o aparelho pede menos movimento.
- As fotos do comparador são de aparelhos diferentes: manter o aviso no rodapé.
- Nunca dizer que a BK é MEI.
- Testar em 360 e 390 px de largura e com `prefers-reduced-motion`. Sem Google Fonts.

## Identidade visual
- Índigo `#2e3192`, índigo escuro `#1b1d63`, ciano `#19b9f5`, ciano claro `#8fe3ff`; verde `#0c7a3d` só nos botões de WhatsApp e orçamento. Fonte Montserrat.
- Logo do Instagram (chave de fenda e ferro de solda). Não esticar nem redesenhar.

## Segurança
- Mesmo com o repositório privado, nunca versionar tokens, chaves ou `.env`. Se o dono colar um token no chat, não usar e orientar a gerar outro e salvar nos Secrets.

## README
- Manter o padrão BK (logo, selos, Sumário, tabelas, estrutura, pendências e rodapé) e atualizar a cada mudança.

## Repositórios novos
- Sempre que o dono criar um repositório novo, perguntar se ele quer criar o `CLAUDE.md` e se os sites entram no BK Serviços HUB.
