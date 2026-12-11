/* Calculate how many blocks from which table are currently cached */

WITH counts AS (
  SELECT relfilenode, count(*) AS buffers
  FROM pg_buffercache
  WHERE reldatabase = (SELECT oid FROM pg_database WHERE datname = current_database())
  GROUP BY relfilenode
)
SELECT c.relname, sum(b.buffers)::bigint AS buffers
FROM counts b
INNER JOIN pg_class c ON c.relfilenode = b.relfilenode
GROUP BY c.relname
ORDER BY 2 DESC
LIMIT %{limit};
