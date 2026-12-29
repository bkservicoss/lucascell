-- LucasCell · 005: diagnóstico de visitas (origem, horário, funil do orçamento, lojas e serviços) para qualquer período.
-- Continua guardando só somas por dia: nada de nome, IP, texto digitado ou histórico de quem entrou.
create table if not exists public.lc_dia (
  dia date not null,
  medida text not null check (medida in ('visita', 'novo', 'origem', 'tela', 'hora', 'viu', 'comecou', 'enviou', 'enviou_origem',
    'orcamento', 'orc_loja', 'orc_servico', 'orc_marca', 'contato', 'contato_loja')),
  chave text not null default '' check (char_length(chave) <= 80),
  n integer not null default 0,
  primary key (dia, medida, chave)
);
alter table public.lc_dia enable row level security;
revoke all on public.lc_dia from anon, authenticated;
insert into public.lc_dia (dia, medida, n) select inicio, medida, n from public.lc_medicao where periodo = 'dia' and medida in ('visita', 'orcamento') on conflict do nothing;

-- soma 1; no máximo 30 nomes diferentes por medida e dia, o resto vira "outros"
create or replace function public.lc__mais(p_dia date, p_medida text, p_chave text default '') returns void language plpgsql security definer set search_path = public
as $$ declare c text := left(trim(regexp_replace(coalesce(p_chave, ''), '[[:cntrl:]]', '', 'g')), 80); begin
  if not exists (select 1 from lc_dia where dia = p_dia and medida = p_medida and chave = c)
    and (select count(*) from lc_dia where dia = p_dia and medida = p_medida) >= 30 then c := 'outros'; end if;
  insert into lc_dia values (p_dia, p_medida, c, 1) on conflict (dia, medida, chave) do update set n = lc_dia.n + 1;
end $$;

create or replace function public.lc_registrar(p jsonb) returns void language plpgsql security definer set search_path = public, extensions
as $$ declare hoje date := (now() at time zone 'America/Sao_Paulo')::date; agora timestamptz := date_trunc('minute', now()); t text := p->>'t'; o text := p->>'o'; tela text := p->>'d';
  loja text := left(coalesce(p->>'l', ''), 40); u date; v integer; q text; begin
  if t is null or t not in ('visita', 'viu', 'comecou', 'orcamento', 'contato') or char_length(p::text) > 1000 then return; end if;
  if o is not null and o not in ('google', 'busca', 'instagram', 'stories', 'facebook', 'whatsapp', 'tiktok', 'anuncio', 'cartao', 'panfleto', 'direto') then o := 'outro'; end if;
  if tela is not null and tela not in ('celular', 'tablet', 'computador') then tela := 'computador'; end if;
  if p->>'u' ~ '^\d{4}-\d\d-\d\d$' then begin u := (p->>'u')::date; exception when others then u := null; end; end if;
  -- freio: no máximo 300 registros por minuto no site todo, para ninguém inflar os números
  insert into lc_medicao_freio values (1, agora, 1)
    on conflict (id) do update set n = case when lc_medicao_freio.minuto = agora then lc_medicao_freio.n + 1 else 1 end, minuto = agora returning n into v;
  if v > 300 then return; end if;
  if t in ('visita', 'orcamento') then
    foreach q in array array['dia', 'semana', 'mes', 'semestre', 'ano'] loop
      insert into lc_medicao values (q, lc__inicio(q, hoje), t, 1) on conflict (periodo, inicio, medida) do update set n = lc_medicao.n + 1;
      if t = 'visita' and (u is null or u < lc__inicio(q, hoje)) then
        insert into lc_medicao values (q, lc__inicio(q, hoje), 'aparelho', 1) on conflict (periodo, inicio, medida) do update set n = lc_medicao.n + 1;
      end if;
    end loop;
  end if;
  if t = 'contato' then
    if coalesce(p->>'c', '') not in ('whatsapp', 'rota', 'instagram') then return; end if;
    perform lc__mais(hoje, 'contato', p->>'c');
    if loja <> '' then perform lc__mais(hoje, 'contato_loja', (p->>'c') || ':' || loja); end if;
    return;
  end if;
  perform lc__mais(hoje, t);
  if t = 'visita' then
    if u is null then perform lc__mais(hoje, 'novo'); end if;
    if o is not null then perform lc__mais(hoje, 'origem', o); end if;
    if tela is not null then perform lc__mais(hoje, 'tela', tela); end if;
    perform lc__mais(hoje, 'hora', to_char(now() at time zone 'America/Sao_Paulo', 'HH24'));
  elsif t = 'orcamento' then
    if loja <> '' then perform lc__mais(hoje, 'orc_loja', loja); end if;
    if coalesce(p->>'s', '') <> '' then perform lc__mais(hoje, 'orc_servico', p->>'s'); end if;
    if coalesce(p->>'m', '') <> '' then perform lc__mais(hoje, 'orc_marca', p->>'m'); end if;
    if p->>'p' = 'true' then perform lc__mais(hoje, 'enviou'); if o is not null then perform lc__mais(hoje, 'enviou_origem', o); end if; end if;
  end if;
