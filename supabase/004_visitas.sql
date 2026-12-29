-- LucasCell · 004: medição de visitas e de orçamentos.
-- Guarda só somas por período. Nada de nome, IP, aparelho ou histórico de quem entrou.
--   visita    = cada vez que alguém abre o site (uma por sessão do navegador)
--   aparelho  = aparelhos diferentes no período (o próprio navegador informa a data da última visita)
--   orcamento = toque em "Enviar no WhatsApp" no pedido de orçamento
create table if not exists public.lc_medicao (
  periodo text not null check (periodo in ('dia', 'semana', 'mes', 'semestre', 'ano')),
  inicio date not null,
  medida text not null check (medida in ('visita', 'aparelho', 'orcamento')),
  n integer not null default 0,
  primary key (periodo, inicio, medida)
);
create table if not exists public.lc_medicao_freio (id integer primary key default 1 check (id = 1), minuto timestamptz not null, n integer not null);
alter table public.lc_medicao enable row level security;
alter table public.lc_medicao_freio enable row level security;
revoke all on public.lc_medicao, public.lc_medicao_freio from anon, authenticated;

-- primeiro dia do período em que a data cai (semana começa na segunda; semestre: janeiro ou julho)
create or replace function public.lc__inicio(p text, d date) returns date language sql immutable set search_path = public
as $$ select case p when 'dia' then d when 'semana' then date_trunc('week', d)::date when 'mes' then date_trunc('month', d)::date
  when 'semestre' then make_date(extract(year from d)::int, case when extract(month from d) <= 6 then 1 else 7 end, 1)
  when 'ano' then date_trunc('year', d)::date end $$;

create or replace function public.lc_contar(p_tipo text, p_ultima date default null) returns void language plpgsql security definer set search_path = public, extensions
as $$ declare hoje date := (now() at time zone 'America/Sao_Paulo')::date; agora timestamptz := date_trunc('minute', now()); v integer; p text; begin
  if p_tipo is null or p_tipo not in ('visita', 'orcamento') then return; end if;
  -- freio: no máximo 120 registros por minuto no site todo, para ninguém inflar os números
  insert into lc_medicao_freio values (1, agora, 1)
    on conflict (id) do update set n = case when lc_medicao_freio.minuto = agora then lc_medicao_freio.n + 1 else 1 end, minuto = agora returning n into v;
  if v > 120 then return; end if;
  foreach p in array array['dia', 'semana', 'mes', 'semestre', 'ano'] loop
    insert into lc_medicao values (p, lc__inicio(p, hoje), p_tipo, 1) on conflict (periodo, inicio, medida) do update set n = lc_medicao.n + 1;
    if p_tipo = 'visita' and (p_ultima is null or p_ultima < lc__inicio(p, hoje)) then
      insert into lc_medicao values (p, lc__inicio(p, hoje), 'aparelho', 1) on conflict (periodo, inicio, medida) do update set n = lc_medicao.n + 1;
    end if;
  end loop;
end $$;

-- números para o painel: o período atual e o anterior
create or replace function public.lc_numeros(p_token text) returns jsonb language plpgsql stable security definer set search_path = public, extensions
as $$ declare hoje date := (now() at time zone 'America/Sao_Paulo')::date; begin
  if lc__quem(p_token) is null then return '{"erro":"sessao"}'; end if;
  return jsonb_build_object('desde', (select min(inicio) from lc_medicao where periodo = 'dia'),
    'periodos', (select jsonb_agg(jsonb_build_object('periodo', x.p, 'inicio', x.i, 'atual', lc__soma(x.p, x.i), 'antes', lc__soma(x.p, lc__inicio(x.p, x.i - 1))) order by x.o)
      from (select p, o, lc__inicio(p, hoje) i from unnest(array['dia', 'semana', 'mes', 'semestre', 'ano']) with ordinality u(p, o)) x));
end $$;
create or replace function public.lc__soma(p text, i date) returns jsonb language sql stable set search_path = public
as $$ select jsonb_build_object('visitas', coalesce(sum(n) filter (where medida = 'visita'), 0), 'aparelhos', coalesce(sum(n) filter (where medida = 'aparelho'), 0),
  'orcamentos', coalesce(sum(n) filter (where medida = 'orcamento'), 0)) from lc_medicao where periodo = p and inicio = i $$;

revoke execute on function public.lc__inicio(text, date), public.lc__soma(text, date) from public, anon, authenticated;
revoke execute on function public.lc_contar(text, date), public.lc_numeros(text) from public, authenticated;
grant execute on function public.lc_contar(text, date), public.lc_numeros(text) to anon;
