-- LucasCell · 003: superadministrador e troca do nome de usuário (login).
-- O superadministrador (dono, criado como admin01) é um só, e ninguém além dele muda nada do acesso dele.
-- Trocar o nome de usuário: só os administradores principais, para si e para os outros, menos o do superadministrador.
-- Senha, permissões e sessões abertas continuam as mesmas.
alter table public.lc_sessoes drop constraint if exists lc_sessoes_login_fkey;
alter table public.lc_sessoes add constraint lc_sessoes_login_fkey foreign key (login) references public.lc_admins(login) on update cascade on delete cascade;

alter table public.lc_admins add column if not exists super boolean not null default false;
update public.lc_admins set super = true where login = 'admin01' and not exists (select 1 from public.lc_admins where super);
create unique index if not exists lc_admins_um_super on public.lc_admins (super) where super;

create or replace function public.lc_painel(p_token text) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); pr boolean := lc__principal(p_token) is not null; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  return (select jsonb_build_object('login', q, 'nome', (select nome from lc_admins where login = q), 'principal', pr,
    'dados', c.dados, 'versao', c.versao, 'em', c.atualizado_em, 'por', c.por,
    'admins', case when pr then (select jsonb_agg(jsonb_build_object('login', login, 'nome', nome, 'principal', principal, 'super', super, 'ativo', senha_hash is not null) order by super desc, principal desc, login) from lc_admins) else '[]'::jsonb end,
    'historico', coalesce((select jsonb_agg(jsonb_build_object('versao', versao, 'em', em, 'por', por) order by versao desc) from lc_historico), '[]'))
    from lc_conteudo c where c.id = 1);
end $$;

create or replace function public.lc_novo_link(p_token text, p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem gerar links de acesso."}'; end if;
  if q = p_login or not exists (select 1 from lc_admins where login = p_login) then return '{"erro":"Escolha outro usuário."}'; end if;
  if exists (select 1 from lc_admins where login = p_login and super) then return '{"erro":"Só o superadministrador pode mexer no próprio acesso."}'; end if;
  return jsonb_build_object('codigo', lc__novo_codigo(p_login));
end $$;

create or replace function public.lc_usuario_remover(p_token text, p_login text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem remover usuários."}'; end if;
  delete from lc_admins where login = p_login and not principal and not super;
  if not found then return '{"erro":"Os administradores principais não podem ser removidos."}'; end if;
  return '{"ok":true}';
end $$;

create or replace function public.lc_usuario_renomear(p_token text, p_login text, p_novo text) returns jsonb language plpgsql security definer set search_path = public, extensions
as $$ declare q text := lc__quem(p_token); n text := lower(trim(coalesce(p_novo, ''))); a lc_admins; begin
  if q is null then return '{"erro":"sessao"}'; end if;
  if lc__principal(p_token) is null then return '{"erro":"Só os administradores principais podem mudar usuários."}'; end if;
  if n !~ '^[a-z0-9._-]{3,30}$' then return '{"erro":"O usuário precisa ter de 3 a 30 letras ou números, sem espaço nem acento."}'; end if;
  select * into a from lc_admins where login = p_login for update;
  if a.login is null then return '{"erro":"Esse usuário não existe mais. Atualize a página."}'; end if;
  if a.super and q is distinct from a.login then return '{"erro":"Só o superadministrador pode mexer no próprio acesso."}'; end if;
  if n = a.login then return '{"erro":"Escreva um usuário diferente do atual."}'; end if;
  if exists (select 1 from lc_admins where login = n) then return '{"erro":"Esse usuário já existe. Escolha outro."}'; end if;
  update lc_admins set login = n where login = a.login;
  update lc_conteudo set por = n where por = a.login;
  update lc_historico set por = n where por = a.login;
  update lc_fotos set por = n where por = a.login;
  -- o link de acesso leva o usuário no endereço: se havia um esperando uso, sai outro com o nome novo
  if a.codigo_hash is not null and a.codigo_expira > now() then return jsonb_build_object('login', n, 'codigo', lc__novo_codigo(n)); end if;
  return jsonb_build_object('login', n);
exception when unique_violation then return '{"erro":"Esse usuário já existe. Escolha outro."}';
end $$;

revoke execute on function public.lc_usuario_renomear(text, text, text) from public, authenticated;
grant execute on function public.lc_usuario_renomear(text, text, text) to anon;
