-- ============================================================
-- TEST GLOBAL : vérification de l'ensemble des transformations
-- effectuées dans transform.sql sur les données NYC TLC 2024
-- dbt attend 0 ligne en retour pour que le test passe
-- Chaque condition recherche des anomalies dans les données
-- ============================================================

SELECT *
FROM {{ ref('transform') }}
WHERE

    -- ============================================================
    -- TESTS TEMPORELS
    -- Vérification des dates et de la durée du trajet
    -- ============================================================

    tpep_pickup_datetime IS NULL                        -- date de prise en charge nulle
    OR tpep_dropoff_datetime IS NULL                    -- date de dépose nulle
    OR tpep_pickup_datetime >= tpep_dropoff_datetime    -- date de prise en charge >= date de dépose
    OR trip_duration_minutes <= 0                       -- durée du trajet nulle ou négative

    -- ============================================================
    -- TESTS TRAJET
    -- Vérification de la distance et du nombre de passagers
    -- ============================================================

    OR trip_distance IS NULL                            -- distance nulle
    OR trip_distance <= 0                               -- distance négative ou nulle
    OR passenger_count IS NULL                          -- nombre de passagers nul
    OR passenger_count <= 0                             -- nombre de passagers négatif ou nul
    OR passenger_count != CAST(passenger_count AS BIGINT) -- type incorrect après cast
    OR PULocationID IS NULL                             -- zone de départ nulle
    OR DOLocationID IS NULL                             -- zone d'arrivée nulle

    -- ============================================================
    -- TESTS QUALITÉ DES DONNÉES
    -- Vérification des flags et modes de paiement
    -- ============================================================

    OR store_and_fwd_flag IS NULL                       -- flag de stockage nul
    OR store_and_fwd_flag != 'N'                        -- trajets hors connexion non filtrés
    OR payment_method IS NULL                           -- mode de paiement nul
    OR payment_method NOT IN ('Credit Card', 'Cash')    -- mode de paiement invalide

    -- ============================================================
    -- TESTS MONTANTS
    -- Vérification des montants facturés au passager
    -- ============================================================

    OR fare_amount IS NULL                              -- tarif de base nul
    OR fare_amount <= 0                                 -- tarif de base négatif ou nul
    OR total_amount IS NULL                             -- montant total nul
    OR total_amount <= 0                                -- montant total négatif ou nul
    OR tip_amount IS NULL                               -- pourboire nul
    OR tip_amount < 0                                   -- pourboire négatif

    -- ============================================================
    -- TESTS TAXES ET SURCHARGES
    -- Vérification des taxes et surcharges appliquées
    -- ============================================================

    OR tolls_amount IS NULL                             -- péages nuls
    OR tolls_amount < 0                                 -- péages négatifs
    OR improvement_surcharge IS NULL                    -- surtaxe d'amélioration nulle
    OR congestion_surcharge IS NULL                     -- surtaxe de congestion nulle
    OR extra IS NULL                                    -- frais supplémentaires nuls
    OR mta_tax IS NULL                                  -- taxe MTA nulle
    OR Airport_fee IS NULL                              -- frais d'aéroport nuls
    OR Airport_fee < 0                                  -- frais d'aéroport négatifs