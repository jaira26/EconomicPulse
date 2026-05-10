USE economicpulse;

-- =============================================
-- QUERY 1: List all regions with their type
-- (metro, county, or state)
-- =============================================
SELECT
    r.REGIONID,
    r.REGIONNAME,
    r.STATECODE,
    r.POPULATION,
    CASE
        WHEN ma.REGIONID IS NOT NULL THEN 'Metropolitan Area'
        WHEN c.REGIONID  IS NOT NULL THEN 'County'
        WHEN s.REGIONID  IS NOT NULL THEN 'State'
        ELSE 'Unclassified'
    END AS REGIONTYPE
FROM REGION r
LEFT JOIN METROPOLITAN_AREA ma ON r.REGIONID = ma.REGIONID
LEFT JOIN COUNTY c             ON r.REGIONID = c.REGIONID
LEFT JOIN STATE s              ON r.REGIONID = s.REGIONID
ORDER BY REGIONTYPE, r.REGIONNAME;

-- =============================================
-- QUERY 2: Average unemployment rate per region
-- =============================================
SELECT
    r.REGIONNAME,
    ei.INDICATORNAME,
    ROUND(AVG(t.VALUE), 2) AS AVG_UNEMPLOYMENT_RATE
FROM TIME_SERIES_OBSERVATION t
JOIN REGION r             ON t.REGIONID    = r.REGIONID
JOIN ECONOMIC_INDICATOR ei ON t.INDICATORID = ei.INDICATORID
WHERE ei.INDICATORNAME = 'Unemployment Rate'
GROUP BY r.REGIONNAME, ei.INDICATORNAME
ORDER BY AVG_UNEMPLOYMENT_RATE DESC;

-- =============================================
-- QUERY 3: All documents referencing more
-- than 2 regions
-- =============================================
SELECT
    d.DOCUMENTID,
    d.TITLE,
    d.DOCTYPE,
    d.SENTIMENTSCORE,
    COUNT(dr.REGIONID) AS REGION_COUNT
FROM DOCUMENT d
JOIN DOCUMENT_REGION dr ON d.DOCUMENTID = dr.DOCUMENTID
GROUP BY d.DOCUMENTID, d.TITLE, d.DOCTYPE, d.SENTIMENTSCORE
HAVING COUNT(dr.REGIONID) > 2
ORDER BY REGION_COUNT DESC;

-- =============================================
-- QUERY 4: Industry hierarchy — show parent
-- and child industries
-- =============================================
SELECT
    parent.INDUSTRYNAME  AS PARENT_INDUSTRY,
    parent.NAICSCODE     AS PARENT_NAICS,
    child.INDUSTRYNAME   AS CHILD_INDUSTRY,
    child.NAICSCODE      AS CHILD_NAICS,
    child.NAICSLEVEL     AS LEVEL
FROM INDUSTRY child
JOIN INDUSTRY parent ON child.PARENTINDUSTRYID = parent.INDUSTRYID
ORDER BY parent.INDUSTRYNAME;

-- =============================================
-- QUERY 5: Most active users by query count
-- =============================================
SELECT
    u.NAME,
    u.EMAIL,
    u.ROLE,
    u.ORGANIZATION,
    COUNT(uq.QUERYID) AS TOTAL_QUERIES
FROM USER u
JOIN USER_QUERY uq ON u.USERID = uq.USERID
GROUP BY u.USERID, u.NAME, u.EMAIL, u.ROLE, u.ORGANIZATION
ORDER BY TOTAL_QUERIES DESC;

-- =============================================
-- QUERY 6: Latest housing price index per region
-- =============================================
SELECT
    r.REGIONNAME,
    ei.INDICATORNAME,
    t.VALUE            AS LATEST_VALUE,
    t.OBSERVATIONDATE  AS LATEST_DATE
FROM TIME_SERIES_OBSERVATION t
JOIN REGION r              ON t.REGIONID    = r.REGIONID
JOIN ECONOMIC_INDICATOR ei ON t.INDICATORID = ei.INDICATORID
WHERE ei.CATEGORY = 'housing'
  AND t.OBSERVATIONDATE = (
      SELECT MAX(t2.OBSERVATIONDATE)
      FROM TIME_SERIES_OBSERVATION t2
      WHERE t2.REGIONID    = t.REGIONID
        AND t2.INDICATORID = t.INDICATORID
  )
ORDER BY r.REGIONNAME;

-- =============================================
-- QUERY 7: Regions with population over 2 million
-- and their GDP observations
-- =============================================
SELECT
    r.REGIONNAME,
    r.POPULATION,
    ei.INDICATORNAME,
    t.VALUE           AS GDP_VALUE,
    t.OBSERVATIONDATE
