-- ═══════════════════════════════════════════════════════════════
-- ORDERIX — Migration 0007 : prévenir les amies d'un temps du jour.
-- Note 226 (« quand quelqu'un de ton équipe fait un temps il faut que on
-- ait une notification »). Un premier temps gagnant du jour met en file un
-- avis pour chaque membre des groupes de la joueuse, sauf elle. La veille
-- du PC vide la file (amies_a_prevenir) et envoie les messages Firebase.
--
-- La file ne doit JAMAIS empêcher un temps d'être enregistré : toute
-- erreur du déclencheur est avalée.
-- Un avis par amie, par jour : un temps amélioré ensuite n'en crée pas.
--
-- Dépend de retours_admin_ok (Tools/retours/supabase.sql du dépôt Unity),
-- donc à appliquer après lui :
--   python Tools/retours/appliquer_sql.py ..\Orderix\supabase\migrations\0007_temps_amies.sql
-- Retour arrière : drop trigger results_avis_amies on public.results;
-- ═══════════════════════════════════════════════════════════════

create table if not exists public.avis_amies (
    pour      uuid not null references auth.users (id) on delete cascade,
    de        uuid not null references auth.users (id) on delete cascade,
    year      int  not null,
    day       int  not null,
    cree_le   timestamptz not null default now(),
    envoye_le timestamptz,
    primary key (pour, de, year, day)
);
create index if not exists avis_amies_attente on public.avis_amies (cree_le) where envoye_le is null;
alter table public.avis_amies enable row level security;
revoke all on public.avis_amies from anon, authenticated;

create or replace function public._avis_amies()
returns trigger
language plpgsql security definer set search_path = public
as $$
begin
    begin
        -- seulement le puzzle d'aujourd'hui (à un jour près pour les fuseaux) : un rattrapage du calendrier ne dérange personne
        if new.status = 'win' and new.year = extract(year from now() at time zone 'utc')::int
           and abs(new.day - extract(doy from now() at time zone 'utc')::int) <= 1 then
            insert into avis_amies (pour, de, year, day)
            select distinct elle.user_id, new.user_id, new.year, new.day
              from friend_members moi
              join friend_members elle on elle.group_id = moi.group_id and elle.user_id <> moi.user_id
             where moi.user_id = new.user_id
            on conflict do nothing;
        end if;
    exception when others then
        null;
    end;
    return new;
end;
$$;

drop trigger if exists results_avis_amies on public.results;
create trigger results_avis_amies after insert on public.results
    for each row execute function public._avis_amies();

-- Les avis à envoyer, marqués envoyés dans le même geste (jamais deux fois). Un avis de plus de trois heures n'est plus une nouvelle.
create or replace function public.amies_a_prevenir(p_cle text)
returns table (pour uuid, pseudo text, temps_ms int, mon_temps_ms int, annee int, jour int)
language plpgsql security definer set search_path = public
as $$
begin
    if not retours_admin_ok(p_cle) then raise exception 'clé refusée'; end if;
    delete from avis_amies a where a.cree_le < now() - interval '7 days';
    return query
    with pris as (
        update avis_amies a set envoye_le = now()
         where a.envoye_le is null and a.cree_le > now() - interval '3 hours'
        returning a.pour, a.de, a.year, a.day
    )
    select p.pour, coalesce(pr.pseudo::text, 'Une amie'), r.time_ms, m.time_ms, p.year, p.day
      from pris p
      join results r on r.user_id = p.de and r.year = p.year and r.day = p.day and r.status = 'win'
      left join results m on m.user_id = p.pour and m.year = p.year and m.day = p.day and m.status = 'win'
      left join profiles pr on pr.id = p.de;
end;
$$;

revoke execute on function public._avis_amies()          from public, anon, authenticated;
revoke execute on function public.amies_a_prevenir(text) from public;
grant  execute on function public.amies_a_prevenir(text) to anon, authenticated;

-- L'API relit la liste des fonctions, sinon elle répond « fonction absente ».
notify pgrst, 'reload schema';