end $$;

-- a página antiga, ainda aberta em algum aparelho, continua contando
create or replace function public.lc_contar(p_tipo text, p_ultima date default null) returns void language sql security definer set search_path = public, extensions
as $$ select lc_registrar(jsonb_build_object('t', p_tipo, 'u', p_ultima)) $$;

create or replace function public.lc__partes(p_de date, p_ate date) returns jsonb language sql stable set search_path = public
as $$ select coalesce(jsonb_object_agg(medida, v), '{}') from (select medida, jsonb_object_agg(chave, s) v
  from (select medida, chave, sum(n) s from lc_dia where dia between p_de and p_ate group by 1, 2) x group by 1) y $$;
create or replace function public.lc__dias(p_de date, p_ate date) returns jsonb language sql stable set search_path = public
as $$ select coalesce(jsonb_agg(jsonb_build_object('d', dia, 'v', v, 'o', o) order by dia), '[]') from (select dia, coalesce(sum(n) filter (where medida = 'visita'), 0) v,
  coalesce(sum(n) filter (where medida = 'orcamento'), 0) o from lc_dia where dia between p_de and p_ate group by dia) x $$;

-- período de X a Y, com o período anterior do mesmo tamanho para comparar
create or replace function public.lc_relatorio(p_token text, p_de date, p_ate date) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ declare a date := least(p_de, p_ate); b date := greatest(p_de, p_ate); begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  if a is null or b is null or b - a > 1100 then return '{"erro":"Escolha um período de até 3 anos."}'; end if;
  return jsonb_build_object('de', a, 'ate', b, 'desde', (select min(dia) from lc_dia), 'dias', lc__dias(a, b), 'partes', lc__partes(a, b), 'antes', lc__partes(a - (b - a + 1), a - 1));
end $$;
create or replace function public.lc_ano(p_token text, p_ano integer) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  if p_ano is null or p_ano not between 2020 and 2100 then return '{"erro":"Ano inválido."}'; end if;
  return jsonb_build_object('ano', p_ano, 'desde', (select min(dia) from lc_dia), 'dias', lc__dias(make_date(p_ano, 1, 1), make_date(p_ano, 12, 31)));
end $$;

revoke execute on function public.lc__mais(date, text, text), public.lc__partes(date, date), public.lc__dias(date, date) from public, anon, authenticated;
revoke execute on function public.lc_registrar(jsonb), public.lc_contar(text, date), public.lc_relatorio(text, date, date), public.lc_ano(text, integer) from public, authenticated;
grant execute on function public.lc_registrar(jsonb), public.lc_contar(text, date), public.lc_relatorio(text, date, date), public.lc_ano(text, integer) to anon;
