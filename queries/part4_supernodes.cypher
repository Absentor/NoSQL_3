// Find nodes with the highest number of relationships

MATCH (n)
OPTIONAL MATCH (n)-[r]-()
WITH n, labels(n) AS nodeLabels, count(r) AS degree
RETURN
    nodeLabels,
    properties(n) AS nodeProperties,
    degree
ORDER BY degree DESC
LIMIT 30;

// Check relationship count for all Genre nodes

MATCH (g:Genre)
OPTIONAL MATCH (g)-[r]-()
RETURN
    g.name AS genre,
    count(r) AS degree
ORDER BY degree DESC;