FROM REGION r
JOIN TIME_SERIES_OBSERVATION t  ON r.REGIONID    = t.REGIONID
JOIN ECONOMIC_INDICATOR ei       ON t.INDICATORID = ei.INDICATORID
WHERE r.POPULATION > 2000000
  AND ei.CATEGORY = 'gdp'
ORDER BY r.REGIONNAME, t.OBSERVATIONDATE;

-- =============================================
-- QUERY 8: Documents with negative sentiment
-- and the regions they reference
-- =============================================
SELECT
    d.TITLE,
    d.SENTIMENTSCORE,
    d.DOCTYPE,
    r.REGIONNAME,
    r.STATECODE
FROM DOCUMENT d
JOIN DOCUMENT_REGION dr ON d.DOCUMENTID = dr.DOCUMENTID
JOIN REGION r           ON dr.REGIONID  = r.REGIONID
WHERE d.SENTIMENTSCORE < 0
ORDER BY d.SENTIMENTSCORE ASC;

-- =============================================
-- QUERY 9: User query summary — count by type
-- =============================================
SELECT
    uq.QUERYTYPE,
    COUNT(*)            AS TOTAL_QUERIES,
    COUNT(DISTINCT uq.USERID)   AS UNIQUE_USERS,
    MIN(uq.QUERYDATE)   AS FIRST_QUERY,
    MAX(uq.QUERYDATE)   AS LATEST_QUERY
FROM USER_QUERY uq
GROUP BY uq.QUERYTYPE
ORDER BY TOTAL_QUERIES DESC;

-- =============================================
-- QUERY 10: Full analytics target breakdown —
-- show whether target is region or industry
-- =============================================
SELECT
    at.TARGETID,
    at.TARGETTYPE,
    at.DESCRIPTION,
    COALESCE(r.REGIONNAME, i.INDUSTRYNAME) AS TARGET_NAME,
    COALESCE(r.STATECODE, i.NAICSCODE)     AS TARGET_CODE,
    COUNT(uq.QUERYID)                      AS TIMES_QUERIED
FROM ANALYTICS_TARGET at
LEFT JOIN REGION r    ON at.REGIONID   = r.REGIONID
LEFT JOIN INDUSTRY i  ON at.INDUSTRYID = i.INDUSTRYID
LEFT JOIN USER_QUERY uq ON at.TARGETID = uq.TARGETID
GROUP BY at.TARGETID, at.TARGETTYPE, at.DESCRIPTION,
         TARGET_NAME, TARGET_CODE
ORDER BY TIMES_QUERIED DESC;

-- =================================================
-- QUERY 11: Users with No Risk Queries (NOT EXISTS) 
--  Find users who have NOT run any risk queries
-- =================================================
SELECT 
    u.NAME,
    u.ROLE,
    u.ORGANIZATION
FROM USER u
WHERE NOT EXISTS (
    SELECT 1 
    FROM USER_QUERY uq
    WHERE uq.USERID = u.USERID
    AND uq.QUERYTYPE = 'risk'
);

-- ===================================================================
-- QUERY 12: Metro Areas and State Capitals (UNION)
-- Combine list of all regions from Metropolitan Area and State tables
-- ===================================================================
SELECT 
    ma.PRIMARYCITY AS NAME,
    'Metropolitan Area' AS TYPE,
    r.STATECODE
FROM METROPOLITAN_AREA ma
JOIN REGION r ON ma.REGIONID = r.REGIONID

UNION

SELECT 
    s.CAPITALCITY AS NAME,
    'State Capital' AS TYPE,
    r.STATECODE
FROM STATE s
JOIN REGION r ON s.REGIONID = r.REGIONID
ORDER BY TYPE, NAME;

-- =======================================================================
-- QUERY 13: Metro Areas and State Capitals (UNION)
-- show each region's population vs average population across all regions
-- =======================================================================
SELECT 
    r.REGIONNAME,
    r.POPULATION,
    (SELECT AVG(POPULATION) FROM REGION) AS AVG_POPULATION,
    ROUND(r.POPULATION / (SELECT AVG(POPULATION) FROM REGION) * 100, 1) 
        AS PCT_OF_AVERAGE,
    sub.TOTAL_OBSERVATIONS
FROM REGION r
JOIN (
    SELECT 
        REGIONID,
        COUNT(*) AS TOTAL_OBSERVATIONS
    FROM TIME_SERIES_OBSERVATION
    GROUP BY REGIONID
) AS sub ON r.REGIONID = sub.REGIONID
ORDER BY r.POPULATION DESC;
