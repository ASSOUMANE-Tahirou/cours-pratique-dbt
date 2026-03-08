--bout de code ajouté à la fin afin de s'assurer que les données sont filtrées correctement et que les trajets avec durée nulle sont exclus
-- avoir les données transformées dans un fichier Parquet pour une utilisation rapide en aval
{{ config(
    materialized='external',
    location='output/trips_2024_transformed.parquet',
    format='parquet'
)}}

-- ============================================================
-- CODE DE TRANSFORMATION DES DONNÉES
-- Architecture en CTEs (Common Table Expressions) pour
-- décomposer la transformation étape par étape
-- ============================================================

with source_data as (
    -- ============================================================
    -- CTE 1 : SOURCE DE DONNÉES
    -- Lecture des données brutes depuis le fichier Parquet distant
    -- On exclut les colonnes non nécessaires pour la transformation
    -- ============================================================
    select * EXCLUDE (VendorID, RateCodeID)
    -- VendorID : identifiant du fournisseur — pas utile pour l'analyse
    -- RateCodeID : code tarifaire — remplacé par payment_method dans la transformation
    from {{ source('tlc_taxi_trips', 'raw_yellow_tripdata') }}
    -- source() permet de référencer la source définie dans sources.yml
    -- Ne jamais mettre l'URL directement ici — toujours passer par source()
),

filtered_data as (
    -- ============================================================
    -- CTE 2 : FILTRAGE DES DONNÉES
    -- Suppression des lignes aberrantes et de mauvaise qualité
    -- identifiées lors de l'analyse exploratoire
    -- ============================================================
    select *
    from source_data
    where 
        passenger_count > 0             -- exclure les trajets sans passager (valeur nulle ou 0)
        and trip_distance > 0           -- exclure les trajets avec distance nulle ou négative
        and total_amount > 0            -- exclure les trajets avec montant total nul ou négatif
        and fare_amount > 0             -- exclure les trajets avec tarif de base nul ou négatif
                                        -- (un trajet peut avoir total_amount > 0 mais fare_amount = 0
                                        -- grâce aux taxes et surcharges)
        and tpep_pickup_datetime < tpep_dropoff_datetime
                                        -- exclure les trajets avec heure de départ >= heure d'arrivée
                                        -- (données corrompues ou erreurs de saisie)
        and store_and_fwd_flag = 'N'    -- garder uniquement les trajets transmis en temps réel
                                        -- Y = stocké hors connexion → données potentiellement incorrectes
        and tip_amount >= 0             -- exclure les pourboires négatifs (anomalies financières)
                                        -- 0 est autorisé car les pourboires cash ne sont pas enregistrés
        and payment_type IN (1, 2)      -- garder uniquement Cash (2) et Carte bancaire (1)
                                        -- exclure : 0=Flex, 3=No charge, 4=Dispute, 5=Unknown, 6=Voided
),

transformed_data as (
    -- ============================================================
    -- CTE 3 : TRANSFORMATION DES DONNÉES
    -- Calcul de nouvelles colonnes et mise en forme des données
    -- pour faciliter l'analyse en aval
    -- ============================================================
    select 
        cast(passenger_count as bigint) as passenger_count,
        -- cast en BIGINT pour standardiser le type de données
        -- et éviter les problèmes de type lors de l'analyse

        case 
            when payment_type = 1 then 'Credit Card'
            when payment_type = 2 then 'Cash'
        end as payment_method,
        -- remplacement des codes numériques par des labels lisibles
        -- pour faciliter l'analyse et la visualisation des données

        date_diff('minute', tpep_pickup_datetime, tpep_dropoff_datetime) as trip_duration_minutes,
        -- calcul de la durée du trajet en minutes
        -- date_diff retourne la différence entre deux timestamps
        -- on utilise 'minute' comme unité de mesure

        * exclude (passenger_count, payment_type)
        -- on exclut passenger_count et payment_type car ils ont été
        -- recalculés/remplacés par les colonnes ci-dessus
        from filtered_data
),

final_data as (
    -- ============================================================
    -- CTE 4 : FILTRAGE TEMPOREL
    -- On ne conserve que les trajets de l'année 2024
    -- afin d'exclure les dates aberrantes identifiées
    -- lors de l'analyse exploratoire (ex: dates en 2002)
    -- ============================================================
    select *
    from transformed_data
    where
        YEAR(tpep_pickup_datetime) = 2024   -- garder uniquement les prises en charge en 2024
        and YEAR(tpep_dropoff_datetime) = 2024  -- garder uniquement les déposées en 2024
        -- ces filtres éliminent les dates aberrantes présentes dans les données brutes
        -- ex: tpep_pickup_datetime = 2002-12-31 identifié dans le summarize exploratoire
)

-- ============================================================
-- SELECT FINAL
-- On filtre une dernière fois sur la durée du trajet
-- pour s'assurer qu'aucun trajet avec durée nulle ne passe
-- ============================================================
select *
from final_data
where trip_duration_minutes > 0
-- dernière vérification : la durée doit être positive
-- (redondant avec filtered_data mais sécurité supplémentaire)