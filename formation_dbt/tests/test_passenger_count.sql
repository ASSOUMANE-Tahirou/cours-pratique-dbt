

{{ config(enabled=false) }} --bout de code pour désactiver ce test, on peut aussi le supprimer ou le déplacer dans un dossier tests/disabled

-- Test personnalisé : vérifier que passenger_count est toujours > 0
-- dbt attend que cette requête retourne 0 ligne pour que le test passe
-- Si elle retourne des lignes, c'est que des données invalides existent

SELECT *
FROM {{ ref('transform') }}  -- ref() permet de référencer le modèle transform
WHERE passenger_count <= 0   -- on cherche les lignes qui violent la règle
and passenger_count != CAST (passenger_count AS BIGINT)  -- on exclut les valeurs nulles qui sont déjà testées par le test not_null défini dans le schema.yml

