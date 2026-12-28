-- LucasCell · 002: usuários do painel. Os principais (admin01 e iranlopes) criam, removem e geram links de acesso;
-- os demais só editam o conteúdo do site.
alter table public.lc_admins add column if not exists principal boolean not null default false;
update public.lc_admins set principal = true where login in ('admin01', 'iranlopes');

create or replace function public.lc__principal(p_token text) returns text language sql stable security definer set search_path = public, extensions
as $$ select login from lc_admins where login = lc__quem(p_token) and principal $$;

create or replace function public.lc_painel(p_token text) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); pr boolean := lc__principal(p_token) is not null; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  return (select jsonb_build_object('login', q, 'nome', (select nome from lc_admins where login = q), 'principal', pr,
    'dados', c.dados, 'versao', c.versao, 'em', c.atualizado_em, 'por', c.por,
    'admins', case when pr then (select jsonb_agg(jsonb_build_object('login', login, 'nome', nome, 'principal', principal, 'ativo', senha_hash is not null) order by principal desc, login) from lc_admins) else '[]'::jsonb end,
    'historico', coalesce((select jsonb_agg(jsonb_build_object('versao', versao, 'em', em, 'por', por) order by versao desc) from lc_historico), '[]'))
    from lc_conteudo c where c.id = 1);
end $$;

create or replace function public.lc_novo_link(p_token text, p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem gerar links de acesso."}'; end if;
  if q = p_login or not exists (select 1 from lc_admins where login = p_login) then return '{"erro":"Escolha outro usuário."}'; end if;
  return jsonb_build_object('codigo', lc__novo_codigo(p_login));
end $$;

create or replace function public.lc_usuario_criar(p_token text, p_login text, p_nome text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare l text := lower(trim(coalesce(p_login, ''))); n text := trim(coalesce(p_nome, '')); begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem criar usuários."}'; end if;
  if l !~ '^[a-z0-9._-]{3,30}$' then return '{"erro":"O usuário precisa ter de 3 a 30 letras ou números, sem espaço nem acento."}'; end if;
  if char_length(n) not between 2 and 60 then return '{"erro":"Escreva o nome da pessoa."}'; end if;
  if (select count(*) from lc_admins) >= 20 then return '{"erro":"O limite é de 20 usuários."}'; end if;
  insert into lc_admins(login, nome) values (l, n) on conflict do nothing;
  if not found then return '{"erro":"Esse usuário já existe. Escolha outro."}'; end if;
  return jsonb_build_object('login', l, 'codigo', lc__novo_codigo(l));
end $$;

create or replace function public.lc_usuario_remover(p_token text, p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem remover usuários."}'; end if;
  delete from lc_admins where login = p_login and not principal; -- as sessões abertas caem junto
  if not found then return '{"erro":"Os administradores principais não podem ser removidos."}'; end if;
  return '{"ok":true}';
end $$;

revoke execute on function public.lc__principal(text) from public, anon, authenticated;
grant execute on function public.lc_usuario_criar(text, text, text), public.lc_usuario_remover(text, text) to anon;
