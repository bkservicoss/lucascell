<p align="center"><img src="assets/logo-lucascell.png" alt="LucasCell" width="420"></p>

<p align="center"><strong>LucasCell: site da assistência técnica de celulares e tablets de Jardim Camburi e Jardim Carapina.</strong><br>
HTML, CSS e JavaScript puros · GitHub Pages</p>

<p align="center">
  <img src="https://img.shields.io/badge/site-em%20publica%C3%A7%C3%A3o-19B9F5" alt="site em publicação">
  <img src="https://img.shields.io/badge/GitHub-Pages-2E3192" alt="GitHub Pages">
  <img src="https://img.shields.io/badge/uso-privado-1B1D63" alt="uso privado">
</p>

---

## Sumário

1. [Visão geral](#1-visão-geral)
2. [Estado do projeto](#2-estado-do-projeto)
3. [Seções da página](#3-seções-da-página)
4. [Configuração](#4-configuração)
5. [Estrutura do repositório](#5-estrutura-do-repositório)
6. [Segurança](#6-segurança)
7. [Pendências](#7-pendências)

---

## 1. Visão geral

| Item | Detalhe |
|---|---|
| Cliente | LucasCell, manutenção de celulares e tablets |
| Endereço | https://lucascell.com.br/ |
| Contato da loja | WhatsApp (27) 99621-7117 (Jardim Carapina) e (27) 99778-3892 (Jardim Camburi); Instagram [@lucas.cell__](https://www.instagram.com/lucas.cell__/) |
| Lojas | Jardim Camburi (Vitória) e Jardim Carapina (Serra) |
| Desenvolvimento | BK Serviços &amp; Sistemas |

## 2. Estado do projeto

| Parte | Estado |
|---|---|
| Página inicial | Pronta |
| Prévia do link (tags `og:`/`twitter:` e `assets/og-lucascell.jpg`) | Pronta |
| Link **BK Serviços ↗** na barra (computador e celular) | Pronto |
| Área do Administrador (`/admin`) | Pronta; tabelas criadas no banco da BK em 28/12/2026 |
| Domínio | Contratado; falta conferir o DNS |
| Edição da prévia pela Área da Equipe | Não incluída por enquanto |

## 3. Seções da página

| Seção | O que mostra |
|---|---|
| Topo | Comparação da tela trincada com a tela nova, arrastando o dedo |
| Serviços | Tela, bateria, conector de carga e tablet |
| Bancada | Fotos de consertos |
| Orçamento | Loja (Jardim Carapina primeiro), marca, serviço e modelo viram uma mensagem pronta no WhatsApp |
| Acessórios e usados | Produtos e compra e venda de aparelhos |
| Lojas | Endereços e rotas |
| Dúvidas | Perguntas frequentes |
| Rodapé | Lojas, contatos e a linha padrão da BK: direitos reservados e "Desenvolvido por BK Serviços & Sistemas" |

## 4. Configuração

O conteúdo é editado em **lucascell.com.br/admin** (sem botão no site), pelo celular ou pelo computador.

| Área do painel | O que muda |
|---|---|
| Lojas | Nome, WhatsApp, endereço, horário, mais informações, até 8 fotos (trocar, adicionar, tirar e mudar a ordem) e a ordem das lojas (a primeira é a prioritária no orçamento) |
| Textos | Títulos e textos da página e o Instagram |
| Serviços, Acessórios, Dúvidas, Fotos | Itens, descrições, fotos e ordem |
| Versões | As últimas 20 publicações, para voltar atrás |
| Acesso | Trocar a própria senha; os principais também criam, removem e geram links para outros usuários |

| Acesso | Como funciona |
|---|---|
| Administradores principais | `admin01` e `iranlopes`: editam o site e gerenciam os usuários (até 20) |
| Outros usuários | Criados pelos principais: editam e publicam o site, sem mexer nos acessos |
| Primeiro acesso | Link de uso único, sem senha, válido por 7 dias: a pessoa cria a senha ao entrar |
| Depois | Usuário e senha; 8 erros bloqueiam por 10 minutos; a sessão dura 7 dias |

| Onde fica | O quê |
|---|---|
| `conteudo.js` | Conteúdo padrão (vale até a primeira publicação no painel e se o banco estiver fora do ar) |
| Banco da BK, tabelas `lc_*` | Conteúdo publicado, versões, fotos e administradores (`supabase/001_painel.sql` e `002_usuarios.sql`) |
| `index.html` | Prévia do link do WhatsApp (tags `og:`), que não é editada pelo painel |

## 5. Estrutura do repositório

```
lucascell/
├── index.html      página do site
├── conteudo.js     conteúdo padrão e ligação com o banco
├── admin/          Área do Administrador
├── supabase/       SQL das tabelas e funções lc_*
├── favicon.ico     ícone da aba (as duas ferramentas da logo)
├── assets/         logo, ícones, prévia do link e fonte Montserrat
├── img/            fotos da loja
├── CNAME           domínio lucascell.com.br (não apagar)
├── .nojekyll       publica os arquivos como estão
├── CLAUDE.md       instruções do projeto
└── README.md
```

## 6. Segurança

- Repositório público: nunca guardar senhas, tokens ou chaves.
- A chave em `conteudo.js` é a publicável. As tabelas não têm acesso direto: só as funções `lc_*` falam com elas.
- Senhas ficam só como hash (bcrypt). Os links de primeiro acesso nunca entram no repositório.
- O site não coleta nem guarda dados: o pedido de orçamento abre o WhatsApp do próprio visitante.

## 7. Pendências

- [ ] Ativar o GitHub Pages e apontar o DNS do domínio
- [ ] Confirmar com a loja: endereço de Jardim Camburi, prazo, garantia, busca e entrega, horário e pagamento
- [ ] Cadastrar no painel o horário das duas lojas
- [ ] Incluir as avaliações reais do Google
- [ ] Trocar a logo e as fotos pelas originais em alta qualidade

---

<p align="center"><sub>Projeto privado · BK Serviços &amp; Sistemas</sub></p>
