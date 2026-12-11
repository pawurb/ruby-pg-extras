/* Calculates percentages of relations buffered in database share buffer */

WITH counts AS (
  SELECT relfilenode, count(*) AS buffers
  FROM pg_buffercache
  WHERE reldatabase = (SELECT oid FROM pg_database WHERE datname = current_database())
  GROUP BY relfilenode
), top AS (
  SELECT c.oid, c.relname, b.buffers
  FROM counts b
  INNER JOIN pg_class c ON c.relfilenode = b.relfilenode
  ORDER BY b.buffers DESC
  LIMIT %{limit}
)
SELECT
  relname,
  pg_size_pretty(buffers * 8192) AS buffered,
  round(100.0 * buffers / (SELECT setting FROM pg_settings WHERE name = 'shared_buffers')::integer, 1) AS buffer_percent,
  round(100.0 * buffers * 8192 / pg_table_size(oid), 1) AS percent_of_relation
FROM top
ORDER BY buffers DESC;
