-- LucasCell · 001: conteúdo editável do site e Área do Administrador (/admin).
-- Tabelas lc_* no esquema public, com RLS ligada e sem acesso direto: só as funções abaixo falam com elas.
create table if not exists public.lc_admins (
  login text primary key check (login ~ '^[a-z0-9._-]{3,30}$'),
  nome text not null,
  senha_hash text,
  codigo_hash text,            -- link de primeiro acesso: uso único, com prazo
  codigo_expira timestamptz,
  falhas integer not null default 0,
  bloqueado_ate timestamptz,
  criado_em timestamptz not null default now()
);
create table if not exists public.lc_sessoes (
  token_hash text primary key,
  login text not null references public.lc_admins(login) on delete cascade,
  expira_em timestamptz not null
);
create table if not exists public.lc_conteudo (
  id integer primary key default 1 check (id = 1),
  dados jsonb not null default '{}'::jsonb,
  versao integer not null default 0,
  atualizado_em timestamptz not null default now(),
  por text
);
create table if not exists public.lc_historico (
  versao integer primary key,
  dados jsonb not null,
  em timestamptz not null,
  por text
);
create table if not exists public.lc_fotos (
  id uuid primary key default gen_random_uuid(),
  dados text not null check (char_length(dados) <= 900000 and dados ~ '^data:image/jpeg;base64,[A-Za-z0-9+/=]+$'),
  criado_em timestamptz not null default now(),
  por text
);
insert into public.lc_conteudo(id) values (1) on conflict do nothing;
insert into public.lc_admins(login, nome) values ('admin01', 'Administrador 01'), ('iranlopes', 'Iran Lopes') on conflict do nothing;

alter table public.lc_admins enable row level security;
alter table public.lc_sessoes enable row level security;
alter table public.lc_conteudo enable row level security;
alter table public.lc_historico enable row level security;
alter table public.lc_fotos enable row level security;
revoke all on public.lc_admins, public.lc_sessoes, public.lc_conteudo, public.lc_historico, public.lc_fotos from anon, authenticated;

-- Funções internas (sem acesso pelo site) --------------------------------------
create or replace function public.lc__hash(p text) returns text language sql immutable set search_path = public, extensions
as $$ select encode(digest(coalesce(p, ''), 'sha256'), 'hex') $$;

create or replace function public.lc__quem(p_token text) returns text language sql stable security definer set search_path = public, extensions
as $$ select login from lc_sessoes where token_hash = lc__hash(p_token) and expira_em > now() $$;

