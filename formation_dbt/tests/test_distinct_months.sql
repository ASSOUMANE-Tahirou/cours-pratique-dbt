-- Ce test vérifie que les données transformées contiennent des trajets pour les 12 mois de l'année 2024
-- Il s'assure que les filtres temporels appliqués dans la transformation sont corrects et que les données couvrent bien toute l'année
-- Si le test échoue, cela signifie que les données transformées ne contiennent pas de trajets pour tous les mois de l'année 2024, ce qui pourrait indiquer un problème dans les filtres temporels appliqués dans la transformation

-- CTE : extraire les mois distincts présents dans les données
with months as (
    select distinct extract(month from tpep_dropoff_datetime) as month
    from {{ ref('transform') }}  -- référence le modèle transform
)

-- Le test retourne 0 ligne si count = 12 (tous les mois présents) → PASS
-- Le test retourne 1 ligne si count ≠ 12 (mois manquants) → FAIL
select count(*)
from months
having count(*) <> 12  -- échoue si le nombre de mois distincts est différent de 12