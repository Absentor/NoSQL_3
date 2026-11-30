// 1. Thriller movies with average rating above 4.0

MATCH (m:Movie)-[:HAS_GENRE]->(:Genre {name: 'Thriller'})
MATCH (:User)-[r:RATED]->(m)
WITH m, avg(r.rating) AS avgRating, count(r) AS ratingCount
WHERE avgRating > 4.0
RETURN
    m.title AS movie,
    round(avgRating, 2) AS averageRating,
    ratingCount
ORDER BY averageRating DESC, ratingCount DESC;

// 2. Users who rated more than 50 movies with 5 stars

MATCH (u:User)-[r:RATED]->(:Movie)
WHERE r.rating = 5
WITH u, count(r) AS fiveStarCount
WHERE fiveStarCount > 50
RETURN
    u.userId AS userId,
    fiveStarCount
ORDER BY fiveStarCount DESC;

// 3. Movies rated 4 or higher by both users 1 and 2

MATCH (u1:User {userId: 1})-[r1:RATED]->(m:Movie)<-[r2:RATED]-(u2:User {userId: 2})
WHERE r1.rating >= 4 AND r2.rating >= 4
RETURN
    m.movieId AS movieId,
    m.title AS movie,
    r1.rating AS user1Rating,
    r2.rating AS user2Rating
ORDER BY movie;

// 4. Genres with average rating and total number of ratings
MATCH (g:Genre)<-[:HAS_GENRE]-(m:Movie)<-[r:RATED]-(:User)
WITH g, avg(r.rating) AS avgRating, count(r) AS ratingCount
RETURN
    g.name AS genre,
    round(avgRating, 2) AS averageRating,
    ratingCount
ORDER BY averageRating DESC, ratingCount DESC;

// 5. Recommendations based on users with similar taste
MATCH (target:User {userId: 1})-[r1:RATED]->(common:Movie)<-[r2:RATED]-(similar:User)
WHERE r1.rating >= 4 AND r2.rating >= 4 AND target <> similar
WITH target, similar, count(DISTINCT common) AS commonLikes
WHERE commonLikes >= 3

MATCH (similar)-[rec:RATED]->(candidate:Movie)
WHERE rec.rating >= 4
  AND NOT EXISTS {
      MATCH (target)-[:RATED]->(candidate)
  }
WITH candidate,
     count(DISTINCT similar) AS recommenderCount,
     avg(rec.rating) AS avgRecommendationRating
RETURN
    candidate.title AS movie,
    recommenderCount,
    round(avgRecommendationRating, 2) AS averageRating
ORDER BY recommenderCount DESC, averageRating DESC
LIMIT 10;

// 6. Shortest path between two users through rated movies

MATCH (u1:User {userId: 1}), (u2:User {userId: 2})
MATCH p = shortestPath((u1)-[:RATED*..6]-(u2))
RETURN
    [n IN nodes(p) |
        CASE
            WHEN n:User THEN 'User ' + toString(n.userId)
            ELSE n.title
        END
    ] AS path,
    length(p) AS hops;