create or replace function public.lc__sessao(p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare t text := encode(gen_random_bytes(32), 'hex'); begin
  delete from lc_sessoes where expira_em < now();
  insert into lc_sessoes values (lc__hash(t), p_login, now() + interval '7 days');
  return jsonb_build_object('token', t);
end $$;

create or replace function public.lc__novo_codigo(p_login text) returns text language plpgsql security definer set search_path = public, extensions
as $$ declare c text := encode(gen_random_bytes(18), 'hex'); begin
  update lc_admins set codigo_hash = lc__hash(c), codigo_expira = now() + interval '7 days', falhas = 0, bloqueado_ate = null where login = p_login;
  if not found then raise exception 'login inexistente'; end if;
  return c;
end $$;

-- Site -------------------------------------------------------------------------
create or replace function public.lc_site() returns jsonb language sql stable security definer set search_path = public
as $$ select dados from lc_conteudo where id = 1 $$;

create or replace function public.lc_foto(p_id uuid) returns text language sql stable security definer set search_path = public
as $$ select dados from lc_fotos where id = p_id $$;

-- Entrada ----------------------------------------------------------------------
create or replace function public.lc_entrar(p_login text, p_senha text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare a lc_admins; begin
  select * into a from lc_admins where login = lower(trim(p_login)) for update;
  if a.bloqueado_ate > now() then return '{"erro":"Muitas tentativas. Espere 10 minutos e tente de novo."}'; end if;
  if a.senha_hash is null or crypt(left(coalesce(p_senha, ''), 64), a.senha_hash) <> a.senha_hash then
    update lc_admins set falhas = case when falhas >= 7 then 0 else falhas + 1 end,
      bloqueado_ate = case when falhas >= 7 then now() + interval '10 minutes' end where login = a.login;
    return '{"erro":"Usuário ou senha incorretos. No primeiro acesso, use o link que você recebeu."}';
  end if;
  update lc_admins set falhas = 0, bloqueado_ate = null where login = a.login;
  return lc__sessao(a.login);
end $$;

create or replace function public.lc_primeiro_acesso(p_login text, p_codigo text, p_senha text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare a lc_admins; begin
  select * into a from lc_admins where login = lower(trim(p_login)) for update;
  if a.codigo_hash is null or a.codigo_expira < now() or a.codigo_hash <> lc__hash(p_codigo) then
    return '{"erro":"Este link já foi usado ou venceu. Peça um novo ao outro administrador."}'; end if;
  if char_length(coalesce(p_senha, '')) not between 8 and 64 then return '{"erro":"A senha precisa ter de 8 a 64 caracteres."}'; end if;
  update lc_admins set senha_hash = crypt(p_senha, gen_salt('bf', 10)), codigo_hash = null, codigo_expira = null, falhas = 0, bloqueado_ate = null where login = a.login;
  delete from lc_sessoes where login = a.login;
  return lc__sessao(a.login);
end $$;

create or replace function public.lc_sair(p_token text) returns void language sql security definer set search_path = public, extensions
as $$ delete from lc_sessoes where token_hash = lc__hash(p_token) $$;

-- Painel -----------------------------------------------------------------------
create or replace function public.lc_painel(p_token text) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); begin
  if q is null then return '{"erro":"sessao"}'; end if;
  return (select jsonb_build_object('login', q, 'nome', (select nome from lc_admins where login = q),
    'dados', c.dados, 'versao', c.versao, 'em', c.atualizado_em, 'por', c.por,
    'admins', (select jsonb_agg(jsonb_build_object('login', login, 'nome', nome, 'ativo', senha_hash is not null) order by login) from lc_admins),
    'historico', coalesce((select jsonb_agg(jsonb_build_object('versao', versao, 'em', em, 'por', por) order by versao desc) from lc_historico), '[]'))
    from lc_conteudo c where c.id = 1);
end $$;

create or replace function public.lc_salvar(p_token text, p_dados jsonb, p_versao integer) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); c lc_conteudo; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if jsonb_typeof(p_dados) is distinct from 'object' or char_length(p_dados::text) > 200000 then return '{"erro":"O conteúdo está grande demais ou inválido."}'; end if;
  select * into c from lc_conteudo where id = 1 for update;
  if c.versao <> p_versao then return jsonb_build_object('erro', 'conflito', 'por', c.por); end if;
  insert into lc_historico values (c.versao, c.dados, c.atualizado_em, c.por) on conflict do nothing;
  delete from lc_historico where versao <= c.versao - 20;
  update lc_conteudo set dados = p_dados, versao = c.versao + 1, atualizado_em = now(), por = q where id = 1;
  delete from lc_fotos f where f.criado_em < now() - interval '1 day' and position(f.id::text in p_dados::text) = 0
    and not exists (select 1 from lc_historico h where position(f.id::text in h.dados::text) > 0);
  return jsonb_build_object('versao', c.versao + 1);
end $$;

create or replace function public.lc_versao(p_token text, p_versao integer) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  return (select jsonb_build_object('dados', dados) from lc_historico where versao = p_versao);
end $$;

create or replace function public.lc_foto_enviar(p_token text, p_dados text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); i uuid; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if (select count(*) from lc_fotos) >= 200 then return '{"erro":"Limite de fotos atingido. Tire fotos antigas, salve e tente amanhã."}'; end if;
  insert into lc_fotos(dados, por) values (p_dados, q) returning id into i;
  return jsonb_build_object('id', i);
exception when check_violation then return '{"erro":"Essa foto não pôde ser usada. Tente outra."}';
end $$;

create or replace function public.lc_trocar_senha(p_token text, p_atual text, p_nova text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); a lc_admins; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  select * into a from lc_admins where login = q;
  if crypt(left(coalesce(p_atual, ''), 64), a.senha_hash) <> a.senha_hash then return '{"erro":"A senha atual não confere."}'; end if;
  if char_length(coalesce(p_nova, '')) not between 8 and 64 then return '{"erro":"A senha precisa ter de 8 a 64 caracteres."}'; end if;
  update lc_admins set senha_hash = crypt(p_nova, gen_salt('bf', 10)) where login = q;
  delete from lc_sessoes where login = q and token_hash <> lc__hash(p_token);
  return '{"ok":true}';
end $$;

create or replace function public.lc_novo_link(p_token text, p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if q = p_login or not exists (select 1 from lc_admins where login = p_login) then return '{"erro":"Escolha o outro administrador."}'; end if;
  return jsonb_build_object('codigo', lc__novo_codigo(p_login));
end $$;

revoke execute on function public.lc__hash(text), public.lc__quem(text), public.lc__sessao(text), public.lc__novo_codigo(text) from public, anon, authenticated;
grant execute on function public.lc_site(), public.lc_foto(uuid), public.lc_entrar(text, text), public.lc_primeiro_acesso(text, text, text), public.lc_sair(text),
  public.lc_painel(text), public.lc_salvar(text, jsonb, integer), public.lc_versao(text, integer), public.lc_foto_enviar(text, text),
  public.lc_trocar_senha(text, text, text), public.lc_novo_link(text, text) to anon;
