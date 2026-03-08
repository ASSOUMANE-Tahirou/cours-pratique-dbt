{{ config(enabled=false) }} --bout de code pour désactiver ce test, on peut aussi le supprimer ou le déplacer dans un dossier tests/disabled

SELECT *
FROM {{ ref('transform') }}  -- ref() permet de référencer le modèle transform
WHERE trip_distance <= 0  -- on cherche les lignes qui violent la règle